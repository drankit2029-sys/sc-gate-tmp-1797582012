/// Backup integrity edge cases: corrupt archives, missing/corrupt payloads,
/// duplicate ids and image basename clashes.
///
/// Native-only: uses `NativeDatabase.memory()` and real temp directories, no
/// platform channels.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/backup/backup_service.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/vault/ui/draft_store.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

Future<List<CardRow>> _cards(AppDatabase db) =>
    (db.select(db.cards)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<List<ReviewRow>> _reviews(AppDatabase db) =>
    (db.select(db.reviews)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<List<EntitlementRow>> _entitlement(AppDatabase db) =>
    (db.select(db.entitlement)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<CardRow> _insertCard(
  AppDatabase db, {
  String front = 'front',
  String? cause,
  String? imagePath,
  DateTime? dueAt,
}) async {
  final t = DateTime.utc(2026, 1, 2, 3, 4, 5);
  final id = await db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          front: front,
          back: '$front back',
          cardType: 'mistake',
          cause: Value(cause),
          imagePath: Value(imagePath),
          dueAt: Value(dueAt),
          createdAt: t,
          updatedAt: t,
        ),
      );
  return (db.select(db.cards)..where((t) => t.id.equals(id))).getSingle();
}

/// A data.json payload with every known table present and empty by default.
Map<String, Object?> _payload({
  List<Map<String, dynamic>> cards = const [],
  List<Map<String, dynamic>> reviews = const [],
  Map<String, String> files = const {},
  Map<String, Object?> extraTables = const {},
}) => <String, Object?>{
  'schemaVersion': BackupService.schemaVersion,
  'exportedAt': DateTime.utc(2026, 1, 2).toIso8601String(),
  'tables': <String, Object?>{
    'cards': cards,
    'reviews': reviews,
    'progress': <Object?>[],
    'attempts': <Object?>[],
    'question_attempts': <Object?>[],
    'test_sessions': <Object?>[],
    'topic_stats': <Object?>[],
    'settings': <Object?>[],
    'entitlement': <Object?>[],
    ...extraTables,
  },
  'files': files,
};

Future<File> _writeZip(Directory dir, String name, Archive archive) async {
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(ZipEncoder().encode(archive));
  return file;
}

Future<File> _writePayloadZip(
  Directory dir,
  String name,
  Map<String, Object?> payload,
) {
  final archive = Archive();
  final jsonBytes = utf8.encode(jsonEncode(payload));
  archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));
  return _writeZip(dir, name, archive);
}

Map<String, dynamic> _readDataJson(File zip) {
  final archive = ZipDecoder().decodeBytes(zip.readAsBytesSync());
  final entry = archive.find('data.json');
  expect(entry, isNotNull, reason: 'exported backup must contain data.json');
  return jsonDecode(utf8.decode(entry!.readBytes()!)) as Map<String, dynamic>;
}

String _basename(String path) {
  final normalized = path.replaceAll('\\', '/');
  return normalized.substring(normalized.lastIndexOf('/') + 1);
}

/// Runs [action] and returns whatever it threw, or null when it succeeded.
Future<Object?> _captureError(Future<void> Function() action) async {
  try {
    await action();
    return null;
  } catch (error) {
    return error;
  }
}

