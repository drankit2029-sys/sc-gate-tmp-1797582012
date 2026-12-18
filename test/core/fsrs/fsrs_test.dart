// FSRS-6 vector/behaviour tests for lib/core/fsrs/fsrs.dart.
//
// Exact-value sources (no invented vectors):
// - py-fsrs tests/test_basic.py `test_review_card` / `test_memo_state` /
//   `test_repeated_correct_reviews` (fetched from py-fsrs main).
// - Hand traces of the py-fsrs scheduler.py formulas at DEFAULT_PARAMETERS
//   (each derivation stated inline where asserted).
// Anything not traceable to those is labelled BEHAVIOURAL (invariant only).

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/fsrs/fsrs.dart';

final DateTime _t0 = DateTime.utc(2022, 11, 29, 12, 30);

CardState _reviewCard({
  required double stability,
  double difficulty = 5.0,
  int cardId = 1,
  DateTime? lastReview,
}) {
  final last = lastReview ?? _t0;
  return CardState(
    cardId: cardId,
    phase: CardPhase.review,
    stability: stability,
    difficulty: difficulty,
    due: last,
    lastReview: last,
  );
}

/// py-fsrs `_get_fuzz_range` band edges for a whole-day interval.
({int min, int max}) _fuzzBand(int intervalDays, int maximumIntervalDays) {
  var delta = 1.0;
  const bands = [
    (2.5, 7.0, 0.15),
    (7.0, 20.0, 0.1),
    (20.0, double.infinity, 0.05),
  ];
  for (final (start, end, factor) in bands) {
    final span = intervalDays.toDouble() > end ? end : intervalDays.toDouble();
    if (span > start) delta += factor * (span - start);
  }
  var lo = (intervalDays - delta).round();
  var hi = (intervalDays + delta).round();
  if (lo < 2) lo = 2;
  if (hi > maximumIntervalDays) hi = maximumIntervalDays;
  if (lo > hi) lo = hi;
  return (min: lo, max: hi);
}

