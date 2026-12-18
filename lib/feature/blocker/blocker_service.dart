/// Dart client for the Android focus blocker (M7a).
///
/// The native side lives in
/// `android/app/src/main/kotlin/com/studycompanion/study_companion/blocker/`.
/// It uses `UsageStatsManager` for foreground detection and a
/// `TYPE_APPLICATION_OVERLAY` window from a `specialUse` foreground service for
/// enforcement (see `BlockerService.kt` for the mechanism trade-off).
///
/// [BlockerApi] is the injectable seam: widget tests use a fake, and
/// [BlockerClient] is the real MethodChannel implementation.
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// Channel name shared with `BlockerPlugin.kt`.
const String kBlockerChannelName = 'study_companion/blocker';

/// An event pushed from the native blocker to Flutter.
///
/// Today the native side emits `permissionNeeded` (start was refused) and
/// `permissionRevoked` (usage access or overlay permission disappeared
/// mid-session and the service stopped). Unknown types are kept as-is so a newer native side never breaks
/// an older Dart side.
class BlockerEvent {
  const BlockerEvent({required this.type, required this.message});

  factory BlockerEvent.fromMap(Map<Object?, Object?> map) {
    return BlockerEvent(
      type: map['type'] as String? ?? 'unknown',
      message: map['message'] as String? ?? '',
    );
  }

  /// Machine-readable event kind, e.g. `permissionRevoked`.
  final String type;

  /// Human-readable detail for the UI or a log line.
  final String message;

  @override
  String toString() => 'BlockerEvent($type): $message';
}

/// One app the student can choose to block.
///
/// [package] is the Android package name the native blocker enforces on;
/// [label] is the human-readable launcher label for the picker.
class LaunchableApp {
  const LaunchableApp({required this.package, required this.label});

  factory LaunchableApp.fromMap(Map<Object?, Object?> map) {
    return LaunchableApp(
      package: map['package'] as String? ?? '',
      label: map['label'] as String? ?? '',
    );
  }

  /// Android package name, e.g. `com.instagram.android`.
  final String package;

  /// Launcher label shown in the picker.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is LaunchableApp &&
      other.package == package &&
      other.label == label;

  @override
  int get hashCode => Object.hash(package, label);

  @override
  String toString() => 'LaunchableApp($package, $label)';
}

/// Failure reported by the native blocker.
///
/// [BlockerClient] converts `PlatformException` and `MissingPluginException`
/// into this type instead of swallowing them, so the UI can show the reason.
class BlockerException implements Exception {
  const BlockerException(this.code, this.message);

  /// Native error code, or `unsupported` when no platform implementation
  /// exists (non-Android builds, plain unit tests without a fake channel).
  final String code;

  /// Human-readable explanation.
  final String message;

  @override
  String toString() => 'BlockerException($code): $message';
}

/// The blocker operations the UI needs, independent of the platform channel.
abstract interface class BlockerApi {
  /// Whether the user granted the Usage Access special permission.
  Future<bool> hasUsageAccess();

  /// Opens the system Usage Access settings screen. Returns whether an
  /// activity was launched.
  Future<bool> openUsageAccessSettings();

  /// Whether the user granted "Display over other apps".
  Future<bool> hasOverlayPermission();

  /// Opens the system overlay-permission screen for this app.
  Future<bool> openOverlaySettings();

  /// Starts the foreground blocker service.
  ///
  /// [unlockMinutes] is the initial earned-unlock window: the service does not
  /// poll or block until it expires. Pass [Duration.zero] to block immediately.
  Future<bool> startBlocker({
    required List<String> blockedPackages,
    required Duration unlockMinutes,
    bool requestNotificationPermission = true,
  });

  /// Stops the service and removes its overlay/notification.
  Future<bool> stopBlocker();

  /// Stops the service and wipes its persisted state (blocked packages,
  /// unlock expiry, permission bookkeeping). Used by erase-all.
  Future<bool> clearBlockerData();

  /// Extends the unlock expiry from now, without stopping the service.
  Future<bool> grantUnlock(Duration duration);

  /// End of the current unlock window, or null when none is active.
  ///
  /// The expiry lives natively (it must survive the app process), so the UI
  /// reads it back instead of only remembering what it granted itself.
  Future<DateTime?> unlockUntil();

  /// Whether the foreground blocker service is currently alive.
  Future<bool> isBlockerRunning();

  /// Whether the Android 13+ notification permission is granted (always
  /// true where the OS has no such gate). The blocker's Stop action lives in
  /// the shade notification, so a denial is worth surfacing before Start.
  Future<bool> hasNotificationPermission();

  /// Whether the notification permission was already asked once this
  /// install (the OS dialog appears at most once from the block start).
  Future<bool> wasNotificationPermissionAsked();

  /// Opens this app's notification settings - the recovery route after a
  /// denial, when the OS will no longer show the dialog.
  Future<bool> openNotificationSettings();

  /// Native events (permission loss, refused start). Broadcast; safe to listen
  /// to more than once.
  Stream<BlockerEvent> get events;

  /// Releases any channel handler owned by the implementation.
  void dispose();
}

/// Optional blocker capability: enumerate installed apps for the picker.
///
/// Kept separate from [BlockerApi] so simpler fakes (permission/start/stop
/// only) stay valid; callers still write `blockerApi.listLaunchablePackages()`
/// through the [BlockerApiLaunchableApps] extension.
abstract interface class LaunchableAppsApi {
  /// Installed apps with a launcher entry.
  ///
  /// Android 11+ package visibility is scoped by the manifest's
  /// MAIN/LAUNCHER `<queries>` intent, so this never needs
  /// `QUERY_ALL_PACKAGES`.
  Future<List<LaunchableApp>> listLaunchablePackages();
}

