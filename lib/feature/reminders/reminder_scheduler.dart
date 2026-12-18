// ignore_for_file: prefer_initializing_formals -- public named constructor parameters feed private fields without exposing mutable internals.
/// Due-card reminders: scheduling policy, permission decisions and payloads.
///
/// This library is deliberately platform-free (no Flutter imports): the
/// [ReminderScheduler] talks to a [ReminderNotifier] gateway and a
/// [ReminderPermissionService] seam, so the whole decision table runs in plain
/// Dart tests. The `flutter_local_notifications` adapter lives in
/// `flutter_local_notifications_gateway.dart`.
///
/// Platform policy (FEATURE_SET §2 row 7 / §5 notifications row,
/// research/04-platform-feasibility.md §4):
/// - Android: schedule daily reminders inexactly. An hour-level reminder does
///   not need exact alarms, so the app never asks for the
///   `SCHEDULE_EXACT_ALARM` special access; the result carries the honest
///   "approximate" label.
/// - iOS: the OS keeps only the last 64 pending notifications, so we schedule
///   a rolling window of one-shot daily reminders (never more than 64).
/// - Everything else: unsupported here; the UI shows in-app due badges.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../core/permissions/permission_service.dart';
import '../../data/repositories/study_repository.dart';

/// Called when the user taps a reminder notification.
///
/// The scheduler never navigates: the app shell wires this handler to its
/// router so the reminders feature stays independent of navigation.
typedef ReminderTapHandler = void Function(ReminderPayload payload);

/// Platforms this feature can schedule on.
enum ReminderPlatform { android, iOS, unsupported }

/// How precisely the OS will fire a scheduled reminder.
enum ReminderPrecision { exact, approximate }

/// Gateway over the local-notifications plugin.
///
/// Implemented for real by `FlutterLocalNotificationsReminderNotifier`; tests
/// provide an in-memory fake.
abstract interface class ReminderNotifier {
  /// Which scheduling strategy applies.
  ReminderPlatform get platform;

  /// Schedules one notification.
  ///
  /// [repeatDaily] asks the platform for a daily repeat at the same wall-clock
  /// time (Android). Platforms without a repeating API schedule one-shots for
  /// a rolling window instead (iOS).
  Future<void> schedule({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
    required String payload,
    required ReminderPrecision precision,
    required bool repeatDaily,
  });

  /// Removes every pending and already-shown notification.
  Future<void> cancelAll();

  /// Number of notifications currently pending in the OS.
  Future<int> pendingCount();

  /// Opens this app's notification settings.
  Future<bool> openNotificationSettings();
}

extension ReminderNotifierX on ReminderNotifier {
  /// Whether this platform can schedule reminders at all.
  bool get isSupported => platform != ReminderPlatform.unsupported;

  /// Human label used by [UnsupportedPlatform] and the settings copy.
  String get platformLabel => switch (platform) {
    ReminderPlatform.android => 'Android',
    ReminderPlatform.iOS => 'iOS',
    ReminderPlatform.unsupported => 'this platform',
  };
}

/// Permission seam for notifications.
///
/// Mirrors the core `PermissionService` lifecycle (check / request /
/// openSettings) while reusing its [PermissionOutcome] vocabulary. The core
/// `PermissionKind` enum only covers camera and photos, and is owned by
/// `lib/core`; adding notifications there is an orchestrator-level change.
abstract interface class ReminderPermissionService {
  /// Current state without prompting.
  Future<PermissionOutcome> check();

  /// Asks the OS; may show its dialog.
  Future<PermissionOutcome> request();

  /// Opens the app's system settings page.
  Future<bool> openSettings();
}

/// Counts cards due at a given instant.
///
/// A seam so scheduler tests need no database. [CardRepositoryDueCounter] is
/// the production adapter over [CardRepository.watchDueCards].
abstract interface class DueCardCounter {
  Future<int> countDue(DateTime now);
}

/// [DueCardCounter] backed by the vault's due-card stream.
class CardRepositoryDueCounter implements DueCardCounter {
  CardRepositoryDueCounter(this._cards);

  final CardRepository _cards;

  @override
  Future<int> countDue(DateTime now) async =>
      (await _cards.watchDueCards(now).first).length;
}

/// Payload carried by a due reminder notification.
///
/// [dueCount] is a snapshot taken when the reminder is scheduled; it refreshes
/// the next time the app reschedules (app start or a settings change), so the
/// notification never claims more than what was due at scheduling time.
class ReminderPayload {
  const ReminderPayload({required this.type, required this.dueCount});

  const ReminderPayload.dueReminder(this.dueCount) : type = dueReminderType;

  /// Type tag for the daily due-cards reminder.
  static const String dueReminderType = 'due-reminder';

