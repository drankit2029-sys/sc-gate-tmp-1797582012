import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'capture_services.dart';

/// Creates a [CaptureCamera] backed by the first back-facing device camera.
///
/// Throws [CaptureCameraUnavailable] when the plugin has no implementation
/// (desktop/web) or the device has no camera; the flow catches it and shows
/// the gallery fallback.
Future<CaptureCamera> createDeviceCamera() async {
  final cameras = await availableCameras();
  if (cameras.isEmpty) {
    throw const CaptureCameraUnavailable('No camera found on this device.');
  }
  final camera = cameras.firstWhere(
    (camera) => camera.lensDirection == CameraLensDirection.back,
    orElse: () => cameras.first,
  );
  return DeviceCamera(camera);
}

/// Runs [attempt] for each item in [items] in order and returns the first
/// result that does not throw.
///
/// The last error is rethrown as [CaptureCameraUnavailable] when every attempt
/// fails. Kept generic so the fallback order is testable without the plugin.
Future<T> firstWorking<T, I>(
  List<I> items,
  Future<T> Function(I item) attempt,
) async {
  Object? lastError;
  for (final item in items) {
    try {
      return await attempt(item);
    } catch (error) {
      lastError = error;
    }
  }
  throw CaptureCameraUnavailable(
    'Camera could not start: ${lastError ?? 'no usable camera'}',
  );
}

/// [CaptureCamera] over the plugin's [CameraController].
class DeviceCamera implements CaptureCamera {
  DeviceCamera(this._camera);

  final CameraDescription _camera;

  /// Best-first: a low-end device that cannot open `high` still gets a
  /// preview instead of a dead end (round 24 panel).
  static const List<ResolutionPreset> presets = <ResolutionPreset>[
    ResolutionPreset.high,
    ResolutionPreset.medium,
    ResolutionPreset.low,
  ];

  CameraController? _controller;

  @override
  Future<void> initialize() async {
    _controller = await firstWorking<CameraController, ResolutionPreset>(
      presets,
      (preset) async {
        final controller = CameraController(
          _camera,
          preset,
          enableAudio: false,
        );
        try {
          await controller.initialize();
          return controller;
        } catch (_) {
          // A half-initialised controller holds the camera: release it
          // before the next preset tries.
          await controller.dispose();
          rethrow;
        }
      },
    );
  }

  @override
  Widget buildPreview(BuildContext context) =>
      CameraPreview(_requireController());

  CameraController _requireController() {
    final controller = _controller;
    if (controller == null) {
      throw StateError('initialize() must run before using the camera');
    }
    return controller;
  }

  @override
  Future<String?> takePicture() async {
    final file = await _requireController().takePicture();
    return file.path;
  }

  @override
  Future<void> pause() => _requireController().pausePreview();

  @override
  Future<void> resume() => _requireController().resumePreview();

  @override
  Future<void> dispose() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}
