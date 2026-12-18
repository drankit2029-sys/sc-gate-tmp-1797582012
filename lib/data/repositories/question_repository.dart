import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/question/mastery.dart';
import '../../core/question/question.dart';
import '../db/app_database.dart';

/// Read/write access to the question bank and question-attempt events.
///
/// This is additive (v3): it does not replace the OMR paper-import flow.
class QuestionRepository {
  QuestionRepository(this._db);

  final AppDatabase _db;

  Future<void> upsertQuestion(QuestionsCompanion entry) async {
    await _db.into(_db.questions).insertOnConflictUpdate(entry);
  }

  Future<void> upsertQuestions(List<QuestionsCompanion> entries) async {
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.questions, entries);
    });
  }

  Future<QuestionRow?> getQuestion(String id) {
    return (_db.select(
      _db.questions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<QuestionRow>> listQuestions({
    String? subject,
    String? chapterId,
    String? topicId,
    String? type,
    int? difficulty,
    String? exam,
    int? limit = 50,
    int offset = 0,
  }) {
    final q = _db.select(_db.questions);
    if (subject != null) q.where((t) => t.subject.equals(subject));
    if (chapterId != null) q.where((t) => t.chapterId.equals(chapterId));
    if (topicId != null) q.where((t) => t.topicId.equals(topicId));
    if (type != null) q.where((t) => t.type.equals(type));
    if (difficulty != null) q.where((t) => t.difficulty.equals(difficulty));
    if (exam != null) q.where((t) => t.exam.equals(exam));
    q.where((t) => t.status.equals('published'));
    q.orderBy([
      (t) => OrderingTerm.asc(t.chapterId),
      (t) => OrderingTerm.asc(t.difficulty),
      (t) => OrderingTerm.asc(t.id),
    ]);
    // Null = everything that matched. Callers that need a page pass a
    // limit; loading an unfiltered capped slice is what hid whole subjects.
    if (limit != null) q.limit(limit, offset: offset);
    return q.get();
  }

  /// A random sample of published questions, filtered in SQL.
  ///
  /// Samples by [Questions.randomKey] around a random pivot and wraps around,
  /// so the `random_key` index serves the query: `ORDER BY RANDOM()` had to
  /// build and sort the whole filtered set on every call, seconds at the
  /// million-question target. Only [limit] rows cross into Dart.
  Future<List<QuestionRow>> sampleQuestions({
    required int limit,
    int? seed,
    String? subject,
    Set<String>? chapterIds,
    Set<String>? exams,
    Set<String>? types,
    Set<int>? difficulties,
  }) async {
    if (limit <= 0) return const <QuestionRow>[];

    // Exactly uniform: every row occupies exactly one position in the
    // random_key order, so a uniform offset picks every row with equal
    // probability. The old pivot-and-wrap sampler was gap-biased (a row's
    // chance was the gap before its key), which the sparse hashed keys made
    // 3-4x uneven (r89 panel).
    Expression<bool> filters(Questions t) {
      var clause = t.status.equals('published');
      if (subject != null) clause = clause & t.subject.equals(subject);
      if (chapterIds != null) clause = clause & t.chapterId.isIn(chapterIds);
      if (exams != null && exams.isNotEmpty) {
        clause = clause & t.exam.isIn(exams);
      }
      if (types != null && types.isNotEmpty) {
        clause = clause & t.type.isIn(types);
      }
      if (difficulties != null && difficulties.isNotEmpty) {
        clause = clause & t.difficulty.isIn(difficulties);
      }
      return clause;
    }

    // selectOnly's where takes the predicate expression directly, while
    // the plain select below takes a callback.
    final count = _db.selectOnly(_db.questions)
      ..addColumns([_db.questions.id.count()])
      ..where(filters(_db.questions));
    final total = (await count.getSingle()).read(_db.questions.id.count()) ?? 0;
    if (total == 0) return const <QuestionRow>[];

    Future<List<QuestionRow>> slice(int take, int offset) {
      final q = _db.select(_db.questions)
        ..where((t) => filters(t))
        ..orderBy([(t) => OrderingTerm.asc(t.randomKey)])
        ..limit(take, offset: offset);
      return q.get();
    }

    final start = Random(seed).nextInt(total);
    // One indexed range scan at most `total` rows deep; the wrap covers the
    // window crossing the end.
    final head = await slice(limit, start);
    if (head.length >= limit || start == 0) return head;
    final tail = await slice(limit - head.length, 0);
    return <QuestionRow>[...head, ...tail];
  }

  /// The distinct subjects the bank serves (for filter chips), in SQL.
  Future<List<String>> bankSubjects() async {
    final subject = _db.questions.subject;
    final q = _db.selectOnly(_db.questions, distinct: true)
      ..addColumns([subject])
      ..where(_db.questions.status.equals('published'))
      ..orderBy([OrderingTerm.asc(subject)]);
    final rows = await q.get();
    return <String>[
      for (final row in rows)
        if (row.read(subject) != null) row.read(subject)!,
    ];
  }

  Future<int> countQuestions({String? subject, String? exam}) async {
    final q = _db.selectOnly(_db.questions)
      ..addColumns([_db.questions.id.count()]);
    if (subject != null) q.where(_db.questions.subject.equals(subject));
    if (exam != null) q.where(_db.questions.exam.equals(exam));
    q.where(_db.questions.status.equals('published'));
    final row = await q.getSingle();
    return row.read(_db.questions.id.count()) ?? 0;
  }

  Stream<int> watchQuestionCount() {
    final q = _db.selectOnly(_db.questions)
      ..addColumns([_db.questions.id.count()]);
    q.where(_db.questions.status.equals('published'));
    return q.watchSingle().map(
      (row) => row.read(_db.questions.id.count()) ?? 0,
    );
  }

  Future<int> insertAttempt(QuestionAttemptsCompanion entry) {
    return _db.into(_db.questionAttempts).insert(entry);
  }

  Future<List<QuestionAttemptRow>> attemptsForQuestion(String questionId) {
    return (_db.select(_db.questionAttempts)
          ..where((t) => t.questionId.equals(questionId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Every recorded question attempt, oldest first.
  ///
  /// One-shot snapshot for whole-history aggregates (the progress report):
  /// a paged or filtered read would understate them. Ordered by creation time
  /// then id so the report input is deterministic.
  Future<List<QuestionAttemptRow>> allAttempts() {
    return (_db.select(_db.questionAttempts)..orderBy([
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]))
        .get();
  }

  Future<void> insertSession(TestSessionsCompanion entry) async {
    await _db.into(_db.testSessions).insert(entry);
  }

  Future<void> markSessionSubmitted(
    String id, {
    required double scoreRaw,
    required double scoreMax,
    required DateTime submittedAt,
  }) async {
    await (_db.update(_db.testSessions)..where((t) => t.id.equals(id))).write(
      TestSessionsCompanion(
        state: const Value('submitted'),
        scoreRaw: Value(scoreRaw),
        scoreMax: Value(scoreMax),
        submittedAt: Value(submittedAt),
      ),
    );
  }

  Future<TestSessionRow?> getSession(String id) {
    return (_db.select(
      _db.testSessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Every topic's mastery snapshot, keyed by topic id.
  ///
  /// Mastery decays with the time since the last evidence (the documented
  /// contract: a topic not seen for weeks should stop looking mastered).
  /// Confidence is evidence volume, not freshness: decaying it made a
  /// genuinely weak topic stop being flagged after a few idle weeks
  /// ([MasteryState.isWeak] gates on it), so it is served as stored. Streaks
  /// are raw evidence and do not decay either.
  Future<Map<String, MasteryState>> masteryByTopic() async {
    final rows = await _db.select(_db.topicStats).get();
    final now = DateTime.now().toUtc();
    return {
      for (final row in rows)
        row.topicId: MasteryState(
          mastery: decayedMastery(row.mastery, row.lastSeenAt, now),
          confidence: row.confidence,
          attempts: row.attemptsCount,
          correct: row.correctCount,
          streakCorrect: row.streakCorrect,
          streakWrong: row.streakWrong,
        ),
    };
  }

  /// Folds one aggregate outcome (a mock's chapter row or a quick-log row:
  /// no single question) into the topic's mastery in one transaction, so the
  /// coach never sees a half-applied update. Evidence from a mock now reaches
  /// the weak-topic coach instead of dying in summaryJson (round 37 panel).
  Future<MasteryState> recordTopicOutcome({
    required String topicKey,
    required double score,
    required int difficulty,
    required bool correct,
    required DateTime now,
  }) async {
    late MasteryState next;
    await _db.transaction(() async {
      next = await _upsertMastery(
        topicKey: topicKey,
        score: score,
        difficulty: difficulty,
        correct: correct,
        now: now,
      );
    });
    return next;
  }

  /// Folds several chapter outcomes in ONE transaction.
  ///
  /// A full mock spans dozens of chapters; one fsync'd transaction per
  /// chapter stalled the result screen behind the mastery fold. Either every
  /// outcome lands or none does.
  Future<void> recordTopicOutcomes(
    Iterable<({String topicKey, double score, int difficulty, bool correct})>
    outcomes, {
    required DateTime now,
  }) async {
    await _db.transaction(() async {
      for (final outcome in outcomes) {
        await _upsertMastery(
          topicKey: outcome.topicKey,
          score: outcome.score,
          difficulty: outcome.difficulty,
          correct: outcome.correct,
          now: now,
        );
      }
    });
  }

  /// Shared mastery upsert: reads the topic row, folds the attempt and
  /// writes the snapshot back.
  Future<MasteryState> _upsertMastery({
    required String topicKey,
    required double score,
    required int difficulty,
    required bool correct,
    required DateTime now,
  }) async {
    final existing = await (_db.select(
      _db.topicStats,
    )..where((t) => t.topicId.equals(topicKey))).getSingleOrNull();
    final current = existing == null
        ? const MasteryState()
        : MasteryState(
            // Fold into today's mastery, not the raw value a months-old
            // row still holds: every read decays, so the fold must too.
            mastery: decayedMastery(existing.mastery, existing.lastSeenAt, now),
            confidence: existing.confidence,
            attempts: existing.attemptsCount,
            correct: existing.correctCount,
            streakCorrect: existing.streakCorrect,
            streakWrong: existing.streakWrong,
          );
    final next = applyAttempt(
      current,
      score: score,
      difficulty: difficulty,
      correct: correct,
    );
    await _db
        .into(_db.topicStats)
        .insertOnConflictUpdate(
          TopicStatsCompanion.insert(
            topicId: topicKey,
            mastery: Value(next.mastery),
            confidence: Value(next.confidence),
            attemptsCount: Value(next.attempts),
            correctCount: Value(next.correct),
            streakCorrect: Value(next.streakCorrect),
            streakWrong: Value(next.streakWrong),
            lastSeenAt: Value(now),
            lastCorrectAt: Value(correct ? now : existing?.lastCorrectAt),
            updatedAt: now,
          ),
        );
    return next;
  }

  Future<MasteryState> recordAttempt({
    required QuestionAttemptsCompanion attempt,
    required String topicKey,
    required double score,
    required int difficulty,
    required bool correct,
    required DateTime now,
  }) async {
    late MasteryState next;
    await _db.transaction(() async {
      await _db.into(_db.questionAttempts).insert(attempt);
      next = await _upsertMastery(
        topicKey: topicKey,
        score: score,
        difficulty: difficulty,
        correct: correct,
        now: now,
      );
    });
    return next;
  }

  /// Records one graded answer and folds it into topic mastery.
  ///
  /// The attempt row shape lives here rather than in each screen that
  /// submits answers (Practice, Quick test, Concept clearing): the three
  /// copies had already drifted - only Practice stored the measured time
  /// (r89 code-structure panel). [timeSpentMs] is the measured solve time
  /// when the screen has one; [sessionId] links a timed-test sitting.
  Future<MasteryState> recordSubmittedAttempt({
    required Question question,
    required SubmittedAnswer submitted,
    required QuestionGrade grade,
    required String mode,
    int timeSpentMs = 0,
    String? sessionId,
    DateTime? now,
  }) {
    final at = (now ?? DateTime.now()).toUtc();
    return recordAttempt(
      topicKey: question.chapterId,
      score: grade.score,
      difficulty: question.difficulty,
      correct: grade.correct,
      now: at,
      attempt: QuestionAttemptsCompanion.insert(
        sessionId: sessionId == null ? const Value.absent() : Value(sessionId),
        questionId: question.id,
        subject: question.subject,
        chapterId: question.chapterId,
        topicId: Value(question.topicId),
        type: question.type.code,
        difficulty: question.difficulty,
        userAnswerJson: Value(jsonEncode(submitted.toJson())),
        correct: grade.correct,
        score: Value(grade.score),
        partialCredit: Value(grade.partiallyCorrect),
        timeSpentMs: Value(timeSpentMs),
        mode: Value(mode),
        exam: Value(question.exam),
        createdAt: at,
      ),
    );
  }

  Future<List<QuestionAttemptRow>> wrongAttempts({int limit = 100}) {
    return (_db.select(_db.questionAttempts)
          ..where((t) => t.correct.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }
}
