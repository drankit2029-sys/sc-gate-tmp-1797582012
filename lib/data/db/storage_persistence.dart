/// Asks the browser for durable storage.
///
/// Picks the real `StorageManager` implementation on web and a stub
/// everywhere else. `persist()`/`persisted()` are browser APIs, so they are
/// called from `storage_persistence_web.dart` with `dart:js_interop` rather
/// than pulling in a new package dependency.
library;

export 'storage_persistence_stub.dart'
    if (dart.library.js_interop) 'storage_persistence_web.dart';