  final String type;
  final int dueCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'type': type,
    'dueCount': dueCount,
  };

  String encode() => jsonEncode(toJson());

  /// Parses [raw], returning null for missing, malformed or unknown payloads
  /// so a tap from an old/foreign notification never crashes the app.
  static ReminderPayload? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final type = decoded['type'];
      final dueCount = decoded['dueCount'];
      if (type is! String || dueCount is! int) return null;
      return ReminderPayload(type: type, dueCount: dueCount);
    } on FormatException {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderPayload &&
      other.type == type &&
      other.dueCount == dueCount;

  @override
  int get hashCode => Object.hash(type, dueCount);

  @override
  String toString() => 'ReminderPayload($type, dueCount: $dueCount)';
}

/// Result of one [ReminderScheduler.scheduleDailyDueReminder] attempt.
sealed class ScheduleOutcome {
  const ScheduleOutcome();
}

/// Reminder scheduled with exact timing.
final class ScheduledExact extends ScheduleOutcome {
  const ScheduledExact({
    required this.pendingCount,
    required this.nextOccurrence,
  });

  /// Notifications left pending after this call.
  final int pendingCount;

  /// First reminder instant.
  final DateTime nextOccurrence;

  bool get approximate => false;
}

/// Reminder scheduled, but Android will only deliver it approximately.
///
/// Exact alarms need the user-granted `SCHEDULE_EXACT_ALARM` permission; when
/// it is missing the OS may delay delivery under Doze or OEM battery savers,
/// so the UI must say "approximate reminder" instead of promising a time.
final class ScheduledInexact extends ScheduleOutcome {
  const ScheduledInexact({
    required this.pendingCount,
    required this.nextOccurrence,
  });

  final int pendingCount;
  final DateTime nextOccurrence;

  bool get approximate => true;
}

/// The current platform has no scheduler (desktop, web); badges-only.
final class UnsupportedPlatform extends ScheduleOutcome {
  const UnsupportedPlatform(this.platformLabel);

  final String platformLabel;
}

/// Notification permission was refused; in-app due badges still work.
final class ReminderPermissionDenied extends ScheduleOutcome {
  const ReminderPermissionDenied({
    this.badgesOnly = true,
    this.showRationale = false,
    this.canRequestAgain = true,
    this.offerSettings = true,
  });

  /// The degraded mode the UI promises.
  final bool badgesOnly;

  /// The user already refused once: explain before asking again.
  final bool showRationale;

  /// Asking again can still show the OS dialog.
  final bool canRequestAgain;

  /// Settings can change the outcome. False for `restricted` (Screen Time,
  /// device policy): the student cannot lift it there, so the button would
  /// be a dead end (round 34 panel).
  final bool offerSettings;
}

/// The OS will not show its dialog again; only Settings can change it.
final class ReminderPermanentlyDenied extends ScheduleOutcome {
  const ReminderPermanentlyDenied({this.offerSettings = true});

  final bool offerSettings;
}

/// Scheduling failed for a non-permission reason (plugin/platform error).
final class ReminderScheduleError extends ScheduleOutcome {
  const ReminderScheduleError(this.message);

  final String message;
}

/// What the permission UI should do for one state.
class ReminderPermissionDecision {
  const ReminderPermissionDecision({
    required this.canProceed,
    required this.request,
    required this.showRationale,
    required this.offerSettings,
  });

  /// Permission is usable (granted, or limited where the OS reports it).
  final bool canProceed;

  /// Calling `request()` is meaningful right now.
  final bool request;

  /// Explain why the reminder needs notifications before asking again.
  final bool showRationale;

  /// Only Settings can change the state.
  final bool offerSettings;
}

/// Decides the next permission step, mirroring the core decision table.
///
/// - granted / limited -> proceed silently.
/// - denied, never asked -> request once.
/// - denied, already asked -> do **not** re-ask automatically; show the
///   rationale (and a Request button) instead. [requestAgain] is the explicit
///   user tap that allows one more OS prompt.
/// - permanentlyDenied -> no request, offer Settings.
/// - restricted -> no request and no Settings (policy cannot be changed by
///   the user); the UI falls back to badges.
ReminderPermissionDecision decideReminderPermissionAction({
  required PermissionOutcome outcome,
  required bool deniedBefore,
  bool requestAgain = false,
  bool canAskAgain = true,
}) {
  final canProceed = outcome.isUsable;
  final denied = outcome == PermissionOutcome.denied;
  return ReminderPermissionDecision(
    canProceed: canProceed,
    request: denied && (!deniedBefore || requestAgain) && canAskAgain,
    showRationale: denied && deniedBefore,
    offerSettings: outcome == PermissionOutcome.permanentlyDenied,
  );
}

