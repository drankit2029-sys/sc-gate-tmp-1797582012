/// Settings + reminders wiring: the section renders only when a scheduler is
/// injected, and its controls drive that scheduler through the existing seams.
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/monetization/purchase_service.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';
import 'package:study_companion/feature/settings/settings_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

import '../reminders/reminder_test_support.dart';

/// Billing is not under test here; a settled owned state keeps Settings quiet.
class _FakePurchaseController implements PurchaseController {
  @override
  PurchaseState get currentState => const PurchaseOwned();

  @override
  String get productId => kPremiumProductId;

  @override
  Stream<PurchaseState> get state =>
      Stream<PurchaseState>.value(const PurchaseOwned());

  @override
  Future<void> init() async {}

  @override
  Future<void> buyUnlock() async {}

  @override
  Future<void> restore() async {}

  @override
  Future<void> dispose() async {}
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  required SettingsScreen screen,
}) async {
  // Tall surface so every section is laid out and tappable.
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pump();
}

void main() {
  testWidgets('section headers keep the page rail, row content the card rail', (
    tester,
  ) async {
    final harness = buildScheduler();
    await _pumpSettings(
      tester,
      screen: SettingsScreen(
        purchaseService: _FakePurchaseController(),
        reminderScheduler: harness.scheduler,
      ),
    );

    // Round-58 census of the 411 settings golden: header ink starts x18
    // (box x16) for About/Monetization/Privacy/Reminders/Data, while a
    // ListTile's leading icon box is x32 and its title ink x74. The split is
    // deliberate (see _SectionHeader): x16 is the container rail, x32 the
    // row-content rail.
    for (final label in <String>[
      'About',
      'Monetization',
      'Privacy',
      'Reminders',
      'Data',
    ]) {
      expect(tester.getRect(find.text(label)).left, 16, reason: label);
    }

    final about = find.byKey(const ValueKey('settings-about'));
    final icon = tester.getRect(
      find.descendant(of: about, matching: find.byIcon(Icons.info_outline)),
    );
    final title = tester.getRect(
      find.descendant(of: about, matching: find.text('Study Companion')),
    );
    expect(icon.left, 32);
    expect(title.left, icon.right + 16);
  });

  testWidgets('no scheduler means no Reminders section', (tester) async {
    await _pumpSettings(
      tester,
      screen: SettingsScreen(purchaseService: _FakePurchaseController()),
    );

    expect(find.text('Reminders'), findsNothing);
    expect(find.byKey(const ValueKey('reminder-enable')), findsNothing);
  });

  testWidgets('an unsupported platform hides the Reminders section', (
    tester,
  ) async {
    final harness = buildScheduler(platform: ReminderPlatform.unsupported);
    await _pumpSettings(
      tester,
      screen: SettingsScreen(
        purchaseService: _FakePurchaseController(),
        reminderScheduler: harness.scheduler,
      ),
    );

    // No toggle that can only dead-end on UnsupportedPlatform.
    expect(find.text('Reminders'), findsNothing);
    expect(find.byKey(const ValueKey('reminder-enable')), findsNothing);
  });

  testWidgets(
    'injected scheduler renders the section and schedules on enable',
    (tester) async {
      final harness = buildScheduler();
      await _pumpSettings(
        tester,
        screen: SettingsScreen(
          purchaseService: _FakePurchaseController(),
          reminderScheduler: harness.scheduler,
        ),
      );

      expect(find.text('Reminders'), findsOneWidget);
      expect(find.byKey(const ValueKey('reminder-enable')), findsOneWidget);
      expect(find.byKey(const ValueKey('reminder-hour')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('reminder-enable')));
      await tester.pumpAndSettle();
      // The first ask is primed in-app before the OS dialog.
      await tester.tap(find.byKey(const ValueKey('reminder-prime-continue')));
      await tester.pumpAndSettle();

      expect(harness.notifier.calls, hasLength(1));
      expect(
        find.byKey(const ValueKey('reminder-outcome-inexact')),
        findsOneWidget,
      );
    },
  );

  testWidgets('the 891 golden ends mid-list: the list is taller than the '
      'viewport', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = buildScheduler();
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: SettingsScreen(
          purchaseService: _FakePurchaseController(),
          reminderScheduler: harness.scheduler,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final list = find.byType(ListView);
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;
    // The golden is the top of the list, and the viewport is the whole body:
    // the row at y890 is a slice of the next card, not a bar laid out past the
    // screen. The list is taller than the 891 px viewport, so the fold is the
    // viewport boundary and the rest is reached by scrolling.
    expect(position.pixels, 0);
    expect(tester.getRect(list).bottom, 891);
    expect(position.maxScrollExtent, greaterThan(0));

    // Trailing controls share the card's 16 px content rail (the M3 ListTile
    // default is 24): the 90x48 hour pill's right edge is 16 from the card
    // box, matching the leading icon. Its height is unchanged at 48.
    final hourRow = find.byKey(const ValueKey('reminder-hour'));
    final hourCard = tester.getRect(
      find.ancestor(of: hourRow, matching: find.byType(Card)).first,
    );
    final hourPill = tester.getRect(
      find.byKey(const ValueKey('reminder-hour-accent')),
    );
    expect(hourCard.right - hourPill.right, 16);
    expect(hourPill.height, 48);

    // Round-56: the card keeps its 16 px bottom padding box below the last
    // row (before it ended flush, leaving the pill 2 px above the inner
    // edge). The row box is one [FeatureMetrics.cardPadding] above the
    // card's bottom edge; the painted pill adds the ListTile's own centring
    // slack on top of that.
    final hourRowRect = tester.getRect(hourRow);
    expect(hourCard.bottom - hourRowRect.bottom, FeatureMetrics.cardPadding);
    expect(
      hourCard.bottom - hourPill.bottom,
      greaterThanOrEqualTo(FeatureMetrics.cardPadding),
    );

    // Scrolling to the end clears the fold and lands on the ListView's own
    // 24 px bottom padding - the content was always reachable, never clipped
    // by a missing pad.
    await tester.drag(list, Offset(0, -position.maxScrollExtent - 100));
    await tester.pumpAndSettle();
    expect(position.pixels, position.maxScrollExtent);
    final last = tester.getRect(
      find.byKey(const ValueKey('settings-last-backup')),
    );
    expect(last.bottom, lessThanOrEqualTo(891));
    expect(last.bottom, closeTo(891 - 24, 1));
  });

  testWidgets('plain-row trailing chevrons sit on the 16 px content rail', (
    tester,
  ) async {
    await _pumpSettings(
      tester,
      screen: SettingsScreen(purchaseService: _FakePurchaseController()),
    );

    // Round-53 census: the chevron's 24 px icon box ends at x378 of the 411
    // golden (16 from the x394 page edge), the same rail as the leading icon
    // and the in-card controls. The glyph ink ends at x370 because
    // chevron_right only paints ~8 px inside its 24 px box - the box, not the
    // ink, is the rail. Assert the box on both plain rows.
    final listRect = tester.getRect(find.byType(ListView));
    for (final key in <String>['settings-privacy', 'settings-ad-privacy']) {
      final tile = find.byKey(ValueKey(key));
      if (tile.evaluate().isEmpty) continue;
      final icons = find.descendant(of: tile, matching: find.byType(Icon));
      expect(
        tester.getRect(icons.first).left - listRect.left,
        FeatureMetrics.pageHorizontal * 2,
        reason: key,
      );
      expect(
        listRect.right - tester.getRect(icons.last).right,
        FeatureMetrics.pageHorizontal * 2,
        reason: key,
      );
    }
  });

  testWidgets('a denied permission surfaces the request action', (
    tester,
  ) async {
    final harness = buildScheduler(checkOutcome: PermissionOutcome.denied);
    await _pumpSettings(
      tester,
      screen: SettingsScreen(
        purchaseService: _FakePurchaseController(),
        reminderScheduler: harness.scheduler,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-prime-continue')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('reminder-outcome-denied')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('reminder-request-permission')));
    await tester.pumpAndSettle();
    // One OS request from enabling, one from the explicit Request button.
    expect(harness.permissions.requestCalls, 2);
  });
}
