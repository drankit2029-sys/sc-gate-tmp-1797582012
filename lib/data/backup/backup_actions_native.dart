/// Native implementation of the Settings backup actions.
///
/// This file imports dart:io, file_picker and [BackupService], so it is only
/// reachable from `main.dart` through `backup_actions_platform.dart` (native
/// today). Keeping it out of `settings_screen.dart` is what lets the Settings
/// UI stay web-compilable, with backup disabled there.
library;

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'backup_actions.dart';
import 'backup_service.dart';

/// Deletes [file] when it lives inside [cache] (a picker copy).
///
/// Returns whether it was deleted. Paths outside the cache are the user's
/// own files and are never touched - and on desktop the picker returns the
/// original path from the OS temp dir, so callers pass the picker's own copy
/// directory, not the whole temp dir.
Future<bool> deleteIfInCache(File file, Directory cache) async {
  final cachePath = cache.absolute.path.endsWith(Platform.pathSeparator)
      ? cache.absolute.path
      : '${cache.absolute.path}${Platform.pathSeparator}';
  if (!file.absolute.path.startsWith(cachePath)) return false;
  if (!await file.exists()) return false;
  await file.delete();
  return true;
}

Future<void> _cleanupPickerCopy(String path) async {
  try {
    final temp = await getTemporaryDirectory();
    final pickerCopy = Directory(
      '${temp.path}${Platform.pathSeparator}file_picker',
    );
    await deleteIfInCache(File(path), pickerCopy);
  } catch (_) {
    // A leftover cache copy is harmless.
  }
}

/// Deletes backup temp directories a crash left in the cache.
///
/// An export writes a full unencrypted copy of the database into
/// `sc-backup-*` and removes it in `finally`; a kill can leave it behind.
Future<void> sweepStaleBackupDirs() async {
  try {
    final temp = await getTemporaryDirectory();
    if (!await temp.exists()) return;
    await for (final entity in temp.list()) {
      // uri.pathSegments.last is empty for a directory (trailing slash).
      final name = entity.path.split(Platform.pathSeparator).last;
      if (!name.startsWith('sc-backup-')) continue;
      try {
        await entity.delete(recursive: true);
      } catch (_) {
        // Best effort: one locked directory must not abort the sweep.
      }
    }
  } catch (_) {
    // Housekeeping only.
  }
}

/// Builds the real backup actions for a native build.
///
/// - Export asks for a directory and writes [BackupService.backupFileName]
///   into it.
/// - Import picks a `.zip`; the caller confirms before
///   [SettingsBackupActions.importBackup] runs.
/// - [filesDir] receives the restored card images.
SettingsBackupActions createNativeBackupActions({
  required BackupService backupService,
  required Directory filesDir,
}) {
  return SettingsBackupActions(
    exportBackup: () async {
      // Build the zip in the app's own temp dir (not the shared one), then
      // hand its bytes to the SAF save dialog (getDirectoryPath is
      // deprecated; content:// URIs are not readable file paths on Android).
      final cache = await getTemporaryDirectory();
      final tmp = await cache.createTemp('sc-backup-');
      try {
        final file = await backupService.exportAll(outDir: tmp);
        // The picker needs the whole archive as bytes: refuse anything the
        // import side would reject rather than OOM a low-end phone right
        // after the export appeared to succeed (round 34 panel).
        final length = await file.length();
        if (length > BackupService.maxInMemorySaveBytes) {
          final mib = (length / (1024 * 1024)).ceil();
          final cap = BackupService.maxInMemorySaveBytes ~/ (1024 * 1024);
          return 'This backup is $mib MiB - larger than the $cap MiB this '
              'build can hand to the save dialog in one piece. It stays in '
              'the app cache for now; free some photo space and retry.';
        }
        final uri = await FilePicker.saveFile(
          dialogTitle: 'Save Study Companion backup',
          fileName: file.uri.pathSegments.last,
          bytes: await file.readAsBytes(),
          mimeType: 'application/zip',
        );
        if (uri == null) return null;
        final missing = backupService.lastExportMissingImages;
        return missing == 0
            ? 'Backup saved'
            : 'Backup saved, but $missing card photo(s) were missing on this '
                  'device and are not inside it.';
      } finally {
        await tmp.delete(recursive: true);
      }
    },
    pickBackupFile: () async {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Choose a Study Companion backup',
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      if (result.isEmpty) return null;
      return result.single.path;
    },
    cleanupPickedBackup: _cleanupPickerCopy,
    importBackup: (path) async {
      try {
        final counts = await backupService.importAll(
          zipFile: File(path),
          filesDir: filesDir,
        );
        return 'Imported ${counts.cards} cards, ${counts.reviews} reviews, '
            '${counts.progress} progress rows, ${counts.attempts} attempts, '
            '${counts.questionAttempts} practice attempts, '
            '${counts.testSessions} test sessions, '
            '${counts.topicStats} topic stats, ${counts.settings} settings '
            'and ${counts.files} images.';
      } finally {
        // Even a failed import must not leave the unencrypted backup the
        // picker copied in the app cache.
        await _cleanupPickerCopy(path);
      }
    },
  );
}
