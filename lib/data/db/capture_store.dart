/// Saves a captured image where the platform can keep it.
///
/// Native builds copy it into `<documents>/captures/` (unchanged M2
/// behaviour); the web has no writable local folder, so the stub keeps the
/// picker's blob/data URL as the image handle.
library;

export 'capture_store_stub.dart'
    if (dart.library.io) 'capture_store_native.dart';
