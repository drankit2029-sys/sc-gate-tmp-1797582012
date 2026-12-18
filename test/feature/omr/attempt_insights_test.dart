import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/omr/attempt_insights.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

const PaperImport _paper = PaperImport(
  paperId: 'p',
  sourceLabel: 'S',
  examConfig: 'neet-2025/26',
  sittingLabel: 'S',
  durationMin: 10,
  marks: Marks.standard,
  questions: [
    PaperQuestion(correctKey: 0, syllabusItemId: 'phy-04-laws-of-motion'),
    PaperQuestion(correctKey: 1, syllabusItemId: 'phy-04-laws-of-motion'),
    PaperQuestion(correctKey: 1, syllabusItemId: 'chem-06-equilibrium'),
  ],
);

AttemptRow _attempt(OmrResult result) => AttemptRow(
  id: 1,
  examConfig: 'neet-2025/26',
  sourceLabel: 'S',
  sittingLabel: 'S',
  kind: 'in-app',
  durationMin: 10,
  windowMin: null,
  startedAt: DateTime.utc(2026, 1, 2),
  finishedAt: DateTime.utc(2026, 1, 2),
  rawScore: result.rawScore.toDouble(),
  maxScore: result.maxScore.toDouble(),
  resultsJson: jsonEncode(result.toJson()),
  summaryJson: null,
  createdAt: DateTime.utc(2026, 1, 2),
);

AttemptRow _quickLog(Map<String, Object?> log) => AttemptRow(
  id: 2,
  examConfig: 'neet-2025/26',
  sourceLabel: 'S',
  sittingLabel: 'S',
  kind: 'quick-log',
  durationMin: 10,
  windowMin: null,
  startedAt: DateTime.utc(2026, 1, 2),
  finishedAt: DateTime.utc(2026, 1, 2),
  rawScore: null,
  maxScore: 100,
  resultsJson: null,
  summaryJson: jsonEncode(log),
  createdAt: DateTime.utc(2026, 1, 2),
);

CardRow _card({required String chapter, required String cause}) => CardRow(
  id: cause.hashCode,
  syllabusItemId: chapter,
  front: 'f',
  back: 'b',
  cardType: 'mistake',
  cause: cause,
  sourceAttemptId: null,
  imagePath: null,
  tagsJson: '[]',
  stability: null,
  difficulty: null,
  dueAt: null,
  phase: 'newCard',
  step: 0,
  scheduledDays: 0,
  reps: 0,
  lapses: 0,
  lastReview: null,
  algorithmVersion: 'FSRS-6',
  createdAt: DateTime.utc(2026, 1, 2),
  updatedAt: DateTime.utc(2026, 1, 2),
);

