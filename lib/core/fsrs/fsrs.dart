// FSRS-6 scheduler (pure Dart, no Flutter imports) — own-code per FEATURE_SET
// §2 row 2 / r4 §1a. Scheduler-only: no optimizer.
//
// Formula sources (fetched live, Dec 2026 cycle):
// - Wiki "The Algorithm" FSRS-6 section (defaults, same-day rule, forgetting
//   curve): https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm
// - py-fsrs fsrs/scheduler.py (DEFAULT_PARAMETERS, review flow, difficulty /
//   recall / forget updates, fuzz ranges):
//   https://github.com/open-spaced-repetition/py-fsrs
// Wiki and py-fsrs FSRS-6 defaults are identical. The wiki FSRS-6 section only
// spells out the same-day rule and forgetting curve; the recall/forget/
// difficulty updates carry over from its FSRS-4.5/5 sections at FSRS-6 weight
// indices, confirmed against py-fsrs `scheduler.py` below.
// Deviations from py-fsrs, per project spec: desired retention clamped to
// [0.85, 0.95] (py-fsrs stores it raw); fuzz draw is seeded-deterministic
// instead of unseeded `random()` (ranges/gate unchanged); non-UTC inputs are
// converted to UTC instead of raising (py-fsrs rejects naive datetimes).

import 'dart:math' as math;

/// FSRS-6 constants shared by [Scheduler] and [CardState].
abstract final class Fsrs6 {
  /// Algorithm version stored per card/preset (FEATURE_SET §2 row 2).
  static const String algorithmVersion = 'FSRS-6';

  /// Default 21 weights. Source: py-fsrs `DEFAULT_PARAMETERS` in
  /// `fsrs/scheduler.py`; identical to the wiki FSRS-6 default parameters.
  static const List<double> defaultWeights = <double>[
    0.212, 1.2931, 2.3065, 8.2956, // w0..w3: initial stability per grade
    6.4133, 0.8334, // w4, w5: initial difficulty
    3.0194, // w6: difficulty delta
    0.001, // w7: mean-reversion weight
    1.8722, 0.1666, 0.796, // w8..w10: recall stability
    1.4835, 0.0614, 0.2629, 1.6483, // w11..w14: post-lapse stability
    0.6014, 1.8729, // w15 hard penalty, w16 easy bonus
    0.5425, 0.0912, 0.0658, // w17..w19: short-term (same-day) stability
    0.1542, // w20: forgetting-curve decay
  ];

  static const double minDesiredRetention = 0.85;
  static const double maxDesiredRetention = 0.95;
  static const double defaultDesiredRetention = 0.9;

  /// py-fsrs `Scheduler(maximum_interval=36500)` default.
  static const int defaultMaximumIntervalDays = 36500;

  /// py-fsrs `STABILITY_MIN`.
  static const double stabilityMin = 0.001;

  /// Difficulty range. Source: wiki Symbol section, `D ∈ [1, 10]`.
  static const double minDifficulty = 1.0;
  static const double maxDifficulty = 10.0;
}

/// Review grade. Values 1–4 match py-fsrs `Rating` (IntEnum) and the wiki
/// Symbol section (`1: again … 4: easy`).
enum Rating {
  again,
  hard,
  good,
  easy;

  /// Grade number 1 (again) .. 4 (easy); the `G` in the FSRS formulas.
  int get grade => index + 1;

  /// Inverse of [grade]; throws [ArgumentError] outside 1..4.
  static Rating fromGrade(int grade) {
    if (grade < 1 || grade > 4) {
      throw ArgumentError.value(grade, 'grade', 'rating grade must be 1..4');
    }
    return Rating.values[grade - 1];
  }
}

/// Card lifecycle phase. `newCard` is the not-yet-reviewed state (py-fsrs
/// represents it as Learning with null stability/difficulty; kept distinct
/// here per FEATURE_SET §2 row 2's new/learning/review/relearning surface).
enum CardPhase { newCard, learning, review, relearning }

