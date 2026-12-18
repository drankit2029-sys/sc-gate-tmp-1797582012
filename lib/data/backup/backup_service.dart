/// Zip backup export/import for Study Companion v2 (FEATURE_SET §8.1 M2).
///
/// Uses `package:archive` plus dart:io only, and takes explicit [Directory]
/// parameters so it is testable without platform channels. The backup layout:
///
/// - `data.json`: `{schemaVersion, exportedAt, tables, files, missingImages}`
///   - `tables` holds one array per table (cards, reviews, progress, attempts,
///     question_attempts, test_sessions, topic_stats, settings). Rows use
///     Drift's generated row JSON, whose DateTime encoding is Drift's default
///     value serializer (Unix epoch seconds, read back as local time). An
///     `entitlement` row in an older backup is validated on import but never
///     exported: it is the install's Play anchor, not profile data.
///   - `files` records each archived image by basename (`name -> name`; the
///     entry itself is `files/<basename>`). On import, cards are rebound to the
///     restored file under the import directory.
///   - `missingImages` lists the card `imagePath` basenames whose file no
///     longer existed at export time. Those cards are exported without an image
///     entry and their `imagePath` is cleared on import, so a restore can never
///     leave a dangling absolute path. The list is informational: import clears
///     any `imagePath` that has no restored file, including one whose `files`
///     entry is present but whose archive entry is missing.
/// - `files/<basename>`: one entry per existing, non-null card image.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' show Value;

import '../../core/drafts/draft_keys.dart';
import '../../core/fsrs/fsrs.dart';
import '../../core/import/json_depth.dart';
import '../db/app_database.dart';

/// Counts of rows/files restored by [BackupService.importAll].
typedef BackupImportCounts = ({
  int cards,
  int reviews,
  int progress,
  int attempts,
  int questionAttempts,
  int testSessions,
  int topicStats,
  int settings,
  int entitlement,
  int files,
});

/// Exports and imports the whole database as a zip.
/// Parsed and validated archive payload, with the planned restore paths.
class _ArchivePayload {
  const _ArchivePayload({
    required this.version,
    required this.tables,
    required this.files,
    required this.entryByName,
    required this.restoredPaths,
  });

  final int version;
  final Map<String, dynamic> tables;
  final Map<String, String> files;
  final Map<String, ArchiveFile> entryByName;
  final Map<String, String> restoredPaths;
}

