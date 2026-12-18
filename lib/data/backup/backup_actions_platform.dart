/// Builds the Settings backup actions for the current platform.
///
/// Native wires the real file-backed backup; web gets typed unsupported
/// actions. `main.dart` calls this so it never imports `dart:io` itself.
library;

export 'backup_actions_platform_stub.dart'
    if (dart.library.io) 'backup_actions_platform_native.dart'
    if (dart.library.js_interop) 'backup_actions_platform_web.dart';
