import 'package:flutter/foundation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/db/capture_store.dart';

/// Picks one image from the system photo picker.
///
/// The system picker (Android photo picker, iOS PHPicker, desktop file dialog,
/// browser file input) does not need broad photo-library permission, so the
/// gallery path deliberately does not gate on a photos permission kind (the
/// permission service models camera only; the Android manifest strips media
/// permissions on purpose).
Future<String?> pickGalleryImage() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    // The default asks for full metadata, which on iOS goes through
    // PHPhotoLibrary. NSPhotoLibraryUsageDescription IS shipped (Info.plist,
    // because App Store policy expects a purpose string for any library
    // reference - image_picker README), but this picker deliberately needs no
    // permission prompt: PHPicker returns the pixels and
    // requestFullMetadata: false keeps the app off the library API
    // (round 35 panel, shards 6/10).
    requestFullMetadata: false,
    imageQuality: 90,
    // A mistake photo only needs enough resolution to read the question.
    // Decoding an untouched 12-50 MP camera original in a list thumbnail is
    // what OOMs low-end phones, so bound the long edge at ingest.
    maxWidth: 1600,
    maxHeight: 1600,
  );
  return picked?.path;
}

/// Crops [sourcePath] with the rectangular cropper UI.
///
/// The cropper has no UI on desktop and its web UI needs a BuildContext, so
/// those platforms keep the original image (capture itself is Tier 2 there).
Future<String?> cropCapturedImage(String sourcePath) async {
  if (!_hasCropperUi) return sourcePath;
  final cropped = await ImageCropper().cropImage(
    sourcePath: sourcePath,
    compressFormat: ImageCompressFormat.jpg,
    compressQuality: 90,
    // Same 1600 px long-edge bound as the gallery picker: a crop of a
    // high-resolution original must not silently reintroduce it.
    maxWidth: 1600,
    maxHeight: 1600,
    uiSettings: <PlatformUiSettings>[
      AndroidUiSettings(toolbarTitle: 'Crop mistake', lockAspectRatio: false),
      IOSUiSettings(title: 'Crop mistake'),
    ],
  );
  if (cropped == null) {
    // Cancel is not "keep the original": the source can be a full-resolution
    // camera file, and silently persisting it was the unbounded-save path
    // (round 27 panel). Drop it; the flow offers a retake.
    await discardCapturedImage(sourcePath);
    return null;
  }
  return cropped.path;
}

/// Keeps the captured image: `<documents>/captures/` on native, the picker's
/// URL on web (no writable local folder).
Future<String> saveCapturedImage(String sourcePath) =>
    persistCapturedImage(sourcePath);

bool get _hasCropperUi =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
