/// Per-chapter mastery evidence from one graded attempt.
///
/// A mock is the strongest evidence the coach can get: 180 exam-like
/// outcomes with chapter ids. Aggregating per chapter matches what quick log
/// already does (one mastery update per chapter, not one per question), and
/// dropped questions are excluded - they award marks to everyone and say
/// nothing about the student.
library;

import 'omr_engine.dart';

/// One chapter's tally inside an attempt.
typedef ChapterOutcome = ({String chapterId, int total, int correct});

/// Groups [perQuestion] by syllabus chapter, skipping dropped questions and
/// ones without a chapter.
List<ChapterOutcome> chapterOutcomes(List<QuestionResult> perQuestion) {
  final byChapter = <String, ({int total, int correct})>{};
  for (final question in perQuestion) {
    if (question.dropped) continue;
    final chapter = question.syllabusItemId;
    if (chapter.isEmpty) continue;
    final previous = byChapter[chapter] ?? (total: 0, correct: 0);
    byChapter[chapter] = (
      total: previous.total + 1,
      correct: previous.correct + (question.correct == true ? 1 : 0),
    );
  }
  return <ChapterOutcome>[
    for (final entry in byChapter.entries)
      (
        chapterId: entry.key,
        total: entry.value.total,
        correct: entry.value.correct,
      ),
  ];
}
