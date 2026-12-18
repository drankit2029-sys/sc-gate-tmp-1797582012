import 'backup_actions.dart';
import '../db/app_database.dart';

/// No backup wiring on this platform.
Future<SettingsBackupActions?> createPlatformBackupActions(
  AppDatabase db,
) async {
  return null;
}

/// Nothing to sweep where there is no cache directory.
Future<void> sweepStaleBackupDirs() async {}
