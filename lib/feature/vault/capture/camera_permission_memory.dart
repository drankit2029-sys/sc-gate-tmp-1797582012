/// Persistence for "the student was already asked for camera access".
///
/// The flag used to live in the capture screen's state only, so process death
/// reset it and a previously refused student got a cold OS re-ask with no
/// rationale (round 23 panel). The value goes through the JSON settings API
/// like every other preference, so it survives restarts. It is device-local
/// (not exported/restored by backup) because it records this install's OS
/// permission history, not the student's data.
library;

import '../../../data/repositories/study_repository.dart';

/// The camera "asked before" seam, so widget tests can fake it.
abstract class CameraAskMemory {
  /// Whether a request was already made on this install.
  Future<bool> wasAsked();

  /// Records that the OS dialog was shown (or the student refused).
  Future<void> markAsked();
}

/// Reads and writes the camera "asked before" flag.
class CameraPermissionMemory implements CameraAskMemory {
  const CameraPermissionMemory(this._settings);

  /// Persisted key: the camera permission was requested at least once.
  static const String askedKey = 'capture.cameraAsked';

  final SettingsRepository _settings;

  @override
  Future<bool> wasAsked() async {
    final raw = await _settings.getJson(askedKey);
    return raw == 'true';
  }

  @override
  Future<void> markAsked() => _settings.setJson(askedKey, 'true');
}