void main() {
  test('the decoded content budget is enforced before rows materialize', () {
    final payload = {
      'rows': [for (var i = 0; i < 10; i++) 'x' * 10],
    };
    expect(BackupService.decodedBudgetError(payload, budget: 50), isNotNull);
    expect(BackupService.decodedBudgetError(payload, budget: 1000), isNull);
    // Non-string leaves cost nothing.
    expect(
      BackupService.decodedBudgetError([1, 2, true, null], budget: 0),
      isNull,
    );
  });

  _panelUncompressedGuardTests();
  late Directory tempDir;
  late AppDatabase db;
  late AppDatabase freshDb;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('study_companion_backup_');
    db = AppDatabase(NativeDatabase.memory());
    freshDb = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    await freshDb.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'garbage zip bytes are rejected and leave the database unchanged',
    () async {
      await _insertCard(freshDb, front: 'keep me');
      final before = await _cards(freshDb);

      final corrupt = File('${tempDir.path}/corrupt.zip');
      await corrupt.writeAsBytes(utf8.encode('definitely not a zip archive'));
      final filesDir = Directory('${tempDir.path}/corrupt-files');

      final error = await _captureError(
        () =>
            BackupService(freshDb)
                .importAll(zipFile: corrupt, filesDir: filesDir),
      );

      expect(error, isNotNull, reason: 'garbage bytes must not import');
      expect(await _cards(freshDb), before);
      expect(filesDir.existsSync(), isFalse);
    },
  );

  test('an import keeps this device\'s permission memory', () async {
    for (final key in <String>[
      'capture.cameraAsked',
      'reminder.deniedBefore',
    ]) {
      await freshDb
          .into(freshDb.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: key,
              valueJson: 'true',
              updatedAt: DateTime.utc(2026, 1, 2),
            ),
          );
    }

    final zip = await _writePayloadZip(
      tempDir,
      'settings.zip',
      _payload(
        extraTables: {
          'settings': [
            // A zip may not claim another device's permission history...
            {
              'key': 'capture.cameraAsked',
              'valueJson': 'false',
              'updatedAt': DateTime.utc(2026, 2, 1).toIso8601String(),
            },
            // ...but ordinary settings do come from it.
            {
              'key': 'desiredRetention',
              'valueJson': '0.9',
              'updatedAt': DateTime.utc(2026, 2, 1).toIso8601String(),
            },
          ],
        },
      ),
    );

    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/settings-files'),
    );

    final rows = await freshDb.select(freshDb.settings).get();
    final byKey = {for (final row in rows) row.key: row.valueJson};
    // The replace used to erase the local rows entirely.
    expect(byKey['capture.cameraAsked'], 'true');
    expect(byKey['reminder.deniedBefore'], 'true');
    expect(byKey['desiredRetention'], '0.9');
  });

  test(
    'a zip without data.json is rejected and leaves the database unchanged',
    () async {
      await _insertCard(freshDb, front: 'keep me');
      final before = await _cards(freshDb);

      final archive = Archive()
        ..addFile(ArchiveFile('files/stray.png', 3, <int>[1, 2, 3]));
      final zip = await _writeZip(tempDir, 'no-data.zip', archive);
      final filesDir = Directory('${tempDir.path}/no-data-files');

      await expectLater(
        BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('missing data.json'),
          ),
        ),
      );

      expect(await _cards(freshDb), before);
      expect(filesDir.existsSync(), isFalse);
    },
  );

  test('unknown table keys in data.json are ignored', () async {
    final row = await _insertCard(db, front: 'known card', cause: 'A');
    final zip = await _writePayloadZip(
      tempDir,
      'unknown-tables.zip',
      _payload(
        cards: <Map<String, dynamic>>[row.toJson()],
        extraTables: <String, Object?>{
          'mystery': <Object?>[
            <String, Object?>{'id': 99, 'front': 'ignored'},
          ],
          'notAList': 'ignored too',
        },
      ),
    );

    final counts = await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/unknown-files'),
    );

    expect(counts.cards, 1);
    expect(counts.reviews, 0);
    expect(counts.entitlement, 0);
    final restored = await _cards(freshDb);
    expect(restored, hasLength(1));
    expect(restored.single.front, 'known card');
    expect(restored.single.cause, 'A');
  });

  test(
    'duplicate card ids fail atomically and roll back the whole import',
    () async {
      await _insertCard(freshDb, front: 'sentinel');
      final before = await _cards(freshDb);

      final base = (await _insertCard(db, front: 'dupe')).toJson();
      final zip = await _writePayloadZip(
        tempDir,
        'duplicate-ids.zip',
        _payload(
          cards: <Map<String, dynamic>>[
            <String, dynamic>{...base, 'id': 42, 'front': 'first'},
            <String, dynamic>{...base, 'id': 42, 'front': 'second'},
          ],
        ),
      );
      final filesDir = Directory('${tempDir.path}/duplicate-files');

      final error = await _captureError(
        () =>
            BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir),
      );

      expect(error, isNotNull, reason: 'a duplicate primary key must abort');
      expect(await _cards(freshDb), before);
      expect((await _cards(freshDb)).single.front, 'sentinel');
      expect(filesDir.existsSync(), isFalse);
    },
  );

  test('two cards sharing an image basename restore distinct files', () async {
    final dirA = Directory('${tempDir.path}/a')..createSync();
    final dirB = Directory('${tempDir.path}/b')..createSync();
    final imageA = File('${dirA.path}/clash.png')
      ..writeAsBytesSync(<int>[1, 2, 3]);
    final imageB = File('${dirB.path}/clash.png')
      ..writeAsBytesSync(<int>[4, 5, 6, 7]);
    final bytesA = await imageA.readAsBytes();
    final bytesB = await imageB.readAsBytes();
    await _insertCard(db, front: 'A', imagePath: imageA.path);
    await _insertCard(db, front: 'B', imagePath: imageB.path);

    final outDir = Directory('${tempDir.path}/out');
    final zip = await BackupService(db).exportAll(outDir: outDir);
    final files = (_readDataJson(zip)['files'] as Map).cast<String, String>();
    expect(files, hasLength(2));
    expect(files.values.toSet(), hasLength(2));

    // Remove the originals so a surviving absolute path cannot pass.
    await imageA.delete();
    await imageB.delete();

    final filesDir = Directory('${tempDir.path}/clash-files');
    final counts = await BackupService(freshDb)
        .importAll(zipFile: zip, filesDir: filesDir);

    expect(counts.cards, 2);
    expect(counts.files, 2);
    final restored = await _cards(freshDb);
    expect(restored, hasLength(2));
    final paths = restored.map((card) => card.imagePath!).toList();
    expect(paths.toSet(), hasLength(2), reason: 'paths must not collide');
    expect(paths, isNot(contains(imageA.path)));
    expect(paths, isNot(contains(imageB.path)));

    expect(paths.map(_basename).toSet(), <String>{'clash.png', '1_clash.png'});
    // Each card is rebound to the file it was exported with, whichever
    // archive name the clash disambiguation gave it.
    final restoredA = restored.singleWhere((card) => card.front == 'A');
    final restoredB = restored.singleWhere((card) => card.front == 'B');
    expect(await File(restoredA.imagePath!).readAsBytes(), bytesA);
    expect(await File(restoredB.imagePath!).readAsBytes(), bytesB);
  });

  test('image names differing only in case restore distinct files', () async {
    final dir = Directory('${tempDir.path}/case')..createSync();
    final upper = File('${dir.path}/Photo.png')..writeAsBytesSync(<int>[1, 2]);
    final lower = File('${dir.path}/photo.png')..writeAsBytesSync(<int>[3, 4]);
    final bytesUpper = await upper.readAsBytes();
    final bytesLower = await lower.readAsBytes();
    await _insertCard(db, front: 'upper', imagePath: upper.path);
    await _insertCard(db, front: 'lower', imagePath: lower.path);

    final outDir = Directory('${tempDir.path}/case-out');
    final zip = await BackupService(db).exportAll(outDir: outDir);
    await upper.delete();
    await lower.delete();

    final filesDir = Directory('${tempDir.path}/case-files');
    await BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir);

    final restored = await _cards(freshDb);
    final paths = restored.map((card) => card.imagePath!).toList();
    // One file on Windows/macOS: two plans that differ only in case would
    // overwrite each other (round 35 panel).
    expect(
      paths.map((path) => _basename(path).toLowerCase()).toSet(),
      hasLength(2),
    );
    final upperCard = restored.singleWhere((card) => card.front == 'upper');
    final lowerCard = restored.singleWhere((card) => card.front == 'lower');
    expect(await File(upperCard.imagePath!).readAsBytes(), bytesUpper);
    expect(await File(lowerCard.imagePath!).readAsBytes(), bytesLower);
  });

  test('a card whose image file is gone exports as missingImages and imports '
      'with a cleared imagePath', () async {
    final existing = File('${tempDir.path}/present.png')
      ..writeAsBytesSync(<int>[1, 2, 3]);
    final missingPath = '${tempDir.path}/gone.png';
    expect(File(missingPath).existsSync(), isFalse);
    await _insertCard(db, front: 'has image', imagePath: existing.path);
    await _insertCard(db, front: 'lost image', imagePath: missingPath);

    final zip = await BackupService(db)
        .exportAll(outDir: Directory('${tempDir.path}/missing-out'));
    final data = _readDataJson(zip);
    final files = (data['files'] as Map).cast<String, String>();
    // The archive is shareable: no absolute device path appears anywhere.
    expect(files.keys.toList(), <String>['present.png']);
    expect(files['present.png'], 'present.png');
    expect(data['missingImages'], <String>['gone.png']);

    final exportedCards = ((data['tables'] as Map)['cards'] as List)
        .cast<Map<String, dynamic>>();
    expect(
      exportedCards.singleWhere(
        (row) => row['front'] == 'has image',
      )['imagePath'],
      'present.png',
    );
    expect(
      exportedCards.singleWhere(
        (row) => row['front'] == 'lost image',
      )['imagePath'],
      isNull,
    );
    expect(zip.readAsBytesSync().toString(), isNot(contains(tempDir.path)));

    final filesDir = Directory('${tempDir.path}/missing-files');
    final counts = await BackupService(freshDb)
        .importAll(zipFile: zip, filesDir: filesDir);
    expect(counts.cards, 2);
    expect(counts.files, 1);

    final restored = await _cards(freshDb);
    final restoredExisting = restored.singleWhere(
      (card) => card.front == 'has image',
    );
    final restoredLost = restored.singleWhere(
      (card) => card.front == 'lost image',
    );
    expect(restoredLost.imagePath, isNull);
    expect(restoredExisting.imagePath, isNotNull);
    expect(restoredExisting.imagePath, isNot(existing.path));
    expect(await File(restoredExisting.imagePath!).readAsBytes(), <int>[
      1,
      2,
      3,
    ]);
  });

  test('an empty database round-trips to an empty database', () async {
    final zip = await BackupService(db).exportAll(outDir: tempDir);
    final filesDir = Directory('${tempDir.path}/empty-files');

    final counts = await BackupService(freshDb)
        .importAll(zipFile: zip, filesDir: filesDir);

    expect(counts.cards, 0);
    expect(counts.reviews, 0);
    expect(counts.progress, 0);
    expect(counts.attempts, 0);
    expect(counts.settings, 0);
    expect(counts.entitlement, 0);
    expect(counts.files, 0);
    expect(await _cards(freshDb), isEmpty);
    expect(await _reviews(freshDb), isEmpty);
    expect(await _entitlement(freshDb), isEmpty);
  });

  test('a memory-deck card round-trips (it used to break restore)', () async {
    // The importer writes cardType 'memory'; the import whitelist did not
    // know it, so the user's own backup was rejected after adding a deck card.
    final t = DateTime.utc(2026, 3, 1);
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'Memory card',
            back: 'Answer',
            cardType: 'memory',
            createdAt: t,
            updatedAt: t,
          ),
        );

    final zip = await BackupService(db).exportAll(outDir: tempDir);
    final counts = await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/memory-files'),
    );

    expect(counts.cards, 1);
    final restored = await _cards(freshDb);
    expect(restored.single.cardType, 'memory');
    expect(restored.single.front, 'Memory card');
  });

  test('a 50-card database round-trips with every row intact', () async {
    final t = DateTime.utc(2026, 2, 1);
    for (var i = 0; i < 50; i++) {
      await _insertCard(
        db,
        front: 'card $i',
        cause: i.isEven ? 'A' : 'R',
        dueAt: i % 3 == 0 ? t.add(Duration(days: i)) : null,
      );
    }
    final source = await _cards(db);
    expect(source, hasLength(50));

    final zip = await BackupService(db).exportAll(outDir: tempDir);
    final counts = await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/fifty-files'),
    );

    expect(counts.cards, 50);
    expect(await _cards(freshDb), source);
  });

  test(
    'a missing table key is rejected instead of wiping that table',
    () async {
      await _insertCard(freshDb, front: 'keep me');
      final before = await _cards(freshDb);

      final payload = _payload();
      (payload['tables']! as Map<String, Object?>).remove('settings');
      final zip = await _writePayloadZip(tempDir, 'missing-table.zip', payload);
      final filesDir = Directory('${tempDir.path}/missing-table-files');

      final error = await _captureError(
        () =>
            BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir),
      );

      expect(
        error,
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('tables.settings'),
        ),
      );
      expect(await _cards(freshDb), before);
      expect(filesDir.existsSync(), isFalse);
    },
  );

  test('an unsafe archive file name is rejected', () async {
    await _insertCard(freshDb, front: 'keep me', imagePath: '/some/img.png');
    final before = await _cards(freshDb);

    final zip = await _writePayloadZip(
      tempDir,
      'unsafe-name.zip',
      _payload(files: <String, String>{'/some/img.png': '../escape.png'}),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/unsafe-files'),
      ),
    );

    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains('unsafe name'),
      ),
    );
    expect(await _cards(freshDb), before);
  });

  test('a card with a negative step is rejected before it reaches '
      'the scheduler', () async {
    await _insertCard(freshDb, front: 'keep me');
    final before = await _cards(freshDb);

    final bad = <String, dynamic>{
      ...(await _insertCard(db, front: 'bad step')).toJson(),
      'step': -1,
      'phase': 'learning',
    };
    final zip = await _writePayloadZip(
      tempDir,
      'negative-step.zip',
      _payload(cards: <Map<String, dynamic>>[bad]),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/negative-step-files'),
      ),
    );

    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains('negative step'),
      ),
    );
    expect(await _cards(freshDb), before);
  });

  test('a scheduled-phase card without memory state is rejected', () async {
    final bad = <String, dynamic>{
      ...(await _insertCard(db, front: 'no memory state')).toJson(),
      'phase': 'review',
      'dueAt': DateTime(2026, 2, 1).millisecondsSinceEpoch,
    };
    final zip = await _writePayloadZip(
      tempDir,
      'no-memory.zip',
      _payload(cards: <Map<String, dynamic>>[bad]),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/no-memory-files'),
      ),
    );

    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains('without memory state'),
      ),
    );
  });

  test('a scheduled-phase card without lastReview is rejected', () async {
    final bad = <String, dynamic>{
      ...(await _insertCard(db, front: 'no last review')).toJson(),
      'phase': 'review',
      'dueAt': DateTime(2026, 2, 1).millisecondsSinceEpoch,
      'stability': 3.0,
      'difficulty': 5.0,
    };
    final zip = await _writePayloadZip(
      tempDir,
      'no-last-review.zip',
      _payload(cards: <Map<String, dynamic>>[bad]),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/no-last-review-files'),
      ),
    );

    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains('without lastReview'),
      ),
    );
  });

  test('a scheduled-phase card without a due date is rejected', () async {
    final bad = <String, dynamic>{
      ...(await _insertCard(db, front: 'no due')).toJson(),
      'phase': 'review',
      'dueAt': null,
    };
    final zip = await _writePayloadZip(
      tempDir,
      'no-due.zip',
      _payload(cards: <Map<String, dynamic>>[bad]),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/no-due-files'),
      ),
    );

    expect(
      error,
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains('no due date'),
      ),
    );
  });

  test(
    'an unknown card phase is rejected instead of silently demoted',
    () async {
      final bad = <String, dynamic>{
        ...(await _insertCard(db, front: 'bad phase')).toJson(),
        'phase': 'not-a-phase',
      };
      final zip = await _writePayloadZip(
        tempDir,
        'unknown-phase.zip',
        _payload(cards: <Map<String, dynamic>>[bad]),
      );

      final error = await _captureError(
        () => BackupService(freshDb).importAll(
          zipFile: zip,
          filesDir: Directory('${tempDir.path}/unknown-phase-files'),
        ),
      );

      expect(
        error,
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('unknown phase'),
        ),
      );
    },
  );

  test('an image write failure leaves the database untouched', () async {
    await _insertCard(freshDb, front: 'keep me');
    final before = await _cards(freshDb);

    final image = File('${tempDir.path}/payload.png')
      ..writeAsBytesSync(<int>[1, 2, 3]);
    final card = (await _insertCard(
      db,
      front: 'with image',
      imagePath: image.path,
    )).toJson();
    final jsonBytes = utf8.encode(
      jsonEncode(
        _payload(
          cards: <Map<String, dynamic>>[card],
          files: <String, String>{image.path: 'payload.png'},
        ),
      ),
    );
    final archive = Archive()
      ..addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes))
      ..addFile(ArchiveFile('files/payload.png', 3, <int>[1, 2, 3]));
    final zip = await _writeZip(tempDir, 'image-write.zip', archive);

    // A regular file where the directory should be makes the image write
    // fail after the payload is read but before the transaction starts.
    final blockedPath = '${tempDir.path}/blocked-files';
    await File(blockedPath).writeAsString('not a directory');

    final error = await _captureError(
      () =>
          BackupService(freshDb)
              .importAll(zipFile: zip, filesDir: Directory(blockedPath)),
    );

    expect(error, isNotNull);
    expect(await _cards(freshDb), before);
  });

  test(
    'a transaction failure removes the already written image files',
    () async {
      final image = File('${tempDir.path}/staged.png')
        ..writeAsBytesSync(<int>[1, 2, 3]);
      final base = (await _insertCard(
        db,
        front: 'dupe',
        imagePath: image.path,
      )).toJson();
      final jsonBytes = utf8.encode(
        jsonEncode(
          _payload(
            cards: <Map<String, dynamic>>[
              <String, dynamic>{...base, 'id': 42},
              <String, dynamic>{...base, 'id': 42},
            ],
            files: <String, String>{image.path: 'staged.png'},
          ),
        ),
      );
      final archive = Archive()
        ..addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes))
        ..addFile(ArchiveFile('files/staged.png', 3, <int>[1, 2, 3]));
      final zip = await _writeZip(tempDir, 'staged-failure.zip', archive);
      final filesDir = Directory('${tempDir.path}/staged-files');

      final error = await _captureError(
        () =>
            BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir),
      );

      expect(error, isNotNull);
      expect(
        filesDir.existsSync(),
        isFalse,
        reason: 'a rolled-back import must not leave its staged images behind',
      );
    },
  );
}