/// Immutable FSRS card memory state (the DSR state plus scheduling fields).
///
/// [stability] and [difficulty] are null until the first review. All
/// [DateTime]s are normalised to UTC. [elapsedDays] is the whole UTC days
/// between the previous review and the review that produced this state;
/// [scheduledDays] is the interval in whole days chosen at that review
/// (0 for sub-day learning steps).
class CardState {
  CardState({
    required this.cardId,
    this.phase = CardPhase.newCard,
    int? step,
    this.stability,
    this.difficulty,
    DateTime? due,
    DateTime? lastReview,
    this.elapsedDays = 0,
    this.scheduledDays = 0,
    this.reps = 0,
    this.lapses = 0,
    this.algorithmVersion = Fsrs6.algorithmVersion,
  }) : step =
           step ??
           ((phase == CardPhase.newCard || phase == CardPhase.learning)
               ? 0
               : null),
       due = (due ?? DateTime.now()).toUtc(),
       lastReview = lastReview?.toUtc();

  final int cardId;
  final CardPhase phase;

  /// Learning/relearning step index; null outside learning-like phases.
  final int? step;

  final double? stability;
  final double? difficulty;
  final DateTime due;
  final DateTime? lastReview;
  final int elapsedDays;
  final int scheduledDays;
  final int reps;

  /// Count of post-graduation `again` lapses (phase review/relearning).
  /// py-fsrs tracks no lapse count; this definition is ours (Anki-style).
  final int lapses;

  /// Algorithm that produced this state; stored per card (FEATURE_SET §2).
  final String algorithmVersion;

  bool get isNew => phase == CardPhase.newCard;

  static const Object _unset = Object();