void main() {
  test('lost marks: a wrong answer costs 5, a skip 4, a correct 0', () {
    // Q1 wrong (-1), Q2 skipped (0), Q3 correct (+4).
    final result = grade(
      _paper,
      AnswerSheet(const {0: Answer.mcq(2), 2: Answer.mcq(1)}),
    );
    final stats = summarizeChapterCauses([_attempt(result)], const []);
    final byChapter = {for (final s in stats) s.syllabusItemId: s};
    expect(byChapter['phy-04-laws-of-motion']!.lostMarks, 9); // 5 + 4
    expect(byChapter['phy-04-laws-of-motion']!.wrongCount, 2);
    expect(byChapter.containsKey('chem-06-equilibrium'), isFalse);
  });

  test('causes come from the Vault cards, counted per chapter', () {
    final result = grade(
      _paper,
      // Both physics questions wrong; chemistry answered correctly.
      AnswerSheet(const {0: Answer.mcq(2), 1: Answer.mcq(0), 2: Answer.mcq(1)}),
    );
    final stats = summarizeChapterCauses(
      [_attempt(result)],
      [
        _card(chapter: 'phy-04-laws-of-motion', cause: 'R'),
        _card(chapter: 'phy-04-laws-of-motion', cause: 'R'),
        _card(chapter: 'phy-04-laws-of-motion', cause: 'S'),
        _card(chapter: 'chem-06-equilibrium', cause: 'A'),
      ],
    );
    final byChapter = {for (final s in stats) s.syllabusItemId: s};
    expect(byChapter['phy-04-laws-of-motion']!.causes, {'R': 2, 'S': 1});
    // Chemistry has no attempt data but its card cause still aggregates.
    expect(byChapter['chem-06-equilibrium']!.causes, {'A': 1});
    expect(byChapter['chem-06-equilibrium']!.lostMarks, 0);
  });

  test('rows sort by lost marks, then wrong count, then id', () {
    final result = grade(
      _paper,
      AnswerSheet(const {0: Answer.mcq(2), 1: Answer.mcq(0), 2: Answer.mcq(0)}),
    );
    final stats = summarizeChapterCauses([_attempt(result)], const []);
    expect(stats.first.syllabusItemId, 'phy-04-laws-of-motion');
    expect(stats.first.lostMarks, 10);
  });

  test('quick-log rows contribute wrong counts, marks and causes', () {
    final stats = summarizeChapterCauses([
      _quickLog({
        'source_label': 'Allen',
        'sitting_label': 'S1',
        'exam_config': 'neet-2025/26',
        'rows': [
          {
            'syllabus_item_id': 'phy-04-laws-of-motion',
            'attempted': 10,
            'correct': 6,
            'wrong': 4,
            'cause_counts': {'R': 3, 'S': 1},
          },
        ],
      }),
    ], const []);
    final byChapter = {for (final s in stats) s.syllabusItemId: s};
    expect(byChapter['phy-04-laws-of-motion']!.wrongCount, 4);
    expect(byChapter['phy-04-laws-of-motion']!.lostMarks, 20);
    expect(byChapter['phy-04-laws-of-motion']!.causes, {'R': 3, 'S': 1});
  });

  test('quick-log causes add to Vault card causes of the same chapter', () {
    final stats = summarizeChapterCauses(
      [
        _quickLog({
          'source_label': 'Allen',
          'sitting_label': 'S1',
          'exam_config': 'neet-2025/26',
          'rows': [
            {
              'syllabus_item_id': 'phy-04-laws-of-motion',
              'attempted': 3,
              'correct': 2,
              'wrong': 1,
              'cause_counts': {'R': 1},
            },
          ],
        }),
      ],
      [_card(chapter: 'phy-04-laws-of-motion', cause: 'R')],
    );
    final byChapter = {for (final s in stats) s.syllabusItemId: s};
    expect(byChapter['phy-04-laws-of-motion']!.causes, {'R': 2});
  });

  test('a non quick-log row without results is still ignored', () {
    final row = AttemptRow(
      id: 3,
      examConfig: 'neet-2025/26',
      sourceLabel: 'S',
      sittingLabel: 'S',
      kind: 'imported-paper',
      durationMin: 10,
      windowMin: null,
      startedAt: DateTime.utc(2026, 1, 2),
      finishedAt: null,
      rawScore: null,
      maxScore: 100,
      resultsJson: null,
      summaryJson: '{"not":"a quick log"}',
      createdAt: DateTime.utc(2026, 1, 2),
    );
    expect(summarizeChapterCauses([row], const []), isEmpty);
  });

  test('a corrupt stored result is ignored, not fatal', () {
    final row = AttemptRow(
      id: 2,
      examConfig: 'neet-2025/26',
      sourceLabel: 'S',
      sittingLabel: 'S',
      kind: 'in-app',
      durationMin: 10,
      windowMin: null,
      startedAt: DateTime.utc(2026, 1, 2),
      finishedAt: null,
      rawScore: null,
      maxScore: 8,
      resultsJson: '{not json',
      summaryJson: null,
      createdAt: DateTime.utc(2026, 1, 2),
    );
    expect(summarizeChapterCauses([row], const []), isEmpty);
  });
}
