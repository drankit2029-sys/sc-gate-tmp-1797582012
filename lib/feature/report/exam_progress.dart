/// Exam-aware progress over the attempts recorded on this device.
///
/// NEET, JEE Main and JEE Advanced are prepared differently, so one combined
/// accuracy hides which exam is actually improving. This module groups
/// recorded practice attempts ([QuestionAttemptRow]) and mock attempts
/// ([AttemptRow]) into per-exam buckets and aggregates each bucket on its
/// own.
///
/// Pure Dart (no Flutter imports) so the rules are unit-testable. Only stored
/// rows feed the numbers: a bucket with no evidence reports zero counts and
/// null averages instead of an invented value.
library;

import '../../data/db/app_database.dart';

/// The exam an attempt was preparing for, in report order.
enum ExamBucket {
  /// NEET (UG).
  neet('NEET'),

  /// JEE (Main).
  jeeMain('JEE Main'),

  /// JEE (Advanced).
  jeeAdvanced('JEE Advanced'),

  /// A row whose stored exam label is missing or not one of the three.
  other('Other');

  const ExamBucket(this.label);

  /// Short human label used by the report screen.
  final String label;
}

/// Non-alphanumeric separators are ignored, so `JEE_MAIN`, `jee-main` and
/// `jee-main-2025/26` all normalise to the same token.
final RegExp _examSeparators = RegExp(r'[^A-Z0-9]');

/// The bucket for a stored exam label.
///
/// Accepts both vocabularies the database holds: question `exam` tags
/// (`NEET`, `JEE_MAIN`, `JEE_ADV`, possibly null or `MIXED`) and attempt
/// `examConfig` ids (`neet-2025/26`, `jee-main`, `jee-main-2025/26`). Matching
/// is by prefix on the normalised token, so a future year suffix still lands
/// in the right bucket. A bare `JEE` is ambiguous (Main or Advanced), and a
/// null/empty/unknown label carries no exam evidence: both go to
/// [ExamBucket.other] rather than being guessed into one.
ExamBucket examBucketFor(String? exam) {
  if (exam == null) return ExamBucket.other;
  final token = exam.toUpperCase().replaceAll(_examSeparators, '');
  if (token.startsWith('NEET')) return ExamBucket.neet;
  if (token.startsWith('JEEMAIN')) return ExamBucket.jeeMain;
  if (token.startsWith('JEEADV')) return ExamBucket.jeeAdvanced;
  return ExamBucket.other;
}

/// Best scored mock in one bucket: [score] out of [maxScore].
///
/// Both values are the stored ones, so the pair always reconciles with the
/// attempt row it came from.
final class MockScore {
  const MockScore({required this.score, required this.maxScore});

  /// Recorded raw score (`Attempts.rawScore`).
  final double score;

  /// Maximum marks of that same attempt (`Attempts.maxScore`).
  final double maxScore;

  /// [score] as a 0..1 share of [maxScore], or null when no maximum was
  /// recorded (a zero-max attempt is not a meaningful comparison).
  double? get fraction => maxScore > 0 ? score / maxScore : null;
}

/// Aggregated progress for one [ExamBucket].
final class ExamProgress {
  const ExamProgress({
    required this.bucket,
    required this.attempted,
    required this.correct,
    required this.averageTimePerQuestion,
    required this.wrongBySubject,
    required this.weakestChapters,
    required this.mockCount,
    required this.bestMock,
  });

  /// Which exam this aggregate covers.
  final ExamBucket bucket;

  /// Practice questions answered: one per stored `QuestionAttempts` row,
  /// right or wrong.
  final int attempted;

  /// Practice questions answered correctly.
  final int correct;

  /// [correct] / [attempted], or null with no practice attempts (0/0 is not
  /// 0% - there is no accuracy to report yet).
  double? get accuracy => attempted == 0 ? null : correct / attempted;

  /// Mean recorded time per practice question, or null when no row recorded
  /// a positive time.
  ///
  /// Rows with `timeSpentMs == 0` (the column default, i.e. no timing was
  /// captured) are excluded from the mean instead of dragging it to zero;
  /// [attempted] still counts them.
  final Duration? averageTimePerQuestion;

  /// Wrong practice answers per stored subject, most wrong first and then
  /// by subject name. Empty when nothing was answered wrong.
  final Map<String, int> wrongBySubject;

  /// Wrong practice answers per chapter id, most wrong first and then by
  /// chapter id, so the weakest chapter is first.
  ///
  /// Rows with an empty chapter id are not listed (they cannot be mapped to
  /// a chapter); their wrongness still counts in [attempted] and
  /// [wrongBySubject]. Empty when nothing was answered wrong.
  final Map<String, int> weakestChapters;

  /// Mock/paper attempts recorded for this exam, including unfinished ones.
  final int mockCount;

  /// Best scored mock, or null when no mock has a raw score yet.
  ///
  /// "Best" compares [MockScore.fraction], not raw marks: within one bucket
  /// a quick-log tally and a full paper have different maxima, so 30/40
  /// beats 500/720 even though its raw number is lower. Equal fractions are
  /// broken by the higher raw score, then the lower attempt id, so the pick
  /// does not depend on input order.
  final MockScore? bestMock;