/// A minimal zip-shaped buffer with a valid central directory: [entries]
/// records, each declaring [uncompressedSize].
Uint8List _directoryOnlyZip({required int uncompressedSize, int entries = 1}) {
  const name = 'a.txt';
  final centralSize = (46 + name.length) * entries;
  final bytes = Uint8List(centralSize + 22);
  final data = ByteData.sublistView(bytes);
  for (var entry = 0; entry < entries; entry++) {
    final offset = (46 + name.length) * entry;
    data.setUint32(offset, 0x02014B50, Endian.little);
    data.setUint32(offset + 24, uncompressedSize, Endian.little);
    data.setUint16(offset + 28, name.length, Endian.little);
    bytes.setAll(offset + 46, name.codeUnits);
  }
  final eocd = centralSize;
  bytes[eocd] = 0x50;
  bytes[eocd + 1] = 0x4B;
  bytes[eocd + 2] = 0x05;
  bytes[eocd + 3] = 0x06;
  data.setUint16(eocd + 10, entries, Endian.little);
  data.setUint32(eocd + 12, centralSize, Endian.little);
  data.setUint32(eocd + 16, 0, Endian.little);
  return bytes;
}

void _panelUncompressedGuardTests() {
  test('a directory declaring an oversized expansion is rejected', () {
    // 600 MiB declared: over the 512 MiB total cap.
    expect(
      () => BackupService.declaredUncompressedBytes(
        _directoryOnlyZip(uncompressedSize: 600 * 1024 * 1024),
      ),
      throwsFormatException,
    );
    // One entry over the per-entry cap is rejected even if the total fits.
    expect(
      () => BackupService.declaredUncompressedBytes(
        _directoryOnlyZip(uncompressedSize: 200 * 1024 * 1024),
      ),
      throwsFormatException,
    );
    // Small declarations are summed and pass.
    expect(
      BackupService.declaredUncompressedBytes(
        _directoryOnlyZip(uncompressedSize: 1024, entries: 3),
      ),
      3 * 1024,
    );
    // A truncated/corrupt directory is a format error, not a crash.
    expect(
      () => BackupService.declaredUncompressedBytes(<int>[1, 2, 3]),
      throwsFormatException,
    );
  });

  test('a decoy end-of-directory in the comment does not aim the guard', () {
    final real = _directoryOnlyZip(uncompressedSize: 600 * 1024 * 1024);
    final realEocd = real.length - 22;
    final data = ByteData.sublistView(real);
    // The real record's comment holds a second EOCD-shaped record whose own
    // comment length does not reach EOF. The decoder prefers the record that
    // reaches EOF exactly, so the guard must not take the decoy's small
    // declared sizes (round 35 panel).
    final decoy = Uint8List(22);
    final decoyData = ByteData.sublistView(decoy);
    decoyData.setUint32(0, 0x06054B50, Endian.little);
    decoyData.setUint16(20, 100, Endian.little);
    data.setUint16(realEocd + 20, decoy.length, Endian.little);
    final bytes = Uint8List.fromList(<int>[...real, ...decoy]);

    expect(
      () => BackupService.declaredUncompressedBytes(bytes),
      throwsFormatException,
    );
  });

  test('the on-disk import guard rejects an oversized declaration before '
      'decoding', () async {
    // The same directory-only zip, but handed to importAll: the guard must
    // reject it from the directory alone, before any content is decoded.
    final tempDir = await Directory.systemTemp.createTemp('bomb_import_');
    addTearDown(() => tempDir.delete(recursive: true));
    final zipFile = File('${tempDir.path}/bomb.zip');
    // 5 x 120 MiB: each entry is under the per-entry cap, the total is not.
    await zipFile.writeAsBytes(
      _directoryOnlyZip(uncompressedSize: 120 * 1024 * 1024, entries: 5),
    );
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final filesDir = Directory('${tempDir.path}/files');

    await expectLater(
      () =>
          BackupService(freshDb)
              .importAll(zipFile: zipFile, filesDir: filesDir),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('expands to more than'),
        ),
      ),
    );
    expect(
      filesDir.existsSync(),
      isFalse,
      reason: 'nothing may be written when the guard rejects the archive',
    );
  });

  test('an imported draft cannot smuggle an image path', () async {
    // Self-contained: this lives in the guard-test helper, outside main's
    // shared fixtures.
    final tempDir = await Directory.systemTemp.createTemp('draft_import_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final t = DateTime.utc(2026, 1, 2);
    final zip = await _writePayloadZip(
      tempDir,
      'draft-path.zip',
      _payload(
        extraTables: {
          'settings': [
            {
              'key': 'draft.new',
              'valueJson': jsonEncode({
                'front': 'x',
                'imagePath': '/etc/passwd',
              }),
              'updatedAt': t.toIso8601String(),
            },
          ],
        },
      ),
    );
    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/restored-draft'),
    );

    final draft = await DraftStore(SettingsRepository(freshDb)).load(null);
    // The draft survives, the foreign path does not: it would otherwise be
    // read as an image and deleted with the card (round 23 panel).
    expect(draft, isNotNull);
    expect(draft!.front, 'x');
    expect(draft.imagePath, isNull);
  });

  test('a non-JSON setting value is dropped, not imported', () async {
    final tempDir = await Directory.systemTemp.createTemp('bad_setting_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final zip = await _writePayloadZip(
      tempDir,
      'bad-setting.zip',
      _payload(
        extraTables: {
          'settings': [
            {
              'key': 'ux.someFlag',
              'valueJson': 'not json',
              'updatedAt': DateTime.utc(2026, 1, 2).toIso8601String(),
            },
          ],
        },
      ),
    );
    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/restored-setting'),
    );

    expect(await freshDb.select(freshDb.settings).get(), isEmpty);
  });

  test('device-local permission memory in a backup is not imported', () async {
    final tempDir = await Directory.systemTemp.createTemp('device_local_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final t = DateTime.utc(2026, 1, 2).toIso8601String();
    final zip = await _writePayloadZip(
      tempDir,
      'device-local.zip',
      _payload(
        extraTables: {
          'settings': [
            {'key': 'capture.cameraAsked', 'valueJson': 'true', 'updatedAt': t},
            {
              'key': 'reminder.deniedBefore',
              'valueJson': 'true',
              'updatedAt': t,
            },
            {'key': 'reminder.enabled', 'valueJson': 'true', 'updatedAt': t},
            {
              'key': 'ux.lastBackupAt',
              'valueJson': '"2025-01-01"',
              'updatedAt': t,
            },
            // A pack stamp is a cache of what the exporting install parsed;
            // the questions table is not in the zip, so importing it would
            // make the loader skip packs whose rows do not exist.
            {
              'key': 'bank.pack.assets/question_bank/authored_v1.json',
              'valueJson': '"1:2"',
              'updatedAt': t,
            },
          ],
        },
      ),
    );
    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/restored-device-local'),
    );

    final keys = (await freshDb.select(freshDb.settings).get())
        .map((row) => row.key)
        .toSet();
    // A crafted zip must not claim this install already asked for the
    // camera or refused reminders; ordinary preferences still travel.
    expect(keys, isNot(contains('capture.cameraAsked')));
    expect(keys, isNot(contains('reminder.deniedBefore')));
    // Another device's backup time is not when this device backed up.
    expect(keys, isNot(contains('ux.lastBackupAt')));
    // Nor is another install's pack stamp this install's cache.
    expect(
      keys,
      isNot(contains('bank.pack.assets/question_bank/authored_v1.json')),
    );
    expect(keys, contains('reminder.enabled'));
  });

  test('a card scheduled by another algorithm imports as a new card', () async {
    final tempDir = await Directory.systemTemp.createTemp('foreign_algo_');
    addTearDown(() => tempDir.delete(recursive: true));
    final source = AppDatabase(NativeDatabase.memory());
    addTearDown(source.close);
    final t = DateTime.utc(2026, 1, 2);
    final id = await source
        .into(source.cards)
        .insert(
          CardsCompanion.insert(
            front: 'from another algorithm',
            back: 'back',
            cardType: 'mistake',
            phase: const Value('review'),
            stability: const Value(30),
            difficulty: const Value(5),
            dueAt: Value(t.add(const Duration(days: 3))),
            algorithmVersion: const Value('FSRS-7'),
            createdAt: t,
            updatedAt: t,
          ),
        );
    final row = await (source.select(
      source.cards,
    )..where((card) => card.id.equals(id))).getSingle();
    final zip = await _writePayloadZip(
      tempDir,
      'foreign-algorithm.zip',
      _payload(cards: [row.toJson()]),
    );

    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/foreign-files'),
    );

    // The content survives; the foreign scheduling state does not (its
    // formulas are not this build's, so it would be silently rewritten).
    final restored = await freshDb.select(freshDb.cards).getSingle();
    expect(restored.front, 'from another algorithm');
    expect(restored.algorithmVersion, 'FSRS-6');
    expect(restored.phase, 'newCard');
    expect(restored.stability, isNull);
    expect(restored.difficulty, isNull);
    expect(restored.dueAt, isNull);
  });

  test('an attempt with unparseable results is rejected', () async {
    final tempDir = await Directory.systemTemp.createTemp('bad_attempt_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final keeper = await _insertCard(freshDb, front: 'keep me');
    final t = DateTime.utc(2026, 1, 2);
    final zip = await _writePayloadZip(
      tempDir,
      'bad-attempt.zip',
      _payload(
        extraTables: {
          'attempts': [
            {
              'id': 1,
              'examConfig': 'jee-main',
              'sourceLabel': 'Imported paper',
              'sittingLabel': 'S1',
              'kind': 'in-app',
              'durationMin': 10,
              'windowMin': null,
              'startedAt': t.toIso8601String(),
              'finishedAt': null,
              'rawScore': null,
              'maxScore': 100,
              'resultsJson': 'not json',
              'summaryJson': null,
              'createdAt': t.toIso8601String(),
            },
          ],
        },
      ),
    );
    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/restored'),
      ),
    );
    // Rejected before any write: a history row with unparseable payloads
    // would only crash later, when that attempt is opened (round 23 panel).
    expect(error, isA<FormatException>());
    expect(await _cards(freshDb), [keeper]);
  });

  test('progress with a negative stage is rejected', () async {
    final tempDir = await Directory.systemTemp.createTemp('bad_progress_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final zip = await _writePayloadZip(
      tempDir,
      'bad-progress.zip',
      _payload(
        extraTables: {
          'progress': [
            {
              'syllabusItemId': 'phys.kinematics',
              'stageIndex': -1,
              'updatedAt': DateTime.utc(2026, 1, 2).toIso8601String(),
            },
          ],
        },
      ),
    );
    final error = await _captureError(
      () => BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/restored'),
      ),
    );
    expect(error, isA<FormatException>());
    expect(await freshDb.select(freshDb.progress).get(), isEmpty);
  });

  test('a successful import sweeps replaced images on disk', () async {
    final tempDir = await Directory.systemTemp.createTemp('sweep_ok_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final filesDir = Directory('${tempDir.path}/captures');
    await filesDir.create(recursive: true);
    final stale = File('${filesDir.path}/old-photo.jpg')
      ..writeAsBytesSync(const [1, 2, 3]);
    final zip = await _writePayloadZip(tempDir, 'replace.zip', _payload());

    await BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir);

    // Import-replace promises the old data is not kept: nothing references
    // this file after the replace, so it is swept (round 24 panel).
    expect(stale.existsSync(), isFalse);
  });

  test('a failed import leaves the previous images alone', () async {
    final tempDir = await Directory.systemTemp.createTemp('sweep_fail_');
    addTearDown(() => tempDir.delete(recursive: true));
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final filesDir = Directory('${tempDir.path}/captures');
    await filesDir.create(recursive: true);
    final previous = File('${filesDir.path}/previous.jpg')
      ..writeAsBytesSync(const [4, 5, 6]);
    final t = DateTime.utc(2026, 1, 2);
    final zip = await _writePayloadZip(
      tempDir,
      'bad.zip',
      _payload(
        extraTables: {
          'attempts': [
            {
              'id': 1,
              'examConfig': 'jee-main',
              'sourceLabel': 'Imported paper',
              'sittingLabel': 'S1',
              'kind': 'in-app',
              'durationMin': 10,
              'windowMin': null,
              'startedAt': t.toIso8601String(),
              'finishedAt': null,
              'rawScore': null,
              'maxScore': 100,
              'resultsJson': 'not json',
              'summaryJson': null,
              'createdAt': t.toIso8601String(),
            },
          ],
        },
      ),
    );

    final error = await _captureError(
      () => BackupService(freshDb).importAll(zipFile: zip, filesDir: filesDir),
    );

    // A rejected backup must not destroy what is already on the device.
    expect(error, isA<FormatException>());
    expect(previous.existsSync(), isTrue);
  });
}
