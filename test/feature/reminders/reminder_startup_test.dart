// App-start reminder renewal: an enabled reminder is refreshed on launch
// without ever prompting, and a disabled one is left alone.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/reminders/reminder_settings_store.dart';
import 'package:study_companion/main.dart';

import 'reminder_test_support.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('startup renews an enabled reminder without prompting', () async {
    final harness = buildScheduler();
    final container = AppContainer(db, reminderScheduler: harness.scheduler);
    final store = ReminderSettingsStore(container.settings);
    await store.saveEnabled(true);
    await store.saveHour(8);

    await container.initializeReminders();

    expect(harness.counter.calls, greaterThan(0));
    expect(harness.notifier.calls, isNotEmpty);
    expect(
      harness.permissions.requestCalls,
      0,
      reason: 'a background renewal must never show the OS prompt',
    );
    expect(harness.notifier.calls.first.scheduledAt.hour, 8);
  });

  test('startup leaves a disabled reminder alone', () async {
    final harness = buildScheduler();
    final container = AppContainer(db, reminderScheduler: harness.scheduler);

    await container.initializeReminders();

    expect(harness.counter.calls, 0);
    expect(harness.notifier.calls, isEmpty);
  });
}
