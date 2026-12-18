// Exact-total tests for the NEET OMR grading engine (M5a gate):
// all-correct = 720, all-wrong = -180, mixed +4/-1/0, the dropped-question
// NEET rule, unattempted = 0 and chapter-breakdown reconciliation.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

PaperQuestion _mcq({
  required int key,
  String chapter = 'phy-chapter-1',
  bool dropped = false,
}) {
  return PaperQuestion(
    correctKey: key,
    syllabusItemId: chapter,
    options: const <String>['A', 'B', 'C', 'D'],
    droppedOrMultiCorrect: dropped,
  );
}

PaperQuestion _multiMcq({
  required int key,
  required List<int> extraKeys,
  String chapter = 'phy-chapter-1',
}) {
  return PaperQuestion(
    correctKey: key,
    extraCorrectKeys: extraKeys,
    syllabusItemId: chapter,
    options: const <String>['A', 'B', 'C', 'D'],
  );
}

PaperImport _paper(List<PaperQuestion> questions) {
  return PaperImport(
    paperId: 'paper-1',
    sourceLabel: 'Mock',
    examConfig: ExamConfigs.neet,
    sittingLabel: 'Sitting 1',
    durationMin: 180,
    questions: questions,
    marks: Marks.standard,
  );
}

AnswerSheet _sheet(Map<int, int> answers) {
  return AnswerSheet(<int, Answer>{
    for (final entry in answers.entries) entry.key: Answer.mcq(entry.value),
  });
}

