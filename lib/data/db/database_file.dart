/// Platform-neutral handle for `AppDatabase.forFile`.
///
/// Native builds use `dart:io`'s `File`; the web has no database file (Drift's
/// `WasmDatabase` owns storage there), so the stub type is `Object` and opening
/// one throws. Keeping this behind a conditional export is what lets
/// `app_database.dart` stay free of `dart:io` and compile for the web.
library;

export 'database_file_stub.dart'
    if (dart.library.io) 'database_file_native.dart';
