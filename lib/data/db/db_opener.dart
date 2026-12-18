/// Opens the app database on the current platform.
///
/// - Native: a SQLite file in the application support directory
///   (`NativeDatabase`), unchanged from M2.
/// - Web: Drift's `WasmDatabase.open`, which walks the documented backend
///   ladder and reports which storage it chose
///   (https://drift.simonbinder.eu/platforms/web).
/// - Anything else: a stub that throws.
library;

export 'db_opener_stub.dart'
    if (dart.library.io) 'db_opener_native.dart'
    if (dart.library.js_interop) 'db_opener_web.dart';
