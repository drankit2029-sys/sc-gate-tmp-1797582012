/// Every question format the product names, mapped onto the answering
/// mechanism that renders and grades it.
///
/// The mechanism is the engineering unit (input widget + grader); a format
/// is the exam-facing shape shown in filters, reports and authoring tools.
/// Several formats share a mechanism on purpose - a JEE "match the
/// following" and a classification table are both a mapping - but each
/// format is a distinct authoring shape with its own instructions and
/// grading rules inside that mechanism.
///
/// Formats whose mechanism is not implemented yet are listed deliberately:
/// the taxonomy is the plan, and the app must only offer what the bank can
/// actually grade ([implementedMechanisms]).
library;

import 'question.dart';

/// How an answer is entered and graded. One mechanism may serve many
/// formats.
enum AnswerMechanism {
  /// Pick keyed options: one, several, or a fixed assertion-reason key.
  option('OPTION'),

  /// Type a number (integer, decimal, fraction, range, ...).
  numeric('NUMERIC'),

  /// Map rows to columns.
  matrix('MATRIX'),

  /// Put items in an order.
  ordering('ORDERING'),

  /// Type free text, graded by a normalising comparator.
  text('TEXT'),

  /// Mark each statement true/false in a grid.
  statementGrid('STATEMENT_GRID'),

  /// A shared passage with child questions.
  passage('PASSAGE');

  const AnswerMechanism(this.code);

  final String code;
}

/// The mechanisms the current app can grade end to end.
///
/// Kept next to the taxonomy so a new mechanism is added here in the same
/// change that ships its input widget and grader.
const Set<AnswerMechanism> implementedMechanisms = <AnswerMechanism>{
  AnswerMechanism.option,
  AnswerMechanism.numeric,
  AnswerMechanism.matrix,
  AnswerMechanism.passage,
};

/// Named question formats, one per authoring shape the bank can hold.
///
/// Codes are stable strings stored in packs and reports; never rename one
/// (the question bank and analytics key on them). Add new values at the
/// end.
enum QuestionFormat {
  // --- option mechanism ---------------------------------------------------
  mcqSingle('MCQ_SINGLE', AnswerMechanism.option),
  mcqMulti('MCQ_MULTI', AnswerMechanism.option),
  assertionReason('ASSERTION_REASON', AnswerMechanism.option),
  statementCombination('STATEMENT_COMBINATION', AnswerMechanism.option),
  trueFalseSingle('TRUE_FALSE_SINGLE', AnswerMechanism.option),
  oddOneOut('ODD_ONE_OUT', AnswerMechanism.option),
  bestMatch('BEST_MATCH', AnswerMechanism.option),
  causeEffect('CAUSE_EFFECT', AnswerMechanism.option),
  diagramBased('DIAGRAM_BASED', AnswerMechanism.option),
  dataInterpretation('DATA_INTERPRETATION', AnswerMechanism.option),
  graphReading('GRAPH_READING', AnswerMechanism.option),
  experimentBased('EXPERIMENT_BASED', AnswerMechanism.option),
  reactionProduct('REACTION_PRODUCT', AnswerMechanism.option),
  sequenceNext('SEQUENCE_NEXT', AnswerMechanism.option),
  definitionPick('DEFINITION_PICK', AnswerMechanism.option),
  numericalMcq('NUMERICAL_MCQ', AnswerMechanism.option),
  unitMcq('UNIT_MCQ', AnswerMechanism.option),
  dimensionMcq('DIMENSION_MCQ', AnswerMechanism.option),
  significantFiguresMcq('SIGNIFICANT_FIGURES_MCQ', AnswerMechanism.option),
  errorAnalysisMcq('ERROR_ANALYSIS_MCQ', AnswerMechanism.option),
  pedigreeBased('PEDIGREE_BASED', AnswerMechanism.option),
  inheritanceCross('INHERITANCE_CROSS', AnswerMechanism.option),
  chronologyMcq('CHRONOLOGY_MCQ', AnswerMechanism.option),
  classificationMcq('CLASSIFICATION_MCQ', AnswerMechanism.option),
  exceptionMcq('EXCEPTION_MCQ', AnswerMechanism.option),
  limitMcq('LIMIT_MCQ', AnswerMechanism.option),
  graphSketch('GRAPH_SKETCH', AnswerMechanism.option),
  vectorMcq('VECTOR_MCQ', AnswerMechanism.option),
  mapBased('MAP_BASED', AnswerMechanism.option),
  labelledDiagramMcq('LABELLED_DIAGRAM_MCQ', AnswerMechanism.option),