class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  /// Backup format version written by [exportAll].
  ///
  /// Version 3 adds the practice history (question attempts, test sessions,
  /// topic mastery) on top of v2's persisted FSRS card columns and
  /// entitlement merge semantics. [importAll] still accepts v2 backups - the
  /// practice tables import as empty, which matches a v2 device - but rejects
  /// v1 rather than half-reading it.
  /// The entitlement row is NOT exported: it is the install's local anchor
  /// and a shareable zip must neither carry nor grant it (import keeps the
  /// local row and never adopts the zip's). Old backups that still contain
  /// it import unchanged.
  /// `missingImages` is additive metadata, not a version bump: readers ignore
  /// unknown fields, and a v2 backup without it still imports.
  static const int schemaVersion = 3;

  /// Versions [importAll] can restore.
  static const Set<int> supportedImportVersions = {2, 3};

  /// Name of the zip written by [exportAll].
  static const String backupFileName = 'study-companion-backup.zip';

  /// Hard cap on the compressed backup archive read into memory (512 MiB).
  ///
  /// A local backup of study cards and images is far smaller; the cap exists
  /// so a hostile or corrupt zip cannot exhaust memory before it is parsed.
  static const int maxBackupBytes = 512 * 1024 * 1024;

  /// Cap for the in-memory save path (the SAF dialog needs the whole zip as
  /// bytes). A photo-heavy vault can reach hundreds of MiB, and allocating
  /// that right after a successful export OOMs a low-end phone, so the save
  /// refuses well below the restore cap instead.
  static const int maxInMemorySaveBytes = 128 * 1024 * 1024;

  /// Hard cap on one decompressed archive entry (128 MiB).
  static const int maxEntryBytes = 128 * 1024 * 1024;

  /// Hard cap on data.json specifically (32 MiB).
  ///
  /// The 128 MiB entry cap exists for image entries; data.json holds only
  /// rows, and a decade of daily study is a few MB. A hostile payload at the
  /// full entry cap multiplies several times over once decoded into Dart
  /// objects, so the rows get their own, much smaller bound.
  static const int maxDataJsonBytes = 32 * 1024 * 1024;

  /// Hard cap on the total string content of the decoded data.json (64 MiB).
  static const int maxDecodedDataBytes = 64 * 1024 * 1024;

  /// Why [json] exceeds [budget] bytes of string content, or null.
  ///
  /// The entry cap bounds the raw bytes; decoding can expand them (each
  /// string becomes an object with overhead), so the decoded payload is
  /// measured before any row is materialized.
  static String? decodedBudgetError(
    Object? json, {
    int budget = maxDecodedDataBytes,
  }) {
    var total = 0;
    void walk(Object? node) {
      if (total > budget) return;
      if (node is String) {
        total += node.length;
      } else if (node is Map) {
        for (final value in node.values) {
          walk(value);
        }
      } else if (node is List) {
        for (final value in node) {
          walk(value);
        }
      }
    }

    walk(json);
    return total > budget
        ? 'backup data.json expands beyond $budget bytes of content'
        : null;
  }

  /// Hard cap on archive entries, so a zip with millions of tiny entries is
  /// rejected instead of decoded.
  static const int maxEntries = 10000;

  /// Hard cap on one table's row count (200000).
  ///
  /// Nothing legitimate comes near it (a decade of daily study is thousands
  /// of rows), and an unbounded array is the memory cost of the whole import.
  static const int maxTableRows = 200000;

  /// Hard cap on the zip central directory itself (16 MiB).
  ///
  /// [maxEntries] entries with maximal names and extras stay well under it,
  /// while a hostile directory cannot force a single huge allocation.
  static const int maxDirectoryBytes = 16 * 1024 * 1024;

  /// Hard cap on the TOTAL declared uncompressed size (sum over entries).
  ///
  /// [ZipDecoder.decodeBytes] materializes every entry in memory, so the
  /// compressed-size cap alone lets a small, highly compressible zip bomb
  /// exhaust a low-end device before any per-entry check runs (round 21
  /// panel). The central directory declares the sizes, so they are summed
  /// BEFORE decoding.
  static const int maxUncompressedBytes = maxBackupBytes;

  /// Sums the central directory's declared uncompressed sizes and throws if
  /// the archive can exceed [maxUncompressedBytes] (or one entry exceeds
  /// [maxEntryBytes]).
  ///
  /// This is a pre-decode guard, not a substitute for the per-entry checks:
  /// a zip that lies in its directory is still bounded by the compressed-size
  /// cap during decode. Zip64 size markers (0xFFFFFFFF) are rejected as
  /// oversized - every real value they could stand for exceeds the caps.
  /// Public so tests can exercise it without building a multi-hundred-MB
  /// archive.
  static int declaredUncompressedBytes(List<int> zipBytes) {
    final bytes = zipBytes is Uint8List
        ? zipBytes
        : Uint8List.fromList(zipBytes);
    final eocd = _endOfCentralDirectory(bytes);
    final data = ByteData.sublistView(bytes);
    return _sumDeclaredSizes(
      bytes,
      entryCount: data.getUint16(eocd + 10, Endian.little),
      firstEntry: data.getUint32(eocd + 16, Endian.little),
      baseOffset: 0,
    );
  }

  /// [declaredUncompressedBytes] for a backup on disk, reading only the
  /// end-of-central-directory record and the central directory.
  ///
  /// The import used to read the whole zip into memory before this guard ran;
  /// with the archive streamed instead (round 27 panel), the declared sizes
  /// are still checked first, but from the directory alone.
  static Future<void> _guardDeclaredSizes(File zipFile) async {
    final length = await zipFile.length();
    final tailLength = length < 22 + 0xFFFF ? length : 22 + 0xFFFF;
    final handle = await zipFile.open();
    try {
      await handle.setPosition(length - tailLength);
      final tail = await handle.read(tailLength);
      final eocd = _endOfCentralDirectory(tail);
      final data = ByteData.sublistView(tail);
      final entryCount = data.getUint16(eocd + 10, Endian.little);
      final directorySize = data.getUint32(eocd + 12, Endian.little);
      final directoryOffset = data.getUint32(eocd + 16, Endian.little);
      if (directoryOffset + directorySize > length) {
        throw const FormatException('backup has a corrupt zip directory');
      }
      if (directorySize > maxDirectoryBytes) {
        // The entry count is 16-bit, but each entry may pad 64 KiB of
        // name/extra/comment: without this the declared directory alone
        // could allocate most of the file cap (round 35 panel).
        throw FormatException(
          'backup zip directory is $directorySize bytes '
          '(limit $maxDirectoryBytes)',
        );
      }
      await handle.setPosition(directoryOffset);
      final directory = await handle.read(directorySize);
      _sumDeclaredSizes(
        directory,
        entryCount: entryCount,
        firstEntry: directoryOffset,
        baseOffset: directoryOffset,
      );
    } finally {
      await handle.close();
    }
  }

  /// Index of the end-of-central-directory record, searching the last 64 KiB
  /// of [bytes] like a zip reader must (the record may carry a comment).
  ///
  /// The signature can also occur inside the archive comment, so - exactly
  /// like the decoder this guard protects (archive's ZipDirectory) - the
  /// candidate whose comment reaches the end of the file is preferred, and
  /// the latest candidate is only a fallback for trailing junk. Taking the
  /// last signature alone let a decoy record in the comment aim the guard at
  /// small declared sizes while the decoder still read the real directory
  /// (round 35 panel).
  static int _endOfCentralDirectory(Uint8List bytes) {
    final min = bytes.length - 22 - 0xFFFF < 0 ? 0 : bytes.length - 22 - 0xFFFF;
    final data = ByteData.sublistView(bytes);
    var fallback = -1;
    for (var i = bytes.length - 22; i >= min; i--) {
      if (bytes[i] == 0x50 &&
          bytes[i + 1] == 0x4B &&
          bytes[i + 2] == 0x05 &&
          bytes[i + 3] == 0x06) {
        if (fallback < 0) fallback = i;
        final commentLength = data.getUint16(i + 20, Endian.little);
        if (i + 22 + commentLength == bytes.length) return i;
      }
    }
    if (fallback >= 0) return fallback;
    throw const FormatException('backup is not a zip archive');
  }

  /// Walks the central directory and sums each entry's declared uncompressed
  /// size, enforcing [maxEntryBytes] and [maxUncompressedBytes].
  ///
  /// [firstEntry] is the directory offset from the EOCD record, absolute in
  /// the archive; [bytes] starts at [baseOffset] in that archive.
  static int _sumDeclaredSizes(
    Uint8List bytes, {
    required int entryCount,
    required int firstEntry,
    required int baseOffset,
  }) {
    final data = ByteData.sublistView(bytes);
    var offset = firstEntry - baseOffset;
    var total = 0;
    for (var entry = 0; entry < entryCount; entry++) {
      if (offset < 0 ||
          offset + 46 > bytes.length ||
          data.getUint32(offset, Endian.little) != 0x02014B50) {
        throw const FormatException('backup has a corrupt zip directory');
      }
      final uncompressed = data.getUint32(offset + 24, Endian.little);
      if (uncompressed > maxEntryBytes) {
        throw FormatException(
          'backup entry expands to $uncompressed bytes '
          '(limit $maxEntryBytes)',
        );
      }
      total += uncompressed;
      if (total > maxUncompressedBytes) {
        throw FormatException(
          'backup expands to more than $maxUncompressedBytes bytes',
        );
      }
      final nameLen = data.getUint16(offset + 28, Endian.little);
      final extraLen = data.getUint16(offset + 30, Endian.little);
      final commentLen = data.getUint16(offset + 32, Endian.little);
      offset += 46 + nameLen + extraLen + commentLen;
    }
    return total;
  }

  /// Card photos that were missing on disk during the LAST [exportAll].
  ///
  /// The zip is still valid (those cards import without an image), but the
  /// UI must say so instead of promising "every photo".
  int lastExportMissingImages = 0;

  /// Writes `<outDir>/study-companion-backup.zip` and returns the file.
  ///
  /// Card image files are copied into the archive only when the path is
  /// non-null and the file exists on disk; the original path is recorded in
  /// the `files` mapping of `data.json` against the archive basename. Paths
  /// whose file is gone are recorded in `missingImages` instead, and import
  /// clears those cards' `imagePath` rather than keeping a dangling path.
  Future<File> exportAll({required Directory outDir}) async {
    // One read transaction for all six tables: a review or edit committed
    // between two selects would otherwise produce a zip with mismatched
    // cards/reviews (e.g. a review row whose card is in the newer snapshot).
    final snapshot = await _db.transaction(() async {
      return (
        cards: await _db.select(_db.cards).get(),
        reviews: await _db.select(_db.reviews).get(),
        progress: await _db.select(_db.progress).get(),
        attempts: await _db.select(_db.attempts).get(),
        questionAttempts: await _db.select(_db.questionAttempts).get(),
        testSessions: await _db.select(_db.testSessions).get(),
        topicStats: await _db.select(_db.topicStats).get(),
        settings: await _db.select(_db.settings).get(),
      );
    });
    final cards = snapshot.cards;
    final reviews = snapshot.reviews;
    final progress = snapshot.progress;
    final attempts = snapshot.attempts;
    final questionAttempts = snapshot.questionAttempts;
    final testSessions = snapshot.testSessions;
    final topicStats = snapshot.topicStats;
    final settings = snapshot.settings;

    final fileMap = <String, String>{};
    final usedNames = <String>{};
    // LinkedHashSet: de-duplicated but still in card order for a stable JSON.
    final missingImages = <String>{};
    for (final card in cards) {
      final imagePath = card.imagePath;
      if (imagePath == null) continue;
      if (fileMap.containsKey(imagePath)) continue;
      final image = File(imagePath);
      if (!await image.exists()) {
        missingImages.add(imagePath);
        continue;
      }
      final base = _basename(imagePath);
      var name = base;
      var suffix = 1;
      // files/<basename> per spec; only disambiguate on a basename clash.
      while (!usedNames.add(name)) {
        name = '${suffix++}_$base';
      }
      fileMap[imagePath] = name;
    }

    // The archive is shareable, so it must not carry this device's absolute
    // paths (round 33 panel). A card's image is referenced by its archive
    // name (the import resolves `files[name]` the same way it always did),
    // the files map is name -> name, and draft settings drop their image
    // handle exactly as the import does - exporting it was pointless leakage.
    final payload = <String, dynamic>{
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': <String, dynamic>{
        'cards': [
          for (final row in cards)
            row.toJson()..['imagePath'] = fileMap[row.imagePath],
        ],
        'reviews': [for (final row in reviews) row.toJson()],
        'progress': [for (final row in progress) row.toJson()],
        'attempts': [for (final row in attempts) row.toJson()],
        'question_attempts': [for (final row in questionAttempts) row.toJson()],
        'test_sessions': [for (final row in testSessions) row.toJson()],
        'topic_stats': [for (final row in topicStats) row.toJson()],
        'settings': [
          for (final row in settings)
            if (!_isDeviceLocalSetting(row.key)) _exportedSetting(row),
        ],
      },
      'files': <String, String>{for (final name in fileMap.values) name: name},
      'missingImages': [for (final path in missingImages) _basename(path)],
    };
    lastExportMissingImages = missingImages.length;

    final jsonBytes = utf8.encode(
      JsonEncoder.withIndent('  ').convert(payload),
    );
    // A backup the app writes must be one it can restore: the importer
    // enforces these caps, so an oversized export has to fail here with a
    // clear message instead of producing an unrestorable zip.
    if (jsonBytes.length > maxDataJsonBytes) {
      throw StateError(
        'The backup data is ${(jsonBytes.length / 1024 / 1024).toStringAsFixed(1)} MB; '
        'the limit is ${maxDataJsonBytes ~/ (1024 * 1024)} MB. '
        'Delete some old attempts or papers and try again.',
      );
    }
    final tables = payload['tables']! as Map<String, dynamic>;
    for (final entry in tables.entries) {
      final rows = entry.value as List<dynamic>;
      if (rows.length > maxTableRows) {
        throw StateError(
          'This profile has ${rows.length} ${entry.key} rows; '
          'a backup holds at most $maxTableRows per table.',
        );
      }
    }
    if (fileMap.length + 2 > maxEntries) {
      throw StateError(
        'This profile has ${fileMap.length} saved images; '
        'a backup holds at most ${maxEntries - 2}.',
      );
    }
    await outDir.create(recursive: true);
    final zipPath = '${outDir.path}${Platform.pathSeparator}$backupFileName';
    // The encoder streams to the file (one image in memory at a time, round
    // 22), but deflating image bytes synchronously froze the UI for seconds
    // to minutes on a low-end phone - the import side was already off the
    // main path, so the write runs on a background isolate too (round 35
    // panel). The database reads stay here: drift is not sendable, and only
    // the finished payload and the image paths cross.
    await _writeZipOffMain(zipPath, jsonBytes, fileMap);
    return File(zipPath);
  }

  /// Reads [entry] fully, refusing more than [cap] bytes.
  ///
  /// The header's declared size is only a claim: a crafted zip can declare a
  /// small entry and decompress to gigabytes, and the archive materialises an
  /// entry in one allocation. The read itself is bounded instead of trusting
  /// `entry.size` (round 34 panel, shard 0).
  static Uint8List _readCapped(ArchiveFile entry, int cap) {
    final stream = entry.getContent();
    if (stream == null) return Uint8List(0);
    final out = BytesBuilder(copy: false);
    while (!stream.isEOS) {
      final chunk = stream.readBytes(64 * 1024).toUint8List();
      if (chunk.isEmpty) break;
      if (out.length + chunk.length > cap) {
        throw FormatException(
          'backup entry ${entry.name} is larger than $cap bytes',
        );
      }
      out.add(chunk);
    }
    return out.takeBytes();
  }

  /// Validates and imports the backup at [zipFile], restoring image payloads
  /// into [filesDir].
  ///
  /// The whole database is replaced atomically: after `schemaVersion`
  /// validation, one transaction clears all six tables and inserts the backup
  /// rows (ids preserved). Card image paths are rewritten to the restored
  /// file under [filesDir] (the exported device's absolute path is never
  /// kept); a path with no restored file is cleared to null. Entitlement
  /// preserves the earlier `firstInstallAt` and the local
  /// `cohortFlag`, and both `premiumEnabled` and `oneTimeUnlockOwned` are
  /// forced false (a local zip must never grant entitlement). Image payloads
  /// are written and flushed into [filesDir] before the transaction starts, so
  /// a failed import leaves the database untouched and never leaves committed
  /// rows pointing at files that were not written.
  Future<BackupImportCounts> importAll({
    required File zipFile,
    required Directory filesDir,
  }) async {
    final zipLength = await zipFile.length();
    if (zipLength > maxBackupBytes) {
      throw FormatException(
        'backup is too large: $zipLength bytes (limit $maxBackupBytes)',
      );
    }
    // Reject a declared oversized expansion from the central directory alone,
    // before any content is materialized.
    await _guardDeclaredSizes(zipFile);
    final input = InputFileStream(zipFile.path);
    try {
      // Entries decompress on demand from the file; the whole archive is
      // never held in memory at once (round 27 panel).
      return await _importArchive(
        archive: ZipDecoder().decodeStream(input),
        filesDir: filesDir,
      );
    } finally {
      await input.close();
    }
  }

  /// Reads and validates the archive's data.json, then plans where each
  /// referenced image will be restored.
  ///
  /// Split out of [_importArchive] (r89 code-structure panel: it was a
  /// ~500-line method mixing parsing, validation, file planning and the
  /// restore transaction). This half touches no database state.
  Future<_ArchivePayload> _readArchivePayload(
    Archive archive,
    Directory filesDir,
  ) async {
    if (archive.length > maxEntries) {
      throw FormatException(
        'backup has too many entries: ${archive.length} '
        '(limit $maxEntries)',
      );
    }
    final dataEntry = archive.find('data.json');
    if (dataEntry == null) {
      throw const FormatException('backup is missing data.json');
    }
    if (dataEntry.size > maxDataJsonBytes) {
      throw FormatException(
        'backup data.json is too large: ${dataEntry.size} bytes '
        '(limit $maxDataJsonBytes)',
      );
    }
    final raw = _readCapped(dataEntry, maxDataJsonBytes);
    if (raw.isEmpty) {
      throw const FormatException('backup data.json is empty');
    }

    // Up to 128 MiB of UTF-8 decode + JSON parse froze the UI; the buffer is
    // moved (not copied) to a background isolate (round 35 panel).
    final transferable = TransferableTypedData.fromList(<TypedData>[raw]);
    final parsed = await _decodeDataJsonOffMain(transferable);
    final decodeError = parsed.error;
    if (decodeError != null) throw FormatException(decodeError);
    final decoded = parsed.json!;
    final budgetError = decodedBudgetError(decoded);
    if (budgetError != null) throw FormatException(budgetError);
    final version = decoded['schemaVersion'];
    if (version is! int || !supportedImportVersions.contains(version)) {
      throw FormatException(
        'unsupported backup schemaVersion: $version '
        '(supported: ${supportedImportVersions.join(', ')})',
      );
    }
    final tables = decoded['tables'];
    if (tables is! Map<String, dynamic>) {
      throw const FormatException('backup data.json is missing "tables"');
    }
    final files = <String, String>{};
    final rawFiles = decoded['files'];
    if (rawFiles is Map) {
      rawFiles.forEach((key, value) {
        if (key is String && value is String) files[key] = value;
      });
    }
    if (files.length > maxEntries) {
      // Every file entry is resolved against the archive; an uncapped map let
      // a hostile data.json force millions of lookups and allocations even
      // though the archive itself was capped (round 37 panel).
      throw FormatException(
        'backup has too many file entries: ${files.length} '
        '(limit $maxEntries)',
      );
    }
    // Index the archive's entries once: the per-file lookup below used to be
    // a linear `archive.find` for every entry.
    final entryByName = <String, ArchiveFile>{
      for (final entry in archive) entry.name: entry,
    };

    final seenFileNames = <String>{};
    for (final name in files.values) {
      if (name.isEmpty ||
          name != _basename(name) ||
          name == '.' ||
          name == '..') {
        throw FormatException('backup file entry has an unsafe name: "$name"');
      }
      if (!seenFileNames.add(name)) {
        throw FormatException(
          'backup maps more than one image to the same file "$name"',
        );
      }
    }

    // Where each referenced archive entry will live after the import. Card
    // rows are rebound to these paths before insertion; the exported
    // device's absolute path must never survive on another device. An
    // existing destination is disambiguated instead of overwritten, so a
    // failed import cannot corrupt the previous images.
    final restoredPaths = <String, String>{};
    final usedDestinations = <String>{};
    for (final name in files.values.toSet()) {
      final entryName = 'files/$name';
      final entry = entryByName[entryName];
      if (entry == null) continue;
      if (entry.size > maxEntryBytes) {
        throw FormatException(
          'backup entry $entryName is too large: ${entry.size} bytes '
          '(limit $maxEntryBytes)',
        );
      }
      final base = _basename(entryName);
      var destination = base;
      var suffix = 1;
      // Folded to lower case: the files are written after the whole plan is
      // made, so the on-disk check cannot see a name planned earlier in this
      // loop, and Windows/macOS treat A.png and a.png as one file - the
      // second write would silently replace the first (round 35 panel).
      while (!usedDestinations.add(destination.toLowerCase()) ||
          await File('${filesDir.path}${Platform.pathSeparator}$destination')
              .exists()) {
        destination = '${suffix++}_$base';
      }
      restoredPaths[entryName] =
          '${filesDir.path}${Platform.pathSeparator}$destination';
    }

    return _ArchivePayload(
      version: version,
      tables: tables,
      files: files,
      entryByName: entryByName,
      restoredPaths: restoredPaths,
    );
  }

  /// Validates and stores an already-opened [archive] into [filesDir].
  Future<BackupImportCounts> _importArchive({
    required Archive archive,
    required Directory filesDir,
  }) async {
    final payload = await _readArchivePayload(archive, filesDir);
    final version = payload.version;
    final tables = payload.tables;
    final files = payload.files;
    final entryByName = payload.entryByName;
    final restoredPaths = payload.restoredPaths;
    // Parse and validate every row before touching the database or writing
    // files, so a malformed backup is rejected without side effects.
    final cardRows = _rows(tables, 'cards');
    final reviewRows = _rows(tables, 'reviews');
    final progressRows = _rows(tables, 'progress');
    final attemptRows = _rows(tables, 'attempts');
    // v3 tables are optional for a v2 backup: their rows import as empty,
    // which is exactly a v2 device's practice history.
    final questionAttemptRows = version >= 3
        ? _rows(tables, 'question_attempts')
        : const <Map<String, dynamic>>[];
    final testSessionRows = version >= 3
        ? _rows(tables, 'test_sessions')
        : const <Map<String, dynamic>>[];
    final topicStatRows = version >= 3
        ? _rows(tables, 'topic_stats')
        : const <Map<String, dynamic>>[];
    final settingRows = _rows(tables, 'settings');
    // Optional: current exports deliberately drop the install anchor, while
    // older backups still carry it (it is validated, never adopted).
    final entitlementRows = tables.containsKey('entitlement')
        ? _rows(tables, 'entitlement')
        : const <Map<String, dynamic>>[];
    if (entitlementRows.length > 1) {
      throw const FormatException(
        'backup tables.entitlement must contain at most one row',
      );
    }
    for (final row in entitlementRows) {
      if (EntitlementRow.fromJson(row).id != 1) {
        throw const FormatException('backup entitlement row must have id 1');
      }
    }
    final attemptIds = <int>{
      for (final row in attemptRows) AttemptRow.fromJson(row).id,
    };
    final cardIds = <int>{};
    for (final row in cardRows) {
      final card = _schedulableCard(
        _withoutDanglingAttempt(CardRow.fromJson(row), attemptIds),
      );
      _validateCard(card, attemptIds);
      cardIds.add(card.id);
    }
    for (final row in reviewRows) {
      final review = ReviewRow.fromJson(row);
      if (!cardIds.contains(review.cardId)) {
        throw FormatException(
          'backup review ${review.id} references missing card '
          '${review.cardId}',
        );
      }
      if (review.rating < 1 || review.rating > 4) {
        throw FormatException(
          'backup review ${review.id} has invalid rating ${review.rating}',
        );
      }
      // Scheduling history is replayed by export/analysis, so impossible
      // values are rejected here instead of surfacing later (round 23 panel).
      if (review.elapsedDays < 0 || review.scheduledDaysBefore < 0) {
        throw FormatException(
          'backup review ${review.id} has negative day counts',
        );
      }
      if (!review.stabilityAfter.isFinite ||
          !review.difficultyAfter.isFinite ||
          review.stabilityAfter < 0 ||
          review.difficultyAfter < 0) {
        throw FormatException(
          'backup review ${review.id} has invalid scheduling values',
        );
      }
    }
    for (final row in progressRows) {
      final progress = ProgressRow.fromJson(row);
      if (progress.stageIndex < 0) {
        throw FormatException(
          'backup progress ${progress.syllabusItemId} has a negative stage',
        );
      }
    }
    for (final row in attemptRows) {
      final attempt = AttemptRow.fromJson(row);
      final rawScore = attempt.rawScore;
      if (attempt.durationMin < 0 ||
          (attempt.windowMin ?? 0) < 0 ||
          attempt.maxScore < 0 ||
          (rawScore != null && !rawScore.isFinite)) {
        throw FormatException(
          'backup attempt ${attempt.id} has invalid numbers',
        );
      }
      for (final json in <String?>[attempt.resultsJson, attempt.summaryJson]) {
        if (json == null) continue;
        try {
          jsonDecode(json);
        } on FormatException {
          throw FormatException(
            'backup attempt ${attempt.id} has unparseable result data',
          );
        }
      }
    }

    for (final row in questionAttemptRows) {
      final attempt = QuestionAttemptRow.fromJson(row);
      if (attempt.timeSpentMs < 0 ||
          attempt.difficulty < 1 ||
          attempt.difficulty > 5 ||
          // R3-18: a crafted backup must not store a score outside 0..1.
          !attempt.score.isFinite ||
          attempt.score < 0 ||
          attempt.score > 1) {
        throw FormatException(
          'backup question attempt ${attempt.id} has invalid numbers',
        );
      }
    }
    for (final row in testSessionRows) {
      final session = TestSessionRow.fromJson(row);
      final raw = session.scoreRaw;
      final max = session.scoreMax;
      if ((raw != null && !raw.isFinite) || (max != null && !max.isFinite)) {
        throw FormatException(
          'backup test session ${session.id} has invalid scores',
        );
      }
    }
    for (final row in topicStatRows) {
      final stat = TopicStatRow.fromJson(row);
      if (!stat.mastery.isFinite ||
          !stat.confidence.isFinite ||
          stat.attemptsCount < 0 ||
          stat.correctCount < 0) {
        throw FormatException('backup topic stat ${stat.topicId} is invalid');
      }
    }

    final hadFilesDir = await filesDir.exists();
    // Snapshot what was on disk before this import: after a successful
    // replace those files are swept if nothing references them (the UI
    // promises the replaced data is not kept). Files written by this import
    // are never candidates - they are referenced by definition.
    final preExistingFiles = hadFilesDir
        ? <String>{
            await for (final entry in filesDir.list())
              if (entry is File) entry.path,
          }
        : <String>{};
    final writtenPaths = <String>[];
    var restoredFiles = 0;
    var restoredBytes = 0;
    try {
      if (restoredPaths.isNotEmpty) {
        await filesDir.create(recursive: true);
      }
      // Write and flush the image payloads first: if this fails, the
      // database was never touched. The transaction below only commits
      // after every referenced file exists.
      for (final entry in restoredPaths.entries) {
        final fileEntry = entryByName[entry.key];
        if (fileEntry == null) continue;
        final bytes = _readCapped(fileEntry, maxEntryBytes);
        restoredBytes += bytes.length;
        if (restoredBytes > maxBackupBytes) {
          throw FormatException(
            'backup images are too large: more than $maxBackupBytes bytes',
          );
        }
        writtenPaths.add(entry.value);
        await File(entry.value).writeAsBytes(bytes, flush: true);
        // readBytes() caches the decompressed entry on the ArchiveFile:
        // drop it so only one image is in memory at a time.
        fileEntry.clear();
        restoredFiles++;
      }

      final counts = await _db.transaction(() async {
        final localEntitlement = await (_db.select(
          _db.entitlement,
        )..where((t) => t.id.equals(1))).getSingleOrNull();

        // Permission memory describes THIS install, not the student's data:
        // the zip may not restore it (see _isDeviceLocalSetting), but the
        // import must not erase it either (round 87).
        final deviceLocalSettings = <SettingRow>[
          for (final row in await _db.select(_db.settings).get())
            if (_isDeviceLocalSetting(row.key)) row,
        ];

        // Children before parents: foreign keys may be enforced.
        await _db.delete(_db.reviews).go();
        await _db.delete(_db.cards).go();
        await _db.delete(_db.progress).go();
        await _db.delete(_db.attempts).go();
        await _db.delete(_db.questionAttempts).go();
        await _db.delete(_db.testSessions).go();
        await _db.delete(_db.topicStats).go();
        await _db.delete(_db.settings).go();
        await _db.delete(_db.entitlement).go();

        final restoredAttemptIds = <int>{
          for (final row in attemptRows) AttemptRow.fromJson(row).id,
        };
        for (final row in cardRows) {
          final card = _schedulableCard(CardRow.fromJson(row));
          final imagePath = card.imagePath;
          var toInsert = _withoutDanglingAttempt(card, restoredAttemptIds);
          if (imagePath != null) {
            // A path is kept only when its payload was actually restored. The
            // exporting device's absolute path (including one listed in
            // missingImages) is never carried over, so no card keeps a dangling
            // image path.
            final name = files[imagePath];
            final entryName = name == null ? null : 'files/$name';
            final restoredPath = entryName == null
                ? null
                : restoredPaths[entryName];
            toInsert = toInsert.copyWith(imagePath: Value(restoredPath));
          }
          await _db.into(_db.cards).insert(toInsert);
        }

        for (final row in reviewRows) {
          await _db.into(_db.reviews).insert(ReviewRow.fromJson(row));
        }

        for (final row in progressRows) {
          await _db.into(_db.progress).insert(ProgressRow.fromJson(row));
        }

        for (final row in attemptRows) {
          await _db.into(_db.attempts).insert(AttemptRow.fromJson(row));
        }

        for (final row in questionAttemptRows) {
          await _db
              .into(_db.questionAttempts)
              .insert(QuestionAttemptRow.fromJson(row));
        }

        for (final row in testSessionRows) {
          await _db.into(_db.testSessions).insert(TestSessionRow.fromJson(row));
        }

        for (final row in topicStatRows) {
          await _db.into(_db.topicStats).insert(TopicStatRow.fromJson(row));
        }

        var restoredSettings = 0;
        for (final row in settingRows) {
          final setting = _sanitizedSetting(row);
          if (setting == null) continue;
          await _db.into(_db.settings).insert(setting);
          restoredSettings++;
        }
        // The replace dropped this device's own permission memory; put it
        // back exactly as it was.
        for (final row in deviceLocalSettings) {
          await _db.into(_db.settings).insertOnConflictUpdate(row);
        }

        final importedEntitlement = entitlementRows.isEmpty
            ? null
            : EntitlementRow.fromJson(entitlementRows.single);

        EntitlementRow? storedEntitlement;
        if (importedEntitlement == null) {
          // No entitlement row in the backup: keep the local grandfather
          // anchor and a purchase this device already owns - neither can come
          // from the zip, so neither is discarded (round 34 panel).
          if (localEntitlement != null) {
            storedEntitlement = EntitlementRow(
              id: 1,
              premiumEnabled: false,
              oneTimeUnlockOwned: localEntitlement.oneTimeUnlockOwned,
              firstInstallAt: localEntitlement.firstInstallAt,
              cohortFlag: localEntitlement.cohortFlag,
              updatedAt: localEntitlement.updatedAt,
            );
          }
        } else {
          // The install anchor and grandfather cohort are LOCAL facts: a
          // shareable backup could otherwise backdate a post-v1 install into
          // the v1 cohort (round 21 panel). Never adopt them from the zip:
          // keep the local row when present, else use what a fresh local
          // install would have (the import runs after app init in practice;
          // v1.0 is the schema default for a new install's cohort).
          final baselineInstall =
              localEntitlement?.firstInstallAt ?? DateTime.now().toUtc();
          final baselineCohort = localEntitlement?.cohortFlag ?? 'v1.0';
          storedEntitlement = EntitlementRow(
            id: 1,
            premiumEnabled: false,
            // The zip's ownership is never adopted, but this device's own
            // purchase is not the zip's to erase.
            oneTimeUnlockOwned: localEntitlement?.oneTimeUnlockOwned ?? false,
            firstInstallAt: baselineInstall,
            cohortFlag: baselineCohort,
            updatedAt: importedEntitlement.updatedAt,
          );
        }
        if (storedEntitlement != null) {
          // premiumEnabled is a legacy column: enablement is build-owned
          // (kPremiumEnabled), so writing false here cannot disable the
          // store surface any more (round 27 panel).
          await _db.into(_db.entitlement).insert(storedEntitlement);
        }

        return (
          cards: cardRows.length,
          reviews: reviewRows.length,
          progress: progressRows.length,
          attempts: attemptRows.length,
          questionAttempts: questionAttemptRows.length,
          testSessions: testSessionRows.length,
          topicStats: topicStatRows.length,
          settings: restoredSettings,
          entitlement: storedEntitlement == null ? 0 : 1,
        );
      });

      // Import-replace is a replace: images that existed before it and are
      // referenced by no card afterwards would otherwise linger forever
      // (round 24 panel). Best effort - a leftover file is not worth failing
      // an otherwise good import, and this runs AFTER the transaction
      // committed: a failure here must never reach the catch below, which
      // deletes the newly written images the committed rows reference
      // (round 31 panel: a sweep error reported failure and left the DB
      // replaced with dangling image paths).
      if (preExistingFiles.isNotEmpty) {
        try {
          final referenced = <String>{
            for (final row in await (_db.select(
              _db.cards,
            )..where((t) => t.imagePath.isNotNull())).get())
              row.imagePath!,
          };
          for (final path in preExistingFiles.difference(referenced)) {
            try {
              await File(path).delete();
            } catch (_) {
              // Best effort.
            }
          }
        } catch (_) {
          // Best effort: the import itself succeeded.
        }
      }

      return (
        cards: counts.cards,
        reviews: counts.reviews,
        progress: counts.progress,
        attempts: counts.attempts,
        questionAttempts: counts.questionAttempts,
        testSessions: counts.testSessions,
        topicStats: counts.topicStats,
        settings: counts.settings,
        entitlement: counts.entitlement,
        files: restoredFiles,
      );
    } catch (_) {
      for (final path in writtenPaths) {
        try {
          await File(path).delete();
        } catch (_) {
          // Best effort: the import failure is the error worth surfacing.
        }
      }
      if (!hadFilesDir && await filesDir.exists()) {
        try {
          final empty = await filesDir.list().isEmpty;
          if (empty) await filesDir.delete();
        } catch (_) {
          // Best effort cleanup; keep the original import error.
        }
      }
      rethrow;
    }
  }

  static List<Map<String, dynamic>> _rows(
    Map<String, dynamic> tables,
    String name,
  ) {
    final value = tables[name];
    if (value == null) {
      // Every table the export writes must be present. An absent key is a
      // truncated/hand-edited backup, not an empty table: treating it as []
      // would let the import transaction delete that table locally.
      throw FormatException('backup data.json is missing "tables.$name"');
    }
    if (value is! List) {
      throw FormatException('backup tables.$name must be a list');
    }
    final rows = <Map<String, dynamic>>[];
    for (final row in value) {
      if (rows.length >= maxTableRows) {
        throw FormatException(
          'backup table $name has more than $maxTableRows rows',
        );
      }
      if (row is! Map<String, dynamic>) {
        throw FormatException('backup tables.$name entries must be objects');
      }
      rows.add(row);
    }
    return rows;
  }

  /// Rejects card rows a scheduler or the UI cannot safely consume.
  ///
  /// The database has no CHECK constraints yet, and backup rows are inserted
  /// verbatim, so this is the boundary that keeps a negative [Cards.step]
  /// (RangeError in the step table), an unknown [Cards.phase] (silent
  /// demotion to a new card while keeping S/D/due) or a non-finite
  /// stability/difficulty out of the store.
  static void _validateCard(CardRow card, Set<int> attemptIds) {
    // 'memory' is the Anki-style deck card: without it here, adding one
    // memory card made the user's own backup unrestorable.
    const validCardTypes = <String>{'mistake', 'formula', 'custom', 'memory'};
    if (!validCardTypes.contains(card.cardType)) {
      throw FormatException(
        'backup card ${card.id} has unknown cardType "${card.cardType}"',
      );
    }
    const validCauses = <String>{'A', 'R', 'W', 'S', 'T'};
    final cause = card.cause;
    if (cause != null && !validCauses.contains(cause)) {
      throw FormatException(
        'backup card ${card.id} has unknown cause "$cause"',
      );
    }
    if (!CardPhase.values.any((phase) => phase.name == card.phase)) {
      throw FormatException(
        'backup card ${card.id} has unknown phase "${card.phase}"',
      );
    }
    if (card.step < 0) {
      throw FormatException('backup card ${card.id} has negative step');
    }
    if (card.scheduledDays < 0 || card.reps < 0 || card.lapses < 0) {
      throw FormatException(
        'backup card ${card.id} has a negative scheduler counter',
      );
    }
    final stability = card.stability;
    if (stability != null &&
        (!stability.isFinite || stability < Fsrs6.stabilityMin)) {
      throw FormatException(
        'backup card ${card.id} has invalid stability $stability',
      );
    }
    final difficulty = card.difficulty;
    if (difficulty != null &&
        (!difficulty.isFinite ||
            difficulty < Fsrs6.minDifficulty ||
            difficulty > Fsrs6.maxDifficulty)) {
      throw FormatException(
        'backup card ${card.id} has invalid difficulty $difficulty',
      );
    }
    if (card.dueAt == null &&
        (card.phase != CardPhase.newCard.name ||
            card.step != 0 ||
            card.stability != null ||
            card.difficulty != null)) {
      // The queue classifies "new" solely by a null due date, so this row
      // would be reviewed as a fresh card and its stored memory state
      // silently discarded (round 31 panel).
      throw FormatException(
        'backup card ${card.id} has no due date but scheduling state '
        '(phase "${card.phase}", step ${card.step})',
      );
    }
    if (card.phase != CardPhase.newCard.name &&
        (card.stability == null || card.difficulty == null)) {
      // A scheduled-phase card without memory state would be graded from a
      // made-up initial state (round 33 panel).
      throw FormatException(
        'backup card ${card.id} is in phase "${card.phase}" without memory '
        'state',
      );
    }
    if (card.phase != CardPhase.newCard.name && card.lastReview == null) {
      // Retrievability is computed from lastReview: a missing one reads as
      // zero and over-inflates the next stability enormously (round 35
      // panel). New cards may carry initial memory state - the repository
      // seeds it - so only a scheduled phase without a review is rejected.
      throw FormatException(
        'backup card ${card.id} is in phase "${card.phase}" without '
        'lastReview',
      );
    }
    final sourceAttemptId = card.sourceAttemptId;
    if (sourceAttemptId != null && !attemptIds.contains(sourceAttemptId)) {
      throw FormatException(
        'backup card ${card.id} references missing attempt $sourceAttemptId',
      );
    }
  }

  /// Editor drafts are ephemeral state: their image handle belongs to the
  /// exporting device, so it is stripped on import.
  ///
  /// Without this, a crafted backup's `draft.*` row points `imagePath` at any
  /// file the app can read - the editor adopts it into a new card, which then
  /// reads it as an image and DELETES it on card delete (round 23 panel).
  /// Unparseable draft JSON becomes `null` (the store's "no draft" value).
  static SettingRow? _sanitizedSetting(Map<String, Object?> row) {
    final setting = SettingRow.fromJson(row);
    // Device-local permission memory is stripped on export and must be
    // refused here too: a crafted backup would otherwise claim this install
    // already asked for the camera or refused reminders, and the OS dialog
    // would never appear (round 35 panel).
    if (_isDeviceLocalSetting(setting.key)) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(setting.valueJson);
    } on FormatException {
      // The column is JSON by contract (every write is jsonEncode), so a
      // value that cannot parse would crash its consumer later. A corrupt
      // draft just means "no draft"; anything else is dropped.
      return setting.key.startsWith(draftSettingPrefix)
          ? setting.copyWith(valueJson: 'null')
          : null;
    }
    if (setting.key.startsWith(draftSettingPrefix) && decoded is Map) {
      final cleaned = Map<String, Object?>.from(decoded)..remove('imagePath');
      return setting.copyWith(valueJson: jsonEncode(cleaned));
    }
    return setting;
  }

  /// Settings that describe THIS device's permission history, not the
  /// student's data.
  ///
  /// `capture.cameraAsked` (CameraPermissionMemory) and
  /// `reminder.deniedBefore` (ReminderSettingsStore) are keyed to the OS
  /// dialogs this install has shown. Restoring them on a new device would
  /// claim the camera or notifications were already refused there - the
  /// first ask becomes a Settings-only dialog (round 35 panel). The keys are
  /// spelled out because the data layer may not import the feature layer.
  /// Settings that describe THIS install, not the student's data: they are
  /// neither exported nor erased by an import.
  static bool _isDeviceLocalSetting(String key) =>
      key == 'capture.cameraAsked' ||
      key == 'reminder.deniedBefore' ||
      // When this device last backed up is a local fact, not profile data.
      key == 'ux.lastBackupAt' ||
      // Pack stamps are a cache of what this install already parsed: the
      // questions table is not backed up, so a restored stamp would make the
      // loader skip a pack whose rows do not exist (practice opens empty).
      key.startsWith('bank.pack.');

  /// A settings row as exported: draft image handles are stripped (they point
  /// at the exporting device and the import discards them anyway).
  static Map<String, Object?> _exportedSetting(SettingRow row) {
    final json = row.toJson();
    if (!row.key.startsWith(draftSettingPrefix)) return json;
    try {
      final decoded = jsonDecode(row.valueJson);
      if (decoded is Map) {
        final cleaned = Map<String, Object?>.from(decoded)..remove('imagePath');
        json['valueJson'] = jsonEncode(cleaned);
      }
    } catch (_) {
      // Keep the row as-is: the import decides what a corrupt draft means.
    }
    return json;
  }

  /// A card whose source attempt is absent keeps its content and loses only
  /// the link - the same policy as a dangling image path, so one deleted
  /// attempt cannot make an archive unrestorable.
  /// A card whose scheduler state this build can actually use.
  ///
  /// A backup from a build running another algorithm (FSRS-7's parameter
  /// reading compat, or a hand-edited zip) carries stability/difficulty and a
  /// phase computed by formulas this build does not have. Scheduling it with
  /// FSRS-6 would silently rewrite months of history from mismatched state,
  /// so the content is kept and the scheduling starts fresh: the card is a
  /// new card again.
  static CardRow _schedulableCard(CardRow card) {
    if (card.algorithmVersion == Fsrs6.algorithmVersion) return card;
    return card.copyWith(
      algorithmVersion: Fsrs6.algorithmVersion,
      phase: CardPhase.newCard.name,
      step: 0,
      scheduledDays: 0,
      reps: 0,
      lapses: 0,
      stability: const Value(null),
      difficulty: const Value(null),
      dueAt: const Value(null),
      lastReview: const Value(null),
    );
  }

  static CardRow _withoutDanglingAttempt(CardRow card, Set<int> attemptIds) {
    final id = card.sourceAttemptId;
    return id != null && !attemptIds.contains(id)
        ? card.copyWith(sourceAttemptId: const Value(null))
        : card;
  }

  static String _basename(String path) {
    final normalized = path.replaceAll('\\', '/');
    final index = normalized.lastIndexOf('/');
    return index < 0 ? normalized : normalized.substring(index + 1);
  }
}