void main() {
  group('constants and guards', () {
    test('algorithm version is FSRS-6 everywhere', () {
      expect(Fsrs6.algorithmVersion, 'FSRS-6');
      expect(Scheduler.algorithmVersion, 'FSRS-6');
      expect(CardState(cardId: 1).algorithmVersion, 'FSRS-6');
    });

    test('default weights are the FSRS-6 21 weights', () {
      expect(Scheduler().parameters, Fsrs6.defaultWeights);
      expect(Fsrs6.defaultWeights.length, 21);
      // Spot-check first/last against wiki FSRS-6 defaults.
      expect(Fsrs6.defaultWeights.first, 0.212);
      expect(Fsrs6.defaultWeights.last, 0.1542);
    });

    test('rejects wrong weight count, non-finite weights, NaN retention', () {
      expect(() => Scheduler(parameters: [1, 2, 3]), throwsArgumentError);
      expect(
        () =>
            Scheduler(parameters: [...Fsrs6.defaultWeights]..[0] = double.nan),
        throwsArgumentError,
      );
      // w20 is the forgetting-curve decay: zero or negative makes the curve
      // flat or increasing, so every interval would silently collapse.
      expect(
        () => Scheduler(parameters: [...Fsrs6.defaultWeights]..[20] = 0),
        throwsArgumentError,
      );
      expect(
        () => Scheduler(parameters: [...Fsrs6.defaultWeights]..[20] = -0.15),
        throwsArgumentError,
      );
      expect(
        () => Scheduler(desiredRetention: double.nan),
        throwsArgumentError,
      );
      expect(() => Scheduler(maximumIntervalDays: 0), throwsArgumentError);
    });

    test('Rating grades are 1..4 and round-trip', () {
      expect(Rating.again.grade, 1);
      expect(Rating.easy.grade, 4);
      for (final r in Rating.values) {
        expect(Rating.fromGrade(r.grade), r);
      }
      expect(() => Rating.fromGrade(0), throwsArgumentError);
      expect(() => Rating.fromGrade(5), throwsArgumentError);
    });
  });

  group('initial stability and difficulty (exact, from weights)', () {
    final scheduler = Scheduler();

    test('initial stability per grade equals w[G-1]', () {
      // py-fsrs `_initial_stability`: parameters[rating-1], clamped >= 0.001.
      expect(scheduler.initialStabilityFor(Rating.again), 0.212);
      expect(scheduler.initialStabilityFor(Rating.hard), 1.2931);
      expect(scheduler.initialStabilityFor(Rating.good), 2.3065);
      expect(scheduler.initialStabilityFor(Rating.easy), 8.2956);
    });

    test('initial stability ordering again < hard < good < easy', () {
      final s = scheduler;
      expect(
        s.initialStabilityFor(Rating.again),
        lessThan(s.initialStabilityFor(Rating.hard)),
      );
      expect(
        s.initialStabilityFor(Rating.hard),
        lessThan(s.initialStabilityFor(Rating.good)),
      );
      expect(
        s.initialStabilityFor(Rating.good),
        lessThan(s.initialStabilityFor(Rating.easy)),
      );
    });

    test(
      'initial difficulty D0(G) = w4 - e^(w5*(G-1)) + 1, clamped [1,10]',
      () {
        // Hand trace: w4=6.4133, w5=0.8334.
        // G=1: 6.4133 - e^0 + 1 = 6.4133.
        expect(
          scheduler.initialDifficultyFor(Rating.again),
          closeTo(6.4133, 1e-12),
        );
        // G=2: 6.4133 - e^0.8334 + 1 = 5.112170705601056.
        expect(
          scheduler.initialDifficultyFor(Rating.hard),
          closeTo(5.112170705601056, 1e-9),
        );
        // G=3: 6.4133 - e^1.6668 + 1 = 2.118103970459016.
        expect(
          scheduler.initialDifficultyFor(Rating.good),
          closeTo(2.118103970459016, 1e-9),
        );
        // G=4: raw = 6.4133 - e^2.5002 + 1 = -4.771630703161737 -> clamped 1.0.
        expect(scheduler.initialDifficultyFor(Rating.easy), 1.0);
        expect(
          scheduler.initialDifficultyFor(Rating.easy, clamp: false),
          closeTo(-4.771630703161737, 1e-9),
        );
      },
    );

    test('difficulty update moves Easy down and Again up (behavioural)', () {
      expect(
        scheduler.difficultyAfter(difficulty: 5.0, rating: Rating.easy),
        lessThan(5.0),
      );
      expect(
        scheduler.difficultyAfter(difficulty: 5.0, rating: Rating.again),
        greaterThan(5.0),
      );
      for (final r in Rating.values) {
        final d = scheduler.difficultyAfter(difficulty: 5.0, rating: r);
        expect(d, inInclusiveRange(1.0, 10.0));
      }
    });

    test('repeated Easy (1s apart x10) ends at difficulty exactly 1.0', () {
      // Port of py-fsrs test_repeated_correct_reviews (asserts == 1.0).
      // Each Easy applies mean reversion toward unclamped D0(Easy) < 0,
      // then clamps to the 1.0 floor.
      var card = CardState(cardId: 7, due: _t0);
      for (var i = 0; i < 10; i++) {
        card = scheduler.reviewCard(
          card,
          Rating.easy,
          _t0.add(Duration(seconds: i)),
        );
        expect(card.difficulty, inInclusiveRange(1.0, 10.0));
      }
      expect(card.difficulty, 1.0);
    });
  });

  group('py-fsrs reference vectors (exact)', () {
    test('test_review_card interval history', () {
      // py-fsrs test_basic.py::test_review_card, fuzzing disabled:
      // Good x6, Again, Again, Good x5 reviewed due-to-due from
      // 2022-11-29T12:30Z; py asserts ivl_history == [0,2,11,46,163,498,0,0,2,4,7,12,21]
      // where ivl = (due - last_review).days == our scheduledDays.
      final scheduler = Scheduler(enableFuzzing: false);
      const ratings = [
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.again,
        Rating.again,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
      ];
      var card = CardState(cardId: 1, due: _t0);
      var now = _t0;
      final intervals = <int>[];
      for (final rating in ratings) {
        card = scheduler.reviewCard(card, rating, now);
        intervals.add(card.scheduledDays);
        expect(
          card.due.difference(card.lastReview!).inDays,
          card.scheduledDays,
        );
        now = card.due;
      }
      expect(intervals, [0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21]);
      expect(card.reps, 13);
      // Our lapse definition: Again x2 after graduation (reviews 7, 8).
      expect(card.lapses, 2);
    });

    test('test_memo_state final stability/difficulty', () {
      // py-fsrs test_basic.py::test_memo_state: ratings Again, Good x5 at
      // cumulative offsets [0,0,1,4,12,33] days (py adds ivl_history
      // [0,0,1,3,8,21] before each review). Py asserts stability
      // ~= 53.62691, difficulty ~= 6.3574867 (abs 1e-4); hand trace of the
      // same formulas gives 53.626902917141365 / 6.357487083997829. Ours
      // widens to 1e-3 for cross-libm headroom.
      final scheduler = Scheduler();
      const offsets = [0, 0, 1, 4, 12, 33];
      const ratings = [
        Rating.again,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
        Rating.good,
      ];
      var card = CardState(cardId: 2, due: _t0);
      for (var i = 0; i < ratings.length; i++) {
        card = scheduler.reviewCard(
          card,
          ratings[i],
          _t0.add(Duration(days: offsets[i])),
        );
      }
      expect(card.stability, closeTo(53.62691, 1e-3));
      expect(card.difficulty, closeTo(6.3574867, 1e-3));
      expect(card.phase, CardPhase.review);
    });

    test('lapse after graduation: relearning, exact post-lapse state', () {
      // Prefix of test_review_card: 6x Good due-to-due, then Again.
      // Hand trace of py-fsrs formulas: S 497.8765551245907 -> 6.890412507565338,
      // D -> 7.383202320049203. (Surrounding intervals are py-asserted exact
      // in the vector test above.)
      final scheduler = Scheduler(enableFuzzing: false);
      var card = CardState(cardId: 3, due: _t0);
      var now = _t0;
      for (var i = 0; i < 6; i++) {
        card = scheduler.reviewCard(card, Rating.good, now);
        now = card.due;
      }
      expect(card.stability, closeTo(497.8765551245907, 1e-3));
      final before = card.stability!;
      card = scheduler.reviewCard(card, Rating.again, now);
      expect(card.phase, CardPhase.relearning);
      expect(card.step, 0);
      expect(card.lapses, 1);
      expect(card.stability, closeTo(6.890412507565338, 1e-3));
      expect(card.difficulty, closeTo(7.383202320049203, 1e-3));
      expect(card.stability, lessThan(before));
      // Relearning step is 10 minutes (py-fsrs default), interval 0 days.
      expect(
        card.due.difference(card.lastReview!),
        const Duration(minutes: 10),
      );
    });
  });

  group('retrievability and interval inversion (exact)', () {
    final scheduler = Scheduler();

    test('R(t=0) = 1 and R(t=S, S) = 0.9 by construction', () {
      final card = _reviewCard(stability: 10.0);
      expect(scheduler.retrievability(card, _t0), 1.0);
      // Wiki forgetting curve: FACTOR chosen so R(S,S) = 90%.
      expect(
        scheduler.retrievability(card, _t0.add(const Duration(days: 10))),
        closeTo(0.9, 1e-9),
      );
      expect(
        scheduler.retrievability(card, _t0.add(const Duration(days: 20))),
        lessThan(0.9),
      );
      // Never-reviewed card: py-fsrs returns 0.
      expect(scheduler.retrievability(CardState(cardId: 9, due: _t0), _t0), 0);
    });

    test('interval inversion at S=100 per retention (hand-derived)', () {
      // I = S/FACTOR * (r^(1/DECAY) - 1), DECAY=-0.1542:
      // r=0.85 -> 190.6426... -> 191; r=0.90 -> 100; r=0.95 -> 40.2558... -> 40.
      expect(
        Scheduler(desiredRetention: 0.85).intervalForStability(100.0),
        191,
      );
      expect(Scheduler().intervalForStability(100.0), 100);
      expect(Scheduler(desiredRetention: 0.95).intervalForStability(100.0), 40);
    });

    test('interval at r=0.9 equals rounded stability (min 1 day)', () {
      // At r=0.9 the raw interval is exactly S; rounding then floors at 1.
      expect(scheduler.intervalForStability(2.3065), 2);
      expect(scheduler.intervalForStability(8.2956), 8);
      expect(scheduler.intervalForStability(0.212), 1);
    });

    test('interval monotonicity in stability and retention (behavioural)', () {
      expect(
        scheduler.intervalForStability(10.0),
        lessThan(scheduler.intervalForStability(100.0)),
      );
      expect(
        scheduler.intervalForStability(100.0),
        lessThan(scheduler.intervalForStability(1000.0)),
      );
      final lo = Scheduler(desiredRetention: 0.95).intervalForStability(100.0);
      final mid = Scheduler(desiredRetention: 0.9).intervalForStability(100.0);
      final hi = Scheduler(desiredRetention: 0.85).intervalForStability(100.0);
      expect(lo, lessThan(mid));
      expect(mid, lessThan(hi));
    });
  });

  group('retention clamp and maximum interval', () {
    test('desired retention clamped to [0.85, 0.95], default 0.9', () {
      expect(Scheduler().desiredRetention, 0.9);
      expect(Scheduler(desiredRetention: 0.5).desiredRetention, 0.85);
      expect(Scheduler(desiredRetention: 0.99).desiredRetention, 0.95);
      expect(Scheduler(desiredRetention: 0.85).desiredRetention, 0.85);
      expect(Scheduler(desiredRetention: 0.95).desiredRetention, 0.95);
      // Clamped-low behaves exactly like 0.85, not like 0.5.
      expect(
        Scheduler(desiredRetention: 0.5).intervalForStability(100.0),
        Scheduler(desiredRetention: 0.85).intervalForStability(100.0),
      );
    });

    test('maximum interval caps unfuzzed and fuzzed intervals', () {
      final capped = Scheduler(maximumIntervalDays: 365);
      expect(capped.intervalForStability(100000.0), 365);
      expect(
        Scheduler().intervalForStability(1e9),
        Fsrs6.defaultMaximumIntervalDays,
      );
      // Fuzz band for 36500 is [34673, 36500] (py _get_fuzz_range, capped).
      final fuzzed = Scheduler().fuzzedIntervalDays(36500, cardId: 1, reps: 0);
      expect(fuzzed, inInclusiveRange(34673, 36500));
    });
  });

  group('learning steps and same-day handling', () {
    final scheduler = Scheduler(enableFuzzing: false);

    test('new card first reviews follow py-fsrs learning steps', () {
      // Good: step 0 -> 1 (10m), still learning.
      final good = scheduler.reviewCard(
        CardState(cardId: 11, due: _t0),
        Rating.good,
        _t0,
      );
      expect(good.phase, CardPhase.learning);
      expect(good.step, 1);
      expect(
        good.due.difference(good.lastReview!),
        const Duration(minutes: 10),
      );
      expect(good.stability, 2.3065);
      expect(good.difficulty, closeTo(2.118103970459016, 1e-9));
      expect(good.elapsedDays, 0);
      expect(good.scheduledDays, 0);
      expect(good.reps, 1);
      expect(good.lapses, 0);

      // Again: step 0 (1m), learning, no lapse counted (not graduated).
      final again = scheduler.reviewCard(
        CardState(cardId: 12, due: _t0),
        Rating.again,
        _t0,
      );
      expect(again.phase, CardPhase.learning);
      expect(again.step, 0);
      expect(
        again.due.difference(again.lastReview!),
        const Duration(minutes: 1),
      );
      expect(again.lapses, 0);

      // Hard at step 0 with 2 steps: average of steps = 5m30s, step stays 0.
      final hard = scheduler.reviewCard(
        CardState(cardId: 13, due: _t0),
        Rating.hard,
        _t0,
      );
      expect(hard.phase, CardPhase.learning);
      expect(hard.step, 0);
      expect(
        hard.due.difference(hard.lastReview!),
        const Duration(minutes: 5, seconds: 30),
      );

      // Easy: graduates immediately; S=8.2956 -> interval 8d at r=0.9.
      final easy = scheduler.reviewCard(
        CardState(cardId: 14, due: _t0),
        Rating.easy,
        _t0,
      );
      expect(easy.phase, CardPhase.review);
      expect(easy.step, isNull);
      expect(easy.scheduledDays, 8);
      expect(easy.due, _t0.add(const Duration(days: 8)));
    });

    test('a negative persisted step is normalised instead of throwing', () {
      final hard = scheduler.reviewCard(
        CardState(
          cardId: 15,
          phase: CardPhase.learning,
          step: -1,
          stability: 2.3065,
          difficulty: 2.1,
          due: _t0,
        ),
        Rating.hard,
        _t0,
      );
      expect(hard.phase, CardPhase.learning);
      expect(hard.step, 0);
      expect(
        hard.due.difference(hard.lastReview!),
        const Duration(minutes: 5, seconds: 30),
      );
    });

    test('a step past the step table graduates instead of throwing', () {
      // Corrupt/imported data can carry a step beyond the table. Hard and
      // Good graduate there; Again restarts at 0. None may index out of
      // range (round 34 panel, shard 0).
      for (final rating in <Rating>[
        Rating.again,
        Rating.hard,
        Rating.good,
        Rating.easy,
      ]) {
        final card = CardState(
          cardId: 16,
          phase: CardPhase.learning,
          step: 99,
          stability: 2.3065,
          difficulty: 2.1,
          due: _t0,
        );
        expect(
          () => scheduler.reviewCard(card, rating, _t0),
          returnsNormally,
          reason: '$rating with an out-of-range persisted step',
        );
      }
      final again = scheduler.reviewCard(
        CardState(
          cardId: 17,
          phase: CardPhase.learning,
          step: 99,
          stability: 2.3065,
          difficulty: 2.1,
          due: _t0,
        ),
        Rating.again,
        _t0,
      );
      expect(again.phase, CardPhase.learning);
      expect(again.step, 0);
    });

    test(
      'same-day Good on fresh S=2.3065 leaves stability unchanged (exact)',
      () {
        // Short-term increase e^(w17*(G-3+w18)) * S^-w19 for Good:
        // e^(0.5425*0.0912) * 2.3065^-0.0658 = 0.9945000657840634 < 1,
        // clamped to 1 for G>=2 (wiki: SInc >= 1 when G >= 2) => S' = S.
        final card = _reviewCard(stability: 2.3065);
        final reviewed = scheduler.reviewCard(
          card,
          Rating.good,
          _t0.add(const Duration(hours: 1)),
        );
        expect(reviewed.stability, 2.3065);
        expect(reviewed.elapsedDays, 0);
      },
    );

    test('same-day Easy grows, Again shrinks stability (exact hand trace)', () {
      // Easy raw increase = 1.7108406971469658 -> S' = 2.3065 * that.
      final easyCard = _reviewCard(stability: 2.3065);
      final easy = scheduler.reviewCard(
        easyCard,
        Rating.easy,
        _t0.add(const Duration(hours: 1)),
      );
      expect(easy.stability, closeTo(3.946054067969477, 1e-6));
      // Again raw increase = 0.3360433483008447 (no >=1 clamp on lapse).
      final againCard = _reviewCard(stability: 2.3065);
      final again = scheduler.reviewCard(
        againCard,
        Rating.again,
        _t0.add(const Duration(hours: 1)),
      );
      expect(again.stability, closeTo(0.7750839828558984, 1e-6));
      expect(again.phase, CardPhase.relearning);
    });

    test('reviewCard does not mutate the input card', () {
      final card = _reviewCard(stability: 2.3065);
      scheduler.reviewCard(card, Rating.easy, _t0.add(const Duration(days: 3)));
      expect(card.stability, 2.3065);
      expect(card.reps, 0);
      expect(card.lastReview, _t0);
    });
  });

  group('UTC day boundary', () {
    final scheduler = Scheduler(enableFuzzing: false);

    test('1h later across UTC midnight counts as elapsed 0 (same-day)', () {
      // 2023-03-01T23:30Z -> 2023-03-02T00:30Z is next calendar day but only
      // 1h elapsed: whole-day elapsed is 0 (py-fsrs `.days`), so the
      // short-term rule applies. For S=10, Good short-term increase
      // raw = 0.9029987596817193 < 1 => clamped => S unchanged exactly.
      final last = DateTime.utc(2023, 3, 1, 23, 30);
      final card = _reviewCard(stability: 10.0, lastReview: last);
      final reviewed = scheduler.reviewCard(
        card,
        Rating.good,
        DateTime.utc(2023, 3, 2, 0, 30),
      );
      expect(reviewed.elapsedDays, 0);
      expect(reviewed.stability, 10.0);
    });

    test('exactly 24h later counts as elapsed 1 (long-term recall, exact)', () {
      // R(1d, S=10) = 0.9856824087775146; recall update with D=5, Good:
      // S' = 13.047176010567354 (hand trace). Contrast with same-day above.
      final last = DateTime.utc(2023, 3, 1, 23, 30);
      final card = _reviewCard(stability: 10.0, lastReview: last);
      final reviewed = scheduler.reviewCard(
        card,
        Rating.good,
        DateTime.utc(2023, 3, 2, 23, 30),
      );
      expect(reviewed.elapsedDays, 1);
      expect(reviewed.stability, closeTo(13.047176010567354, 1e-6));
    });

    test('non-UTC review times are converted to UTC', () {
      final card = _reviewCard(stability: 10.0);
      final localReview = DateTime(2023, 3, 2, 12, 0); // local, not UTC
      final reviewed = scheduler.reviewCard(card, Rating.good, localReview);
      expect(reviewed.lastReview!.isUtc, isTrue);
      expect(reviewed.due.isUtc, isTrue);
      expect(reviewed.lastReview, localReview.toUtc());
    });
  });

  group('fuzz (deterministic, seeded)', () {
    test('intervals below 2.5 days are never fuzzed', () {
      // Gate verified in py-fsrs `_get_fuzzed_interval`:
      // `if interval_days < 2.5: return interval`.
      final s = Scheduler(fuzzSeed: 42);
      expect(s.fuzzedIntervalDays(0, cardId: 1, reps: 0), 0);
      expect(s.fuzzedIntervalDays(1, cardId: 1, reps: 0), 1);
      expect(s.fuzzedIntervalDays(2, cardId: 1, reps: 0), 2);
      // End-to-end: the 10m -> Good graduation interval is 2d, unfuzzed.
      var card = CardState(cardId: 21, due: _t0);
      card = s.reviewCard(card, Rating.good, _t0);
      card = s.reviewCard(card, Rating.good, card.due);
      expect(card.scheduledDays, 2);
    });

    test('fuzzed values stay inside the py-fsrs bands (exact bounds)', () {
      // Band edges from _get_fuzz_range hand trace:
      // ivl 7 -> delta 1.675 -> [5,9]; ivl 20 -> delta 2.975 -> [17,23];
      // ivl 50 -> delta 4.475 -> [46,54]; ivl 100 -> delta 6.975 -> [93,107].
      final s = Scheduler(fuzzSeed: 3);
      expect(
        s.fuzzedIntervalDays(7, cardId: 5, reps: 1),
        inInclusiveRange(5, 9),
      );
      expect(
        s.fuzzedIntervalDays(20, cardId: 5, reps: 1),
        inInclusiveRange(17, 23),
      );
      expect(
        s.fuzzedIntervalDays(50, cardId: 5, reps: 1),
        inInclusiveRange(46, 54),
      );
      expect(
        s.fuzzedIntervalDays(100, cardId: 5, reps: 1),
        inInclusiveRange(93, 107),
      );
    });

    test('same seed + same card gives identical fuzzed result', () {
      final a = Scheduler(fuzzSeed: 42);
      final b = Scheduler(fuzzSeed: 42);
      final card = _reviewCard(stability: 100.0, cardId: 31);
      final at = _t0.add(const Duration(days: 100));
      final first = a.reviewCard(card, Rating.good, at);
      final second = b.reviewCard(card, Rating.good, at);
      expect(second, first);
      expect(
        a.fuzzedIntervalDays(100, cardId: 31, reps: 0),
        a.fuzzedIntervalDays(100, cardId: 31, reps: 0),
      );
      // And the fuzzed review interval lies in the band of the unfuzzed one.
      final unfuzzed = Scheduler(enableFuzzing: false)
          .reviewCard(card, Rating.good, at)
          .scheduledDays;
      final band = _fuzzBand(unfuzzed, Fsrs6.defaultMaximumIntervalDays);
      expect(first.scheduledDays, inInclusiveRange(band.min, band.max));
    });

    test('fuzz spreads across cards (behavioural: not constant)', () {
      final s = Scheduler(fuzzSeed: 0);
      final values = <int>{
        for (var id = 1; id <= 20; id++)
          s.fuzzedIntervalDays(100, cardId: id, reps: 0),
      };
      expect(values.length, greaterThan(5));
      expect(values.every((v) => v >= 93 && v <= 107), isTrue);
    });
  });

  group('behavioural invariants', () {
    test('stability is non-decreasing on due-driven Good reviews', () {
      final scheduler = Scheduler(enableFuzzing: false);
      var card = CardState(cardId: 41, due: _t0);
      var now = _t0;
      double? previous;
      for (var i = 0; i < 6; i++) {
        card = scheduler.reviewCard(card, Rating.good, now);
        if (previous != null) {
          expect(card.stability, greaterThanOrEqualTo(previous));
        }
        previous = card.stability;
        now = card.due;
      }
      // Strict growth once graduated and reviewed at >= 1 day (wiki v4
      // point 4: recall SInc >= 1, > 1 away from saturation).
      expect(card.stability, greaterThan(100.0));
    });

    test(
      'difficulty stays in [1,10] and stability >= min under mixed stress',
      () {
        final scheduler = Scheduler(enableFuzzing: false);
        const pattern = [Rating.easy, Rating.again, Rating.hard, Rating.good];
        var card = CardState(cardId: 42, due: _t0);
        var now = _t0;
        for (var i = 0; i < 60; i++) {
          card = scheduler.reviewCard(card, pattern[i % pattern.length], now);
          expect(card.difficulty, inInclusiveRange(1.0, 10.0));
          expect(card.stability, greaterThanOrEqualTo(Fsrs6.stabilityMin));
          expect(card.due.isAfter(card.lastReview!), isTrue);
          now = card.due;
        }
        expect(card.reps, 60);
      },
    );

    test('stored per-card algorithm version survives review', () {
      final scheduler = Scheduler(enableFuzzing: false);
      final card = CardState(cardId: 43, due: _t0);
      final reviewed = scheduler.reviewCard(card, Rating.good, _t0);
      expect(reviewed.algorithmVersion, 'FSRS-6');
    });
  });
}
