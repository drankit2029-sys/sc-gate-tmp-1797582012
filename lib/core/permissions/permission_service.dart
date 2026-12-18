/// Runtime permission lifecycle for device features (camera, photos).
///
/// [decidePermissionAction] is pure Dart so the whole decision table can be
/// tested without a device, plugin channel or widget tree;
/// [PermissionHandlerService] is the thin platform adapter the app uses.
library;

import 'package:permission_handler/permission_handler.dart';

/// Device features the app asks the operating system about.
enum PermissionKind { camera }

/// Normalised permission states, independent of the plugin's vocabulary.
///
/// [limited] means partial access was granted (iOS limited photo library,
/// Android 14+ selected photos): enough to use the system picker, not enough
/// to read the whole library.
enum PermissionOutcome {
  granted,
  limited,
  denied,
  permanentlyDenied,
  restricted,
}

extension PermissionOutcomeX on PermissionOutcome {
  /// Whether the feature can be used with this outcome.
  bool get isUsable =>
      this == PermissionOutcome.granted || this == PermissionOutcome.limited;
}

/// Seam over the platform permission APIs so the capture flow can be driven
/// by a fake in widget tests.
abstract interface class PermissionService {
  /// Current state without prompting the user.
  Future<PermissionOutcome> check(PermissionKind kind);

  /// Asks the operating system. May show the system dialog.
  Future<PermissionOutcome> request(PermissionKind kind);

  /// Opens the app's system settings page. Returns whether it opened.
  Future<bool> openSettings();
}

/// [PermissionService] backed by `permission_handler`.
class PermissionHandlerService implements PermissionService {
  const PermissionHandlerService();

  @override
  Future<PermissionOutcome> check(PermissionKind kind) async =>
      mapPermissionStatus(await _permission(kind).status);

  @override
  Future<PermissionOutcome> request(PermissionKind kind) async =>
      mapPermissionStatus(await _permission(kind).request());

  @override
  Future<bool> openSettings() => openAppSettings();

  static Permission _permission(PermissionKind kind) => switch (kind) {
    PermissionKind.camera => Permission.camera,
  };
}

/// Maps a `permission_handler` status onto [PermissionOutcome].
///
/// - `granted` -> [PermissionOutcome.granted]
/// - `limited` -> [PermissionOutcome.limited]. On Android 14+ this is how
///   partial photo access ("Select photos") surfaces for `Permission.photos`
///   when the installed plugin exposes it; on iOS 14+ it is limited library
///   access. Older plugin/platform combinations report the selection as
///   `denied`, which the decision helper handles by offering the system
///   picker or Settings instead of blocking.
/// - `restricted` -> [PermissionOutcome.restricted] (parental controls or
///   device policy; the user cannot fix it in Settings).
/// - `permanentlyDenied` -> [PermissionOutcome.permanentlyDenied] (the OS will
///   not show its dialog again; only Settings can change it).
/// - `provisional` -> [PermissionOutcome.granted]: iOS provisional
///   authorization delivers notifications quietly but scheduling works.
///   Mapping it to denied showed a Request button that could not improve
///   anything and kept a working reminder labelled broken (round 34 panel).
/// - anything else (including `denied`) -> denied.
PermissionOutcome mapPermissionStatus(PermissionStatus status) {
  if (status.isGranted || status.isProvisional) {
    return PermissionOutcome.granted;
  }
  if (status.isLimited) return PermissionOutcome.limited;
  if (status.isRestricted) return PermissionOutcome.restricted;
  if (status.isPermanentlyDenied) return PermissionOutcome.permanentlyDenied;
  return PermissionOutcome.denied;
}

/// What the capture UI should do for one permission state.
class PermissionDecision {
  const PermissionDecision({
    required this.canProceed,
    required this.request,
    required this.showRationale,
    required this.offerSettings,
    required this.offerGalleryFallback,
    required this.offerTextOnlyFallback,
  });

  /// The feature is usable ([PermissionOutcome.granted] or limited).
  final bool canProceed;

  /// Calling `request()` is meaningful; the OS may still show a dialog.
  final bool request;

  /// Explain why the permission is needed *before* the OS dialog, on every
  /// ask (first one included).
  final bool showRationale;

  /// Only Settings can change the state, so offer a deep link.
  final bool offerSettings;

  /// Offer picking an existing image instead of using the camera.
  final bool offerGalleryFallback;

  /// Offer logging the mistake as text when no image source is usable.
  final bool offerTextOnlyFallback;
}

/// Decides the next permission UI step.
///
/// | outcome           | canAskAgain | request | rationale | settings | gallery* | text-only |
/// |-------------------|-------------|---------|-----------|----------|----------|-----------|
/// | granted / limited | any         | no      | no        | no       | no       | no        |
/// | denied            | yes         | yes     | yes       | no       | yes      | if no gal |
/// | denied            | no          | no      | no        | yes      | yes      | if no gal |
/// | permanentlyDenied | any         | no      | no        | yes      | yes      | if no gal |
/// | restricted        | any         | no      | no        | no       | yes      | if no gal |
///
/// \* gallery fallback applies to [PermissionKind.camera] only: when the photo
/// library is the denied permission, the picker is the thing being denied, so
/// the fallback is text instead. `restricted` never offers Settings because
/// parental controls/device policy cannot be changed there by the user.
PermissionDecision decidePermissionAction({
  required PermissionKind kind,
  required PermissionOutcome outcome,
  required bool galleryAvailable,
  bool canAskAgain = true,
}) {
  final canProceed = outcome.isUsable;
  // iOS and the web never show the OS dialog twice: requesting again after a
  // denial is a silent no-op loop, so the only way forward is Settings
  // (round 34 panel). Android can ask again.
  final request = outcome == PermissionOutcome.denied && canAskAgain;
  // Always explain in-app before the OS dialog - the first ask included
  // (round 27 panel: the system prompt appeared with no preceding rationale).
  final showRationale = request;
  final offerSettings =
      outcome == PermissionOutcome.permanentlyDenied ||
      (outcome == PermissionOutcome.denied && !canAskAgain);
  final showsDialog = showRationale || (!request && !canProceed);
  final offerGallery =
      showsDialog && kind == PermissionKind.camera && galleryAvailable;
  final offerTextOnly = showsDialog && !offerGallery;

  return PermissionDecision(
    canProceed: canProceed,
    request: request,
    showRationale: showRationale,
    offerSettings: offerSettings,
    offerGalleryFallback: offerGallery,
    offerTextOnlyFallback: offerTextOnly,
  );
}
