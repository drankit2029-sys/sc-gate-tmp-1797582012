// Exact-total tests for JEE (Main) grading (M5b gate) using the shared M5a
// engine: 75Q / 300, +4/-1 in both sections, Section-B integer answers and the
// dropped-question award for numeric and MCQ questions.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

PaperQuestion _mcq(
  int key, {
  String chapter = 'phy-chapter',
  bool dropped = false,
}) {
  return PaperQuestion(
    correctKey: key,
    syllabusItemId: chapter,
    options: const <String>['A', 'B', 'C', 'D'],
    droppedOrMultiCorrect: dropped,
  );
}

PaperQuestion _numeric(
  int key, {
  String chapter = 'math-chapter',
  bool dropped = false,
}) {
  return PaperQuestion(
    correctKey: key,
    syllabusItemId: chapter,
    droppedOrMultiCorrect: dropped,
  );
}

PaperImport _jeePaper(List<PaperQuestion> questions) {
  return PaperImport(
    paperId: 'jee-paper-1',
    sourceLabel: 'JEE Mock',
    examConfig: ExamConfigs.jeeMain,
    sittingLabel: 'Session 1',
    durationMin: 180,
    questions: questions,
    marks: Marks.standard,
  );
}

/// 60 MCQ (Section A) then 15 integer (Section B), the fixture's shape.
List<PaperQuestion> _fullPaper() => <PaperQuestion>[
  for (var i = 0; i < 60; i++) _mcq(i % 4, chapter: 'phy-$i'),
  for (var i = 0; i < 15; i++) _numeric(i, chapter: 'math-$i'),
];

Map<int, Answer> _allCorrect() => <int, Answer>{
  for (var i = 0; i < 60; i++) i: Answer.mcq(i % 4),
  for (var i = 0; i < 15; i++) 60 + i: Answer.numeric(i),
};

Map<int, Answer> _allWrong() => <int, Answer>{
  for (var i = 0; i < 60; i++) i: Answer.mcq((i % 4 + 1) % 4),
  for (var i = 0; i < 15; i++) 60 + i: Answer.numeric(i + 1),
};

void main() {
  test('all correct on a 75-question JEE paper = 300', () {
    final result = grade(_jeePaper(_fullPaper()), AnswerSheet(_allCorrect()));

    expect(result.rawScore, 300);
    expect(result.maxScore, 300);
    expect(result.correct, 75);
    expect(result.wrong, 0);
    expect(result.unattempted, 0);
    expect(result.droppedAwarded, 0);
    expect(result.scoreLabel, '300 / 300');
  });

  test('all wrong on a 75-question JEE paper = -75', () {
    final result = grade(_jeePaper(_fullPaper()), AnswerSheet(_allWrong()));

    expect(result.rawScore, -75);
    expect(result.maxScore, 300);
    expect(result.correct, 0);
    expect(result.wrong, 75);
    expect(result.unattempted, 0);
  });

  test('one numeric correct + one MCQ wrong + rest blank = 3', () {
    final sheet = AnswerSheet(<int, Answer>{
      0: const Answer.mcq(1), // Q1 key is 0: wrong, -1
      60: const Answer.numeric(0), // Q61 key is 0: correct, +4
    });

    final result = grade(_jeePaper(_fullPaper()), sheet);

    expect(result.rawScore, 3);
    expect(result.correct, 1);
    expect(result.wrong, 1);
    expect(result.unattempted, 73);
    expect(result.perQuestion[60].given, 0);
    expect(result.perQuestion[60].expected, 0);
    expect(result.perQuestion[60].correct, isTrue);
  });

  test('a dropped numeric awards +4 to an unattempted candidate', () {
    final questions = _fullPaper();
    questions[74] = _numeric(5, dropped: true);

    final result = grade(_jeePaper(questions), AnswerSheet());

    expect(result.rawScore, 4);
    expect(result.maxScore, 300);
    expect(result.correct, 1);
    expect(result.wrong, 0);
    expect(result.unattempted, 74);
    expect(result.droppedAwarded, 1);
    expect(result.perQuestion[74].dropped, isTrue);
    expect(result.perQuestion[74].given, isNull);
    expect(result.perQuestion[74].marks, 4);
  });

  test('a dropped numeric still awards +4 when a wrong value is entered', () {
    final questions = _fullPaper();
    questions[74] = _numeric(5, dropped: true);

    final result = grade(
      _jeePaper(questions),
      AnswerSheet(<int, Answer>{74: const Answer.numeric(9)}),
    );

    expect(result.rawScore, 4);
    expect(result.wrong, 0);
    expect(result.droppedAwarded, 1);
  });

  test('a dropped MCQ awards +4 to all, whatever was bubbled', () {
    final questions = _fullPaper();
    questions[59] = _mcq(3, dropped: true);

    final blank = grade(_jeePaper(questions), AnswerSheet());
    expect(blank.rawScore, 4);
    expect(blank.droppedAwarded, 1);
    expect(blank.unattempted, 74);

    final wrong = grade(
      _jeePaper(questions),
      AnswerSheet(<int, Answer>{59: const Answer.mcq(0)}),
    );
    expect(wrong.rawScore, 4);
    expect(wrong.wrong, 0);
    expect(wrong.droppedAwarded, 1);
  });

  test('numeric per-question results round-trip through resultsJson', () {
    final result = grade(
      _jeePaper(_fullPaper()),
      AnswerSheet(<int, Answer>{60: const Answer.numeric(3)}),
    );

    final restored = OmrResult.fromJson(result.toJson());

    expect(restored.rawScore, -1);
    expect(restored.perQuestion[60].given, 3);
    expect(restored.perQuestion[60].expected, 0);
    expect(restored.maxScore, 300);

    // The numeric flag survives so labels show raw integers, not options
    // (round 30 panel: the vault card showed entered+1 for JEE numerics).
    expect(restored.perQuestion[60].numeric, isTrue);
    expect(restored.perQuestion[60].answerLabel(3), '3');
    expect(restored.perQuestion[0].numeric, isFalse);
    expect(restored.perQuestion[0].answerLabel(2), 'option 3');
  });
}