void main() {
  group('exact totals', () {
    test('all correct on a 180-question NEET paper = 720', () {
      final questions = <PaperQuestion>[
        for (var i = 0; i < 180; i++) _mcq(key: i % 4),
      ];
      final answers = <int, int>{for (var i = 0; i < 180; i++) i: i % 4};

      final result = grade(_paper(questions), _sheet(answers));

      expect(result.rawScore, 720);
      expect(result.maxScore, 720);
      expect(result.correct, 180);
      expect(result.wrong, 0);
      expect(result.unattempted, 0);
      expect(result.droppedAwarded, 0);
      expect(result.perQuestion.every((q) => q.correct == true), isTrue);
    });

    test('all wrong on a 180-question NEET paper = -180', () {
      final questions = <PaperQuestion>[
        for (var i = 0; i < 180; i++) _mcq(key: i % 4),
      ];
      final answers = <int, int>{for (var i = 0; i < 180; i++) i: (i + 1) % 4};

      final result = grade(_paper(questions), _sheet(answers));

      expect(result.rawScore, -180);
      expect(result.maxScore, 720);
      expect(result.correct, 0);
      expect(result.wrong, 180);
      expect(result.unattempted, 0);
    });

    test('mixed correct / wrong / unattempted is exact', () {
      final paper = _paper([_mcq(key: 0), _mcq(key: 1), _mcq(key: 2)]);

      // q0 correct (+4), q1 wrong (-1), q2 unattempted (0).
      final result = grade(paper, _sheet(<int, int>{0: 0, 1: 3}));

      expect(result.rawScore, 3);
      expect(result.correct, 1);
      expect(result.wrong, 1);
      expect(result.unattempted, 1);
      expect(result.perQuestion[2].given, isNull);
      expect(result.perQuestion[2].correct, isNull);
      expect(result.perQuestion[2].marks, 0);
    });

    test('a blank sheet scores 0 with every question unattempted', () {
      final questions = <PaperQuestion>[
        for (var i = 0; i < 180; i++) _mcq(key: i % 4),
      ];

      final result = grade(_paper(questions), AnswerSheet());

      expect(result.rawScore, 0);
      expect(result.correct, 0);
      expect(result.wrong, 0);
      expect(result.unattempted, 180);
    });
  });

  group('multi-key answers', () {
    test('a single key grades exactly as before', () {
      final paper = _paper([_mcq(key: 1)]);

      expect(grade(paper, _sheet(<int, int>{0: 1})).rawScore, 4);
      expect(grade(paper, _sheet(<int, int>{0: 2})).rawScore, -1);
    });

    test('an exact multi-key set earns full marks', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[2]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[2, 0]),
        }),
      );

      expect(result.rawScore, 4);
      expect(result.correct, 1);
      expect(result.wrong, 0);
      expect(result.perQuestion.single.correct, isTrue);
      expect(result.perQuestion.single.partial, 0);
      expect(result.chapterBreakdown.values.single.correct, 1);
    });

    test('an extra option is wrong', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[2]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0, 1, 2]),
        }),
      );

      expect(result.rawScore, -1);
      expect(result.correct, 0);
      expect(result.wrong, 1);
      expect(result.perQuestion.single.correct, isFalse);
    });

    test('missing one key earns the +1 partial award', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[2]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0]),
        }),
      );

      expect(result.rawScore, 1);
      expect(result.correct, 0);
      expect(result.wrong, 1);
      expect(result.perQuestion.single.correct, isFalse);
      expect(result.perQuestion.single.partial, 1);
    });

    test('a multi-key question left blank is unattempted', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[2]),
      ]);
      final result = grade(paper, AnswerSheet());

      expect(result.rawScore, 0);
      expect(result.unattempted, 1);
      expect(result.perQuestion.single.correct, isNull);
    });

    test('a multi selection is answered and keeps its full set', () {
      final answer = Answer.multi(<int>[2, 0]);

      expect(answer.isAnswered, isTrue);
      expect(answer.option, 0);
      expect(answer.selectedOptions, <int>{0, 2});
    });

    test('a partial multi-key answer earns the scheme marks and fills '
        'partial', () {
      // Three keys, two chosen: +2 (not +3; +3 is only three of four).
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[1, 2]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0, 2]),
        }),
      );

      expect(result.rawScore, 2);
      expect(result.correct, 0);
      expect(result.wrong, 1);
      final question = result.perQuestion.single;
      expect(question.marks, 2);
      expect(question.partial, 2);
      expect(question.correct, isFalse);
    });

    test('a wrong option in a multi-key answer earns no partial marks', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[1]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0, 2]),
        }),
      );

      expect(result.rawScore, -1);
      expect(result.perQuestion.single.marks, -1);
      expect(result.perQuestion.single.partial, 0);
    });

    test('three of four keys earns +3', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[1, 2, 3]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0, 1, 2]),
        }),
      );

      expect(result.rawScore, 3);
      expect(result.perQuestion.single.marks, 3);
      expect(result.perQuestion.single.partial, 3);
    });

    test('a partial award survives resultsJson', () {
      final paper = _paper([
        _multiMcq(key: 0, extraKeys: const <int>[1, 2]),
      ]);
      final result = grade(
        paper,
        AnswerSheet(<int, Answer>{
          0: Answer.multi(<int>[0]),
        }),
      );
      final restored = OmrResult.fromJson(result.toJson());

      expect(restored.rawScore, 1);
      expect(restored.perQuestion.single.marks, 1);
      expect(restored.perQuestion.single.partial, 1);
    });
  });

  group('dropped-question NEET rule', () {
    test(
      'a paper-flagged dropped question awards +4 to an unattempted one',
      () {
        final paper = _paper([
          _mcq(key: 0),
          _mcq(key: 1),
          _mcq(key: 2),
          _mcq(key: 3, dropped: true),
        ]);

        // q0 correct, q1 wrong, q2 correct, q3 dropped and unattempted.
        final result = grade(paper, _sheet(<int, int>{0: 0, 1: 0, 2: 2}));

        expect(result.rawScore, 4 - 1 + 4 + 4);
        expect(result.correct, 3);
        expect(result.wrong, 1);
        expect(result.unattempted, 0);
        expect(result.droppedAwarded, 1);
        expect(result.perQuestion[3].dropped, isTrue);
        expect(result.perQuestion[3].correct, isTrue);
        expect(result.perQuestion[3].given, isNull);
        expect(result.perQuestion[3].marks, 4);
      },
    );

    test('droppedIndexes from the caller behaves like the paper flag', () {
      final paper = _paper([
        _mcq(key: 0),
        _mcq(key: 1),
        _mcq(key: 2),
        _mcq(key: 3),
      ]);

      final result = grade(
        paper,
        _sheet(<int, int>{0: 0, 1: 0, 2: 2}),
        droppedIndexes: <int>{3},
      );

      expect(result.rawScore, 11);
      expect(result.correct, 3);
      expect(result.wrong, 1);
      expect(result.droppedAwarded, 1);
      expect(result.perQuestion[3].dropped, isTrue);
    });

    test('dropped +4 survives an otherwise all-wrong sheet', () {
      final paper = _paper([
        _mcq(key: 0),
        _mcq(key: 1),
        _mcq(key: 2),
        _mcq(key: 3, dropped: true),
      ]);

      // Three wrong answers (-3) plus the dropped award (+4).
      final result = grade(paper, _sheet(<int, int>{0: 1, 1: 2, 2: 3, 3: 0}));

      expect(result.rawScore, 1);
      expect(result.wrong, 3);
      expect(result.droppedAwarded, 1);
      expect(result.correct, 1);
    });

    test('max stays 720 with one dropped question and a perfect sheet', () {
      final questions = <PaperQuestion>[
        _mcq(key: 0, dropped: true),
        for (var i = 1; i < 180; i++) _mcq(key: i % 4),
      ];
      final answers = <int, int>{for (var i = 0; i < 180; i++) i: i % 4};

      final result = grade(_paper(questions), _sheet(answers));

      expect(result.rawScore, 720);
      expect(result.maxScore, 720);
      expect(result.correct, 180);
      expect(result.droppedAwarded, 1);
    });
  });

  test('marked-for-review keeps a bubbled answer and hides an empty one', () {
    final paper = _paper([_mcq(key: 1), _mcq(key: 1)]);
    final sheet = AnswerSheet(<int, Answer>{
      0: const Answer.markedForReview(option: 1),
      1: const Answer.markedForReview(),
    });

    final result = grade(paper, sheet);

    expect(result.rawScore, 4);
    expect(result.correct, 1);
    expect(result.unattempted, 1);
    expect(sheet.answeredCount, 1);
    expect(sheet.markedForReviewIndexes, unorderedEquals(<int>[0, 1]));
  });

  test('chapter breakdown reconciles with the overall result', () {
    final paper = _paper([
      _mcq(key: 0, chapter: 'a'),
      _mcq(key: 1, chapter: 'a'),
      _mcq(key: 2, chapter: 'b'),
      _mcq(key: 3, chapter: 'c', dropped: true),
    ]);

    final result = grade(paper, _sheet(<int, int>{0: 0, 1: 3, 2: 2}));

    int sum(int Function(ChapterBreakdown) pick) => result
        .chapterBreakdown
        .values
        .fold<int>(0, (total, c) => total + pick(c));

    expect(sum((c) => c.marks), result.rawScore);
    expect(sum((c) => c.correct), result.correct);
    expect(sum((c) => c.wrong), result.wrong);
    expect(sum((c) => c.unattempted), result.unattempted);
    expect(sum((c) => c.dropped), result.droppedAwarded);
    expect(sum((c) => c.questions), result.totalQuestions);

    final chapterA = result.chapterBreakdown['a']!;
    expect(chapterA.questions, 2);
    expect(chapterA.correct, 1);
    expect(chapterA.wrong, 1);
    expect(result.chapterBreakdown['c']!.dropped, 1);
    expect(result.chapterBreakdown['c']!.marks, 4);
  });

  test('OmrResult JSON round-trips through the Attempts resultsJson shape', () {
    final paper = _paper([
      _mcq(key: 0, chapter: 'a'),
      _mcq(key: 1, chapter: 'b', dropped: true),
    ]);
    final result = grade(paper, _sheet(<int, int>{0: 0, 1: 3}));

    final decoded =
        jsonDecode(jsonEncode(result.toJson())) as Map<String, dynamic>;
    final restored = OmrResult.fromJson(Map<String, Object?>.from(decoded));

    expect(restored.rawScore, result.rawScore);
    expect(restored.maxScore, result.maxScore);
    expect(restored.correct, result.correct);
    expect(restored.wrong, result.wrong);
    expect(restored.droppedAwarded, result.droppedAwarded);
    expect(restored.perQuestion.length, 2);
    expect(restored.perQuestion[1].dropped, isTrue);
    expect(restored.chapterBreakdown['a']!.marks, 4);
    expect(restored.chapterBreakdown['b']!.dropped, 1);
  });

  test('QuestionResult JSON round-trips the partial slot', () {
    const result = QuestionResult(
      index: 3,
      correct: true,
      given: 2,
      expected: 1,
      dropped: false,
      marks: 4,
      partial: 2,
      syllabusItemId: 'phy-chapter-1',
    );

    final restored = QuestionResult.fromJson(result.toJson());

    expect(restored.index, 3);
    expect(restored.correct, isTrue);
    expect(restored.given, 2);
    expect(restored.expected, 1);
    expect(restored.marks, 4);
    expect(restored.partial, 2);
    expect(restored.syllabusItemId, 'phy-chapter-1');
  });

  test('a multi-key result round-trips given and expected sets', () {
    const result = QuestionResult(
      index: 0,
      correct: true,
      given: 0,
      expected: 0,
      givenKeys: <int>[0, 2],
      expectedKeys: <int>[0, 2],
      dropped: false,
      marks: 4,
      syllabusItemId: 'phy-chapter-1',
    );

    final restored = QuestionResult.fromJson(result.toJson());

    expect(restored.givenKeys, <int>[0, 2]);
    expect(restored.expectedKeys, <int>[0, 2]);
  });

  test('a stored result without key sets reads the legacy singles', () {
    final restored = QuestionResult.fromJson(<String, Object?>{
      'index': 0,
      'given': 2,
      'expected': 1,
      'marks': 4,
    });

    expect(restored.givenKeys, <int>[2]);
    expect(restored.expectedKeys, <int>[1]);
  });

  test('a stored result without partial reads it as zero', () {
    final restored = QuestionResult.fromJson(<String, Object?>{
      'index': 0,
      'marks': 4,
    });
    expect(restored.partial, 0);
  });

  test('a graded multi-key result round-trips through resultsJson', () {
    final paper = _paper([
      _multiMcq(key: 0, extraKeys: const <int>[2]),
    ]);
    final result = grade(
      paper,
      AnswerSheet(<int, Answer>{
        0: Answer.multi(<int>[0, 2]),
      }),
    );

    final restored = OmrResult.fromJson(result.toJson());

    expect(restored.rawScore, 4);
    expect(restored.perQuestion.single.correct, isTrue);
    expect(restored.perQuestion.single.partial, 0);
  });

  test('per-question time is stored and round-trips through JSON', () {
    final paper = _paper([_mcq(key: 0), _mcq(key: 1)]);
    final result = grade(
      paper,
      _sheet(<int, int>{0: 0}),
      timeSpentMs: const <int, int>{0: 42000, 1: 7000},
    );

    expect(result.perQuestion[0].timeSpentMs, 42000);
    expect(result.perQuestion[1].timeSpentMs, 7000);

    final restored = OmrResult.fromJson(result.toJson());
    expect(restored.perQuestion[0].timeSpentMs, 42000);
    expect(restored.perQuestion[1].timeSpentMs, 7000);
  });

  test('a result stored without per-question time reads as zero', () {
    // Results saved by older builds predate the field: zero, not a guess.
    final restored = OmrResult.fromJson(<String, Object?>{
      'per_question': <Map<String, Object?>>[
        <String, Object?>{'index': 0, 'marks': 4},
      ],
    });
    expect(restored.perQuestion.single.timeSpentMs, 0);
  });

  test('AnswerSheet with/without answer helpers', () {
    final sheet = AnswerSheet()
        .withAnswer(0, const Answer.mcq(2))
        .withAnswer(1, const Answer.markedForReview(option: 3));

    expect(sheet.answeredCount, 2);
    expect(sheet.selectedOption(0), 2);
    expect(sheet.isMarkedForReview(1), isTrue);

    final cleared = sheet.withoutAnswer(0);
    expect(cleared.answerFor(0), isNull);
    expect(sheet.answerFor(0), isNotNull);
  });
}
