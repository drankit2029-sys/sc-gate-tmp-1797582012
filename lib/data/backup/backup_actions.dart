/// Platform-neutral backup actions for the Settings "Data" section.
///
/// The native implementation lives in `backup_actions_native.dart` (dart:io
/// + file_picker + [BackupService]); this file stays free of dart:io so the
/// Settings screen compiles on every platform, including web where backup is
/// disabled. The whole port lives in the data layer so `data/` never imports
/// `feature/`.
library;

/// Runs one backup action and returns a user-facing message.
///
/// Returns `null` when the user cancelled, in which case the screen stays
/// quiet.
typedef BackupAction = Future<String?> Function();

/// Picks a backup file for import; returns its path or `null` on cancel.
typedef BackupFilePicker = Future<String?> Function();

/// Imports the backup at a picked path and returns a user-facing message.
typedef BackupImporter = Future<String> Function(String path);

/// Cleans up a picked backup file that was not imported (e.g. user cancelled).
typedef BackupPickerCleanup = Future<void> Function(String path);

/// Backup operations wired into the Settings screen.
///
/// Built at the composition root with `createNativeBackupActions` on native
/// platforms; tests inject fakes directly.
class SettingsBackupActions {
  const SettingsBackupActions({
    required this.exportBackup,
    required this.pickBackupFile,
    required this.importBackup,
    this.cleanupPickedBackup,
  });

  /// Asks for a destination and writes the backup zip there.
  final BackupAction exportBackup;

  /// Asks for a backup zip to import.
  final BackupFilePicker pickBackupFile;

  /// Imports the picked zip. The screen confirms with the user first.
  final BackupImporter importBackup;

  /// Best-effort cleanup for a picked file the user chose not to import.
  final BackupPickerCleanup? cleanupPickedBackup;
}