/// Picker query available on every [BlockerApi].
///
/// A blocker that also implements [LaunchableAppsApi] answers it; anything
/// else (desktop, a minimal test fake) reports [BlockerException] with code
/// `unsupported`.
extension BlockerApiLaunchableApps on BlockerApi {
  Future<List<LaunchableApp>> listLaunchablePackages() {
    // The explicit cast is required: BlockerApi and LaunchableAppsApi are
    // unrelated interface types, so an `is` check does not promote `this`.
    // Without the cast, `this.listLaunchablePackages()` statically resolves
    // back to this extension and recurses forever.
    if (this is LaunchableAppsApi) {
      return (this as LaunchableAppsApi).listLaunchablePackages();
    }
    // Duck-typed fallback for fakes that expose the method without
    // implementing the capability interface. Dynamic dispatch never sees
    // extension methods, so this cannot recurse into this extension.
    final dynamic dynamicSelf = this;
    try {
      final result = dynamicSelf.listLaunchablePackages();
      if (result is Future<List<LaunchableApp>>) return result;
    } on NoSuchMethodError {
      // Fall through to the capability error below.
    }
    return Future<List<LaunchableApp>>.error(
      const BlockerException(
        'unsupported',
        'This blocker cannot list installed apps.',
      ),
    );
  }
}

/// [BlockerApi] backed by the `study_companion/blocker` MethodChannel.
class BlockerClient implements BlockerApi, LaunchableAppsApi {
  BlockerClient({this.channel = const MethodChannel(kBlockerChannelName)});

  final MethodChannel channel;
  final StreamController<BlockerEvent> _events =
      StreamController<BlockerEvent>.broadcast();
  bool _handlerInstalled = false;

  @override
  Future<bool> hasUsageAccess() => _invokeBool('hasUsageAccess');

  @override
  Future<bool> openUsageAccessSettings() =>
      _invokeBool('openUsageAccessSettings');

  @override
  Future<bool> hasOverlayPermission() => _invokeBool('hasOverlayPermission');

  @override
  Future<bool> openOverlaySettings() => _invokeBool('openOverlaySettings');

  @override
  Future<bool> startBlocker({
    required List<String> blockedPackages,
    required Duration unlockMinutes,
    bool requestNotificationPermission = true,
  }) {
    return _invokeBool('startBlocker', {
      'blockedPackages': List<String>.unmodifiable(blockedPackages),
      // Fractional minutes keep sub-minute durations exact on the native side.
      'unlockMinutes':
          unlockMinutes.inMilliseconds / Duration.millisecondsPerMinute,
      // 'Not now' on the priming dialog starts the block without the OS ask.
      'requestNotificationPermission': requestNotificationPermission,
    });
  }

  @override
  Future<bool> stopBlocker() => _invokeBool('stopBlocker');

  @override
  Future<bool> hasNotificationPermission() =>
      _invokeBool('hasNotificationPermission');

  @override
  Future<bool> wasNotificationPermissionAsked() =>
      _invokeBool('wasNotificationPermissionAsked');

  @override
  Future<bool> openNotificationSettings() =>
      _invokeBool('openNotificationSettings');

  @override
  Future<bool> clearBlockerData() => _invokeBool('clearBlockerData');

  @override
  Future<bool> grantUnlock(Duration duration) {
    return _invokeBool('grantUnlock', {
      'unlockMinutes': duration.inMilliseconds / Duration.millisecondsPerMinute,
    });
  }

  @override
  Future<DateTime?> unlockUntil() async {
    final int? millis;
    try {
      millis = await channel.invokeMethod<int>('getUnlockUntil');
    } on PlatformException catch (error) {
      // Same normalisation as every other call: a raw PlatformException used
      // to escape as an unhandled async error.
      throw BlockerException(
        error.code,
        error.message ?? 'The Android blocker reported an error.',
      );
    } on MissingPluginException {
      throw const BlockerException(
        'unsupported',
        'The focus blocker is only implemented on Android.',
      );
    }
    if (millis == null || millis <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  @override
  Future<bool> isBlockerRunning() => _invokeBool('isBlockerRunning');

  @override
  Future<List<LaunchableApp>> listLaunchablePackages() async {
    try {
      final raw =
          await channel.invokeListMethod<Object?>('listLaunchablePackages') ??
          const <Object?>[];
      return <LaunchableApp>[
        for (final entry in raw)
          if (entry is Map)
            LaunchableApp.fromMap(Map<Object?, Object?>.from(entry)),
      ].where((app) => app.package.isNotEmpty).toList(growable: false);
    } on PlatformException catch (error) {
      throw BlockerException(
        error.code,
        error.message ?? 'The Android blocker reported an error.',
      );
    } on MissingPluginException {
      throw const BlockerException(
        'unsupported',
        'The focus blocker is only implemented on Android.',
      );
    }
  }

  @override
  Stream<BlockerEvent> get events {
    _installHandler();
    return _events.stream;
  }

  void _installHandler() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    channel.setMethodCallHandler((call) async {
      if (call.method != 'onBlockerEvent') return;
      final arguments = call.arguments;
      if (arguments is Map) {
        _events.add(
          BlockerEvent.fromMap(Map<Object?, Object?>.from(arguments)),
        );
      }
    });
  }

  Future<bool> _invokeBool(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<bool>(method, arguments) ?? false;
    } on PlatformException catch (error) {
      throw BlockerException(
        error.code,
        error.message ?? 'The Android blocker reported an error.',
      );
    } on MissingPluginException {
      throw const BlockerException(
        'unsupported',
        'The focus blocker is only implemented on Android.',
      );
    }
  }

  @override
  void dispose() {
    channel.setMethodCallHandler(null);
    unawaited(_events.close());
  }
}
