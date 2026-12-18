import 'dart:io';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'db_opener_types.dart';
import 'web_storage_status.dart';

/// Native path, unchanged from M2: one SQLite file in the app support dir.
/// Moves the SQLite file (and its -wal/-shm sidecars) aside, returning the
/// quarantined path, or null when there is no database file.
///
/// Nothing is deleted: a database that cannot be opened stays on disk under
/// the returned name for manual recovery, while the app starts on a fresh
/// file from which a backup can be imported. Startup offers this only after a
/// failed open, with a confirmation.
Future<String?> quarantineLocalDatabase() async {
  final supportDir = await getApplicationSupportDirectory();
  final base =
      '${supportDir.path}${Platform.pathSeparator}study_companion.sqlite';
  final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
  final target = '$base.corrupt-$stamp';
  var moved = false;
  // Sidecars first: a kill between renames must never leave a stale WAL
  // beside a freshly created database (SQLite could recover foreign pages
  // into it). With the sidecars moved the old database simply fails to open
  // again and quarantine can retry; a lone WAL without its database is also
  // moved away so it cannot poison the next fresh file.
  for (final suffix in const ['-wal', '-shm']) {
    final sidecar = File('$base$suffix');
    if (await sidecar.exists()) {
      await sidecar.rename('$target$suffix');
      moved = true;
    }
  }
  final file = File(base);
  if (await file.exists()) {
    await file.rename(target);
    moved = true;
  }
  return moved ? target : null;
}

/// Deletes every database quarantined by [quarantineLocalDatabase].
///
/// Quarantine keeps a copy for manual recovery on purpose, but an explicit
/// "Delete all my data" must not leave a complete copy of the database
/// behind (round 36 panel).
Future<void> clearQuarantinedDatabases() async {
  final supportDir = await getApplicationSupportDirectory();
  if (!await supportDir.exists()) return;
  await for (final entity in supportDir.list()) {
    final name = entity.uri.pathSegments.last;
    if (!name.startsWith('study_companion.sqlite.corrupt-')) continue;
    try {
      await entity.delete(recursive: true);
    } catch (_) {
      // Best effort: one locked file must not abort the wipe.
    }
  }
}

Future<AppDatabaseOpenResult> openAppDatabase() async {
  final supportDir = await getApplicationSupportDirectory();
  final file = File(
    '${supportDir.path}${Platform.pathSeparator}study_companion.sqlite',
  );
  return AppDatabaseOpenResult(
    // createInBackground runs every query (and full scan) on a database
    // isolate, so a large Vault read no longer blocks frames; the pragmas are
    // applied in that isolate before the schema is opened.
    db: AppDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (db) {
          // WAL lets readers run while a write is in flight; NORMAL is the
          // recommended durability trade for WAL; the busy timeout waits
          // instead of throwing SQLITE_BUSY; -20000 is a 20 MiB page cache
          // (SQLite reads negative values as KiB).
          db.execute('PRAGMA journal_mode = WAL');
          db.execute('PRAGMA synchronous = NORMAL');
          db.execute('PRAGMA busy_timeout = 5000');
          db.execute('PRAGMA cache_size = -20000');
        },
      ),
    ),
    storage: const WebStorageStatus.native(),
  );
}