/// Schedules the daily due-cards reminder and owns the permission policy.
///
/// The rolling-window cap on iOS (64 pending notifications, plugin README
/// "iOS pending notifications limit") is enforced here: at most
/// [iosPendingCap] one-shot reminders are ever scheduled, however large
/// [iosRollingWindowDays] is.
///
/// Refreshes reuse fixed notification ids, so an existing window is replaced
/// instead of cancelled first; [ReminderNotifier.cancelAll] runs only when the
/// reminder is disabled. If another feature starts scheduling notifications,
/// subtract its pending count from [iosPendingCap] before scheduling.
class ReminderScheduler {
  ReminderScheduler({
    required ReminderNotifier notifier,
    required ReminderPermissionService permissions,
    required DueCardCounter dueCards,
    DateTime Function()? clock,
    this.iosPendingCap = defaultIosPendingCap,
    this.iosRollingWindowDays = defaultIosRollingWindowDays,
  }) : _notifier = notifier,
       _permissions = permissions,
       _dueCards = dueCards,
       _clock = clock ?? DateTime.now;

  /// Default reminder hour (19:00 local).
  static const int defaultHour = 19;

  /// iOS keeps only the last 64 pending notifications.
  static const int defaultIosPendingCap = 64;

  /// Days of one-shot reminders pre-scheduled on iOS.
  static const int defaultIosRollingWindowDays = 30;

  /// First notification id reserved by this feature.
  static const int notificationIdBase = 8100;

  /// Android's single repeating daily notification id.
  static const int androidDailyNotificationId = notificationIdBase;

  /// Android notification channel owned by the real gateway.
  static const String channelId = 'study_due_reminders';

  final ReminderNotifier _notifier;
  final ReminderPermissionService _permissions;
  final DueCardCounter _dueCards;
  final DateTime Function() _clock;

  /// Whether this platform has a reminder implementation at all. The
  /// settings UI hides the section when it does not, instead of offering a
  /// toggle that can only dead-end.
  bool get isSupported => _notifier.isSupported;

  /// Human name of the platform, for an honest unsupported message.
  String get platformLabel => _notifier.platformLabel;

  /// Hard cap for iOS scheduled reminders.
  final int iosPendingCap;

  /// Requested rolling-window length on iOS, clamped to [iosPendingCap].
  final int iosRollingWindowDays;

  /// Schedules (or refreshes) the daily reminder at [hour] local time.
  ///
  /// Permission handling never throws for a user refusal: it returns
  /// [ReminderPermissionDenied] or [ReminderPermanentlyDenied]. Set
  /// [deniedBefore] once the user has refused at least once so this call shows
  /// the rationale instead of re-prompting in a loop; [requestAgain] is the
  /// explicit Request-button tap.
  Future<ScheduleOutcome> scheduleDailyDueReminder({
    int hour = defaultHour,
    bool deniedBefore = false,
    bool requestAgain = false,
    bool checkOnly = false,
  }) async {
    final normalizedHour = hour < 0 ? 0 : (hour > 23 ? 23 : hour);
    try {
      if (!_notifier.isSupported) {
        return UnsupportedPlatform(_notifier.platformLabel);
      }

      final now = _clock();
      final next = nextOccurrence(now, normalizedHour);
      final dueCount = await _dueCards.countDue(now);
      final payload = ReminderPayload.dueReminder(dueCount).encode();

      var permission = await _permissions.check();
      if (!permission.isUsable) {
        // iOS and the web never re-show the OS dialog after a refusal:
        // asking again is a silent no-op, so the button must not promise it
        // (round 35 panel - the capture gate does the same on Android only).
        final canAskAgain =
            _notifier.platform == ReminderPlatform.android || !deniedBefore;
        final decision = decideReminderPermissionAction(
          outcome: permission,
          deniedBefore: deniedBefore,
          requestAgain: requestAgain,
          canAskAgain: canAskAgain,
        );

        if (checkOnly) {
          // Restore refresh: derive the true outcome and renew the window
          // when healthy, but never prompt from a background check.
          if (permission == PermissionOutcome.permanentlyDenied) {
            return const ReminderPermanentlyDenied();
          }
          return ReminderPermissionDenied(
            showRationale: decision.showRationale,
            canRequestAgain:
                permission == PermissionOutcome.denied && canAskAgain,
            offerSettings: permission != PermissionOutcome.restricted,
          );
        }
        if (decision.request) {
          permission = await _permissions.request();
          // The request result is what the OS actually answered:
          // permission_handler's check() never reports a terminal denial on
          // Android, so without this the Settings route was unreachable
          // (round 23 panel).
          if (permission == PermissionOutcome.permanentlyDenied) {
            return const ReminderPermanentlyDenied();
          }
          if (permission.isUsable) {
            // A grant is not delivery: the app-level notification toggle or
            // the reminder channel can still be blocked, and Android then
            // drops every reminder silently. check() carries the delivery
            // probe, so re-run it before promising a scheduled reminder
            // (round 37 panel).
            permission = await _permissions.check();
            if (!permission.isUsable) {
              return permission == PermissionOutcome.permanentlyDenied
                  ? const ReminderPermanentlyDenied()
                  : ReminderPermissionDenied(
                      showRationale: true,
                      canRequestAgain: false,
                      offerSettings: permission != PermissionOutcome.restricted,
                    );
            }
          }
          if (!permission.isUsable) {
            final recheck = await _permissions.check();
            if (!recheck.isUsable) {
              if (recheck == PermissionOutcome.permanentlyDenied) {
                return const ReminderPermanentlyDenied();
              }
              return ReminderPermissionDenied(
                showRationale: true,
                // The request just failed: only Android can show it again.
                canRequestAgain:
                    recheck == PermissionOutcome.denied &&
                    _notifier.platform == ReminderPlatform.android,
                offerSettings: recheck != PermissionOutcome.restricted,
              );
            }
          }
        } else if (decision.offerSettings) {
          return const ReminderPermanentlyDenied();
        } else {
          return ReminderPermissionDenied(
            showRationale: decision.showRationale,
            // iOS never shows the notification dialog twice: offering
            // Request there was a no-op button (round 35 panel).
            canRequestAgain:
                permission == PermissionOutcome.denied &&
                _notifier.platform == ReminderPlatform.android,
            offerSettings: permission != PermissionOutcome.restricted,
          );
        }
      }

      // An hour-level reminder does not need exact alarms: Android may
      // deliver it a little late, and SCHEDULE_EXACT_ALARM is special access
      // the student would have to grant in system settings. Asking for it was
      // overkill for hour precision (round 27 panel). Elsewhere precision is
      // not an Android special-access question and stays exact.
      final exact = _notifier.platform != ReminderPlatform.android;
      final pending = await _scheduleWindow(
        first: next,
        hour: normalizedHour,
        payload: payload,
        exact: exact,
      );
      return exact
          ? ScheduledExact(pendingCount: pending, nextOccurrence: next)
          : ScheduledInexact(pendingCount: pending, nextOccurrence: next);
    } catch (error) {
      return ReminderScheduleError('$error');
    }
  }

