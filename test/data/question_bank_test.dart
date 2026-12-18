import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';

void main() {
  late AppDatabase db;
  late QuestionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = QuestionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  QuestionsCompanion sample({
    String id = 'q_phy_001',
    String exam = 'JEE_MAIN',
    String subject = 'PHYSICS',
    String chapterId = 'P-11-02',
    String type = 'MCQ_SINGLE',
    int difficulty = 2,
    int randomKey = 0,
  }) {
    return QuestionsCompanion.insert(
      id: id,
      exam: exam,
      subject: subject,
      chapterId: chapterId,
      type: type,
      difficulty: difficulty,
      randomKey: Value(randomKey),
      stemJson: '{"text":"A body moves with constant velocity. Net force is?"}',
      optionsJson: const Value(
        '[{"key":"A","text":"0"},{"key":"B","text":"mg"},{"key":"C","text":"ma"},{"key":"D","text":"mv"}]',
      ),
      answerJson: '{"correct":"A"}',
      solutionJson: const Value('{"steps":["Newton 1st law"]}'),
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }

  test('upsert and fetch question', () async {
    await repo.upsertQuestion(sample());
    final row = await repo.getQuestion('q_phy_001');
    expect(row, isNotNull);
    expect(row!.subject, 'PHYSICS');
    expect(row.type, 'MCQ_SINGLE');
    expect(row.difficulty, 2);
  });

  test('sampling wraps around the random-key pivot', () async {
    // Production-like density: hash keys spread over 0..2^31.
    await repo.upsertQuestions([
      for (var i = 0; i < 2000; i++)
        sample(
          id: 'q$i',
          randomKey: (i * 1067207) & 0x7fffffff,
          subject: i.isEven ? 'PHYSICS' : 'CHEMISTRY',
        ),
    ]);

    final firsts = <String>{};
    for (var seed = 0; seed < 20; seed++) {
      final rows = await repo.sampleQuestions(limit: 4, seed: seed);
      expect(rows, hasLength(4), reason: 'seed $seed fills the sample');
      expect(rows.map((row) => row.id).toSet(), hasLength(4));
      firsts.add(rows.first.id);
    }
    // The pivot moves with the seed: not always the same window.
    expect(firsts.length, greaterThan(1));

    // Filters still apply before sampling.
    final physics = await repo.sampleQuestions(
      limit: 4,
      seed: 3,
      subject: 'PHYSICS',
    );
    expect(physics, hasLength(4));
    expect(physics.every((row) => row.subject == 'PHYSICS'), isTrue);
  });

  test('sampling is uniform despite sparse random keys', () async {
    // Two rows with wildly uneven gaps: the old pivot-and-wrap sampler all
    // but always returned the second one (its gap is ~2^31 wide), while an
    // exactly uniform sampler returns each about half the time.
    await repo.upsertQuestions([
      sample(id: 'low_key', randomKey: 1),
      sample(id: 'high_key', randomKey: 0x7fffffff),
    ]);
    final picks = <String, int>{'low_key': 0, 'high_key': 0};
    for (var seed = 0; seed < 100; seed++) {
      final rows = await repo.sampleQuestions(limit: 1, seed: seed);
      picks[rows.single.id] = picks[rows.single.id]! + 1;
    }
    expect(picks['low_key']!, greaterThan(20), reason: '$picks');
    expect(picks['high_key']!, greaterThan(20), reason: '$picks');
  });

  test('list filters by subject/chapter/type/difficulty', () async {
    await repo.upsertQuestions([
      sample(
        id: 'q1',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'MCQ_SINGLE',
        difficulty: 1,
      ),
      sample(
        id: 'q2',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'NUM_INT',
        difficulty: 3,
      ),
      sample(
        id: 'q3',
        subject: 'CHEMISTRY',
        chapterId: 'C-11-P01',
        type: 'MCQ_SINGLE',
        difficulty: 2,
      ),
    ]);

    expect((await repo.listQuestions(subject: 'PHYSICS')).length, 2);
    expect((await repo.listQuestions(chapterId: 'C-11-P01')).length, 1);
    expect((await repo.listQuestions(type: 'NUM_INT')).length, 1);
    expect((await repo.listQuestions(difficulty: 1)).length, 1);

    // No cap: the practice screen derives its subject chips from this list,
    // so a default page size used to hide whole subjects.
    await repo.upsertQuestions([
      for (var i = 0; i < 60; i++)
        sample(
          id: 'bulk-$i',
          chapterId: 'Z-99-${i.toString().padLeft(2, '0')}',
        ),
    ]);
    expect((await repo.listQuestions()).length, 50); // default page
    expect((await repo.listQuestions(limit: null)).length, 63);
  });

  test('count and watchQuestionCount', () async {
    await repo.upsertQuestions([
      sample(id: 'q1'),
      sample(id: 'q2', subject: 'CHEMISTRY', chapterId: 'C-11-P01'),
    ]);
    expect(await repo.countQuestions(), 2);
    expect(await repo.countQuestions(subject: 'PHYSICS'), 1);

    final values = <int>[];
    final sub = repo.watchQuestionCount().listen(values.add);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await repo.upsertQuestion(sample(id: 'q3', chapterId: 'P-11-03'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(values.first, 2);
    expect(values.last, 3);
  });

  test('insert and query question attempts', () async {
    await repo.upsertQuestion(sample());
    await repo.insertAttempt(
      QuestionAttemptsCompanion.insert(
        questionId: 'q_phy_001',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'MCQ_SINGLE',
        difficulty: 2,
        correct: false,
        userAnswerJson: const Value('{"selected":"B"}'),
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    );
    await repo.insertAttempt(
      QuestionAttemptsCompanion.insert(
        questionId: 'q_phy_001',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'MCQ_SINGLE',
        difficulty: 2,
        correct: true,
        createdAt: DateTime.utc(2026, 1, 3),
      ),
    );

    final attempts = await repo.attemptsForQuestion('q_phy_001');
    expect(attempts.length, 2);
    // newest first
    expect(attempts.first.correct, isTrue);

    final wrong = await repo.wrongAttempts();
    expect(wrong.length, 1);
    expect(wrong.first.questionId, 'q_phy_001');
  });

  test('recordSubmittedAttempt owns the attempt row shape', () async {
    final question = parseQuestion({
      'id': 'q_phy_002',
      'exam': 'JEE_MAIN',
      'examMask': 3,
      'subject': 'PHYSICS',
      'chapterId': 'P-11-02',
      'type': 'MCQ_SINGLE',
      'difficulty': 3,
      'stemJson': {'text': 'What is the SI unit of force?'},
      'optionsJson': [
        {'key': 'A', 'text': 'newton'},
        {'key': 'B', 'text': 'joule'},
      ],
      'answerJson': {'correct': 'A'},
    });
    final submitted = SubmittedAnswer.option(['A']);
    final grade = gradeQuestion(question, submitted);
    final now = DateTime.utc(2026, 2, 3);
    await repo.recordSubmittedAttempt(
      question: question,
      submitted: submitted,
      grade: grade,
      mode: 'quick_test',
      timeSpentMs: 4200,
      sessionId: 'sitting_1',
      now: now,
    );
    final row = (await db.select(db.questionAttempts).get()).single;
    expect(row.questionId, 'q_phy_002');
    expect(row.mode, 'quick_test');
    expect(row.sessionId, 'sitting_1');
    // Every submitter stores the measured time now; the copies had drifted
    // to a hard-coded 0 outside Practice (r89 code-structure panel).
    expect(row.timeSpentMs, 4200);
    expect(row.score, grade.score);
    expect(row.correct, isTrue);
    // Drift round-trips DateTimes through the local zone; compare instants.
    expect(row.createdAt.toUtc(), now);
    expect(jsonDecode(row.userAnswerJson!), {
      'selected': ['A'],
    });
    // And the same call folds it into mastery on the syllabus chapter key.
    final map = await repo.masteryByTopic();
    expect(map['P-11-02']!.correct, 1);
  });

  test(
    'recordAttempt folds the attempt into topic mastery atomically',
    () async {
      final now = DateTime.utc(2026, 1, 2);
      final next = await repo.recordAttempt(
        topicKey: 'kinematics',
        score: 1,
        difficulty: 3,
        correct: true,
        now: now,
        attempt: QuestionAttemptsCompanion.insert(
          questionId: 'q_phy_001',
          subject: 'PHYSICS',
          chapterId: 'P-11-02',
          type: 'MCQ_SINGLE',
          difficulty: 3,
          correct: true,
          createdAt: now,
        ),
      );
      expect(next.attempts, 1);
      expect(next.mastery, greaterThan(0));

      final stats = await db.select(db.topicStats).get();
      expect(stats, hasLength(1));
      expect(stats.single.topicId, 'kinematics');
      expect(stats.single.correctCount, 1);
      expect(stats.single.lastCorrectAt, isNotNull);

      final map = await repo.masteryByTopic();
      expect(map['kinematics']!.correct, 1);

      // A second wrong attempt keeps one row and records the wrong streak.
      await repo.recordAttempt(
        topicKey: 'kinematics',
        score: 0,
        difficulty: 3,
        correct: false,
        now: now,
        attempt: QuestionAttemptsCompanion.insert(
          questionId: 'q_phy_001',
          subject: 'PHYSICS',
          chapterId: 'P-11-02',
          type: 'MCQ_SINGLE',
          difficulty: 3,
          correct: false,
          createdAt: now,
        ),
      );
      final after = (await db.select(db.topicStats).get()).single;
      expect(after.attemptsCount, 2);
      expect(after.streakWrong, 1);
      expect(after.streakCorrect, 0);
    },
  );

  test('schema v3 migration creates question tables', () async {
    // A fresh v3 database should have the new tables usable.
    await db.customSelect('SELECT COUNT(*) AS c FROM questions').getSingle();
    await db
        .customSelect('SELECT COUNT(*) AS c FROM question_attempts')
        .getSingle();
    await db
        .customSelect('SELECT COUNT(*) AS c FROM test_sessions')
        .getSingle();
    await db.customSelect('SELECT COUNT(*) AS c FROM topic_stats').getSingle();
  });

  test('a stale mastery row is decayed before folding new evidence', () async {
    // Last evidence two years ago: the stored 1.0 is long stale.
    await db
        .into(db.topicStats)
        .insert(
          TopicStatsCompanion.insert(
            topicId: 'P-11-02',
            mastery: const Value(1),
            confidence: const Value(0.9),
            attemptsCount: const Value(10),
            lastSeenAt: Value(
              DateTime.now().toUtc().subtract(const Duration(days: 700)),
            ),
            updatedAt: DateTime.now().toUtc(),
          ),
        );

    final next = await repo.recordTopicOutcome(
      topicKey: 'P-11-02',
      score: 1,
      difficulty: 3,
      correct: true,
      now: DateTime.now().toUtc(),
    );
    // Folding into the raw 1.0 would stay near 1.0; decayed it is ~0.
    expect(next.mastery, lessThan(0.5));
  });

  test('a batch of chapter outcomes folds in one transaction', () async {
    await repo.recordTopicOutcomes([
      (topicKey: 'P-11-02', score: 0.5, difficulty: 3, correct: true),
      (topicKey: 'C-11-P01', score: 1.0, difficulty: 3, correct: true),
    ], now: DateTime.now().toUtc());

    final snapshot = await repo.masteryByTopic();
    // Every chapter in the batch got its row, not just the first.
    expect(snapshot.keys, containsAll(<String>['P-11-02', 'C-11-P01']));
    expect(snapshot['C-11-P01']!.attempts, 1);
  });

  test('confidence is evidence volume and does not decay on read', () async {
    await db
        .into(db.topicStats)
        .insert(
          TopicStatsCompanion.insert(
            topicId: 'P-11-02',
            mastery: const Value(0.9),
            confidence: const Value(0.9),
            attemptsCount: const Value(10),
            lastSeenAt: Value(
              DateTime.now().toUtc().subtract(const Duration(days: 200)),
            ),
            updatedAt: DateTime.now().toUtc(),
          ),
        );

    final snapshot = (await repo.masteryByTopic())['P-11-02']!;
    // Mastery fades with time...
    expect(snapshot.mastery, lessThan(0.1));
    // ...but the evidence behind it is still there, so a weak chapter
    // keeps being flagged instead of silently dropping off after weeks.
    expect(snapshot.confidence, 0.9);
  });
}
