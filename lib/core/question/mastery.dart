/// Mastery bookkeeping for a topic, fed by question attempts.
///
/// Pure Dart so the rules are unit-testable: an exponentially weighted
/// moving average of the per-attempt score, a confidence that grows with
/// evidence and decays when a topic is not seen, and correct/wrong streaks
/// that targeted practice uses to find struggling topics.
library;

import 'dart:math' as math;

/// Days after which unpractised mastery halves.
///
/// Twenty-one days matches the FSRS-6 default maximum interval scale: a few
/// weeks without evidence should not leave a topic at its old strength.
const double masteryHalfLifeDays = 21;

/// [mastery] decayed exponentially since [lastSeenAt] (half-life
/// [masteryHalfLifeDays]). A null time means no evidence of staleness.
double decayedMastery(double mastery, DateTime? lastSeenAt, DateTime now) {
  if (lastSeenAt == null) return mastery;
  final days = now.difference(lastSeenAt).inMinutes / (60 * 24);
  if (days <= 0) return mastery;
  return mastery * math.pow(0.5, days / masteryHalfLifeDays).toDouble();
}

/// Snapshot of one topic's mastery.
final class MasteryState {
  const MasteryState({
    this.mastery = 0,
    this.confidence = 0,
    this.attempts = 0,
    this.correct = 0,
    this.streakCorrect = 0,
    this.streakWrong = 0,
  });

  final double mastery;
  final double confidence;
  final int attempts;
  final int correct;
  final int streakCorrect;
  final int streakWrong;

  /// True when the topic deserves targeted practice: low mastery with
  /// enough evidence, or a run of wrong answers.
  bool get isWeak => streakWrong >= 2 || (confidence >= 0.3 && mastery < 0.55);
}

/// Folds one graded attempt into [current].
///
/// [score] is the 0..1 credit for the answer (partial credit counts), and
/// [difficulty] (1..5) scales how much one answer says: a hard question is
/// stronger evidence than an easy one. The learning rate shrinks as
/// [MasteryState.attempts] grows, so mastery stabilises instead of swinging
/// on every answer.
MasteryState applyAttempt(
  MasteryState current, {
  required double score,
  required int difficulty,
  required bool correct,
}) {
  final evidence = 1 / (1 + current.attempts / 8);
  final difficultyWeight = 0.6 + 0.1 * difficulty.clamp(1, 5);
  final alpha = (0.15 + 0.25 * evidence) * difficultyWeight;
  final mastery =
      (current.mastery + alpha * (score.clamp(0, 1) - current.mastery)).clamp(
        0.0,
        1.0,
      );
  final attempts = current.attempts + 1;
  final confidence = (1 - 1 / (1 + attempts / 3)).clamp(0.0, 1.0);
  return MasteryState(
    mastery: mastery,
    confidence: confidence,
    attempts: attempts,
    correct: current.correct + (correct ? 1 : 0),
    streakCorrect: correct ? current.streakCorrect + 1 : 0,
    streakWrong: correct ? 0 : current.streakWrong + 1,
  );
}