  /// Cancels every reminder (the settings toggle's "off" path).
  Future<void> disable() => _notifier.cancelAll();

  /// Opens notification settings for the permanently-denied case.
  ///
  /// The notifier's notification-specific screen, not the app-info page:
  /// that is where the per-channel controls live (round 34 panel).
  Future<bool> openNotificationSettings() =>
      _notifier.openNotificationSettings();

  /// Next instant at [hour]:00 local, today if still ahead, else tomorrow.
  static DateTime nextOccurrence(DateTime now, int hour) {
    final today = DateTime(now.year, now.month, now.day, hour);
    return now.isBefore(today)
        ? today
        : DateTime(now.year, now.month, now.day + 1, hour);
  }

  Future<int> _scheduleWindow({
    required DateTime first,
    required int hour,
    required String payload,
    required bool exact,
  }) async {
    final precision = exact
        ? ReminderPrecision.exact
        : ReminderPrecision.approximate;
    // Neutral and always true: one repeating alarm cannot carry a fresh
    // count (it would freeze at schedule time and keep claiming cards on a
    // zero-due day). The count still travels in the payload for the app.
    const title = 'Daily review';
    const body = 'Open Study Companion to review your cards.';

    if (_notifier.platform == ReminderPlatform.android) {
      // One repeating request: Android has a real daily-repeat API, and a
      // single alarm stays far below Samsung's 500-alarm cap.
      await _notifier.schedule(
        id: androidDailyNotificationId,
        scheduledAt: first,
        title: title,
        body: body,
        payload: payload,
        precision: precision,
        repeatDaily: true,
      );
      return 1;
    }

    if (_notifier.platform == ReminderPlatform.iOS) {
      // iOS has no reliable repeating scheduler here and keeps only 64
      // pending requests, so refresh a bounded one-shot window instead.
      final days = math.max(0, math.min(iosRollingWindowDays, iosPendingCap));
      var scheduled = 0;
      for (var i = 0; i < days; i++) {
        final day = DateTime(first.year, first.month, first.day + i, hour);
        // `first` is the NEXT occurrence: when the hour already passed today,
        // i=0 is a past date and the iOS plugin rejects the whole schedule
        // (validateDateIsInTheFuture), leaving no reminders at all - the
        // window used to start there (round 26 panel).
        if (day.isBefore(first)) continue;
        await _notifier.schedule(
          id: notificationIdBase + i,
          scheduledAt: day,
          title: title,
          body: body,
          payload: payload,
          precision: precision,
          repeatDaily: false,
        );
        scheduled++;
      }
      // The today slot can be skipped (hour passed): count real requests.
      return scheduled;
    }

    return 0;
  }
}
