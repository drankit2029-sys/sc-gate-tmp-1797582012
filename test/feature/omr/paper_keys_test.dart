// Stored answer-key edits: the raw paper JSON a resumed attempt re-imports
// does not contain them, so they are persisted separately.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/paper_keys.dart';

const PaperImport _paper = PaperImport(
  paperId: 'p',
  sourceLabel: 'S',
  examConfig: 'neet-2025/26',
  sittingLabel: 'S',
  durationMin: 10,
  marks: Marks.standard,
  questions: [
    PaperQuestion(correctKey: 0, syllabusItemId: 'phy-04-laws-of-motion'),
    PaperQuestion(correctKey: -1, syllabusItemId: 'chem-06-equilibrium'),
  ],
);

List<int> _keys(PaperImport paper) => [
  for (final question in paper.questions) question.correctKey,
];

void main() {
  test('round-trips every key, including a missing one', () {
    expect(_keys(applyPaperKeys(_paper, encodePaperKeys(_paper))), [0, -1]);
  });

  test('a corrected key replaces the imported one', () {
    expect(_keys(applyPaperKeys(_paper, '[2, 1]')), [2, 1]);
  });

  test('anything unreadable or mismatched is ignored', () {
    for (final stored in <String?>[
      '[1]',
      '{not json',
      '["a"]',
      '[1, 2, 3]',
      null,
    ]) {
      expect(_keys(applyPaperKeys(_paper, stored)), [0, -1], reason: '$stored');
    }
  });

  test('the settings key is per paper', () {
    expect(paperKeysSetting('p1'), isNot(paperKeysSetting('p2')));
  });
}
