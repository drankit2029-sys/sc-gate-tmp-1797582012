/// M2 repository contracts: cascade delete, the review queue and FSRS state
/// persistence. Native-only (`NativeDatabase.memory()`), no platform channels.
library;

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/fsrs/fsrs.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/card_state_mapper.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

Future<CardRow?> _card(AppDatabase db, int id) =>
    (db.select(db.cards)..where((t) => t.id.equals(id))).getSingleOrNull();

Future<int> _cardCount(AppDatabase db) async =>
    (await db.select(db.cards).get()).length;

Future<int> _reviewCount(AppDatabase db) async =>
    (await db.select(db.reviews).get()).length;

Future<int> _insertCard(
  AppDatabase db, {
  required String front,
  required DateTime createdAt,
  DateTime? dueAt,
}) {
  // Raw on purpose: these tests seed scheduling fields the domain-shaped
  // repository API does not expose.
  return db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          front: front,
          back: 'back',
          cardType: 'custom',
          dueAt: Value(dueAt),
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
      );
}

Future<void> _waitFor(
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException('condition was not met within $timeout');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  _attemptHistoryTests();
  _attemptDeleteTests();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('a shared image path counts as referenced by its other card', () async {
    final cards = CardRepository(db);
    final first = await cards.insertCard(
      front: 'first',
      back: 'back',
      imagePath: '/tmp/shared.png',
    );
    await cards.insertCard(
      front: 'second',
      back: 'back',
      imagePath: '/tmp/shared.png',
    );

    expect(await cards.isImageReferenced('/tmp/shared.png'), isTrue);
    // Deleting the first card must not orphan the shared file.
    expect(
      await cards.isImageReferenced('/tmp/shared.png', exceptCardId: first),
      isTrue,
    );
    await cards.deleteCard(first);
    expect(await cards.isImageReferenced('/tmp/shared.png'), isTrue);
    expect(await cards.isImageReferenced('/tmp/other.png'), isFalse);
  });

  test('deleting a reviewed card cascades its reviews', () async {
    final t = DateTime.utc(2026, 1, 2);
    final cardId = await _insertCard(db, front: 'reviewed', createdAt: t);
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: cardId,
            reviewedAt: t,
            rating: 3,
            elapsedDays: 0,
            scheduledDaysBefore: 0,
            stabilityAfter: 1.5,
            difficultyAfter: 5,
            stateAfter: 'review',
          ),
        );
    expect(await _reviewCount(db), 1);

    final cards = CardRepository(db);
    expect(await cards.deleteCard(cardId), 1);

    expect(await _cardCount(db), 0);
    expect(await _reviewCount(db), 0);
  });

  test(
    'restoreCard reinserts the review history under the new card id',
    () async {
      final cards = CardRepository(db);
      final t = DateTime.utc(2026, 1, 2);
      final cardId = await _insertCard(db, front: 'undo me', createdAt: t);
      await db
          .into(db.reviews)
          .insert(
            ReviewsCompanion.insert(
              cardId: cardId,
              reviewedAt: t,
              rating: 3,
              elapsedDays: 0,
              scheduledDaysBefore: 0,
              stabilityAfter: 1.5,
              difficultyAfter: 5,
              stateAfter: 'review',
            ),
          );
      final snapshot = await cards.reviewsForCard(cardId);
      expect(snapshot, hasLength(1));

      expect(await cards.deleteCard(cardId), 1);
      expect(await _reviewCount(db), 0);

      final newId = await cards.restoreCard(
        CardsCompanion.insert(
          front: 'undo me',
          back: 'back',
          cardType: 'custom',
          createdAt: t,
          updatedAt: t,
        ),
        snapshot,
      );
      expect(newId, isNot(cardId));
      final restored = await (db.select(
        db.reviews,
      )..where((row) => row.cardId.equals(newId))).getSingle();
      expect(restored.rating, 3);
      expect(restored.stateAfter, 'review');
      expect(await _reviewCount(db), 1);
    },
  );

  test(
    'watchReviewQueue puts due cards first, then capped new cards',
    () async {
      final now = DateTime.utc(2026, 5, 1, 10);
      final cards = CardRepository(db);
      final newA = await _insertCard(
        db,
        front: 'new A',
        createdAt: now.subtract(const Duration(hours: 3)),
      );
      final due = await _insertCard(
        db,
        front: 'due',
        createdAt: now.subtract(const Duration(days: 5)),
        dueAt: now.subtract(const Duration(hours: 1)),
      );
      final newB = await _insertCard(
        db,
        front: 'new B',
        createdAt: now.subtract(const Duration(hours: 2)),
      );
      await _insertCard(
        db,
        front: 'future',
        createdAt: now.subtract(const Duration(hours: 4)),
        dueAt: now.add(const Duration(days: 1)),
      );
      final newC = await _insertCard(
        db,
        front: 'new C',
        createdAt: now.subtract(const Duration(hours: 1)),
      );

      final queue = await cards.watchReviewQueue(now, newCardLimit: 2).first;

      expect(queue.map((card) => card.id), <int>[due, newA, newB]);
      expect(queue.map((card) => card.id), isNot(contains(newC)));
    },
  );

  test('the daily new-card cap counts cards introduced today', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(db);
    // A card introduced this morning already used one slot.
    final introduced = await _insertCard(
      db,
      front: 'introduced today',
      createdAt: now.subtract(const Duration(days: 4)),
      dueAt: now.add(const Duration(days: 2)),
    );
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: introduced,
            reviewedAt: DateTime.utc(2026, 5, 1, 8),
            rating: 3,
            elapsedDays: 0,
            scheduledDaysBefore: 0,
            stabilityAfter: 1,
            difficultyAfter: 5,
            stateAfter: 'review',
          ),
        );
    // A card reviewed first yesterday does not count against today.
    final yesterday = await _insertCard(
      db,
      front: 'introduced yesterday',
      createdAt: now.subtract(const Duration(days: 5)),
      dueAt: now.add(const Duration(days: 3)),
    );
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: yesterday,
            reviewedAt: DateTime.utc(2026, 4, 30, 20),
            rating: 3,
            elapsedDays: 0,
            scheduledDaysBefore: 0,
            stabilityAfter: 1,
            difficultyAfter: 5,
            stateAfter: 'review',
          ),
        );
    for (var i = 0; i < 3; i++) {
      await _insertCard(
        db,
        front: 'new $i',
        createdAt: now.subtract(Duration(hours: 3 - i)),
      );
    }

    // Two per day: one already introduced, so one new card is served.
    final queue = await cards.watchReviewQueue(now, dailyNewLimit: 2).first;
    expect(queue.where((card) => card.dueAt == null), hasLength(1));

    // The batch size still caps below the daily allowance.
    final batch = await cards
        .watchReviewQueue(now, newCardLimit: 1, dailyNewLimit: 20)
        .first;
    expect(batch.where((card) => card.dueAt == null), hasLength(1));

    // A used-up allowance serves none.
    final none = await cards.watchReviewQueue(now, dailyNewLimit: 1).first;
    expect(none.where((card) => card.dueAt == null), isEmpty);
  });

  test('the review queue windows a large due backlog', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    for (var i = 0; i < 205; i++) {
      await _insertCard(
        db,
        front: 'due $i',
        createdAt: now.subtract(Duration(minutes: i)),
        dueAt: now.subtract(Duration(minutes: 205 - i)),
      );
    }

    final queue = await CardRepository(db).watchReviewQueue(now).first;
    expect(queue, hasLength(CardRepository.dueWindow));
    // Earliest due first: the window keeps the front of the backlog. SQLite
    // returns local-flagged DateTimes for the same instants.
    expect(
      queue.first.dueAt!.toUtc(),
      now.subtract(const Duration(minutes: 205)),
    );
  });

  test('watchDueCards re-evaluates as the clock advances', () async {
    var fakeNow = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(
      db,
      queueRefreshInterval: const Duration(milliseconds: 10),
      clock: () => fakeNow,
    );
    final dueAt = fakeNow.add(const Duration(minutes: 30));
    final cardId = await _insertCard(
      db,
      front: 'later',
      createdAt: fakeNow,
      dueAt: dueAt,
    );

    final emissions = <List<CardRow>>[];
    final subscription = cards.watchDueCards(fakeNow).listen(emissions.add);
    await _waitFor(() => emissions.isNotEmpty);
    expect(emissions.last, isEmpty);

    fakeNow = fakeNow.add(const Duration(hours: 1));
    await _waitFor(() => emissions.last.isNotEmpty);
    expect(emissions.last.single.id, cardId);

    await subscription.cancel();
  });

  test('recordReview updates the card and logs the review', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(db);
    final cardId = await _insertCard(db, front: 'grade me', createdAt: now);

    final after = await ReviewRepository(
      db,
      SettingsRepository(db),
    ).recordReview(cardId, Rating.good, now);

    final row = (await _card(db, cardId))!;
    expect(row.stability, after.stability);
    expect(row.difficulty, after.difficulty);
    expect(row.dueAt!.toUtc(), after.due);
    expect(row.phase, after.phase.name);
    expect(row.reps, 1);
    expect(row.lastReview!.toUtc(), now);

    final reviews = await db.select(db.reviews).get();
    expect(reviews, hasLength(1));
    expect(reviews.single.cardId, cardId);
    expect(reviews.single.rating, Rating.good.grade);

    final dueAtNewDue = await cards.watchDueCards(after.due).first;
    expect(dueAtNewDue.map((card) => card.id), contains(cardId));
    final dueJustBefore = await cards
        .watchDueCards(after.due.subtract(const Duration(seconds: 1)))
        .first;
    expect(dueJustBefore.map((card) => card.id), isNot(contains(cardId)));
  });

  test(
    'an undoable review restores the card and drops its review row',
    () async {
      final now = DateTime.utc(2026, 5, 1, 10);
      final cardId = await _insertCard(db, front: 'undo me', createdAt: now);
      final before = (await _card(db, cardId))!;
      final reviews = ReviewRepository(db, SettingsRepository(db));

      final recorded = await reviews.recordReviewUndoable(
        cardId,
        Rating.good,
        now,
      );
      expect((await _card(db, cardId))!.reps, 1);

      await reviews.undoRecordedReview(recorded);

      final restored = (await _card(db, cardId))!;
      expect(restored.stability, before.stability);
      expect(restored.difficulty, before.difficulty);
      expect(restored.dueAt, before.dueAt);
      expect(restored.phase, before.phase);
      expect(restored.reps, before.reps);
      expect(restored.lastReview, before.lastReview);
      expect(await db.select(db.reviews).get(), isEmpty);

      // Only the latest review is undoable: a second undo would delete a row
      // that no longer exists and overwrite newer scheduling.
      expect(
        () => reviews.undoRecordedReview(recorded),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('activity dates combine reviews, practice and finished mocks', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    final cardId = await _insertCard(db, front: 'activity', createdAt: now);
    await ReviewRepository(
      db,
      SettingsRepository(db),
    ).recordReview(cardId, Rating.good, now);

    await QuestionRepository(db).insertAttempt(
      QuestionAttemptsCompanion.insert(
        questionId: 'q1',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'MCQ_SINGLE',
        difficulty: 2,
        correct: true,
        createdAt: now.add(const Duration(minutes: 1)),
      ),
    );

    final attempts = AttemptRepository(db);
    await attempts.insertAttempt(
      examConfig: 'neet-2025/26',
      sourceLabel: 'Mock',
      sittingLabel: 'S1',
      kind: 'mock',
      durationMin: 180,
      startedAt: now,
      finishedAt: now.add(const Duration(minutes: 2)),
      maxScore: 720,
      rawScore: 500,
      createdAt: now,
    );
    // An unfinished mock is not activity.
    await attempts.insertAttempt(
      examConfig: 'neet-2025/26',
      sourceLabel: 'Mock',
      sittingLabel: 'S2',
      kind: 'mock',
      durationMin: 180,
      startedAt: now,
      maxScore: 720,
      createdAt: now,
    );

    final dates = await ProgressRepository(db).watchActivityDates().first;
    // One row per local day, with the day's activity count: the three rows
    // above are one day of three activities, and the unfinished mock adds
    // nothing.
    expect(dates, hasLength(1));
    final local = now.toLocal();
    expect(dates.single.day, DateTime(local.year, local.month, local.day));
    expect(dates.single.count, 3);
  });

  test('previewSchedule matches recordReview and writes nothing', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    final cardId = await _insertCard(db, front: 'preview me', createdAt: now);
    final before = (await _card(db, cardId))!;

    final preview = await ReviewRepository(
      db,
      SettingsRepository(db),
    ).previewSchedule(cardId, now);
    expect(preview.keys, containsAll(Rating.values));
    // A preview is read-only.
    expect((await _card(db, cardId))!.dueAt, before.dueAt);
    expect(await db.select(db.reviews).get(), isEmpty);

    // What the preview promised is what a tap commits.
    final after = await ReviewRepository(
      db,
      SettingsRepository(db),
    ).recordReview(cardId, Rating.good, now);
    expect(after.due, preview[Rating.good]);
  });

  test('watchReviewQueue re-emits when a card is written', () async {
    final now = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(db, clock: () => now);
    final emissions = <List<CardRow>>[];
    final subscription = cards.watchReviewQueue(now).listen(emissions.add);
    await _waitFor(() => emissions.isNotEmpty);
    expect(emissions.last, isEmpty);

    await _insertCard(db, front: 'added later', createdAt: now);
    await _waitFor(() => emissions.last.isNotEmpty);
    expect(emissions.last.single.front, 'added later');

    await subscription.cancel();
  });

  test('cancelling watchDueCards stops the tick and card updates', () async {
    var fakeNow = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(
      db,
      queueRefreshInterval: const Duration(milliseconds: 10),
      clock: () => fakeNow,
    );
    await _insertCard(
      db,
      front: 'later',
      createdAt: fakeNow,
      dueAt: fakeNow.add(const Duration(minutes: 30)),
    );

    final emissions = <List<CardRow>>[];
    final subscription = cards.watchDueCards(fakeNow).listen(emissions.add);
    await _waitFor(() => emissions.isNotEmpty);
    expect(emissions.first, isEmpty);

    await subscription.cancel();
    final afterCancel = emissions.length;

    // Neither the periodic tick nor the cards table-update subscription may
    // survive the cancel: advancing the clock (the card becomes due) and
    // writing another card produce no further emission.
    fakeNow = fakeNow.add(const Duration(hours: 1));
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'written after cancel',
            back: 'back',
            cardType: 'custom',
            dueAt: Value(fakeNow),
            createdAt: fakeNow,
            updatedAt: fakeNow,
          ),
        );
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(emissions.length, afterCancel);
  });

  test('cancelling watchReviewQueue stops the tick', () async {
    var fakeNow = DateTime.utc(2026, 5, 1, 10);
    final cards = CardRepository(
      db,
      queueRefreshInterval: const Duration(milliseconds: 10),
      clock: () => fakeNow,
    );
    await _insertCard(db, front: 'new', createdAt: fakeNow);

    final emissions = <List<CardRow>>[];
    final subscription = cards.watchReviewQueue(fakeNow).listen(emissions.add);
    await _waitFor(() => emissions.isNotEmpty);
    expect(emissions.first.single.front, 'new');

    await subscription.cancel();
    final afterCancel = emissions.length;
    fakeNow = fakeNow.add(const Duration(hours: 1));
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(emissions.length, afterCancel);
  });

  test(
    'queue streams are single-subscription, so a second listen throws',
    () async {
      final now = DateTime.utc(2026, 5, 1, 10);
      final stream = CardRepository(db).watchReviewQueue(now);
      final subscription = stream.listen((_) {});
      // A second listener would otherwise set up a second table-update
      // subscription and tick timer on the same controller.
      expect(() => stream.listen((_) {}), throwsStateError);
      await subscription.cancel();
    },
  );

  test(
    'a resumed card schedules the same interval as the in-memory chain',
    () async {
      final t0 = DateTime.utc(2026, 5, 1, 9);
      final reviews = ReviewRepository(db, SettingsRepository(db));
      final cardId = await _insertCard(db, front: 'resume', createdAt: t0);
      final scheduler = Scheduler();

      var memory = CardStateMapper.fromRow((await _card(db, cardId))!);
      final t1 = t0.add(const Duration(minutes: 1));
      memory = scheduler.reviewCard(memory, Rating.good, t1);
      await reviews.recordReview(cardId, Rating.good, t1);

      final t2 = t1.add(const Duration(minutes: 10));
      memory = scheduler.reviewCard(memory, Rating.good, t2);
      await reviews.recordReview(cardId, Rating.good, t2);

      final resumed = CardStateMapper.fromRow((await _card(db, cardId))!);
      expect(resumed.scheduledDays, memory.scheduledDays);
      expect(resumed.reps, memory.reps);
      expect(resumed.phase, memory.phase);

      final t3 = t2.add(const Duration(days: 3));
      final fromMemory = scheduler.reviewCard(memory, Rating.good, t3);
      final fromResumed = scheduler.reviewCard(resumed, Rating.good, t3);

      expect(fromResumed.scheduledDays, fromMemory.scheduledDays);
      expect(fromResumed.due, fromMemory.due);
      expect(fromResumed.stability, fromMemory.stability);
      expect(fromResumed.difficulty, fromMemory.difficulty);
    },
  );

  test('an unknown persisted phase is treated as a new card, not a demoted '
      'review card', () async {
    final t0 = DateTime.utc(2026, 5, 1, 9);
    final cardId = await _insertCard(db, front: 'bogus', createdAt: t0);
    await (db.update(db.cards)..where((t) => t.id.equals(cardId))).write(
      CardsCompanion(
        phase: const Value('not-a-phase'),
        stability: const Value(42),
        difficulty: const Value(9),
        step: const Value(7),
        reps: const Value(3),
        lapses: const Value(2),
        dueAt: Value(t0.add(const Duration(days: 30))),
      ),
    );

    final state = CardStateMapper.fromRow((await _card(db, cardId))!);
    expect(state.phase, CardPhase.newCard);
    expect(state.stability, isNull);
    expect(state.difficulty, isNull);
    expect(state.step, 0);
    expect(state.reps, 0);
    expect(state.lapses, 0);
    expect(state.due, t0);
  });
}

