/// Builds full exam-pattern mock papers from the local question bank.
///
/// Pure Dart: sampling, seeded determinism and the honesty of short sections
/// are unit-testable without Flutter. The paper is then handed to the existing
/// OMR/JEE attempt engine - this file never grades or persists.
///
/// Technique (brief: full-mock-brief.md): retrieval practice under exam
/// conditions (full timing, negative marking), the strongest testing-effect
/// evidence the app can produce.
library;

import 'dart:math';

import '../import/paper_import.dart' show ExamConfigs;
import '../question/question.dart';

/// One section of a mock paper (e.g. NEET Physics, 45 questions).
final class MockSectionSpec {
  const MockSectionSpec({
    required this.name,
    required this.subject,
    required this.count,
    this.types,
  });

  final String name;

  /// Syllabus subject code the section draws from ('PHYSICS', ...).
  final String subject;
  final int count;

  /// Allowed question types; null accepts every type.
  final Set<QuestionType>? types;
}

/// A full paper shape (counts, timing, marking).
final class MockPattern {
  const MockPattern({
    required this.id,
    required this.label,
    required this.examConfig,
    required this.duration,
    required this.sections,
  });

  final String id;
  final String label;

  /// Exam config id the attempt engine already knows.
  final String examConfig;
  final Duration duration;
  final List<MockSectionSpec> sections;
}

/// NEET (UG) asks single-correct MCQs only - assertion-reason is asked in
/// that same single-correct shape, while multi-correct and matrix-match are
/// JEE Advanced formats it never uses (r89 product-completeness panel).
const Set<QuestionType> neetMcqTypes = {
  QuestionType.mcqSingle,
  QuestionType.assertionReason,
};

/// JEE Main asks single-correct MCQs (its other section is numeric).
const Set<QuestionType> jeeMainMcqTypes = {QuestionType.mcqSingle};

/// NEET (UG): 180 questions, 720 marks, 180 minutes, four 45-question
/// sections, all MCQ.
///
/// Duration from the NEET (UG) 2026 Information Bulletin ("Duration of
/// Examination: 180 minutes (03 hours)"): the 200-minute figure was wrong.
const MockPattern neetPattern = MockPattern(
  id: 'mock-neet-2025',
  label: 'NEET full mock',
  examConfig: 'neet-2025/26',
  duration: Duration(minutes: 180),
  sections: [
    MockSectionSpec(
      name: 'Physics',
      subject: 'PHYSICS',
      count: 45,
      types: neetMcqTypes,
    ),
    MockSectionSpec(
      name: 'Chemistry',
      subject: 'CHEMISTRY',
      count: 45,
      types: neetMcqTypes,
    ),
    MockSectionSpec(
      name: 'Botany',
      subject: 'BOTANY',
      count: 45,
      types: neetMcqTypes,
    ),
    MockSectionSpec(
      name: 'Zoology',
      subject: 'ZOOLOGY',
      count: 45,
      types: neetMcqTypes,
    ),
  ],
);

