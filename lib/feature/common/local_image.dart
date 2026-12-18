/// Renders a card image from a local path, or a placeholder where local files
/// do not exist (web).
///
/// The Vault stores native images as file paths, but a web build has no
/// `dart:io` and no readable file system for those paths. Native builds use
/// `Image.file`; the web stub returns [fallback] instead, so the editor and
/// list stay honest instead of crashing on `File`.
library;

export 'local_image_stub.dart' if (dart.library.io) 'local_image_native.dart';
