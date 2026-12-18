/// Erase-all wipes content but keeps the install's grandfather anchor.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/db/erase_all.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

void main() {
  test('a busy checkpoint is reported, a clean one is not', () {
    // The pragma returns busy=1 instead of throwing when an open reader
    // keeps the WAL; the wipe must not then claim to be complete.
    expect(walCheckpointWarning(1), contains('write-ahead log'));
    expect(walCheckpointWarning(0), isNull);
    expect(walCheckpointWarning(null), isNull);
  });

  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('erase clears practice history but keeps the seeded bank', () async {
    final now = DateTime.utc(2026, 1, 2);
    await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            id: 'q1',
            exam: 'JEE_MAIN',
            subject: 'PHYSICS',
            chapterId: 'P-11-02',
            type: 'MCQ_SINGLE',
            difficulty: 2,
            stemJson: '{"text":"stem"}',
            answerJson: '{"correct":"A"}',
            createdAt: now,
          ),
        );
    await db
        .into(db.questionAttempts)
        .insert(
          QuestionAttemptsCompanion.insert(
            questionId: 'q1',
            subject: 'PHYSICS',
            chapterId: 'P-11-02',
            type: 'MCQ_SINGLE',
            difficulty: 2,
            correct: true,
            createdAt: now,
          ),
        );
    await db
        .into(db.testSessions)
        .insert(
          TestSessionsCompanion.insert(
            id: 's1',
            mode: 'quick_test',
            exam: 'MIXED',
            createdAt: now,
          ),
        );
    await db
        .into(db.topicStats)
        .insert(
          TopicStatsCompanion.insert(topicId: 'kinematics', updatedAt: now),
        );

    expect(await eraseAllUserData(db, clearFiles: () async {}), isNull);

    expect(await db.select(db.questionAttempts).get(), isEmpty);
    expect(await db.select(db.testSessions).get(), isEmpty);
    expect(await db.select(db.topicStats).get(), isEmpty);
    // The bank is content, not user data.
    expect(await db.select(db.questions).get(), hasLength(1));
  });

  test('erase also clears quarantined database copies', () async {
    var cleared = 0;
    await eraseAllUserData(
      db,
      clearFiles: () async {},
      clearQuarantine: () async => cleared++,
    );

    expect(cleared, 1);
  });

  test(
    'eraseAllUserData wipes content and captures but keeps the anchor',
    () async {
      await EntitlementRepository(db)
          .ensureSingleton(DateTime.utc(2025, 12, 1));
      final now = DateTime.utc(2026, 1, 2);
      await db
          .into(db.cards)
          .insert(
            CardsCompanion.insert(
              front: 'f',
              back: 'b',
              cardType: 'mistake',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'draft.1',
              valueJson: '{}',
              updatedAt: now,
            ),
          );
      final cardId = await db
          .into(db.cards)
          .insert(
            CardsCompanion.insert(
              front: 'f2',
              back: 'b2',
              cardType: 'mistake',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.reviews)
          .insert(
            ReviewsCompanion.insert(
              cardId: cardId,
              reviewedAt: now,
              rating: 3,
              elapsedDays: 1,
              scheduledDaysBefore: 1,
              stabilityAfter: 2,
              difficultyAfter: 5,
              stateAfter: 'review',
            ),
          );
      await db
          .into(db.progress)
          .insert(
            ProgressCompanion.insert(
              syllabusItemId: 'phy-04-laws-of-motion',
              updatedAt: now,
            ),
          );
      await db
          .into(db.attempts)
          .insert(
            AttemptsCompanion.insert(
              examConfig: 'neet-2025/26',
              sourceLabel: 'paper',
              sittingLabel: 'S1',
              kind: 'in-app',
              durationMin: 10,
              startedAt: now,
              maxScore: 8,
              createdAt: now,
            ),
          );
      var filesCleared = 0;

      await eraseAllUserData(db, clearFiles: () async => filesCleared++);

      expect(await db.select(db.cards).get(), isEmpty);
      expect(await db.select(db.reviews).get(), isEmpty);
      expect(await db.select(db.progress).get(), isEmpty);
      expect(await db.select(db.attempts).get(), isEmpty);
      expect(await db.select(db.settings).get(), isEmpty);
      expect(filesCleared, 1);
      // The install anchor is not user content: it survives so a v1 student
      // does not lose the cohort by erasing their data.
      final anchor = await db.select(db.entitlement).getSingle();
      expect(anchor.firstInstallAt.toUtc(), DateTime.utc(2025, 12, 1));
      expect(anchor.cohortFlag, 'v1.0');
    },
  );

  test(
    'erase leaves no readable copy of deleted content in the file',
    () async {
      // Free pages keep deleted rows until they are zeroed and compacted: scan
      // the real file for a distinctive string after erase.
      const secret = 'SECRET-CARD-CONTENT-9Q';
      final dir = await Directory.systemTemp.createTemp('erase-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/erase.sqlite');
      final fileDb = AppDatabase(NativeDatabase(file));
      final now = DateTime.utc(2026, 1, 2);
      await fileDb
          .into(fileDb.cards)
          .insert(
            CardsCompanion.insert(
              front: secret,
              back: 'b',
              cardType: 'mistake',
              createdAt: now,
              updatedAt: now,
            ),
          );

      await eraseAllUserData(fileDb, clearFiles: () async {});
      await fileDb.close();

      final bytes = await file.readAsBytes();
      expect(
        String.fromCharCodes(bytes).contains(secret),
        isFalse,
        reason: 'the deleted card text must not survive in the file',
      );
    },
  );
}
