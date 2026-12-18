/// Scheduler policy tests: exact vs inexact, iOS 64-cap window, permission
/// outcomes, payload shape and disable. Pure Dart with in-memory fakes.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/feature/reminders/flutter_local_notifications_gateway.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';

import 'reminder_test_support.dart';

void main() {
  group('applyDeliveryCheck', () {
    test('a blocked channel turns a grant into a Settings route', () {
      expect(
        applyDeliveryCheck(PermissionOutcome.granted, false),
        PermissionOutcome.permanentlyDenied,
      );
    });

    test('a failed or successful probe never invents a block', () {
      expect(
        applyDeliveryCheck(PermissionOutcome.granted, true),
        PermissionOutcome.granted,
      );
      expect(
        applyDeliveryCheck(PermissionOutcome.denied, false),
        PermissionOutcome.denied,
      );
    });
  });

  group('ReminderPayload', () {
    test('encodes the documented due-reminder shape', () {
      final encoded = const ReminderPayload.dueReminder(3).encode();
      expect(jsonDecode(encoded), <String, Object?>{
        'type': 'due-reminder',
        'dueCount': 3,
      });
    });

    test('round-trips through tryDecode', () {
      const payload = ReminderPayload.dueReminder(7);
      expect(ReminderPayload.tryDecode(payload.encode()), payload);
    });

    test('rejects null, malformed and incomplete payloads', () {
      expect(ReminderPayload.tryDecode(null), isNull);
      expect(ReminderPayload.tryDecode(''), isNull);
      expect(ReminderPayload.tryDecode('not json'), isNull);
      expect(ReminderPayload.tryDecode('{"type":"due-reminder"}'), isNull);
      expect(
        ReminderPayload.tryDecode('{"type":"due-reminder","dueCount":"3"}'),
        isNull,
      );
    });
  });

  group('nextOccurrence', () {
    test('uses today when the hour is still ahead', () {
      expect(
        ReminderScheduler.nextOccurrence(DateTime(2026, 12, 11, 10), 19),
        DateTime(2026, 12, 11, 19),
      );
    });

    test('rolls to tomorrow at or after the hour', () {
      expect(
        ReminderScheduler.nextOccurrence(DateTime(2026, 12, 11, 19), 19),
        DateTime(2026, 12, 12, 19),
      );
    });

    test('rolls across month and year boundaries', () {
      expect(
        ReminderScheduler.nextOccurrence(DateTime(2026, 12, 31, 20), 19),
        DateTime(2027, 1, 1, 19),
      );
    });
  });

  group('decideReminderPermissionAction', () {
    test('a platform that cannot re-ask never requests', () {
      // iOS/web after a refusal: the OS dialog will not appear again.
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.denied,
        deniedBefore: false,
        canAskAgain: false,
      );
      expect(decision.request, isFalse);
      expect(decision.offerSettings, isFalse);
    });

    test('granted proceeds silently', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.granted,
        deniedBefore: false,
      );
      expect(decision.canProceed, isTrue);
      expect(decision.request, isFalse);
      expect(decision.showRationale, isFalse);
      expect(decision.offerSettings, isFalse);
    });

    test('first denial requests without a rationale', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.denied,
        deniedBefore: false,
      );
      expect(decision.request, isTrue);
      expect(decision.showRationale, isFalse);
    });

    test('second denial shows rationale and stops auto-requesting', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.denied,
        deniedBefore: true,
      );
      expect(decision.request, isFalse);
      expect(decision.showRationale, isTrue);
    });

    test('an explicit tap allows one more request', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.denied,
        deniedBefore: true,
        requestAgain: true,
      );
      expect(decision.request, isTrue);
      expect(decision.showRationale, isTrue);
    });

    test('permanently denied offers settings', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.permanentlyDenied,
        deniedBefore: false,
      );
      expect(decision.request, isFalse);
      expect(decision.offerSettings, isTrue);
    });

    test('restricted offers neither request nor settings', () {
      final decision = decideReminderPermissionAction(
        outcome: PermissionOutcome.restricted,
        deniedBefore: false,
      );
      expect(decision.request, isFalse);
      expect(decision.offerSettings, isFalse);
    });
  });

  group('Android never asks for exact alarms', () {
    test(
      'an hour reminder schedules inexactly with the honest label',
      () async {
        // SCHEDULE_EXACT_ALARM is a special access the student would grant in
        // system settings; an hour-level reminder does not need it (round 27
        // panel), so the scheduler always takes the inexact path on Android.
        final f = buildScheduler();
        final outcome = await f.scheduler.scheduleDailyDueReminder(hour: 19);

        expect(outcome, isA<ScheduledInexact>());
        expect((outcome as ScheduledInexact).approximate, isTrue);
        expect(f.notifier.calls, hasLength(1));
        final call = f.notifier.calls.single;
        expect(call.id, ReminderScheduler.androidDailyNotificationId);
        expect(call.precision, ReminderPrecision.approximate);
        expect(call.repeatDaily, isTrue);
        expect(call.scheduledAt, DateTime(2026, 12, 11, 19));
      },
    );
  });

  group('iOS rolling window', () {
    test('never schedules more than 64 pending notifications', () async {
      final f = buildScheduler(
        platform: ReminderPlatform.iOS,
        iosRollingWindowDays: 90,
      );
      final outcome = await f.scheduler.scheduleDailyDueReminder(hour: 19);

      expect(outcome, isA<ScheduledExact>());
      expect(f.notifier.calls, hasLength(64));
      expect(f.notifier.maxPending, lessThanOrEqualTo(64));
      expect(f.notifier.calls.first.id, ReminderScheduler.notificationIdBase);
      expect(
        f.notifier.calls.last.id,
        ReminderScheduler.notificationIdBase + 63,
      );
      expect(f.notifier.calls.every((call) => !call.repeatDaily), isTrue);
    });

    test(
      'starts the window at the next occurrence, never in the past',
      () async {
        final f = buildScheduler(
          platform: ReminderPlatform.iOS,
          iosRollingWindowDays: 7,
          now: DateTime(2026, 12, 11, 21),
        );
        await f.scheduler.scheduleDailyDueReminder(hour: 19);

        // 21:00 is past today's 19:00: the window starts tomorrow, not with a
        // past date the iOS plugin rejects outright (round 26 panel).
        expect(f.notifier.calls, hasLength(7));
        expect(f.notifier.calls.first.scheduledAt, DateTime(2026, 12, 12, 19));
        expect(f.notifier.calls.last.scheduledAt, DateTime(2026, 12, 18, 19));
      },
    );

    test('schedules the configured window as consecutive days', () async {
      final f = buildScheduler(
        platform: ReminderPlatform.iOS,
        iosRollingWindowDays: 7,
      );
      await f.scheduler.scheduleDailyDueReminder(hour: 19);

      expect(f.notifier.calls, hasLength(7));
      expect(f.notifier.calls.first.scheduledAt, DateTime(2026, 12, 11, 19));
      expect(f.notifier.calls[1].scheduledAt, DateTime(2026, 12, 12, 19));
      expect(f.notifier.calls.last.scheduledAt, DateTime(2026, 12, 17, 19));
    });
  });

  group('payload and due count', () {
    test('payload carries the due count computed at schedule time', () async {
      final f = buildScheduler(due: 12);
      await f.scheduler.scheduleDailyDueReminder();

      final decoded = jsonDecode(f.notifier.calls.single.payload);
      expect(decoded, <String, Object?>{
        'type': 'due-reminder',
        'dueCount': 12,
      });
    });

    test('due count is read at the injected clock instant', () async {
      final now = DateTime(2026, 12, 11, 10);
      final f = buildScheduler(now: now);
      await f.scheduler.scheduleDailyDueReminder();

      expect(f.counter.lastNow, now);
    });
  });

  group('permission outcomes', () {
    test('first denial asks once, then degrades to badges', () async {
      final f = buildScheduler(
        checkOutcome: PermissionOutcome.denied,
        requestOutcome: PermissionOutcome.denied,
      );
      final outcome = await f.scheduler.scheduleDailyDueReminder();

      expect(outcome, isA<ReminderPermissionDenied>());
      final denied = outcome as ReminderPermissionDenied;
      expect(denied.badgesOnly, isTrue);
      expect(denied.showRationale, isTrue);
      expect(f.permissions.requestCalls, 1);
      expect(f.notifier.calls, isEmpty);
    });

    test('deniedBefore shows the rationale without re-asking', () async {
      final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
      final outcome = await f.scheduler.scheduleDailyDueReminder(
        deniedBefore: true,
      );

      expect(outcome, isA<ReminderPermissionDenied>());
      expect((outcome as ReminderPermissionDenied).showRationale, isTrue);
      expect(f.permissions.requestCalls, 0);
    });

    test('an explicit requestAgain tap allows one more prompt', () async {
      final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
      await f.scheduler.scheduleDailyDueReminder(
        deniedBefore: true,
        requestAgain: true,
      );

      expect(f.permissions.requestCalls, 1);
    });

    test('permanently denied offers settings and never requests', () async {
      final f = buildScheduler(
        checkOutcome: PermissionOutcome.permanentlyDenied,
      );
      final outcome = await f.scheduler.scheduleDailyDueReminder();

      expect(outcome, isA<ReminderPermanentlyDenied>());
      expect((outcome as ReminderPermanentlyDenied).offerSettings, isTrue);
      expect(f.permissions.requestCalls, 0);
    });

    test('a terminal request denial maps to the settings route', () async {
      final f = buildScheduler(
        checkOutcome: PermissionOutcome.denied,
        requestOutcome: PermissionOutcome.permanentlyDenied,
      );
      final outcome = await f.scheduler.scheduleDailyDueReminder(
        requestAgain: true,
      );

      // check() would still say "denied" on Android; the request result is
      // the OS's actual answer (round 23 panel).
      expect(outcome, isA<ReminderPermanentlyDenied>());
      expect(f.permissions.requestCalls, 1);
    });

    test('checkOnly derives the outcome without requesting', () async {
      final f = buildScheduler(checkOutcome: PermissionOutcome.denied);
      final outcome = await f.scheduler.scheduleDailyDueReminder(
        checkOnly: true,
      );

      // The restore refresh must never show an OS dialog.
      expect(outcome, isA<ReminderPermissionDenied>());
      expect(f.permissions.requestCalls, 0);
    });

    test('restricted degrades to badges without a settings offer', () async {
      final f = buildScheduler(checkOutcome: PermissionOutcome.restricted);
      final outcome = await f.scheduler.scheduleDailyDueReminder();

      expect(outcome, isA<ReminderPermissionDenied>());
      final denied = outcome as ReminderPermissionDenied;
      expect(denied.canRequestAgain, isFalse);
      expect(denied.showRationale, isFalse);
      expect(f.permissions.requestCalls, 0);
    });

    test(
      'unsupported platform returns a typed outcome, never throws',
      () async {
        final f = buildScheduler(platform: ReminderPlatform.unsupported);
        final outcome = await f.scheduler.scheduleDailyDueReminder();

        expect(outcome, isA<UnsupportedPlatform>());
        expect((outcome as UnsupportedPlatform).platformLabel, 'this platform');
        expect(f.notifier.calls, isEmpty);
      },
    );
  });

  group('errors and disable', () {
    test('gateway errors become ReminderScheduleError', () async {
      final f = buildScheduler();
      f.notifier.scheduleError = StateError('alarm manager unavailable');
      final outcome = await f.scheduler.scheduleDailyDueReminder();

      expect(outcome, isA<ReminderScheduleError>());
      expect(
        (outcome as ReminderScheduleError).message,
        contains('alarm manager unavailable'),
      );
    });

    test('disable cancels every pending notification', () async {
      final f = buildScheduler();
      f.notifier.pending = 3;

      await f.scheduler.disable();

      expect(f.notifier.cancelAllCalls, 1);
      expect(f.notifier.pending, 0);
    });

    test(
      'refresh replaces the window without cancelling pending ones',
      () async {
        final f = buildScheduler();
        f.notifier.pending = 2;

        await f.scheduler.scheduleDailyDueReminder();

        expect(f.notifier.cancelAllCalls, 0);
      },
    );
  });
}