/// Runs [_writeZipArchive] on a background isolate.
///
/// Static on purpose: a closure created inside an instance method shares that
/// method's context, which includes `this` - and with it the drift database,
/// which is not sendable to an isolate (round 35 panel).
Future<void> _writeZipOffMain(
  String zipPath,
  List<int> jsonBytes,
  Map<String, String> fileMap,
) => Isolate.run(() => _writeZipArchive(zipPath, jsonBytes, fileMap));

/// Writes [zipPath] with `data.json` plus one entry per image.
Future<void> _writeZipArchive(
  String zipPath,
  List<int> jsonBytes,
  Map<String, String> fileMap,
) async {
  final encoder = ZipFileEncoder()..create(zipPath);
  try {
    encoder.addArchiveFile(
      ArchiveFile('data.json', jsonBytes.length, jsonBytes),
    );
    for (final MapEntry(key: path, value: name) in fileMap.entries) {
      encoder.addFileSync(File(path), 'files/$name');
    }
  } finally {
    await encoder.close();
  }
}

/// Runs [_decodeDataJson] on a background isolate.
///
/// Top-level so the closure shares no instance context - a closure created in
/// an instance method captures `this` (and the drift database with it), which
/// is not sendable (round 35 panel).
Future<({Map<String, dynamic>? json, String? error})> _decodeDataJsonOffMain(
  TransferableTypedData data,
) => Isolate.run(() => _decodeDataJson(data.materialize().asUint8List()));

/// Decodes `data.json` text: the decoded object, or the rejection message.
({Map<String, dynamic>? json, String? error}) _decodeDataJson(Uint8List raw) {
  final text = utf8.decode(raw);
  if (jsonExceedsDepth(text)) {
    return (
      json: null,
      error: 'backup data.json nests deeper than $maxImportJsonDepth levels',
    );
  }
  try {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      return (json: null, error: 'backup data.json must be a JSON object');
    }
    return (json: decoded, error: null);
  } on FormatException catch (error) {
    return (
      json: null,
      error: 'backup data.json is not valid JSON: ${error.message}',
    );
  }
}