void _attemptHistoryTests() {
  group('AttemptRepository history reads', () {
    late AppDatabase db;
    late AttemptRepository repo;
    final t = DateTime.utc(2026, 1, 2);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = AttemptRepository(db);
      for (var i = 0; i < 3; i++) {
        await repo.insertAttempt(
          examConfig: 'neet',
          sourceLabel: 'a$i',
          sittingLabel: 'S1',
          kind: 'in-app',
          durationMin: 60,
          startedAt: t,
          finishedAt: t.add(Duration(minutes: i)),
          maxScore: 10,
          rawScore: i.toDouble(),
          resultsJson: '{"perQuestion":[]}',
          summaryJson: '{"rows":[]}',
          createdAt: t,
        );
      }
    });

    tearDown(() => db.close());

    test('the list projection is bounded and carries no payload', () async {
      final page = await repo.watchAttemptSummaries(limit: 2).first;

      expect(page, hasLength(2));
      // Newest first.
      expect(page.first.sourceLabel, 'a2');
      expect(page.first.rawScore, 2.0);
      expect(
        page.first.finishedAt?.isAtSameMomentAs(
          t.add(const Duration(minutes: 2)),
        ),
        isTrue,
      );
      // The projection type has no resultsJson/summaryJson at all: they are
      // loaded per row only when one is opened.
      final full = await repo.attemptById(page.first.id);
      expect(full, isNotNull);
      expect(full!.resultsJson, isNotNull);
      expect(full.summaryJson, isNotNull);
    });

    test('the insight read is bounded to the newest rows', () async {
      final rows = await repo.recentAttempts(limit: 2);

      expect(rows.map((row) => row.sourceLabel), ['a2', 'a1']);
    });
  });
}

