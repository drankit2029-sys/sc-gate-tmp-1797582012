/// Fakes for the reminders feature tests: no plugins, no database, no clock.
library;

import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';

typedef ScheduleCall = ({
  int id,
  DateTime scheduledAt,
  String payload,
  ReminderPrecision precision,
  bool repeatDaily,
});

class FakeReminderNotifier implements ReminderNotifier {
  FakeReminderNotifier({this.platform = ReminderPlatform.android});

  @override
  ReminderPlatform platform;

  int pending = 0;
  int maxPending = 0;

  int cancelAllCalls = 0;
  int openSettingsCalls = 0;

  final List<ScheduleCall> calls = <ScheduleCall>[];

  /// When set, [schedule] throws it (plugin/platform failure path).
  Object? scheduleError;

  @override
  Future<void> schedule({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
    required String payload,
    required ReminderPrecision precision,
    required bool repeatDaily,
  }) async {
    final error = scheduleError;
    if (error != null) throw error;
    calls.add((
      id: id,
      scheduledAt: scheduledAt,
      payload: payload,
      precision: precision,
      repeatDaily: repeatDaily,
    ));
    pending++;
    if (pending > maxPending) maxPending = pending;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    pending = 0;
  }

  @override
  Future<int> pendingCount() async => pending;

  @override
  Future<bool> openNotificationSettings() async {
    openSettingsCalls++;
    return true;
  }
}

class FakeReminderPermissionService implements ReminderPermissionService {
  FakeReminderPermissionService({
    this.checkOutcome = PermissionOutcome.granted,
    this.requestOutcome,
  });

  /// Returned by [check] and updated after a [request].
  PermissionOutcome checkOutcome;

  /// Returned by [request]; defaults to the current [checkOutcome].
  PermissionOutcome? requestOutcome;

  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<PermissionOutcome> check() async {
    checkCalls++;
    return checkOutcome;
  }

  @override
  Future<PermissionOutcome> request() async {
    requestCalls++;
    final result = requestOutcome ?? checkOutcome;
    checkOutcome = result;
    return result;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCalls++;
    return true;
  }
}

class FakeDueCardCounter implements DueCardCounter {
  FakeDueCardCounter(this.due);

  int due;
  int calls = 0;
  DateTime? lastNow;

  @override
  Future<int> countDue(DateTime now) async {
    calls++;
    lastNow = now;
    return due;
  }
}

/// A scheduler wired to fresh fakes with a fixed clock.
class SchedulerHarness {
  const SchedulerHarness({
    required this.scheduler,
    required this.notifier,
    required this.permissions,
    required this.counter,
  });

  final ReminderScheduler scheduler;
  final FakeReminderNotifier notifier;
  final FakeReminderPermissionService permissions;
  final FakeDueCardCounter counter;
}

SchedulerHarness buildScheduler({
  ReminderPlatform platform = ReminderPlatform.android,
  PermissionOutcome checkOutcome = PermissionOutcome.granted,
  PermissionOutcome? requestOutcome,
  int due = 4,
  int iosPendingCap = ReminderScheduler.defaultIosPendingCap,
  int iosRollingWindowDays = ReminderScheduler.defaultIosRollingWindowDays,
  DateTime? now,
}) {
  final notifier = FakeReminderNotifier(platform: platform);
  final permissions = FakeReminderPermissionService(
    checkOutcome: checkOutcome,
    requestOutcome: requestOutcome,
  );
  final counter = FakeDueCardCounter(due);
  final scheduler = ReminderScheduler(
    notifier: notifier,
    permissions: permissions,
    dueCards: counter,
    clock: () => now ?? DateTime(2026, 12, 11, 10),
    iosPendingCap: iosPendingCap,
    iosRollingWindowDays: iosRollingWindowDays,
  );
  return SchedulerHarness(
    scheduler: scheduler,
    notifier: notifier,
    permissions: permissions,
    counter: counter,
  );
}
