import 'backup_actions.dart';
import '../db/app_database.dart';
import 'backup_web.dart';

/// Web backup wiring: typed unsupported results, no file system access.
Future<SettingsBackupActions?> createPlatformBackupActions(
  AppDatabase db,
) async {
  return createWebBackupActions();
}

/// Nothing to sweep: the browser owns storage and there is no cache dir.
Future<void> sweepStaleBackupDirs() async {}
