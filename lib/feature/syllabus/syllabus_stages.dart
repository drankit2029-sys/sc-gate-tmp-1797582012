/// The app-internal syllabus stage vocabulary.
///
/// FEATURE_SET §1 row 5: the six stages are **app-internal labels only**, not
/// an exam fact. They exist so a student can mark how far a chapter has been
/// worked; nothing here is shown as official NEET/JEE terminology.
///
/// `Progress.stageIndex` (see `lib/data/db/app_database.dart`) stores how many
/// stages are done: 0 = not started, 6 = every stage done.
library;

/// Number of stages tracked per syllabus item.
const int syllabusStageCount = 6;

/// Stage names in order, from the first pass to the last revision.
const List<String> syllabusStageLabels = <String>[
  'Lecture',
  'NCERT',
  'PYQ',
  'Rev1',
  'Rev2',
  'Rev3',
];

/// Clamps a stored stage count to `0..syllabusStageCount`.
int clampSyllabusStage(int stageIndex) {
  if (stageIndex < 0) return 0;
  if (stageIndex > syllabusStageCount) return syllabusStageCount;
  return stageIndex;
}
