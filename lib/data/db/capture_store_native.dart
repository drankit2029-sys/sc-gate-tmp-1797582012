import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Deletes a captured image the student chose to discard (best effort).
///
/// Only called on the just-captured source file after a cancelled crop, so a
/// full-resolution camera original is never kept by accident.
Future<void> discardCapturedImage(String path) async {
  try {
    await File(path).delete();
  } catch (_) {
    // Already gone or not deletable: nothing is kept either way.
  }
}

/// Copies [sourcePath] into `<documents>/captures/` and returns the saved path.
Future<String> persistCapturedImage(String sourcePath) async {
  final documents = await getApplicationDocumentsDirectory();
  final captures = Directory(
    '${documents.path}${Platform.pathSeparator}captures',
  );
  if (!await captures.exists()) {
    await captures.create(recursive: true);
  }
  final name =
      'mistake-${DateTime.now().microsecondsSinceEpoch}'
      '${_extensionOf(sourcePath)}';
  final saved = await File(sourcePath)
      .copy('${captures.path}${Platform.pathSeparator}$name');
  return saved.path;
}

/// Keeps a known image extension, defaults to `.jpg` for anything else.
String _extensionOf(String path) {
  final dot = path.lastIndexOf('.');
  if (dot < 0) return '.jpg';
  final extension = path.substring(dot).toLowerCase();
  const known = <String>{'.jpg', '.jpeg', '.png', '.webp'};
  return known.contains(extension) ? extension : '.jpg';
}

/// Deletes every saved capture. Used by the erase-all flow; the directory is
/// recreated on the next capture.
///
/// [cacheIsAppPrivate] overrides the platform rule for the OS temp directory
/// (tests). On Android/iOS the cache path is the app's own sandbox and is
/// emptied completely; on desktop the temp directory is shared with every
/// other program, so only entries this app stages (`sc-` prefix) are removed.
Future<void> clearCapturedImages({bool? cacheIsAppPrivate}) async {
  final documents = await getApplicationDocumentsDirectory();
  final captures = Directory(
    '${documents.path}${Platform.pathSeparator}captures',
  );
  if (await captures.exists()) {
    await captures.delete(recursive: true);
  }
  // Erase-all also owns the app cache: camera originals, cropper outputs and
  // any backup zip staged by the picker live there, so copies of the same
  // photos survived "Delete all my data" (round 35 panel).
  final cache = await getTemporaryDirectory();
  if (!await cache.exists()) return;
  final appOwnsCache =
      cacheIsAppPrivate ?? (Platform.isAndroid || Platform.isIOS);
  await for (final entity in cache.list()) {
    // On desktop the OS temp dir belongs to everyone: deleting all of it
    // (as the mobile wipe did) destroyed other programs' files. Only our own
    // staged entries go there.
    final name = entity.path.split(Platform.pathSeparator).last;
    if (!appOwnsCache && !name.startsWith('sc-')) continue;
    try {
      await entity.delete(recursive: true);
    } catch (_) {
      // One locked entry must not abort the wipe of the rest.
    }
  }
}

/// Deletes files in the captures folder that [referenced] does not name.
///
/// Returns how many were removed. [directory] overrides the folder for
/// tests. Best effort: a file that cannot be deleted is left alone.
Future<int> sweepUnreferencedCaptures(
  Set<String> referenced, {
  String? directory,
  Duration minAge = const Duration(minutes: 10),
}) async {
  final path =
      directory ??
      '${(await getApplicationDocumentsDirectory()).path}'
          '${Platform.pathSeparator}captures';
  final captures = Directory(path);
  if (!await captures.exists()) return 0;
  final now = DateTime.now();
  var removed = 0;
  // Snapshot first so deleting cannot race the open directory stream.
  final entries = await captures.list().toList();
  for (final entry in entries) {
    if (entry is! File || referenced.contains(entry.path)) continue;
    // A just-written capture may not be referenced yet (the editor seeds its
    // draft a frame later): never sweep fresh files.
    final stat = await entry.stat();
    if (now.difference(stat.modified) < minAge) continue;
    try {
      await entry.delete();
      removed++;
    } catch (_) {
      // Best effort.
    }
  }
  return removed;
}
