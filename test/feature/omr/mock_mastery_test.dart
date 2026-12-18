// Mock results fold into mastery per chapter, not per question.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/omr/mock_mastery.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

QuestionResult _result({
  required int index,
  required String chapter,
  bool? correct,
  bool dropped = false,
}) => QuestionResult(
  index: index,
  correct: correct,
  given: correct == true ? 1 : 2,
  expected: 1,
  dropped: dropped,
  marks: dropped ? 0 : (correct == true ? 4 : (correct == false ? -1 : 0)),
  syllabusItemId: chapter,
);

void main() {
  test('groups by chapter and skips dropped or unknown chapters', () {
    final outcomes = chapterOutcomes([
      _result(index: 0, chapter: 'phy-04-laws-of-motion', correct: true),
      _result(index: 1, chapter: 'phy-04-laws-of-motion', correct: false),
      _result(index: 2, chapter: 'chem-06-equilibrium', correct: true),
      _result(index: 3, chapter: 'chem-06-equilibrium', dropped: true),
      _result(index: 4, chapter: ''),
    ]);
    final byChapter = {
      for (final outcome in outcomes) outcome.chapterId: outcome,
    };
    expect(byChapter, hasLength(2));
    expect(byChapter['phy-04-laws-of-motion']!.total, 2);
    expect(byChapter['phy-04-laws-of-motion']!.correct, 1);
    expect(byChapter['chem-06-equilibrium']!.total, 1);
    expect(byChapter['chem-06-equilibrium']!.correct, 1);
  });

  test('an empty attempt yields nothing', () {
    expect(chapterOutcomes(const []), isEmpty);
  });
}