  /// Whether any practice or mock attempt was recorded for this bucket.
  bool get hasData => attempted > 0 || mockCount > 0;
}

/// Per-exam aggregates for every [ExamBucket], in enum order.
final class ExamProgressReport {
  const ExamProgressReport(this.exams);

  /// One entry per [ExamBucket] from [summarizeExamProgress] - always four,
  /// in enum order.
  ///
  /// Entries without evidence keep zero counts and null averages; use
  /// [recorded] to skip them in the UI.
  final List<ExamProgress> exams;

  /// The buckets that actually recorded something, in report order.
  Iterable<ExamProgress> get recorded => exams.where((exam) => exam.hasData);

  /// True when no practice or mock attempt was recorded at all.
  bool get isEmpty => !exams.any((exam) => exam.hasData);
}

/// Groups [questionAttempts] and [mockAttempts] into exam buckets and
/// aggregates each one.
///
/// Practice rows feed the question counts, accuracy, timing, subject and
/// chapter tallies; mock rows feed the mock count and best score. Mock
/// per-question results are not re-counted as practice answers: they are
/// marks-based graded results (a dropped question is "correct" with awarded
/// marks) and carry no subject, so folding them into the practice accuracy
/// would misstate it. The input order never changes the output.
ExamProgressReport summarizeExamProgress({
  required List<QuestionAttemptRow> questionAttempts,
  required List<AttemptRow> mockAttempts,
}) {
  final practice = <ExamBucket, _QuestionTally>{
    for (final bucket in ExamBucket.values) bucket: _QuestionTally(),
  };
  for (final row in questionAttempts) {
    practice[examBucketFor(row.exam)]!.add(row);
  }
  final mocks = <ExamBucket, List<AttemptRow>>{
    for (final bucket in ExamBucket.values) bucket: <AttemptRow>[],
  };
  for (final row in mockAttempts) {
    mocks[examBucketFor(row.examConfig)]!.add(row);
  }
  return ExamProgressReport(
    List<ExamProgress>.unmodifiable(
      ExamBucket.values.map((bucket) {
        final tally = practice[bucket]!;
        final mockRows = mocks[bucket]!;
        return ExamProgress(
          bucket: bucket,
          attempted: tally.attempted,
          correct: tally.correct,
          averageTimePerQuestion: tally.averageTime,
          wrongBySubject: _sortedCounts(tally.wrongBySubject),
          weakestChapters: _sortedCounts(tally.wrongByChapter),
          mockCount: mockRows.length,
          bestMock: _bestMock(mockRows),
        );
      }),
    ),
  );
}

/// Mutable per-bucket practice accumulator; only [summarizeExamProgress]
/// builds the immutable [ExamProgress] from it.
final class _QuestionTally {
  int attempted = 0;
  int correct = 0;
  int timedCount = 0;
  int totalTimeMs = 0;
  final Map<String, int> wrongBySubject = <String, int>{};
  final Map<String, int> wrongByChapter = <String, int>{};

  void add(QuestionAttemptRow row) {
    attempted++;
    if (row.correct) {
      correct++;
    } else {
      wrongBySubject.update(
        row.subject,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      if (row.chapterId.isNotEmpty) {
        wrongByChapter.update(
          row.chapterId,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    if (row.timeSpentMs > 0) {
      timedCount++;
      totalTimeMs += row.timeSpentMs;
    }
  }

  Duration? get averageTime => timedCount == 0
      ? null
      : Duration(milliseconds: (totalTimeMs / timedCount).round());
}

/// Counts sorted by value descending, then key ascending, as an unmodifiable
/// map (insertion order is the documented report order).
Map<String, int> _sortedCounts(Map<String, int> counts) {
  final entries = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return Map<String, int>.unmodifiable(<String, int>{
    for (final entry in entries) entry.key: entry.value,
  });
}

/// Best scored mock among [rows], or null when none has a usable score.
///
/// A mock with no raw score is unfinished (or failed to grade), so it cannot
/// be the best. A zero maximum cannot be compared against anything.
MockScore? _bestMock(List<AttemptRow> rows) {
  AttemptRow? best;
  var bestFraction = 0.0;
  for (final row in rows) {
    final score = row.rawScore;
    if (score == null || row.maxScore <= 0) continue;
    final fraction = score / row.maxScore;
    if (best == null || _isBetterMock(row, fraction, best, bestFraction)) {
      best = row;
      bestFraction = fraction;
    }
  }
  if (best == null) return null;
  return MockScore(score: best.rawScore!, maxScore: best.maxScore);
}

/// Deterministic best-mock order: fraction, then raw score, then attempt id.
bool _isBetterMock(
  AttemptRow candidate,
  double candidateFraction,
  AttemptRow best,
  double bestFraction,
) {
  if (candidateFraction != bestFraction) {
    return candidateFraction > bestFraction;
  }
  final candidateScore = candidate.rawScore!;
  final bestScore = best.rawScore!;
  if (candidateScore != bestScore) return candidateScore > bestScore;
  return candidate.id < best.id;
}
