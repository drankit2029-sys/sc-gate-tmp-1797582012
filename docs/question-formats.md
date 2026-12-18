# Question formats and answer mechanisms

The product names 54 question formats, but only a handful of *answering
mechanisms* grade them. Formats are the exam-facing shapes (filters, reports,
authoring); mechanisms are the input widget plus grader. Keeping the two
separate is what makes breadth affordable: a new format can ship without a new
grader, and a new grader lifts every format that shares it.

Code: `lib/core/question/question_format.dart` (`QuestionFormat`,
`AnswerMechanism`, `implementedMechanisms`).

## Mechanisms

| mechanism | answer model | status |
|---|---|---|
| OPTION | keyed options, one or several | shipped |
| NUMERIC | typed number (+ tolerance) | shipped |
| MATRIX | row -> columns mapping | shipped |
| PASSAGE | shared passage with child questions | shipped |
| ORDERING | arrange items in a sequence | shipped |
| TEXT | normalised free-text comparator | core done, input pending |
| STATEMENT_GRID | per-statement true/false marks | core done, input pending |

`implementedMechanisms` lists what the app can grade end to end; a format
whose mechanism is not in it must not be offered in practice or tests.

## Formats by mechanism

- OPTION (30): MCQ_SINGLE, MCQ_MULTI, ASSERTION_REASON,
  STATEMENT_COMBINATION, TRUE_FALSE_SINGLE, ODD_ONE_OUT, BEST_MATCH,
  CAUSE_EFFECT, DIAGRAM_BASED, DATA_INTERPRETATION, GRAPH_READING,
  EXPERIMENT_BASED, REACTION_PRODUCT, SEQUENCE_NEXT, DEFINITION_PICK,
  NUMERICAL_MCQ, UNIT_MCQ, DIMENSION_MCQ, SIGNIFICANT_FIGURES_MCQ,
  ERROR_ANALYSIS_MCQ, PEDIGREE_BASED, INHERITANCE_CROSS, CHRONOLOGY_MCQ,
  CLASSIFICATION_MCQ, EXCEPTION_MCQ, LIMIT_MCQ, GRAPH_SKETCH, VECTOR_MCQ,
  MAP_BASED, LABELLED_DIAGRAM_MCQ, FLASHCARD.
- NUMERIC (7): NUM_INT, NUM_DECIMAL, NUM_SIGNIFICANT_FIGURES, NUM_UNIT_AWARE,
  NUM_RANGE, NUM_FRACTION, NUM_SCIENTIFIC.
- MATRIX (4): MATRIX_MATCH, MATRIX_MATCH_MULTI, MATCH_LIST_COMBINATION,
  CONCEPT_MAP.
- ORDERING (3): SEQUENCE_ORDER, RANK_BY_VALUE, STEP_ORDERING.
- TEXT (4): CLOZE_FILL, SHORT_ANSWER, CHEMICAL_EQUATION, NAME_THE_STRUCTURE.
- STATEMENT_GRID (2): STATEMENT_GRID, MULTI_TRUE_COUNT.
- PASSAGE (3): PARAGRAPH, CASE_STUDY, DIAGRAM_LABEL_SET.

## Rules

- Codes are stable strings; never rename one (analytics and stored attempts
  key on them). Append new values at the end of the enum.
- A question row without an explicit format code takes
  `QuestionFormat.defaultForType(type)`.
- Every format's mechanism must match its stored `QuestionType` (checked by
  the pack validator once packs carry the field).
- New mechanisms ship with: input widget, grader, unit tests, a validator
  rule, and at least one generated or authored question.

## Rollout plan

1. (done) Core taxonomy + tests.
2. Persist `formatCode` on questions (pack JSON, parser, schema column) and
   validate it; the audit reports per-format coverage.
3. ORDERING mechanism end to end (closest to OPTION: reuse option UI with an
   ordered selection), then STATEMENT_GRID, then TEXT.
4. Author formats per chapter alongside the per-type coverage work.
