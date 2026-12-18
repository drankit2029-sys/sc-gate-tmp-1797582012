/// App-shell navigation: the four destinations and the ad-surface rule.
library;

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/blocker/blocker_service.dart';
import 'package:study_companion/feature/blocker/focus_screen.dart';
import 'package:study_companion/feature/dashboard/dashboard_screen.dart';
import 'package:study_companion/feature/monetization/ad_banner.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';
import 'package:study_companion/feature/review/review_screen.dart';
import 'package:study_companion/feature/syllabus/syllabus_screen.dart';
import 'package:study_companion/feature/vault/ui/card_editor_screen.dart';
import 'package:study_companion/main.dart';

/// No platform channel in a widget test: every blocker call is answered here.
class _FakeBlocker implements BlockerApi {
  DateTime? unlockAt;

  final StreamController<BlockerEvent> _events =
      StreamController<BlockerEvent>.broadcast();
  bool running = false;

  @override
  Future<bool> hasUsageAccess() async => true;

  @override
  Future<bool> openUsageAccessSettings() async => true;

  @override
  Future<bool> hasOverlayPermission() async => true;

  @override
  Future<bool> openOverlaySettings() async => true;

  @override
  Future<bool> startBlocker({
    required List<String> blockedPackages,
    required Duration unlockMinutes,
    bool requestNotificationPermission = true,
  }) async {
    running = true;
    return true;
  }

  @override
  Future<bool> stopBlocker() async {
    running = false;
    return true;
  }

  @override
  Future<bool> clearBlockerData() async {
    running = false;
    return true;
  }

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> wasNotificationPermissionAsked() async => true;

  @override
  Future<bool> openNotificationSettings() async => true;

  @override
  Future<bool> grantUnlock(Duration duration) async => true;

  @override
  Future<DateTime?> unlockUntil() async => unlockAt;

  @override
  Future<bool> isBlockerRunning() async => running;

  @override
  Stream<BlockerEvent> get events => _events.stream;

  @override
  void dispose() {
    unawaited(_events.close());
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('four destinations switch and the banner stays off Review', (
    tester,
  ) async {
    // Tall phone surface so the Dashboard quick actions are laid out and
    // tappable (a >=720 width would be the rail layout, tested separately).
    tester.view.physicalSize = const Size(411, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocker = _FakeBlocker();
    final container = AppContainer(db, blockerClient: blocker);
    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    // Four destinations, opening on the Vault (the home surface).
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in <String>['Dashboard', 'Vault', 'Review', 'Syllabus']) {
      expect(find.text(label), findsOneWidget, reason: 'missing $label');
    }
    expect(find.text('Mistake Vault'), findsOneWidget);
    expect(find.byType(StudyAdBanner), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(StudyAdBanner), findsOneWidget);

    // The Focus block quick action pushes the blocker screen with the
    // container's client; no ad may appear on it.
    await tester.tap(find.byKey(const ValueKey('dashboard-action-focus')));
    await tester.pumpAndSettle();
    expect(find.byType(FocusScreen), findsOneWidget);
    expect(find.byType(StudyAdBanner), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // A due-reminder notification tap routes to Review.
    container.onReminderTap?.call(const ReminderPayload.dueReminder(2));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    // Hard rule: no ad surface on Review. The banner stays mounted (one
    // instance for the shell's lifetime) but collapses to nothing.
    expect(find.byType(StudyAdBanner), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsOneWidget);

    await tester.tap(find.text('Syllabus'));
    await tester.pump();
    // The seed loads from the asset bundle asynchronously; the screen itself
    // (and the absence of the banner) is what this test pins.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SyllabusScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    // Settings is not an ad surface either (round 36 panel: only Review,
    // Syllabus and Focus were pinned).
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsOneWidget);

    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Mistake Vault'), findsOneWidget);
    expect(find.byType(StudyAdBanner), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsNothing);

    await _unmount(tester);
  });

  testWidgets('a wide window uses a rail instead of the bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocker = _FakeBlocker();
    final container = AppContainer(db, blockerClient: blocker);
    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    // A desktop window is not a stretched phone: side rail, no bottom bar.
    expect(find.byKey(const ValueKey('shell-rail')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Switching works from the rail too (the Vault is the default tab).
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);

    // Dispose the shell inside the test so its stream timers are cancelled
    // before the binding checks for pending timers.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('switching tabs keeps each tab state', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocker = _FakeBlocker();
    final container = AppContainer(db, blockerClient: blocker);
    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('vault-search')),
      'motion',
    );
    await tester.pumpAndSettle();

    // Vault -> Review -> Vault crosses an ad surface boundary: the keep-alive
    // stack must survive it (the ad slot used to restructure the tree and
    // rebuild every tab's State - round 36 panel).
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();

    expect(find.text('motion'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('the dashboard Add-mistake action opens the Vault add sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocker = _FakeBlocker();
    final container = AppContainer(db, blockerClient: blocker);
    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add mistake'));
    await tester.pumpAndSettle();

    // It opens the add sheet, not just the Vault tab (round 35 panel).
    expect(find.text('Type mistake'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);

    await tester.tap(find.text('Type mistake'));
    await tester.pumpAndSettle();
    expect(find.byType(CardEditorScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _unmount(tester);
  });
}
