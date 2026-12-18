// ignore_for_file: prefer_initializing_formals -- public named constructor parameters feed private fields without exposing mutable internals.
/// Real platform adapters for the reminders feature.
///
/// Only Android and iOS can schedule reminders (FEATURE_SET §2 row 7, §5
/// notifications row; research/04-platform-feasibility.md §4). Desktop and web
/// report [ReminderPlatform.unsupported] and the UI shows in-app due badges
/// instead.
///
/// API names verified against flutter_local_notifications 23.0.4 docs:
/// - `initialize({settings: ...})`, `zonedSchedule({id, scheduledDate,
///   notificationDetails, androidScheduleMode, ...})`, `pendingNotificationRequests()`,
///   `cancelAll()`, `openAppNotificationSettings()`
///   (https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/FlutterLocalNotificationsPlugin-class.html)
/// - `AndroidScheduleMode.exactAllowWhileIdle` / `inexactAllowWhileIdle`
///   (https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/AndroidScheduleMode.html)
/// - `requestNotificationsPermission()`, `createNotificationChannel(...)`
///   (https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/AndroidFlutterLocalNotificationsPlugin-class.html)
/// - `requestPermissions(alert:, badge:, sound:)`
///   (https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/IOSFlutterLocalNotificationsPlugin-class.html)
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest_all.dart' as tzdata;
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

import '../../core/permissions/permission_service.dart';
import 'reminder_scheduler.dart';

/// [ReminderNotifier] backed by `flutter_local_notifications`.
///
/// Android channel creation stays in this real implementation only: fakes in
/// tests never touch a platform channel.
class FlutterLocalNotificationsReminderNotifier implements ReminderNotifier {
  FlutterLocalNotificationsReminderNotifier({
    FlutterLocalNotificationsPlugin? plugin,
    ReminderTapHandler? onTap,
    tz.Location? localLocation,
    TargetPlatform? debugPlatform,
    bool? debugIsWeb,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _onTap = onTap,
       _localLocation = localLocation,
       _debugPlatform = debugPlatform,
       _debugIsWeb = debugIsWeb;

  final FlutterLocalNotificationsPlugin _plugin;
  final ReminderTapHandler? _onTap;
  final tz.Location? _localLocation;
  final TargetPlatform? _debugPlatform;
  final bool? _debugIsWeb;

  bool _initialized = false;
  tz.Location? _location;

  bool get _isWeb => _debugIsWeb ?? kIsWeb;

  TargetPlatform get _targetPlatform => _debugPlatform ?? defaultTargetPlatform;

  @override
  ReminderPlatform get platform {
    if (_isWeb) return ReminderPlatform.unsupported;
    return switch (_targetPlatform) {
      TargetPlatform.android => ReminderPlatform.android,
      TargetPlatform.iOS => ReminderPlatform.iOS,
      _ => ReminderPlatform.unsupported,
    };
  }

  /// Registers the plugin, initializes the timezone database and (Android
  /// only) creates the reminder channel. Idempotent.
  Future<void> initialize() async {
    if (_initialized) return;
    if (platform == ReminderPlatform.unsupported) {
      // No scheduler on desktop/web; the UI shows in-app due badges instead.
      _initialized = true;
      return;
    }
    tzdata.initializeTimeZones();
    // timezone's `tz.local` is UTC unless the host app sets it. Resolve the
    // device zone from its current offset/abbreviation so scheduling lands on
    // the right wall-clock hour; callers can inject an exact Location.
    _location = _localLocation ?? _resolveLocalLocation(DateTime.now());

    const androidSettings = AndroidInitializationSettings(
      // A monochrome vector, not the launcher mipmap (which renders as a
      // white blob in the status bar).
      'ic_notification',
    );
    // Do not prompt during initialization: the reminder settings section asks
    // at the point of need through ReminderPermissionService.
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = ReminderPayload.tryDecode(response.payload);
        if (payload != null) _onTap?.call(payload);
      },
    );

    if (platform == ReminderPlatform.android) {
      const channel = AndroidNotificationChannel(
        ReminderScheduler.channelId,
        'Study reminders',
        description: 'Daily reminder when cards are due.',
        importance: Importance.defaultImportance,
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
    _initialized = true;
  }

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
    if (platform == ReminderPlatform.unsupported) return;
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      ReminderScheduler.channelId,
      'Study reminders',
      channelDescription: 'Daily reminder when cards are due.',
      importance: Importance.defaultImportance,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    assert(
      precision != ReminderPrecision.exact ||
          defaultTargetPlatform != TargetPlatform.android,
      'exact alarms are never scheduled on Android: SCHEDULE_EXACT_ALARM is '
      'not declared',
    );
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(scheduledAt, _location ?? tz.UTC),
      notificationDetails: details,
      // Inexact on Android whatever the caller asks: the exact-alarm
      // permission is deliberately never declared, so exactAllowWhileIdle
      // could only fail on Android 12+ (round 35 panel).
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: title,
      body: body,
      payload: payload,
      matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
    );
  }

