/// End-to-end study loop over the real data layer: a mistake card enters the
/// queue, is graded through learning and review into relearning, then the whole
/// database is backed up and restored into a fresh one.
///
/// Native-only: uses `NativeDatabase.memory()` and a real temp directory, no
/// platform channels.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/fsrs/fsrs.dart';
import 'package:study_companion/data/backup/backup_service.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

Future<CardRow> _card(AppDatabase db, int id) =>
    (db.select(db.cards)..where((t) => t.id.equals(id))).getSingle();

Future<List<ReviewRow>> _reviews(AppDatabase db) =>
    (db.select(db.reviews)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

void main() {
  late Directory tempDir;
  late AppDatabase db;
  late AppDatabase freshDb;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('study_loop_');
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
    'mistake -> review -> relearn -> backup -> import resumes identically',
    () async {
      final t0 = DateTime.utc(2026, 5, 1, 9);
      // A fixed clock keeps every queue read anchored to the `now` passed in.
      DateTime clock() => t0;
      final cards = CardRepository(
        db,
        queueRefreshInterval: const Duration(hours: 1),
        clock: clock,
      );
      final reviews = ReviewRepository(db, SettingsRepository(db));
      // No retention setting is stored, so the repository uses its default.
      final scheduler = Scheduler(
        desiredRetention: SettingsRepository.defaultDesiredRetention,
      );

      final cardId = await cards.insertCard(
        front: 'Newton third law',
        back: 'Equal and opposite',
        cause: 'A',
      );

      // A new mistake card is a "new" item in the mixed queue, not a due one.
      final newQueue = await cards.watchReviewQueue(t0).first;
      final newCard = newQueue.singleWhere((card) => card.id == cardId);
      expect(newCard.dueAt, isNull);
      expect(newCard.cause, 'A');
      expect(newCard.phase, 'newCard');
      expect((await cards.watchDueCards(t0).first).map((c) => c.id), isEmpty);

      // First Good on a new card: learning step 1, due in the 10 minute step.
      final first = await reviews.recordReview(cardId, Rating.good, t0);
      expect(first.phase, CardPhase.learning);
      expect(first.step, 1);
      expect(first.due, t0.add(const Duration(minutes: 10)));
      expect(first.scheduledDays, 0);
      expect(first.stability, scheduler.initialStabilityFor(Rating.good));
      expect(first.difficulty, scheduler.initialDifficultyFor(Rating.good));

      final t1 = t0.add(const Duration(minutes: 10));
      // The due queue follows the scheduled date exactly.
      expect((await cards.watchDueCards(t0).first).map((c) => c.id), isEmpty);
      expect((await cards.watchDueCards(t1).first).map((c) => c.id), <int>[
        cardId,
      ]);

      // Second Good at the learning due time graduates the card to review with
      // a real FSRS interval (fuzzed deterministically by card id and reps).
      final second = await reviews.recordReview(cardId, Rating.good, t1);
      expect(second.phase, CardPhase.review);
      expect(second.step, isNull);
      expect(second.reps, 2);
      expect(second.scheduledDays, greaterThan(0));
      final expectedInterval = scheduler.fuzzedIntervalDays(
        scheduler.intervalForStability(second.stability!),
        cardId: cardId,
        reps: 1,
      );
      expect(second.scheduledDays, expectedInterval);
      expect(second.due, t1.add(Duration(days: expectedInterval)));

      final t2 = second.due;
      expect(
        (await cards
                .watchDueCards(t2.subtract(const Duration(seconds: 1)))
                .first)
            .map((c) => c.id),
        isEmpty,
      );
      expect((await cards.watchDueCards(t2).first).map((c) => c.id), <int>[
        cardId,
      ]);

      // Again on a review card: back to relearning step 0 (10 minutes) + lapse.
      final again = await reviews.recordReview(cardId, Rating.again, t2);
      expect(again.phase, CardPhase.relearning);
      expect(again.step, 0);
      expect(again.due, t2.add(const Duration(minutes: 10)));
      expect(again.lapses, 1);
      expect((await cards.watchDueCards(t2).first).map((c) => c.id), isEmpty);

      final sourceCard = await _card(db, cardId);
      final sourceReviews = await _reviews(db);
      expect(sourceReviews.map((review) => review.rating), <int>[3, 3, 1]);
      // The log records the interval the card had before each grade.
      expect(sourceReviews[0].scheduledDaysBefore, 0);
      expect(sourceReviews[1].scheduledDaysBefore, 0);
      expect(sourceReviews[2].scheduledDaysBefore, second.scheduledDays);

      // Backup the whole database and restore it into a fresh one.
      final zip = await BackupService(db).exportAll(outDir: tempDir);
      final counts = await BackupService(
        freshDb,
      ).importAll(zipFile: zip, filesDir: Directory('${tempDir.path}/files'));
      expect(counts.cards, 1);
      expect(counts.reviews, 3);

      expect(await _card(freshDb, cardId), sourceCard);
      expect(await _reviews(freshDb), sourceReviews);

      // The restored queues must behave identically at every point of the
      // chain: new, learning, review due, and relearning.
      final restoredCards = CardRepository(
        freshDb,
        queueRefreshInterval: const Duration(hours: 1),
        clock: clock,
      );
      for (final at in <DateTime>[t0, t1, t2, again.due]) {
        expect(
          (await restoredCards.watchReviewQueue(at).first)
              .map((c) => c.id)
              .toList(),
          (await cards.watchReviewQueue(at).first).map((c) => c.id).toList(),
          reason: 'review queue differs at $at',
        );
        expect(
          (await restoredCards.watchDueCards(at).first)
              .map((c) => c.id)
              .toList(),
          (await cards.watchDueCards(at).first).map((c) => c.id).toList(),
          reason: 'due queue differs at $at',
        );
      }

      // Grading the restored card resumes the same FSRS chain as the source.
      final resumeAt = again.due;
      final fromSource = await ReviewRepository(
        db,
        SettingsRepository(db),
      ).recordReview(cardId, Rating.good, resumeAt);
      final fromRestored = await ReviewRepository(
        freshDb,
        SettingsRepository(freshDb),
      ).recordReview(cardId, Rating.good, resumeAt);
      expect(fromRestored.phase, fromSource.phase);
      expect(fromRestored.step, fromSource.step);
      expect(fromRestored.stability, fromSource.stability);
      expect(fromRestored.difficulty, fromSource.difficulty);
      expect(fromRestored.due, fromSource.due);
      expect(fromRestored.scheduledDays, fromSource.scheduledDays);
      expect(await _card(freshDb, cardId), await _card(db, cardId));
    },
  );

  test(
    'attempt -> history -> wrong answer to Vault -> Review shows it',
    () async {
      final t0 = DateTime.utc(2026, 6, 1, 9);
      final attempts = AttemptRepository(db);
      const question = QuestionResult(
        index: 4,
        correct: false,
        given: 2,
        expected: 1,
        dropped: false,
        marks: -1,
        syllabusItemId: 'phy-units',
      );
      final result = OmrResult(
        rawScore: -1,
        maxScore: 720,
        correct: 0,
        wrong: 1,
        unattempted: 0,
        droppedAwarded: 0,
        perQuestion: const <QuestionResult>[question],
        chapterBreakdown: const <String, ChapterBreakdown>{},
      );

      // A finished attempt is saved with its per-question JSON.
      final attemptId = await attempts.insertAttempt(
        examConfig: 'neet-2025/26',
        sourceLabel: 'NEET 2026 practice',
        sittingLabel: 'Sitting 1',
        kind: 'in-app',
        durationMin: 180,
        startedAt: t0,
        maxScore: 720,
        createdAt: t0,
        finishedAt: t0.add(const Duration(minutes: 170)),
        rawScore: -1.0,
        resultsJson: jsonEncode(result.toJson()),
      );

      // The history surface reads it back, newest first, and can rebuild the
      // result (including the wrong question and its syllabus link).
      final history = await attempts.watchAttempts().first;
      expect(history.map((row) => row.id), contains(attemptId));
      final saved = OmrResult.fromJson(
        (jsonDecode(history.single.resultsJson!) as Map)
            .cast<String, Object?>(),
      );
      final wrong = saved.perQuestion.singleWhere((q) => q.correct == false);
      expect(wrong.index, 4);
      expect(wrong.syllabusItemId, 'phy-units');

      // Wrong answer -> Vault card carrying the attempt and syllabus link.
      final cardId = await CardRepository(db).insertCard(
        front: 'OMR Q5: answered 3, key 2',
        back: '',
        cause: 'S',
        syllabusItemId: wrong.syllabusItemId,
        sourceAttemptId: attemptId,
      );
      final card = await _card(db, cardId);
      expect(card.sourceAttemptId, attemptId);
      expect(card.syllabusItemId, 'phy-units');

      // The new mistake is in the Review queue.
      final queue = await CardRepository(db).watchReviewQueue(t0).first;
      expect(queue.map((c) => c.id), contains(cardId));
    },
  );
}