  // --- numeric mechanism --------------------------------------------------
  numInt('NUM_INT', AnswerMechanism.numeric),
  numDecimal('NUM_DECIMAL', AnswerMechanism.numeric),
  numSignificantFigures('NUM_SIGNIFICANT_FIGURES', AnswerMechanism.numeric),
  numUnitAware('NUM_UNIT_AWARE', AnswerMechanism.numeric),
  numRange('NUM_RANGE', AnswerMechanism.numeric),
  numFraction('NUM_FRACTION', AnswerMechanism.numeric),
  numScientific('NUM_SCIENTIFIC', AnswerMechanism.numeric),

  // --- matrix mechanism ---------------------------------------------------
  matrixMatch('MATRIX_MATCH', AnswerMechanism.matrix),
  matrixMatchMulti('MATRIX_MATCH_MULTI', AnswerMechanism.matrix),
  matchListCombination('MATCH_LIST_COMBINATION', AnswerMechanism.matrix),

  // --- ordering mechanism -------------------------------------------------
  sequenceOrder('SEQUENCE_ORDER', AnswerMechanism.ordering),
  rankByValue('RANK_BY_VALUE', AnswerMechanism.ordering),
  stepOrdering('STEP_ORDERING', AnswerMechanism.ordering),

  // --- text mechanism -----------------------------------------------------
  clozeFill('CLOZE_FILL', AnswerMechanism.text),
  shortAnswer('SHORT_ANSWER', AnswerMechanism.text),
  chemicalEquation('CHEMICAL_EQUATION', AnswerMechanism.text),
  nameTheStructure('NAME_THE_STRUCTURE', AnswerMechanism.text),

  // --- statement grid mechanism -------------------------------------------
  statementGrid('STATEMENT_GRID', AnswerMechanism.statementGrid),
  multiTrueCount('MULTI_TRUE_COUNT', AnswerMechanism.statementGrid),

  // --- passage mechanism --------------------------------------------------
  paragraph('PARAGRAPH', AnswerMechanism.passage),
  caseStudy('CASE_STUDY', AnswerMechanism.passage),
  diagramLabelSet('DIAGRAM_LABEL_SET', AnswerMechanism.passage),

  // --- learning formats ---------------------------------------------------
  flashcard('FLASHCARD', AnswerMechanism.option),
  conceptMap('CONCEPT_MAP', AnswerMechanism.matrix);

  const QuestionFormat(this.code, this.mechanism);

  /// Stable storage/report code, e.g. `MATRIX_MATCH`.
  final String code;

  /// The input widget + grader this format uses.
  final AnswerMechanism mechanism;

  /// Human label derived from the code: `MATRIX_MATCH` -> `Matrix match`.
  String get label {
    final words = code.toLowerCase().split('_');
    final first = words.first;
    return [
      first[0].toUpperCase() + first.substring(1),
      ...words.skip(1),
    ].join(' ');
  }

  /// The format a row of [type] is shown as when it carries no more specific
  /// format code.
  static QuestionFormat defaultForType(QuestionType type) => switch (type) {
    QuestionType.mcqSingle => mcqSingle,
    QuestionType.mcqMulti => mcqMulti,
    QuestionType.numInt => numInt,
    QuestionType.numDecimal => numDecimal,
    QuestionType.matrixMatch => matrixMatch,
    QuestionType.assertionReason => assertionReason,
    QuestionType.paragraph => paragraph,
    QuestionType.ordering => sequenceOrder,
    QuestionType.statementGrid => statementGrid,
    QuestionType.textEntry => shortAnswer,
  };

  /// Case-insensitive lookup by [code]; null when unknown.
  static QuestionFormat? fromCode(String? code) {
    if (code == null) return null;
    for (final format in values) {
      if (format.code == code) return format;
    }
    return null;
  }

  /// Every format graded by [mechanism].
  static List<QuestionFormat> withMechanism(AnswerMechanism mechanism) =>
      values.where((format) => format.mechanism == mechanism).toList();
}