  CardState copyWith({
    CardPhase? phase,
    Object? step = _unset,
    Object? stability = _unset,
    Object? difficulty = _unset,
    DateTime? due,
    Object? lastReview = _unset,
    int? elapsedDays,
    int? scheduledDays,
    int? reps,
    int? lapses,
    String? algorithmVersion,
  }) {
    return CardState(
      cardId: cardId,
      phase: phase ?? this.phase,
      step: identical(step, _unset) ? this.step : step as int?,
      stability: identical(stability, _unset)
          ? this.stability
          : stability as double?,
      difficulty: identical(difficulty, _unset)
          ? this.difficulty
          : difficulty as double?,
      due: due ?? this.due,
      lastReview: identical(lastReview, _unset)
          ? this.lastReview
          : lastReview as DateTime?,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CardState &&
      other.cardId == cardId &&
      other.phase == phase &&
      other.step == step &&
      other.stability == stability &&
      other.difficulty == difficulty &&
      other.due == due &&
      other.lastReview == lastReview &&
      other.elapsedDays == elapsedDays &&
      other.scheduledDays == scheduledDays &&
      other.reps == reps &&
      other.lapses == lapses &&
      other.algorithmVersion == algorithmVersion;

  @override
  int get hashCode => Object.hash(
    cardId,
    phase,
    step,
    stability,
    difficulty,
    due,
    lastReview,
    elapsedDays,
    scheduledDays,
    reps,
    lapses,
    algorithmVersion,
  );

  @override
  String toString() =>
      'CardState#$cardId ${phase.name} step=$step '
      'S=$stability D=$difficulty due=${due.toIso8601String()} '
      'elapsed=${elapsedDays}d scheduled=${scheduledDays}d '
      'reps=$reps lapses=$lapses v=$algorithmVersion';
}

/// FSRS-6 scheduler: closed-form DSR updates (py-fsrs `Scheduler`), no
/// optimizer. Pure and deterministic given [fuzzSeed].
class Scheduler {
  /// Algorithm version this scheduler implements.
  static const String algorithmVersion = Fsrs6.algorithmVersion;

  /// Fuzz bands from py-fsrs `FUZZ_RANGES` in `fsrs/scheduler.py`.
  static const List<({double start, double end, double factor})> _fuzzRanges =
      <({double start, double end, double factor})>[
        (start: 2.5, end: 7.0, factor: 0.15),
        (start: 7.0, end: 20.0, factor: 0.1),
        (start: 20.0, end: double.infinity, factor: 0.05),
      ];

  Scheduler({
    List<double> parameters = Fsrs6.defaultWeights,
    double desiredRetention = Fsrs6.defaultDesiredRetention,
    this.learningSteps = const <Duration>[
      Duration(minutes: 1),
      Duration(minutes: 10),
    ],
    this.relearningSteps = const <Duration>[Duration(minutes: 10)],
    this.maximumIntervalDays = Fsrs6.defaultMaximumIntervalDays,
    this.enableFuzzing = true,
    this.fuzzSeed = 0,
  }) : parameters = List<double>.unmodifiable(parameters),
       desiredRetention = _clampRetention(desiredRetention) {
    if (this.parameters.length != 21) {
      throw ArgumentError.value(
        this.parameters.length,
        'parameters',
        'FSRS-6 requires exactly 21 weights',
      );
    }
    if (this.parameters.any((w) => !w.isFinite)) {
      throw ArgumentError.value(
        this.parameters,
        'parameters',
        'weights must be finite',
      );
    }
    // The forgetting curve is (1 + factor*t/S)^decay with decay = -w20:
    // w20 <= 0 makes the curve flat or increasing, so every scheduled
    // interval silently collapses. Only the mathematically required sign is
    // checked here; the optimiser's per-weight ranges are wider than this.
    if (this.parameters[20] <= 0) {
      throw ArgumentError.value(
        this.parameters[20],
        'parameters',
        'w20 (forgetting-curve decay) must be positive',
      );
    }
    if (maximumIntervalDays < 1) {
      throw ArgumentError.value(
        maximumIntervalDays,
        'maximumIntervalDays',
        'must be >= 1',
      );
    }
    if (desiredRetention.isNaN) {
      throw ArgumentError.value(
        desiredRetention,
        'desiredRetention',
        'must not be NaN',
      );
    }
  }

  /// The 21 FSRS-6 weights (w0..w20).
  final List<double> parameters;

  /// Clamped to [[Fsrs6.minDesiredRetention], [Fsrs6.maxDesiredRetention]].
  final double desiredRetention;

  /// Sub-day intervals while learning (py-fsrs default: 1m, 10m).
  final List<Duration> learningSteps;

  /// Sub-day intervals while relearning (py-fsrs default: 10m).
  final List<Duration> relearningSteps;

  final int maximumIntervalDays;
  final bool enableFuzzing;

  /// Seed for deterministic fuzz: same seed + card + reps + interval
  /// always yields the same fuzzed interval (FEATURE_SET §1a(vii)).
  final int fuzzSeed;

  // Forgetting curve: R(t,S) = (1 + FACTOR*t/S)^DECAY with DECAY = -w20 and
  // FACTOR chosen so R(S,S) = 0.9. Source: wiki FSRS-6 "Formula".
  late final double _decay = -parameters[20];
  late final double _factor = math.pow(0.9, 1 / _decay).toDouble() - 1;

  static double _clampRetention(double r) {
    if (r < Fsrs6.minDesiredRetention) return Fsrs6.minDesiredRetention;
    if (r > Fsrs6.maxDesiredRetention) return Fsrs6.maxDesiredRetention;
    return r;
  }

  static double _clampDifficulty(double d) => d < Fsrs6.minDifficulty
      ? Fsrs6.minDifficulty
      : (d > Fsrs6.maxDifficulty ? Fsrs6.maxDifficulty : d);

  static double _clampStability(double s) =>
      s < Fsrs6.stabilityMin ? Fsrs6.stabilityMin : s;

  /// Whole days in UTC between [from] and [to] (floor for forward spans;
  /// mirrors py-fsrs `(now - last_review).days` on UTC datetimes).
  static int _wholeDaysBetween(DateTime from, DateTime to) =>
      to.difference(from).inDays;

  /// Initial stability for [rating]: `S0(G) = clamp(w[G-1])`.
  /// Source: py-fsrs `_initial_stability`; wiki FSRS v4 Symbol formula at
  /// FSRS-6 indices.
  double initialStabilityFor(Rating rating) =>
      _clampStability(parameters[rating.grade - 1]);

  /// Initial difficulty: `D0(G) = w4 - e^(w5*(G-1)) + 1`
  /// (wiki FSRS-5 section, same form at FSRS-6 indices; py-fsrs
  /// `_initial_difficulty`). [clamp] bounds to [1, 10]; the unclamped value
  /// at Easy is the mean-reversion target in [difficultyAfter].
  double initialDifficultyFor(Rating rating, {bool clamp = true}) {
    final d = parameters[4] - math.exp(parameters[5] * (rating.grade - 1)) + 1;
    return clamp ? _clampDifficulty(d) : d;
  }

  /// Difficulty after a review: linear damping
  /// `D + (10-D)*(-w6*(G-3))/9`, then mean reversion toward `D0(Easy)` with
  /// weight w7, clamped to [1, 10].
  /// Source: wiki FSRS-5 "Linear Damping" + py-fsrs `_next_difficulty`.
  double difficultyAfter({required double difficulty, required Rating rating}) {
    final delta = -(parameters[6] * (rating.grade - 3));
    final damped = difficulty + (10.0 - difficulty) * delta / 9.0;
    final target = initialDifficultyFor(Rating.easy, clamp: false);
    final reverted = parameters[7] * target + (1 - parameters[7]) * damped;
    return _clampDifficulty(reverted);
  }

  /// Retrievability at [atUtc]: `(1 + FACTOR*elapsed/S)^DECAY` with elapsed
  /// in whole UTC days since [CardState.lastReview] (0 if never reviewed).
  /// Source: wiki FSRS-6 forgetting curve; py-fsrs
  /// `get_card_retrievability` (elapsed clamped >= 0).
  double retrievability(CardState card, DateTime atUtc) {
    final last = card.lastReview;
    final s = card.stability;
    if (last == null || s == null) return 0;
    final elapsed = math.max(0, _wholeDaysBetween(last, atUtc.toUtc()));
    return _retrievabilityFor(elapsedDays: elapsed, stability: s);
  }

  double _retrievabilityFor({
    required int elapsedDays,
    required double stability,
  }) => math.pow(1 + _factor * elapsedDays / stability, _decay).toDouble();

  /// Next interval in whole days for [stability] at [desiredRetention]:
  /// invert the forgetting curve, `I = S/FACTOR * (r^(1/DECAY) - 1)`,
  /// rounded, at least 1 day, at most [maximumIntervalDays].
  /// Source: py-fsrs `_next_interval`; at r = 0.9, I = S by construction.
  int intervalForStability(double stability) {
    var days =
        (stability / _factor) *
        (math.pow(desiredRetention, 1 / _decay).toDouble() - 1);
    days = days.round().toDouble();
    if (days < 1) days = 1;
    if (days > maximumIntervalDays) days = maximumIntervalDays.toDouble();
    return days.toInt();
  }

  /// Deterministic fuzz of a whole-day interval. Intervals < 2.5 days are
  /// returned unchanged; otherwise the result lies in the py-fsrs fuzz band
  /// around [intervalDays] (py-fsrs `FUZZ_RANGES`), capped by
  /// [maximumIntervalDays]. Source: py-fsrs `_get_fuzzed_interval` /
  /// `_get_fuzz_range`, with the unseeded draw replaced by a seeded one.
  /// Note: Dart `round()` (half away from zero) vs Python `round()`
  /// (banker's) can differ only at exact .5 raw values.
  int fuzzedIntervalDays(
    int intervalDays, {
    required int cardId,
    required int reps,
  }) {
    if (intervalDays < 2.5) return intervalDays;
    final ivl = intervalDays.toDouble();
    var delta = 1.0;
    for (final band in _fuzzRanges) {
      final span = math.min(ivl, band.end) - band.start;
      if (span > 0) delta += band.factor * span;
    }
    var minIvl = (ivl - delta).round();
    var maxIvl = (ivl + delta).round();
    minIvl = math.max(2, minIvl);
    maxIvl = math.min(maxIvl, maximumIntervalDays);
    minIvl = math.min(minIvl, maxIvl);
    final u = _fuzzUnit(cardId: cardId, reps: reps, intervalDays: intervalDays);
    final fuzzed = (u * (maxIvl - minIvl + 1) + minIvl).floor();
    return math.min(fuzzed, maximumIntervalDays);
  }

  /// Seeded draw in [0, 1). Lehmer LCG mod 2^31-1 (multiplier 48271): all
  /// intermediate products stay below 2^53, so the draw is identical on VM
  /// and web. Same (fuzzSeed, cardId, reps, intervalDays) => same value.
  double _fuzzUnit({
    required int cardId,
    required int reps,
    required int intervalDays,
  }) {
    const mod = 2147483647;
    const mult = 48271;
    var h = ((fuzzSeed % (mod - 1)) + (mod - 1)) % (mod - 1) + 1;
    void fold(int v) {
      h = (h * mult) % mod;
      final chunk = ((v % (mod - 1)) + (mod - 1)) % (mod - 1) + 1;
      h = ((h + chunk) % (mod - 1)) + 1;
      h = (h * mult) % mod;
    }

    fold(cardId);
    fold(reps);
    fold(intervalDays);
    h = (h * mult) % mod;
    return h / mod;
  }

  /// Same-day stability: `S' = S * e^(w17*(G-3+w18)) * S^-w19`, with the
  /// increase clamped to >= 1 for successful grades (G >= 2) so same-day
  /// success never reduces stability.
  /// Source: wiki FSRS-6 "same-day review" formula ("SInc >= 1 when G >= 2");
  /// py-fsrs `_short_term_stability`.
  double _shortTermStability(double stability, Rating rating) {
    var increase =
        math.exp(parameters[17] * (rating.grade - 3 + parameters[18])) *
        math.pow(stability, -parameters[19]).toDouble();
    if (rating != Rating.again && increase < 1.0) increase = 1.0;
    return _clampStability(stability * increase);
  }

  /// Post-lapse stability: `min(w11 * D^-w12 * ((S+1)^w13 - 1) *
  /// e^((1-R)*w14), S / e^(w17*w18))`. The short-term cap term is from
  /// py-fsrs `_next_forget_stability` (not stated on the wiki page).
  double _nextForgetStability({
    required double difficulty,
    required double stability,
    required double retrievability,
  }) {
    final longTerm =
        parameters[11] *
        math.pow(difficulty, -parameters[12]).toDouble() *
        (math.pow(stability + 1, parameters[13]).toDouble() - 1) *
        math.exp((1 - retrievability) * parameters[14]);
    final shortTermCap = stability / math.exp(parameters[17] * parameters[18]);
    return _clampStability(math.min(longTerm, shortTermCap));
  }

  /// Recall stability: `S * (1 + e^w8 * (11-D) * S^-w9 *
  /// (e^((1-R)*w10) - 1) * hardPenalty * easyBonus)` with hardPenalty = w15
  /// (Hard only) and easyBonus = w16 (Easy only), else 1.
  /// Source: wiki FSRS v4 recall formula at FSRS-6 indices; py-fsrs
  /// `_next_recall_stability`.
  double _nextRecallStability({
    required double difficulty,
    required double stability,
    required double retrievability,
    required Rating rating,
  }) {
    final hardPenalty = rating == Rating.hard ? parameters[15] : 1.0;
    final easyBonus = rating == Rating.easy ? parameters[16] : 1.0;
    final grown =
        stability *
        (1 +
            math.exp(parameters[8]) *
                (11 - difficulty) *
                math.pow(stability, -parameters[9]).toDouble() *
                (math.exp((1 - retrievability) * parameters[10]) - 1) *
                hardPenalty *
                easyBonus);
    return _clampStability(grown);
  }

  double _nextStability({
    required double difficulty,
    required double stability,
    required double retrievability,
    required Rating rating,
  }) {
    if (rating == Rating.again) {
      return _nextForgetStability(
        difficulty: difficulty,
        stability: stability,
        retrievability: retrievability,
      );
    }
    return _nextRecallStability(
      difficulty: difficulty,
      stability: stability,
      retrievability: retrievability,
      rating: rating,
    );
  }

  /// Reviews [card] with [rating] at [reviewUtc] (converted to UTC) and
  /// returns the new state; the input card is not mutated.
  ///
  /// Flow mirrors py-fsrs `review_card`: learning steps for new/learning
  /// cards, relearning steps after a post-graduation lapse, same-day
  /// (< 1 whole day since last review) short-term stability, otherwise the
  /// long-term recall/forget update using the pre-review difficulty;
  /// difficulty is then updated. Fuzz applies only when the result is in
  /// review phase (and, inside [fuzzedIntervalDays], only at >= 2.5 days).
  CardState reviewCard(CardState card, Rating rating, DateTime reviewUtc) {
    final review = reviewUtc.toUtc();
    final last = card.lastReview;
    final int? daysSince = last == null
        ? null
        : _wholeDaysBetween(last, review);
    final elapsedDays = daysSince == null ? 0 : math.max(0, daysSince);

    var stability = card.stability;
    var difficulty = card.difficulty;
    var phase = card.phase;
    var step = card.step;
    late Duration nextInterval;

    void graduate() {
      phase = CardPhase.review;
      step = null;
      nextInterval = Duration(days: intervalForStability(stability!));
    }

    void stepThrough(List<Duration> steps) {
      // Mirror of py-fsrs Learning/Relearning interval pick, including the
      // step-overflow graduation and Hard averaging at step 0. A negative
      // persisted step (only possible from corrupt/imported data) is treated
      // as 0 instead of indexing the step table out of range.
      final s = math.max(0, step ?? 0);
      step = s;
      if (steps.isEmpty || (s >= steps.length && rating != Rating.again)) {
        graduate();
        return;
      }
      switch (rating) {
        case Rating.again:
          step = 0;
          nextInterval = steps[0];
        case Rating.hard:
          if (s == 0 && steps.length == 1) {
            nextInterval = steps[0] * 1.5;
          } else if (s == 0 && steps.length >= 2) {
            nextInterval = steps[0] + (steps[1] - steps[0]) ~/ 2;
          } else {
            nextInterval = steps[s];
          }
        case Rating.good:
          if (s + 1 == steps.length) {
            graduate();
          } else {
            step = s + 1;
            nextInterval = steps[s + 1];
          }
        case Rating.easy:
          graduate();
      }
    }

    switch (phase) {
      case CardPhase.newCard || CardPhase.learning:
        // A reviewed new card that does not graduate is now learning
        // (py-fsrs: New cards are Learning from the start).
        if (phase == CardPhase.newCard) phase = CardPhase.learning;
        if (stability == null || difficulty == null) {
          stability = initialStabilityFor(rating);
          difficulty = initialDifficultyFor(rating);
        } else if (daysSince != null && daysSince < 1) {
          stability = _shortTermStability(stability, rating);
          difficulty = difficultyAfter(difficulty: difficulty, rating: rating);
        } else {
          stability = _nextStability(
            difficulty: difficulty,
            stability: stability,
            retrievability: retrievability(card, review),
            rating: rating,
          );
          difficulty = difficultyAfter(difficulty: difficulty, rating: rating);
        }
        stepThrough(learningSteps);
      case CardPhase.relearning:
        // Like learning, but with relearning steps. (py-fsrs asserts
        // non-null S/D/step here; fall back to initial values defensively.)
        final s0 = stability ?? initialStabilityFor(rating);
        final d0 = difficulty ?? initialDifficultyFor(rating);
        if (daysSince != null && daysSince < 1) {
          stability = _shortTermStability(s0, rating);
        } else {
          stability = _nextStability(
            difficulty: d0,
            stability: s0,
            retrievability: retrievability(card, review),
            rating: rating,
          );
        }
        difficulty = difficultyAfter(difficulty: d0, rating: rating);
        stepThrough(relearningSteps);
      case CardPhase.review:
        final s0 = stability ?? initialStabilityFor(rating);
        final d0 = difficulty ?? initialDifficultyFor(rating);
        final updatedStability = daysSince != null && daysSince < 1
            ? _shortTermStability(s0, rating)
            : _nextStability(
                difficulty: d0,
                stability: s0,
                retrievability: retrievability(card, review),
                rating: rating,
              );
        stability = updatedStability;
        difficulty = difficultyAfter(difficulty: d0, rating: rating);
        if (rating == Rating.again) {
          if (relearningSteps.isEmpty) {
            nextInterval = Duration(
              days: intervalForStability(updatedStability),
            );
          } else {
            phase = CardPhase.relearning;
            step = 0;
            nextInterval = relearningSteps[0];
          }
        } else {
          nextInterval = Duration(days: intervalForStability(updatedStability));
        }
    }

    if (enableFuzzing && phase == CardPhase.review) {
      nextInterval = Duration(
        days: fuzzedIntervalDays(
          nextInterval.inDays,
          cardId: card.cardId,
          reps: card.reps,
        ),
      );
    }

    var nextStep = step;
    if (phase == CardPhase.review) nextStep = null;

    return CardState(
      cardId: card.cardId,
      phase: phase,
      step: nextStep,
      stability: stability,
      difficulty: difficulty,
      due: review.add(nextInterval),
      lastReview: review,
      elapsedDays: elapsedDays,
      scheduledDays: nextInterval.inDays,
      reps: card.reps + 1,
      lapses:
          card.lapses +
          ((rating == Rating.again &&
                  (card.phase == CardPhase.review ||
                      card.phase == CardPhase.relearning))
              ? 1
              : 0),
      algorithmVersion: card.algorithmVersion,
    );
  }
}
