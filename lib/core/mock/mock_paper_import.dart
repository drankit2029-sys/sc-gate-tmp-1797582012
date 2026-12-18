/// Converts a built [MockPaper] into the OMR/JEE attempt engine's paper
/// model, so a full mock is graded and persisted by the SAME engine - no
/// second grading path.
///
/// Only exactly gradeable questions are accepted: an option answer (one key
/// or a multi-correct set, as in JEE Advanced) with options, or an integral
/// numeric answer. Anything else is refused loudly instead of being
/// mis-graded.
library;

import '../import/paper_import.dart';
import '../question/option_order.dart';
import '../question/question.dart';
import 'mock_paper_builder.dart';

/// Whether the attempt engine can grade [question] exactly.
bool isMockGradeable(Question question) {
  final answer = question.answer;
  if (answer is OptionAnswer) {
    return question.options.isNotEmpty && answer.keys.isNotEmpty;
  }
  if (answer is NumericAnswer) {
    final value = answer.value;
    // The OMR/JEE keypad takes digits only: a negative key can never be
    // entered, so such a question must not be sampled into a mock.
    return value.isFinite && value >= 0 && value == value.roundToDouble();
  }
  return false;
}

/// The attempt-engine paper for [paper].
///
/// Throws [ArgumentError] naming the question when the paper contains one the
/// engine cannot grade (the caller must build with [isMockGradeable] as an
/// acceptance filter).
PaperImport mockPaperToImport(MockPaper paper, {String? paperId}) {
  final questions = <PaperQuestion>[];
  for (final section in paper.sections) {
    for (final question in section.questions) {
      if (!isMockGradeable(question)) {
        throw ArgumentError.value(
          question.id,
          'paper',
          'contains a question the attempt engine cannot grade',
        );
      }
      questions.add(_paperQuestion(question));
    }
  }
  return PaperImport(
    paperId: paperId ?? '${paper.pattern.id}-${paper.seed}',
    sourceLabel: '${paper.pattern.label} (seed ${paper.seed})',
    examConfig: paper.pattern.examConfig,
    sittingLabel: 'Full mock',
    durationMin: paper.pattern.duration.inMinutes,
    marks: Marks.standard,
    questions: questions,
  );
}

PaperQuestion _paperQuestion(Question question) {
  final answer = question.answer;
  if (answer is OptionAnswer) {
    // Same stable rotation Practice shows: the authored key is A-biased, and
    // a mock in stored order would teach "always pick A". The engine grades
    // by position, so every key moves with its option.
    //
    // Multi-correct keys (JEE Advanced) are admitted too: the first key is
    // the primary one and the rest travel in extraCorrectKeys, which the
    // attempt engine already grades with the partial-marking scheme.
    final displayed = displayOptions(question);
    final correctIndexes = [
      for (final key in answer.keys)
        displayed.indexWhere((d) => d.option.key == key),
    ]..sort();
    final correctIndex = correctIndexes.first;
    return PaperQuestion(
      stemText: question.stem,
      options: [for (final d in displayed) d.option.text],
      correctKey: correctIndex,
      extraCorrectKeys: correctIndexes.skip(1).toList(),
      syllabusItemId: question.chapterId,
      explanation: question.explanation,
      solutionSteps: question.solutionSteps,
      imageAsset: question.imageAsset,
      imageCaption: question.imageCaption,
      imageAlt: question.imageAlt,
    );
  }
  final numeric = answer as NumericAnswer;
  return PaperQuestion(
    stemText: question.stem,
    correctKey: numeric.value.round(),
    syllabusItemId: question.chapterId,
    explanation: question.explanation,
    solutionSteps: question.solutionSteps,
    imageAsset: question.imageAsset,
    imageCaption: question.imageCaption,
    imageAlt: question.imageAlt,
  );
}