void _attemptDeleteTests() {
  group('AttemptRepository.deleteAttempt', () {
    test('removes only the requested attempt', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = AttemptRepository(db);
      final t = DateTime.utc(2026, 1, 2);
      Future<int> insert(String label) => repo.insertAttempt(
        examConfig: 'neet',
        sourceLabel: label,
        sittingLabel: 'S1',
        kind: 'in-app',
        durationMin: 60,
        startedAt: t,
        maxScore: 10,
        createdAt: t,
      );
      final first = await insert('a');
      final second = await insert('b');

      expect(await repo.deleteAttempt(first), 1);
      final rows = await db.select(db.attempts).get();
      expect(rows.single.id, second);
    });

    test(
      'clears a vault card\'s link instead of leaving it dangling',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = AttemptRepository(db);
        final t = DateTime.utc(2026, 1, 2);
        final attemptId = await repo.insertAttempt(
          examConfig: 'neet',
          sourceLabel: 'a',
          sittingLabel: 'S1',
          kind: 'in-app',
          durationMin: 60,
          startedAt: t,
          maxScore: 10,
          createdAt: t,
        );
        await db
            .into(db.cards)
            .insert(
              CardsCompanion.insert(
                front: 'f',
                back: 'b',
                cardType: 'mistake',
                sourceAttemptId: Value(attemptId),
                createdAt: t,
                updatedAt: t,
              ),
            );

        await repo.deleteAttempt(attemptId);

        final card = await db.select(db.cards).getSingle();
        // Content survives, the link goes: a dangling id made a later backup
        // restore reject the whole archive.
        expect(card.front, 'f');
        expect(card.sourceAttemptId, isNull);
      },
    );
  });
}
