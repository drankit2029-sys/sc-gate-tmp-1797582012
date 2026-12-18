/// Settings section widget tests: one render per schedule outcome plus the
/// enable/disable, hour-picker, persistence and lifecycle interactions, all
/// over fake gateways (and an in-memory database for persistence).
library;

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';
import 'package:study_companion/feature/reminders/reminder_settings_section.dart';
import 'package:study_companion/feature/reminders/reminder_settings_store.dart';

import 'reminder_test_support.dart';

/// A settings repository whose reads wait for [gate], so a test can act
/// while the section's restore is still in flight.
class _GatedSettings extends SettingsRepository {
  _GatedSettings(super.db, this.gate);

  final Future<void> gate;

  @override
  Future<String?> getJson(String key) async {
    await gate;
    return super.getJson(key);
  }
}

Future<void> _pumpSection(
  WidgetTester tester,
  ReminderSettingsSection section,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: section)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('exact outcome renders the scheduled state', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialOutcome: ScheduledExact(
          pendingCount: 1,
          nextOccurrence: DateTime(2026, 12, 11, 19),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-exact')),
      findsOneWidget,
    );
    expect(find.text('Reminder scheduled'), findsOneWidget);
  });

  testWidgets('inexact outcome is labelled approximate', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialOutcome: ScheduledInexact(
          pendingCount: 1,
          nextOccurrence: DateTime(2026, 12, 11, 19),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-inexact')),
      findsOneWidget,
    );
    expect(find.text('Approximate reminder'), findsOneWidget);
    expect(
      find.textContaining('In-app due badges are always accurate'),
      findsOneWidget,
    );
    // No exact-alarm solicitation: the reminder is hour-level.
    expect(find.byKey(const ValueKey('reminder-exact-alarms')), findsNothing);
  });

  testWidgets('unsupported platform points at in-app badges', (tester) async {
    final f = buildScheduler(platform: ReminderPlatform.unsupported);
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialOutcome: const UnsupportedPlatform('this platform'),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-unsupported')),
      findsOneWidget,
    );
    expect(find.textContaining('In-app due badges still work'), findsOneWidget);
  });

  testWidgets('denied outcome offers one more request', (tester) async {
    final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialOutcome: const ReminderPermissionDenied(canRequestAgain: true),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-denied')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('reminder-request-permission')));
    await tester.pumpAndSettle();

    expect(f.permissions.requestCalls, 1);

    // The settings route is offered alongside: the OS can stop showing the
    // dialog while the flag still says "requestable".
    await tester.tap(
      find.byKey(const ValueKey('reminder-open-settings-denied')),
    );
    await tester.pumpAndSettle();
    expect(f.notifier.openSettingsCalls, 1);
  });

  testWidgets('permanently denied offers system settings', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialOutcome: const ReminderPermanentlyDenied(),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-permanent')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('reminder-open-settings')));
    await tester.pumpAndSettle();

    // The notification-specific screen (per-channel controls), not the
    // generic app-info page.
    expect(f.notifier.openSettingsCalls, 1);
    expect(f.permissions.openSettingsCalls, 0);
  });

  testWidgets('a blocked reminder does not claim it will fire', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialOutcome: const ReminderPermissionDenied(),
      ),
    );

    expect(find.textContaining('Reminds you at'), findsNothing);
    expect(find.textContaining('Notifications are blocked'), findsOneWidget);
  });

  testWidgets('a restricted outcome hides the settings route', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialOutcome: const ReminderPermissionDenied(
          canRequestAgain: false,
          offerSettings: false,
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-denied')),
      findsOneWidget,
    );
    // Screen Time / device policy cannot be fixed in Settings: no dead end.
    expect(
      find.byKey(const ValueKey('reminder-open-settings-denied')),
      findsNothing,
    );
  });

  testWidgets('error outcome can be retried', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialOutcome: const ReminderScheduleError(
          'alarm manager unavailable',
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('reminder-outcome-error')),
      findsOneWidget,
    );
    expect(find.textContaining('alarm manager unavailable'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reminder-retry')));
    await tester.pumpAndSettle();

    expect(f.notifier.calls, hasLength(1));
    expect(
      find.byKey(const ValueKey('reminder-outcome-inexact')),
      findsOneWidget,
    );
  });

  testWidgets('enabling schedules and disabling cancels', (tester) async {
    final f = buildScheduler();
    await _pumpSection(tester, ReminderSettingsSection(scheduler: f.scheduler));

    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-prime-continue')));
    await tester.pumpAndSettle();

    expect(f.notifier.calls, hasLength(1));
    expect(
      find.byKey(const ValueKey('reminder-outcome-inexact')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();

    expect(f.notifier.cancelAllCalls, 1);
    expect(
      find.byKey(const ValueKey('reminder-outcome-inexact')),
      findsNothing,
    );
  });

  testWidgets('changing the hour reschedules an enabled reminder', (
    tester,
  ) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialHour: 19,
        initialOutcome: ScheduledExact(
          pendingCount: 1,
          nextOccurrence: DateTime(2026, 12, 11, 19),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('reminder-hour-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20:00').last);
    await tester.pumpAndSettle();

    expect(f.notifier.calls.last.scheduledAt, DateTime(2026, 12, 11, 20));
  });

  testWidgets('resuming re-checks without prompting', (tester) async {
    final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialOutcome: ScheduledExact(
          pendingCount: 1,
          nextOccurrence: DateTime(2026, 12, 11, 19),
        ),
      ),
    );

    // Returning to the app must derive the true outcome and renew, never
    // pop the OS dialog from a lifecycle callback.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(f.permissions.checkCalls, greaterThan(0));
    expect(f.permissions.requestCalls, 0);
  });

  testWidgets('changing the hour re-checks without prompting', (tester) async {
    final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        initialEnabled: true,
        initialOutcome: ScheduledExact(
          pendingCount: 1,
          nextOccurrence: DateTime(2026, 12, 11, 19),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('reminder-hour-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20:00').last);
    await tester.pumpAndSettle();

    expect(f.permissions.requestCalls, 0);
  });

  testWidgets('a temporary revocation keeps the saved preference', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final store = ReminderSettingsStore(settings);
    await store.saveEnabled(true);
    await store.saveHour(19);
    final f = buildScheduler(checkOutcome: PermissionOutcome.denied);

    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();

    // The restored "on" was re-checked and the grant is gone: the outcome
    // says so, but the preference must survive for after a re-grant.
    expect((await store.load()).enabled, isTrue);

    f.permissions.checkOutcome = PermissionOutcome.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(f.notifier.calls, isNotEmpty, reason: 're-grant resumes it');
    expect((await store.load()).enabled, isTrue);
  });

  testWidgets('an interaction during restore wins over the disk', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final real = SettingsRepository(db);
    final store = ReminderSettingsStore(real);
    await store.saveEnabled(false);
    await store.saveHour(19);
    final gate = Completer<void>();
    final f = buildScheduler();

    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        settingsRepository: _GatedSettings(db, gate.future),
      ),
    );

    // The disk read is stuck; the student turns the reminder on meanwhile.
    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();
    final prime = find.byKey(const ValueKey('reminder-prime-continue'));
    if (prime.evaluate().isNotEmpty) {
      await tester.tap(prime);
      await tester.pumpAndSettle();
    }
    expect(f.notifier.calls, isNotEmpty);

    // The restored "off" must not overwrite the newer choice.
    gate.complete();
    await tester.pumpAndSettle();

    final toggle = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('reminder-enable')),
    );
    expect(toggle.value, isTrue);
    expect((await store.load()).enabled, isTrue);
  });

  testWidgets('toggle and hour survive a rebuild with the same repository', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final first = buildScheduler();

    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: first.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-prime-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-hour-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20:00').last);
    await tester.pumpAndSettle();

    // A fresh state object (different key) reads the same repository.
    final second = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        key: const ValueKey('rebuilt'),
        scheduler: second.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const ValueKey('reminder-enable')))
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<DropdownButton<int>>(
            find.byKey(const ValueKey('reminder-hour-dropdown')),
          )
          .value,
      20,
    );
  });

  testWidgets('a refusal is remembered across a rebuild', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final first = buildScheduler(checkOutcome: PermissionOutcome.denied);

    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: first.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-prime-continue')));
    await tester.pumpAndSettle();
    expect(first.permissions.requestCalls, 1);
    expect(
      find.byKey(const ValueKey('reminder-outcome-denied')),
      findsOneWidget,
    );

    final second = buildScheduler(checkOutcome: PermissionOutcome.denied);
    await _pumpSection(
      tester,
      ReminderSettingsSection(
        key: const ValueKey('rebuilt-denied'),
        scheduler: second.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-enable')));
    await tester.pumpAndSettle();

    // The restored deniedBefore flag suppresses the automatic re-prompt.
    expect(second.permissions.requestCalls, 0);
    expect(
      find.textContaining('Notifications were refused before'),
      findsOneWidget,
    );
  });

  testWidgets('restoring an enabled reminder renews the schedule', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    await settings.setJson('reminder.enabled', 'true');
    await settings.setJson('reminder.hour', '8');
    final f = buildScheduler(checkOutcome: PermissionOutcome.granted);

    await _pumpSection(
      tester,
      ReminderSettingsSection(
        scheduler: f.scheduler,
        settingsRepository: settings,
      ),
    );
    await tester.pumpAndSettle();

    // A healthy enabled reminder is refreshed on every launch (the iOS
    // 30-day window expires, a force-stop kills the Android alarm) - not
    // only after a refusal (round 26 panel). checkOnly keeps it prompt-free.
    expect(f.notifier.calls, isNotEmpty);
    expect(f.permissions.requestCalls, 0);
  });

  testWidgets('enable switch keeps a 48dp Material tap target', (tester) async {
    final f = buildScheduler();
    await _pumpSection(tester, ReminderSettingsSection(scheduler: f.scheduler));

    final tile = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('reminder-enable')),
    );
    expect(tile.materialTapTargetSize, MaterialTapTargetSize.padded);
    expect(
      tester.getSize(find.byType(Switch)).height,
      greaterThanOrEqualTo(48),
    );
    // The switch uses the theme's track/thumb pair; a local override would
    // replace it with a surface role (the nested tone is only 1.31:1 on the
    // card). Every colour property stays null so switchTheme owns them.
    expect(tile.inactiveTrackColor, isNull);
    expect(tile.inactiveThumbColor, isNull);
    expect(tile.activeTrackColor, isNull);
    expect(tile.activeThumbColor, isNull);
    expect(tile.trackOutlineColor, isNull);
  });

  testWidgets('selected hour uses the accent container', (tester) async {
    final f = buildScheduler();
    await _pumpSection(
      tester,
      ReminderSettingsSection(scheduler: f.scheduler, initialHour: 19),
    );

    final accentFinder = find.byKey(const ValueKey('reminder-hour-accent'));
    final scheme = Theme.of(tester.element(accentFinder)).colorScheme;

    // A real selected-state accent, not a new hex: the hour sits on the
    // scheme's accent container with its on-colour.
    expect(
      tester.widget<Material>(accentFinder).color,
      scheme.secondaryContainer,
    );
    // The fill carries the selected state; there is no decorative side.
    expect(tester.widget<Material>(accentFinder).shape, isNull);
    expect(
      tester
          .widget<DropdownButton<int>>(
            find.byKey(const ValueKey('reminder-hour-dropdown')),
          )
          .style
          ?.color,
      scheme.onSecondaryContainer,
    );

    // The closed dropdown renders the selected item's child. It must use the
    // container's on-colour: the menu item's onSurface label would be 1.70:1
    // on the accent fill in dark mode.
    final shown = tester.widget<Text>(
      find.descendant(of: accentFinder, matching: find.text('19:00')),
    );
    expect(shown.style?.color, scheme.onSecondaryContainer);

    // The card keeps the sheet role; the nested tone is not painted under the
    // whole row (that made it the dominant dark surface).
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('reminder-hour')),
        matching: find.byType(ListTileTheme),
      ),
      findsNothing,
    );
  });

  testWidgets('trailing controls sit on the 16 dp content rail', (
    tester,
  ) async {
    final f = buildScheduler();
    await _pumpSection(tester, ReminderSettingsSection(scheduler: f.scheduler));

    // M3's ListTile default end inset is 24; every trailing affordance in the
    // section uses the same 16 as the leading icon. Heights are untouched:
    // the switch keeps its 32 track and the hour pill its 48 box.
    const rail = EdgeInsetsDirectional.only(start: 16, end: 16);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const ValueKey('reminder-enable')))
          .contentPadding,
      rail,
    );
    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('reminder-hour')))
          .contentPadding,
      rail,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('reminder-hour-accent'))).height,
      48,
    );
  });
}
