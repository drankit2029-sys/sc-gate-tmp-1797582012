/// Web backup surface: honest "unsupported" results instead of a crash.
///
/// The zip backup in `BackupService` is file-system bound (`dart:io`), so the
/// web build cannot export or import it. Settings already disables the Data
/// buttons on web; these actions exist so the composition root can still hand
/// the screen a typed, non-null answer if a caller invokes them.
library;

import 'backup_actions.dart';

/// Which file-bound backup operation was attempted.
enum BackupOperation { export, import }

/// Typed "not supported on web" outcome.
///
/// It is an [Exception] so a future caller can `throw` it, but today the
/// actions return [message] so Settings can show it without a red error path.
class WebBackupUnsupported implements Exception {
  const WebBackupUnsupported(this.operation);

  final BackupOperation operation;

  String get message => switch (operation) {
    BackupOperation.export =>
      'Backup export is not available in the web preview yet. '
          'Use a phone or desktop build to export your data.',
    BackupOperation.import =>
      'Backup import is not available in the web preview yet. '
          'A backup can only be restored in a phone or desktop build.',
  };

  @override
  String toString() => message;
}

/// Backup actions for a browser: export/import report [WebBackupUnsupported],
/// and there is no file picker to offer.
SettingsBackupActions createWebBackupActions() {
  return SettingsBackupActions(
    exportBackup: () async =>
        const WebBackupUnsupported(BackupOperation.export).message,
    pickBackupFile: () async => null,
    importBackup: (path) async =>
        const WebBackupUnsupported(BackupOperation.import).message,
  );
}
