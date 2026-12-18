import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'backup_actions.dart';
import 'backup_actions_native.dart';
import '../db/app_database.dart';
import 'backup_service.dart';

export 'backup_actions_native.dart' show sweepStaleBackupDirs;

/// Native backup wiring: real directories, file picker and zip service.
Future<SettingsBackupActions?> createPlatformBackupActions(
  AppDatabase db,
) async {
  final documentsDir = await getApplicationDocumentsDirectory();
  return createNativeBackupActions(
    backupService: BackupService(db),
    // Same folder the Vault writes captured images to, so restored card
    // images live next to fresh ones.
    filesDir: Directory(
      '${documentsDir.path}${Platform.pathSeparator}captures',
    ),
  );
}