  @override
  Future<void> cancelAll() async {
    if (platform == ReminderPlatform.unsupported) return;
    await initialize();
    // Pending only: cancelAll() would also remove the focus blocker's
    // foreground-service notification on Android.
    await _plugin.cancelAllPendingNotifications();
  }

  @override
  Future<int> pendingCount() async {
    if (platform == ReminderPlatform.unsupported) return 0;
    await initialize();
    return (await _plugin.pendingNotificationRequests()).length;
  }

  @override
  Future<bool> openNotificationSettings() async {
    if (platform == ReminderPlatform.unsupported) return false;
    return await _plugin.openAppNotificationSettings() ?? false;
  }

  /// Whether a scheduled reminder can actually appear: the app-level toggle
  /// and the reminder channel's importance (Android). True elsewhere, and on
  /// any error - an unprovable block is not reported as one.
  Future<bool> notificationsDeliverable() async {
    if (platform != ReminderPlatform.android) return true;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    try {
      if (!(await android.areNotificationsEnabled() ?? true)) return false;
      final channels =
          await android.getNotificationChannels() ??
          const <AndroidNotificationChannel>[];
      for (final channel in channels) {
        if (channel.id == ReminderScheduler.channelId) {
          return channel.importance != Importance.none;
        }
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Payload of the notification that cold-started the app, if any.
  ///
  /// The warm-tap path goes through [ReminderTapHandler] passed to the
  /// constructor; the shell calls this once at startup for the cold path.
  Future<ReminderPayload?> takeLaunchPayload() async {
    if (platform == ReminderPlatform.unsupported) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return ReminderPayload.tryDecode(details.notificationResponse?.payload);
  }

  tz.Location _resolveLocalLocation(DateTime now) {
    final offset = now.timeZoneOffset;
    final name = now.timeZoneName;
    tz.Location? byOffset;
    for (final location in tz.timeZoneDatabase.locations.values) {
      final local = tz.TZDateTime.now(location);
      if (local.timeZoneOffset != offset) continue;
      byOffset ??= location;
      if (local.timeZoneName == name) return location;
    }
    return byOffset ?? tz.UTC;
  }
}

/// Downgrades a usable OS grant when a reminder could not actually appear.
///
/// A granted runtime permission is not delivery: the student can switch the
/// app's notifications off or block the reminder channel, and Android then
/// silently drops every reminder. The OS dialog cannot fix that - only
/// Settings can - so the outcome becomes [PermissionOutcome.permanentlyDenied]
/// (the route that offers Settings). A failed probe proves nothing and keeps
/// the grant.
PermissionOutcome applyDeliveryCheck(
  PermissionOutcome outcome,
  bool deliverable,
) {
  if (!outcome.isUsable || deliverable) return outcome;
  return PermissionOutcome.permanentlyDenied;
}

/// [ReminderPermissionService] backed by `permission_handler`.
///
/// Reuses the core [mapPermissionStatus] vocabulary so reminders and capture
/// speak the same permission language.
class PermissionHandlerReminderPermissionService
    implements ReminderPermissionService {
  const PermissionHandlerReminderPermissionService({this.canDeliver});

  /// Optional delivery probe (Android: app toggle and channel importance).
  final Future<bool> Function()? canDeliver;

  @override
  Future<PermissionOutcome> check() async {
    final outcome = mapPermissionStatus(await Permission.notification.status);
    final probe = canDeliver;
    if (probe == null) return outcome;
    try {
      return applyDeliveryCheck(outcome, await probe());
    } catch (_) {
      return outcome;
    }
  }

  @override
  Future<PermissionOutcome> request() async =>
      mapPermissionStatus(await Permission.notification.request());

  @override
  Future<bool> openSettings() => openAppSettings();
}
