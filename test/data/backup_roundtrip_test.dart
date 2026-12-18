/// M2 backup round-trip and data-layer contract tests.
///
/// Native-only: uses `NativeDatabase.memory()` and real temp directories, no
/// platform channels.
library;

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/backup/backup_service.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

Future<List<CardRow>> _cards(AppDatabase db) =>
    (db.select(db.cards)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<List<ReviewRow>> _reviews(AppDatabase db) =>
    (db.select(db.reviews)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<List<ProgressRow>> _progress(AppDatabase db) => (db.select(
  db.progress,
)..orderBy([(t) => OrderingTerm.asc(t.syllabusItemId)])).get();

Future<List<AttemptRow>> _attempts(AppDatabase db) =>
    (db.select(db.attempts)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<List<SettingRow>> _settings(AppDatabase db) =>
    (db.select(db.settings)..orderBy([(t) => OrderingTerm.asc(t.key)])).get();

Future<List<EntitlementRow>> _entitlement(AppDatabase db) =>
    (db.select(db.entitlement)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

void main() {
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

  test('export -> import preserves all tables, image file, settings and '
      'entitlement', () async {
    final t = DateTime.utc(2026, 1, 2, 3, 4, 5);
    final image = File('${tempDir.path}/mistake-image.png');
    await image.writeAsBytes(<int>[9, 8, 7, 6]);

    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'FSRS front',
            back: 'FSRS back',
            cardType: 'formula',
            stability: const Value(3.5),
            difficulty: const Value(4.25),
            dueAt: Value(t.subtract(const Duration(days: 1))),
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'Mistake front',
            back: 'Mistake back',
            cardType: 'mistake',
            syllabusItemId: const Value('neet-phy-1'),
            cause: const Value('A'),
            imagePath: Value(image.path),
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: 1,
            reviewedAt: t,
            rating: 3,
            elapsedDays: 2,
            scheduledDaysBefore: 4,
            stabilityAfter: 3.5,
            difficultyAfter: 4.25,
            stateAfter: 'review',
          ),
        );
    await db
        .into(db.progress)
        .insert(
          ProgressCompanion.insert(
            syllabusItemId: 'neet-phy-1',
            stageIndex: const Value(2),
            updatedAt: t,
          ),
        );
    await db
        .into(db.attempts)
        .insert(
          AttemptsCompanion.insert(
            examConfig: 'neet-2025/26',
            sourceLabel: 'Coaching mock 5',
            sittingLabel: 'Sitting A',
            kind: 'quick-log',
            durationMin: 60,
            startedAt: t,
            maxScore: 720,
            summaryJson: Value(
              jsonEncode(<Map<String, Object>>[
                <String, Object>{'question': 1, 'correct': 3, 'wrong': 1},
              ]),
            ),
            createdAt: t,
          ),
        );
    await db
        .into(db.questionAttempts)
        .insert(
          QuestionAttemptsCompanion.insert(
            questionId: 'q-bank-1',
            subject: 'PHYSICS',
            chapterId: 'P-11-02',
            type: 'MCQ_SINGLE',
            difficulty: 3,
            correct: true,
            timeSpentMs: const Value(42000),
            createdAt: t,
          ),
        );
    await db
        .into(db.testSessions)
        .insert(
          TestSessionsCompanion.insert(
            id: 'session-1',
            mode: 'quick_test',
            exam: 'MIXED',
            state: const Value('submitted'),
            scoreRaw: const Value(8),
            scoreMax: const Value(12),
            createdAt: t,
          ),
        );
    await db
        .into(db.topicStats)
        .insert(
          TopicStatsCompanion.insert(
            topicId: 'kinematics',
            mastery: const Value(0.6),
            attemptsCount: const Value(3),
            updatedAt: t,
          ),
        );
    await SettingsRepository(db).setDesiredRetention(0.88);
    await EntitlementRepository(db).ensureSingleton(DateTime.utc(2025, 12, 1));

    final zip = await BackupService(db).exportAll(outDir: tempDir);
    expect(zip.existsSync(), isTrue);
    expect(zip.path, endsWith(BackupService.backupFileName));

    final sourceCards = await _cards(db);
    final originalImagePath = image.path;
    final imageBytes = await image.readAsBytes();
    // Delete the original: an import that keeps the exporting device's
    // absolute path can no longer pass by pointing at the still-present file.
    await image.delete();

    final restoredDir = Directory('${tempDir.path}/restored');
    // Production always has its local anchor before an import can run (it is
    // written at startup); the import must keep it, never adopt the zip's.
    final importStartedAt = DateTime.now().toUtc();
    await EntitlementRepository(freshDb).ensureSingleton(importStartedAt);
    final counts = await BackupService(freshDb)
        .importAll(zipFile: zip, filesDir: restoredDir);

    expect(counts.cards, 2);
    expect(counts.reviews, 1);
    expect(counts.progress, 1);
    expect(counts.attempts, 1);
    expect(counts.settings, 1);
    // The zip carries no anchor, but the local row is kept (never the zip's).
    expect(counts.entitlement, 1);
    expect(counts.files, 1);
    // v3 practice history round-trips too (a wiped or mixed history would
    // silently reset the coach's evidence).
    expect(counts.questionAttempts, 1);
    expect(counts.testSessions, 1);
    expect(counts.topicStats, 1);

    final restoredImage = File('${restoredDir.path}/mistake-image.png');
    final restoredCards = await _cards(freshDb);
    expect(restoredCards.length, sourceCards.length);
    for (var i = 0; i < sourceCards.length; i++) {
      final source = sourceCards[i];
      expect(
        restoredCards[i],
        source.imagePath == null
            ? source
            : source.copyWith(imagePath: Value(restoredImage.path)),
      );
    }
    expect(
      restoredCards.where((card) => card.imagePath == originalImagePath),
      isEmpty,
    );

    expect(await _reviews(freshDb), await _reviews(db));
    expect(await _progress(freshDb), await _progress(db));
    expect(await _attempts(freshDb), await _attempts(db));
    expect(await _settings(freshDb), await _settings(db));
    expect(
      await freshDb.select(freshDb.questionAttempts).get(),
      await db.select(db.questionAttempts).get(),
    );
    expect(
      (await freshDb.select(freshDb.testSessions).get()).single.id,
      'session-1',
    );
    expect(
      (await freshDb.select(freshDb.topicStats).get()).single.topicId,
      'kinematics',
    );

    final entitlement = (await _entitlement(freshDb)).single;
    expect(entitlement.premiumEnabled, isFalse);
    expect(entitlement.oneTimeUnlockOwned, isFalse);
    // The install anchor is a local fact: a shareable zip must never be able
    // to backdate a fresh install into the v1 cohort (round 21 panel), so
    // the restored anchor is this install's, not the exporter's 2025 date.
    // Drift stores DateTime as whole unix seconds, so compare floored to the
    // second - the truncation is not a backdate.
    final importStartedAtSecond = DateTime.fromMillisecondsSinceEpoch(
      (importStartedAt.millisecondsSinceEpoch ~/ 1000) * 1000,
      isUtc: true,
    );
    expect(
      entitlement.firstInstallAt.toUtc().isBefore(importStartedAtSecond),
      isFalse,
      reason: 'the install anchor is local, never adopted from the zip',
    );

    expect(restoredImage.existsSync(), isTrue);
    expect(await restoredImage.readAsBytes(), imageBytes);

    expect(await SettingsRepository(freshDb).getDesiredRetention(), 0.88);
  });

  test(
    'import without an entitlement row keeps the local grandfather anchor',
    () async {
      final localInstall = DateTime.utc(2025, 6, 1);
      await EntitlementRepository(freshDb).ensureSingleton(localInstall);

      final t = DateTime.utc(2026, 1, 2);
      await db
          .into(db.cards)
          .insert(
            CardsCompanion.insert(
              front: 'f',
              back: 'b',
              cardType: 'custom',
              createdAt: t,
              updatedAt: t,
            ),
          );
      final zip = await BackupService(db).exportAll(outDir: tempDir);
      final counts = await BackupService(freshDb).importAll(
        zipFile: zip,
        filesDir: Directory('${tempDir.path}/restored-no-entitlement'),
      );

      // The local anchor row is kept (and rewritten), never the zip's.
      expect(counts.entitlement, 1);
      final row = (await _entitlement(freshDb)).single;
      expect(row.firstInstallAt.toUtc(), localInstall);
      expect(row.cohortFlag, 'v1.0');
      expect(row.premiumEnabled, isFalse);
      expect(row.oneTimeUnlockOwned, isFalse);
    },
  );

  test('import prefers the local install anchor and never adopts the zip entitlement', () async {
    final localInstall = DateTime.utc(2025, 1, 1);
    await EntitlementRepository(freshDb).ensureSingleton(localInstall);
    await (freshDb.update(
      freshDb.entitlement,
    )..where((t) => t.id.equals(1))).write(
      const EntitlementCompanion(
        cohortFlag: Value('local-cohort'),
        // A purchase this device legitimately owns.
        oneTimeUnlockOwned: Value(true),
      ),
    );

    final zip = await BackupService(db).exportAll(outDir: tempDir);
    // The export never carries the install anchor, so inject a forged row
    // into the archive to keep proving the import can never adopt one.
    final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
    final payload = jsonDecode(
      utf8.decode(archive.findFile('data.json')!.content as List<int>),
    ) as Map<String, dynamic>;
    (payload['tables'] as Map<String, dynamic>)['entitlement'] = [
      EntitlementRow(
        id: 1,
        premiumEnabled: true,
        oneTimeUnlockOwned: true,
        firstInstallAt: DateTime.utc(2026, 1, 1),
        cohortFlag: 'imported-cohort',
        updatedAt: DateTime.utc(2026, 1, 2),
      ).toJson(),
    ];
    final json = utf8.encode(jsonEncode(payload));
    final forged = Archive();
    for (final entry in archive.files) {
      forged.addFile(
        entry.name == 'data.json'
            ? ArchiveFile('data.json', json.length, json)
            : ArchiveFile(entry.name, entry.size, entry.content),
      );
    }
    final forgedZip = File('${tempDir.path}/forged-entitlement.zip');
    await forgedZip.writeAsBytes(ZipEncoder().encode(forged));
    final counts = await BackupService(freshDb).importAll(
      zipFile: forgedZip,
      filesDir: Directory('${tempDir.path}/restored-entitlement'),
    );

    expect(counts.entitlement, 1);
    final row = (await _entitlement(freshDb)).single;
    expect(row.firstInstallAt.toUtc(), localInstall);
    expect(row.cohortFlag, 'local-cohort');
    expect(row.premiumEnabled, isFalse);
    // Never adopted from the zip, but the local purchase survives.
    expect(row.oneTimeUnlockOwned, isTrue);
  });

  test(
    'a v2 backup still imports, replacing v3 history with nothing',
    () async {
      final t = DateTime.utc(2026, 1, 2);
      // Local v3 history that a v2 restore must not keep (import replaces).
      await freshDb
          .into(freshDb.questionAttempts)
          .insert(
            QuestionAttemptsCompanion.insert(
              questionId: 'old',
              subject: 'PHYSICS',
              chapterId: 'P-11-02',
              type: 'MCQ_SINGLE',
              difficulty: 2,
              correct: false,
              createdAt: t,
            ),
          );

      final payload = <String, Object?>{
        'schemaVersion': 2,
        'exportedAt': t.toIso8601String(),
        'tables': <String, Object?>{
          'cards': <Object?>[],
          'reviews': <Object?>[],
          'progress': <Object?>[],
          'attempts': <Object?>[],
          'settings': <Object?>[],
        },
        'files': <String, String>{},
      };
      final jsonBytes = utf8.encode(jsonEncode(payload));
      final archive = Archive()
        ..addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));
      final v2Zip = File('${tempDir.path}/v2-backup.zip');
      await v2Zip.writeAsBytes(ZipEncoder().encode(archive));

      final counts = await BackupService(freshDb).importAll(
        zipFile: v2Zip,
        filesDir: Directory('${tempDir.path}/v2-files'),
      );

      expect(counts.questionAttempts, 0);
      expect(counts.testSessions, 0);
      expect(counts.topicStats, 0);
      expect(await freshDb.select(freshDb.questionAttempts).get(), isEmpty);
    },
  );

  test('device-local permission memory is not backed up', () async {
    final t = DateTime.utc(2026, 1, 2);
    for (final key in <String>[
      'capture.cameraAsked',
      'reminder.deniedBefore',
      'reminder.enabled',
    ]) {
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(key: key, valueJson: 'true', updatedAt: t),
          );
    }

    final zip = await BackupService(db).exportAll(outDir: tempDir);
    final freshDb = AppDatabase(NativeDatabase.memory());
    addTearDown(freshDb.close);
    await BackupService(freshDb).importAll(
      zipFile: zip,
      filesDir: Directory('${tempDir.path}/restored-device-local'),
    );

    final keys = (await freshDb.select(freshDb.settings).get())
        .map((row) => row.key)
        .toSet();
    // The permission ask-history is this device's, so a restore on another
    // device must not inherit it; ordinary preferences still travel.
    expect(keys, isNot(contains('capture.cameraAsked')));
    expect(keys, isNot(contains('reminder.deniedBefore')));
    expect(keys, contains('reminder.enabled'));
  });

  test('watchDueCards excludes future and null due dates', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'past',
            back: 'b',
            cardType: 'custom',
            dueAt: Value(now.subtract(const Duration(hours: 1))),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'future',
            back: 'b',
            cardType: 'custom',
            dueAt: Value(now.add(const Duration(days: 1))),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'new',
            back: 'b',
            cardType: 'custom',
            createdAt: now,
            updatedAt: now,
          ),
        );

    final due = await CardRepository(db).watchDueCards(now).first;
    expect(due.map((card) => card.front), <String>['past']);
  });

  test('setPremiumEnabled(true) throws in v1.0', () async {
    final repo = EntitlementRepository(db);
    await repo.ensureSingleton(DateTime.utc(2026));

    await expectLater(repo.setPremiumEnabled(true), throwsStateError);

    final row = (await _entitlement(db)).single;
    expect(row.premiumEnabled, isFalse);
  });

  test('desired retention is clamped to [0.85, 0.95]', () async {
    final repo = SettingsRepository(db);
    expect(await repo.setDesiredRetention(0.5), 0.85);
    expect(await repo.getDesiredRetention(), 0.85);
    expect(await repo.setDesiredRetention(0.99), 0.95);
    expect(await repo.getDesiredRetention(), 0.95);
  });

  test(
    'import rejects schemaVersion 99 and leaves the database unchanged',
    () async {
      final t = DateTime.utc(2026, 1, 1);
      await freshDb
          .into(freshDb.cards)
          .insert(
            CardsCompanion.insert(
              front: 'keep me',
              back: 'b',
              cardType: 'custom',
              createdAt: t,
              updatedAt: t,
            ),
          );
      final before = await _cards(freshDb);

      final json = utf8.encode(
        jsonEncode(<String, Object>{
          'schemaVersion': 99,
          'exportedAt': t.toIso8601String(),
          'tables': <String, Object>{
            'cards': <Object>[],
            'reviews': <Object>[],
            'progress': <Object>[],
            'attempts': <Object>[],
            'settings': <Object>[],
            'entitlement': <Object>[],
          },
        }),
      );
      final archive = Archive()
        ..addFile(ArchiveFile('data.json', json.length, json));
      final badZip = File('${tempDir.path}/bad-version.zip');
      await badZip.writeAsBytes(ZipEncoder().encode(archive));

      final filesDir = Directory('${tempDir.path}/bad-files');
      await expectLater(
        BackupService(freshDb).importAll(zipFile: badZip, filesDir: filesDir),
        throwsFormatException,
      );

      expect(await _cards(freshDb), before);
      expect(filesDir.existsSync(), isFalse);
    },
  );
}
