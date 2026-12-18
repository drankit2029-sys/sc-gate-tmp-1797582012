import 'package:flutter/widgets.dart';

/// Seam around the camera plugin so [CaptureScreen] can be widget-tested
/// without a device camera.
abstract interface class CaptureCamera {
  /// Opens the camera and starts the preview.
  Future<void> initialize();

  /// The live preview widget.
  Widget buildPreview(BuildContext context);

  /// Takes one still photo. Returns its temporary file path, or null when
  /// the platform produced nothing.
  Future<String?> takePicture();

  /// Stops the preview (app went to the background, picker opened, ...).
  Future<void> pause();

  /// Restarts the preview after [pause].
  Future<void> resume();

  /// Releases the camera. Must be idempotent enough for a double call.
  Future<void> dispose();
}

/// Creates the platform camera. Throws [CaptureCameraUnavailable] when the
/// device has no usable camera.
typedef CaptureCameraFactory = Future<CaptureCamera> Function();

/// Picks one image from the system photo picker. Returns its path or null
/// when the user cancelled.
typedef GalleryImagePicker = Future<String?> Function();

/// Crops an image. Returns the cropped path, or null when the student
/// cancelled or cropping failed - the original is discarded then (it can be
/// a full-resolution camera file), and the flow offers a retake.
typedef CapturedImageCropper = Future<String?> Function(String sourcePath);

/// Copies an image into permanent app storage and returns the saved path.
typedef CapturedImageSaver = Future<String> Function(String sourcePath);

/// The camera plugin has no implementation on this device/platform, or the
/// device has no camera at all. The flow degrades to the gallery instead of
/// crashing.
class CaptureCameraUnavailable implements Exception {
  const CaptureCameraUnavailable(this.message);

  /// Short, user-showable explanation.
  final String message;

  @override
  String toString() => 'CaptureCameraUnavailable: $message';
}