/// JEE Main: 75 questions, 300 marks, 180 minutes; per subject 20 MCQ +
/// 5 numerical-value.
const MockPattern jeeMainPattern = MockPattern(
  id: 'mock-jee-main-2025',
  label: 'JEE Main full mock',
  examConfig: ExamConfigs.jeeMain,
  duration: Duration(minutes: 180),
  sections: [
    MockSectionSpec(
      name: 'Physics MCQ',
      subject: 'PHYSICS',
      count: 20,
      types: jeeMainMcqTypes,
    ),
    MockSectionSpec(
      name: 'Physics numeric',
      subject: 'PHYSICS',
      count: 5,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
    MockSectionSpec(
      name: 'Chemistry MCQ',
      subject: 'CHEMISTRY',
      count: 20,
      types: jeeMainMcqTypes,
    ),
    MockSectionSpec(
      name: 'Chemistry numeric',
      subject: 'CHEMISTRY',
      count: 5,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
    MockSectionSpec(
      name: 'Maths MCQ',
      subject: 'MATHEMATICS',
      count: 20,
      types: jeeMainMcqTypes,
    ),
    MockSectionSpec(
      name: 'Maths numeric',
      subject: 'MATHEMATICS',
      count: 5,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
  ],
);

/// JEE Advanced practice mock.
///
/// The official Advanced pattern changes every year (research brief §1), so
/// this is deliberately an APPROXIMATE practice shape, clearly labelled as
/// such: per subject a single-correct, a multi-correct, a numeric and a
/// matching-list section. Multi-correct items are graded by the official
/// partial-marking scheme in the attempt engine.
const MockPattern jeeAdvancedPattern = MockPattern(
  id: 'mock-jee-advanced-practice',
  label: 'JEE Advanced practice mock (approximate pattern)',
  examConfig: ExamConfigs.jeeAdvanced,
  duration: Duration(minutes: 180),
  sections: [
    MockSectionSpec(
      name: 'Physics single',
      subject: 'PHYSICS',
      count: 8,
      types: {QuestionType.mcqSingle},
    ),
    MockSectionSpec(
      name: 'Physics multi',
      subject: 'PHYSICS',
      count: 4,
      types: {QuestionType.mcqMulti},
    ),
    MockSectionSpec(
      name: 'Physics numeric',
      subject: 'PHYSICS',
      count: 4,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
    MockSectionSpec(
      name: 'Physics matching',
      subject: 'PHYSICS',
      count: 3,
      types: {QuestionType.matrixMatch},
    ),
    MockSectionSpec(
      name: 'Chemistry single',
      subject: 'CHEMISTRY',
      count: 8,
      types: {QuestionType.mcqSingle},
    ),
    MockSectionSpec(
      name: 'Chemistry multi',
      subject: 'CHEMISTRY',
      count: 4,
      types: {QuestionType.mcqMulti},
    ),
    MockSectionSpec(
      name: 'Chemistry numeric',
      subject: 'CHEMISTRY',
      count: 4,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
    MockSectionSpec(
      name: 'Chemistry matching',
      subject: 'CHEMISTRY',
      count: 3,
      types: {QuestionType.matrixMatch},
    ),
    MockSectionSpec(
      name: 'Maths single',
      subject: 'MATHEMATICS',
      count: 8,
      types: {QuestionType.mcqSingle},
    ),
    MockSectionSpec(
      name: 'Maths multi',
      subject: 'MATHEMATICS',
      count: 4,
      types: {QuestionType.mcqMulti},
    ),
    MockSectionSpec(
      name: 'Maths numeric',
      subject: 'MATHEMATICS',
      count: 4,
      types: {QuestionType.numInt, QuestionType.numDecimal},
    ),
    MockSectionSpec(
      name: 'Maths matching',
      subject: 'MATHEMATICS',
      count: 3,
      types: {QuestionType.matrixMatch},
    ),
  ],
);

/// One filled section.
final class MockSection {
  const MockSection({required this.spec, required this.questions});

  final MockSectionSpec spec;
  final List<Question> questions;

  /// How many the pattern wanted but the bank could not supply.
  int get shortfall => spec.count - questions.length;
  bool get isComplete => shortfall == 0;
}

/// A built paper.
final class MockPaper {
  const MockPaper({
    required this.pattern,
    required this.seed,
    required this.sections,
  });

  final MockPattern pattern;
  final int seed;
  final List<MockSection> sections;

  int get questionCount =>
      sections.fold(0, (sum, section) => sum + section.questions.length);

  int get shortfall =>
      sections.fold(0, (sum, section) => sum + section.shortfall);

  bool get isComplete => shortfall == 0;

  /// Every question in paper order (section by section).
  List<Question> get questions => [
    for (final section in sections) ...section.questions,
  ];
}

/// Difficulty bands the sampler spreads: easy 1-2, medium 3, hard 4-5.
const List<double> mockDifficultyMix = [0.3, 0.5, 0.2];

/// Builds a paper of [pattern] from [bank], deterministically for [seed].
///
/// Sampling is without replacement across the whole paper. A section the bank
/// cannot fill is returned short (with [MockSection.shortfall] > 0) - it is
/// never padded with another subject and a question never appears twice.
/// At most this many variants of one parametric template per paper.
const int mockPerTemplate = 2;

MockPaper buildMockPaper({
  required List<Question> bank,
  required MockPattern pattern,
  required int seed,
  bool Function(Question)? accepts,
}) {
  final random = Random(seed);
  final used = <String>{};
  final sections = <MockSection>[];

  for (final spec in pattern.sections) {
    final pool = bank.where((question) {
      if (used.contains(question.id)) return false;
      if (question.subject != spec.subject) return false;
      final types = spec.types;
      if (types != null && !types.contains(question.type)) return false;
      if (accepts != null && !accepts(question)) return false;
      return true;
    }).toList();

    // Seeded shuffle first, then a stable sort into the difficulty bands so
    // the spread is real while ties stay seed-dependent.
    pool.shuffle(random);
    // Template de-dup: the generated bank holds thousands of variants of one
    // archetype, and a paper of near-identical twins measures nothing (r89
    // product-completeness panel). At most [mockPerTemplate] per template.
    final perTemplate = <String, int>{};
    pool.retainWhere((question) {
      final template = question.templateId;
      if (template == null) return true;
      final seen = perTemplate[template] ?? 0;
      if (seen >= mockPerTemplate) return false;
      perTemplate[template] = seen + 1;
      return true;
    });
    final bands = <List<Question>>[[], [], []];
    for (final question in pool) {
      final band = question.difficulty <= 2
          ? 0
          : question.difficulty == 3
          ? 1
          : 2;
      bands[band].add(question);
    }
    final picked = <Question>[];
    for (var band = 0; band < bands.length; band++) {
      // Floor: rounded targets can sum above the section count (45 -> 46),
      // which would overfill the section. The fill step tops up any gap.
      final target = (spec.count * mockDifficultyMix[band]).floor();
      picked.addAll(bands[band].take(target));
    }
    // Belt and braces: never exceed the pattern's count.
    if (picked.length > spec.count) {
      picked.removeRange(spec.count, picked.length);
    }
    // Fill whatever the bands could not supply (or short sections) from the
    // remaining pool in shuffled order.
    if (picked.length < spec.count) {
      final chosen = picked.map((q) => q.id).toSet();
      for (final question in pool) {
        if (picked.length >= spec.count) break;
        if (chosen.contains(question.id)) continue;
        picked.add(question);
      }
    }
    // The paper order is shuffled so a section is not sorted easy-to-hard.
    picked.shuffle(random);
    used.addAll(picked.map((q) => q.id));
    sections.add(
      MockSection(spec: spec, questions: List<Question>.unmodifiable(picked)),
    );
  }

  return MockPaper(
    pattern: pattern,
    seed: seed,
    sections: List<MockSection>.unmodifiable(sections),
  );
}
