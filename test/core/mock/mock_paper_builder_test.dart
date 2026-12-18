// Mock paper builder: exact counts, seeded determinism, honest shortfall.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart' show ExamConfigs;
import 'package:study_companion/core/mock/mock_paper_builder.dart';
import 'package:study_companion/core/question/question.dart';

Question _q(
  String id, {
  String subject = 'PHYSICS',
  String exam = 'NEET',
  QuestionType type = QuestionType.mcqSingle,
  int difficulty = 3,
  String? templateId,
}) => Question(
  id: id,
  exam: exam,
  examMask: 4,
  subject: subject,
  chapterId: 'P-11-02',
  type: type,
  difficulty: difficulty,
  stem: 'stem $id',
  options: const [
    QuestionOption(key: 'A', text: 'a'),
    QuestionOption(key: 'B', text: 'b'),
    QuestionOption(key: 'C', text: 'c'),
    QuestionOption(key: 'D', text: 'd'),
  ],
  answer: const OptionAnswer(['A']),
  templateId: templateId,
);

List<Question> _bank({
  int perSubject = 60,
  int numericsPerSubject = 10,
  String exam = 'NEET',
}) => [
  // All five subjects: the JEE pattern has a Mathematics section.
  for (final subject in [
    'PHYSICS',
    'CHEMISTRY',
    'BOTANY',
    'ZOOLOGY',
    'MATHEMATICS',
  ])
    for (var i = 0; i < perSubject; i++)
      _q(
        '$subject-$i',
        subject: subject,
        exam: exam,
        difficulty: 1 + (i % 5),
        type: i < numericsPerSubject
            ? QuestionType.numInt
            : QuestionType.mcqSingle,
      ),
];

void main() {
  test('a NEET paper has four 45-question sections and no duplicate', () {
    final paper = buildMockPaper(
      bank: _bank(),
      pattern: neetPattern,
      seed: 7,
      accepts: (q) => q.exam == 'NEET',
    );
    expect(paper.sections, hasLength(4));
    expect(paper.sections.every((s) => s.questions.length == 45), isTrue);
    expect(paper.questionCount, 180);
    expect(paper.isComplete, isTrue);
    expect(paper.questions.map((q) => q.id).toSet(), hasLength(180));
  });

  test('the same seed rebuilds the same paper, a new seed does not', () {
    List<String> ids(int seed) => buildMockPaper(
      bank: _bank(),
      pattern: neetPattern,
      seed: seed,
    ).questions.map((q) => q.id).toList();
    expect(ids(11), ids(11));
    expect(ids(11), isNot(ids(12)));
  });

  test('a short bank is reported, never padded with another subject', () {
    final paper = buildMockPaper(
      bank: [
        for (var i = 0; i < 10; i++) _q('PHY-$i', subject: 'PHYSICS'),
        for (var i = 0; i < 5; i++) _q('CHEM-$i', subject: 'CHEMISTRY'),
      ],
      pattern: neetPattern,
      seed: 3,
    );
    expect(paper.sections[0].questions, hasLength(10));
    expect(paper.sections[0].shortfall, 35);
    expect(paper.sections[1].questions, hasLength(5));
    expect(paper.sections[2].questions, isEmpty);
    expect(paper.isComplete, isFalse);
    expect(paper.shortfall, 165);
    // Every physics slot holds a physics question.
    expect(
      paper.sections[0].questions.every((q) => q.subject == 'PHYSICS'),
      isTrue,
    );
  });

  test('the difficulty mix is spread, not whatever sorted first', () {
    // Enough items in every band that the exact targets are reachable (a
    // short band is topped up from the pool, which shifts the counts).
    final paper = buildMockPaper(
      bank: _bank(perSubject: 200),
      pattern: neetPattern,
      seed: 5,
    );
    final section = paper.sections.first.questions;
    final easy = section.where((q) => q.difficulty <= 2).length;
    final medium = section.where((q) => q.difficulty == 3).length;
    final hard = section.where((q) => q.difficulty >= 4).length;
    // Targets are floored (13/22/9 = 44) and the last slot is filled from
    // the pool, so every band sits within one of its share.
    expect(easy, inInclusiveRange(13, 14));
    expect(medium, inInclusiveRange(22, 24));
    expect(hard, inInclusiveRange(9, 10));
    expect(easy + medium + hard, 45);
  });

  test('JEE numeric sections only hold numeric-value types', () {
    // The saved attempt stores this config and a resume re-imports it: it
    // must be the id the import validator knows.
    expect(ExamConfigs.isKnown(jeeMainPattern.examConfig), isTrue);
    expect(jeeMainPattern.examConfig, ExamConfigs.jeeMain);
    final paper = buildMockPaper(
      bank: _bank(perSubject: 80, numericsPerSubject: 20, exam: 'JEE_MAIN'),
      pattern: jeeMainPattern,
      seed: 9,
      accepts: (q) => q.exam == 'JEE_MAIN' || q.exam == 'JEE_ADV',
    );
    expect(paper.sections, hasLength(6));
    for (final section in paper.sections.where(
      (s) => s.spec.name.endsWith('numeric'),
    )) {
      expect(section.questions, hasLength(5));
      expect(
        section.questions.every(
          (q) =>
              q.type == QuestionType.numInt ||
              q.type == QuestionType.numDecimal,
        ),
        isTrue,
      );
    }
    // MCQ sections only take single-correct MCQs, like the real paper.
    for (final section in paper.sections.where(
      (s) => s.spec.types == jeeMainMcqTypes,
    )) {
      expect(
        section.questions.every((q) => q.type == QuestionType.mcqSingle),
        isTrue,
      );
    }
    expect(paper.questionCount, 75);
  });

  test('a paper keeps at most two variants of one template', () {
    final bank = <Question>[
      for (var i = 0; i < 10; i++)
        _q('tpl-$i', templateId: 'tpl_one', difficulty: 1 + (i % 5)),
    ];
    final paper = buildMockPaper(bank: bank, pattern: neetPattern, seed: 3);
    final ids = [
      for (final section in paper.sections)
        for (final question in section.questions) question.templateId,
    ];
    expect(ids.where((t) => t == 'tpl_one').length, mockPerTemplate);
  });

  test('the JEE Advanced practice pattern covers every mechanism', () {
    expect(ExamConfigs.isKnown(jeeAdvancedPattern.examConfig), isTrue);
    final types = <QuestionType>{
      for (final section in jeeAdvancedPattern.sections) ...?section.types,
    };
    expect(
      types,
      containsAll(<QuestionType>[
        QuestionType.mcqSingle,
        QuestionType.mcqMulti,
        QuestionType.numInt,
        QuestionType.matrixMatch,
      ]),
    );
    final paper = buildMockPaper(
      bank: _bank(),
      pattern: jeeAdvancedPattern,
      seed: 5,
    );
    expect(paper.questionCount, greaterThan(0));
    expect(paper.sections, hasLength(jeeAdvancedPattern.sections.length));
  });
}
