// Revision planner maths: FSRS curve reuse, budgeted plan, on-device model.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/revision/revision_planner.dart';

final DateTime _now = DateTime.utc(2026, 12, 17, 9);

RevisionCandidate _candidate({
  String id = 'c1',
  String chapter = 'phy-04-laws-of-motion',
  double stability = 10,
  int daysAgo = 10,
  int? dueInDays,
  int difficulty = 3,
  double mastery = 0,
  Map<String, int> causes = const <String, int>{},
  int wrongStreak = 0,
  int seconds = 60,
}) => RevisionCandidate(
  id: id,
  chapterId: chapter,
  stabilityDays: stability,
  lastReviewedAt: _now.subtract(Duration(days: daysAgo)),
  dueAt: dueInDays == null ? null : _now.add(Duration(days: dueInDays)),
  difficulty: difficulty,
  mastery: mastery,
  causeCounts: causes,
  wrongStreak: wrongStreak,
  estimatedSeconds: seconds,
);

void main() {
  test('retrievability follows the FSRS curve: 90% at stability', () {
    final fresh = _candidate(daysAgo: 0, stability: 10);
    expect(revisionRetrievability(fresh, _now), closeTo(1.0, 0.001));
    final atStability = _candidate(daysAgo: 10, stability: 10);
    expect(revisionRetrievability(atStability, _now), closeTo(0.9, 0.01));
    final late = _candidate(daysAgo: 30, stability: 10);
    expect(
      revisionRetrievability(late, _now),
      lessThan(revisionRetrievability(atStability, _now)),
    );
  });

  test('the plan stays inside the minute budget', () {
    final plan = buildRevisionPlan(
      candidates: [
        _candidate(id: 'a', seconds: 120),
        _candidate(id: 'b', seconds: 120),
        _candidate(id: 'c', seconds: 120),
      ],
      now: _now,
      budgetMinutes: 5,
    );
    expect(plan.entries, hasLength(2));
    expect(plan.totalMinutes, lessThanOrEqualTo(5));
  });

  test('due reviews come before drills even when the drill risks more', () {
    final plan = buildRevisionPlan(
      candidates: [
        _candidate(id: 'drill', stability: 1, daysAgo: 30, wrongStreak: 5),
        _candidate(id: 'review', stability: 100, daysAgo: 1, dueInDays: -1),
      ],
      now: _now,
      budgetMinutes: 1,
    );
    expect(plan.entries, hasLength(1));
    expect(plan.entries.single.candidate.id, 'review');
    expect(plan.entries.single.kind, RevisionKind.review);
  });

  test('drills fill the remaining budget up to the cap', () {
    final plan = buildRevisionPlan(
      candidates: [
        for (var i = 0; i < 9; i++)
          _candidate(id: 'd$i', stability: 2, daysAgo: 20, wrongStreak: 2),
      ],
      now: _now,
      budgetMinutes: 60,
      maxDrills: 5,
    );
    expect(plan.drillCount, 5);
  });

  test('expectedRecallAfter reports what stopping costs', () {
    final plan = buildRevisionPlan(
      candidates: [
        _candidate(id: 'a', daysAgo: 10, stability: 10),
        _candidate(id: 'b', daysAgo: 20, stability: 10),
      ],
      now: _now,
      budgetMinutes: 1,
    );
    // One item planned, one left out: the mean of only the left-out one.
    expect(plan.entries, hasLength(1));
    final left = plan.entries.single.candidate.id == 'a' ? 'b' : 'a';
    final leftOut = _candidate(id: left, daysAgo: left == 'a' ? 10 : 20);
    expect(
      plan.expectedRecallAfter,
      closeTo(revisionRetrievability(leftOut, _now), 0.01),
    );
  });

  test('the model is not ready below the sample floor', () {
    final data = [
      for (var i = 0; i < 10; i++)
        (features: <double>[0.5, 0, 0, 0, 0], lapsed: i.isEven),
    ];
    final model = ForgetRiskModel.train(data, epochs: 50);
    expect(model.isReady, isFalse);
    expect(model.tryPredict(const [0.5, 0, 0, 0, 0]), isNull);
    // The planner falls back to the FSRS risk, never a half-trained guess.
    final c = _candidate(daysAgo: 10, stability: 10);
    expect(
      revisionRisk(c, _now, model: model),
      closeTo(1 - revisionRetrievability(c, _now), 1e-9),
    );
  });

  test('the model learns a separable pattern', () {
    final data = [
      for (var i = 0; i < 40; i++)
        (
          features: <double>[i.isEven ? 0.9 : 0.1, 0, 0, 0, 0],
          lapsed: i.isEven,
        ),
    ];
    final model = ForgetRiskModel.train(data);
    expect(model.isReady, isTrue);
    expect(model.tryPredict(const [0.9, 0, 0, 0, 0]), greaterThan(0.7));
    expect(model.tryPredict(const [0.1, 0, 0, 0, 0]), lessThan(0.3));
  });

  test('weights round-trip through JSON and foreign versions are refused', () {
    final model = ForgetRiskModel.train([
      for (var i = 0; i < 40; i++)
        (
          features: <double>[i.isEven ? 0.8 : 0.2, 0, 0, 0, 0],
          lapsed: i.isEven,
        ),
    ]);
    final restored = ForgetRiskModel.fromJson(model.toJson())!;
    expect(restored.samples, model.samples);
    expect(
      restored.tryPredict(const [0.8, 0, 0, 0, 0]),
      closeTo(model.tryPredict(const [0.8, 0, 0, 0, 0])!, 1e-9),
    );
    expect(
      ForgetRiskModel.fromJson({'version': 99, 'samples': 1, 'weights': []}),
      isNull,
    );
  });

  test('the forecast buckets due load per day and grows forgetting', () {
    final forecast = forecastRevision(
      candidates: [
        _candidate(id: 'today', dueInDays: 0),
        _candidate(id: 'later', dueInDays: 2),
      ],
      now: _now,
    );
    expect(forecast, hasLength(7));
    // Per-day load, not a running total: the middle day is empty again.
    expect(forecast[0].dueCount, 1);
    expect(forecast[1].dueCount, 0);
    expect(forecast[2].dueCount, 1);
    expect(
      forecast[2].expectedForgetting,
      greaterThan(forecast[0].expectedForgetting),
    );
    expect(forecast[0].estimatedMinutes, 1);
  });

  test('the top driver names the largest weighted feature', () {
    final model = ForgetRiskModel(
      weights: const [0, 0, 5, 0, 0, 0],
      samples: 100,
    );
    expect(model.topDriver(const [0.9, 0.1, 0.2, 0.1, 0]), 'a weak chapter');
    expect(
      ForgetRiskModel.untrained().topDriver(const [1, 1, 1, 1, 1]),
      isNull,
    );
  });

  test('chapter risk carries the model top driver when ready', () {
    final model = ForgetRiskModel(
      weights: const [0, 0, 10, 0, 0, 0],
      samples: 100,
    );
    final rows = rankChapterRisks(
      candidates: [_candidate(id: 'a', mastery: 0.9)],
      now: _now,
      model: model,
    );
    expect(rows.single.topDriver, 'a weak chapter');
  });

  test('one class of outcome never becomes a ready model', () {
    final data = [
      for (var i = 0; i < 40; i++)
        (features: const <double>[0.5, 0.5, 0, 0.5, 0], lapsed: false),
    ];
    // No lapses at all: a fit would push every weight negative and rank a
    // forgotten card below a fresh one.
    expect(ForgetRiskModel.train(data).isReady, isFalse);
  });

  test('chapter cause counts are not multiplied by card count', () {
    final rows = rankChapterRisks(
      candidates: [
        _candidate(id: 'a', causes: const {'A': 2}),
        _candidate(id: 'b', causes: const {'A': 2}),
      ],
      now: _now,
    );
    // Each card carries the chapter-level map, not its own causes.
    expect(rows.single.causes, {'A': 2});
  });

  test('chapters rank by risk and keep their cause mix', () {
    final rows = rankChapterRisks(
      candidates: [
        _candidate(
          id: 'weak',
          chapter: 'chem-06-equilibrium',
          stability: 1,
          daysAgo: 40,
          wrongStreak: 3,
          causes: const {'A': 2},
        ),
        _candidate(
          id: 'strong',
          chapter: 'phy-04-laws-of-motion',
          stability: 200,
          daysAgo: 1,
        ),
      ],
      now: _now,
    );
    expect(rows.first.chapterId, 'chem-06-equilibrium');
    expect(rows.first.causes, {'A': 2});
    expect(rows.first.worstWrongStreak, 3);
    expect(rows.first.riskScore, greaterThan(rows.last.riskScore));
  });

  test('drills alternate chapters when another chapter has work', () {
    final plan = buildRevisionPlan(
      candidates: [
        _candidate(id: 'a1', stability: 1, daysAgo: 120, dueInDays: 30),
        _candidate(id: 'a2', stability: 1, daysAgo: 120, dueInDays: 30),
        _candidate(
          id: 'b1',
          chapter: 'chem-06-equilibrium',
          stability: 1,
          daysAgo: 120,
          dueInDays: 30,
        ),
      ],
      now: _now,
      budgetMinutes: 30,
    );
    final drills = plan.entries
        .where((entry) => entry.kind == RevisionKind.drill)
        .map((entry) => entry.candidate.id)
        .toList();
    expect(drills, ['a1', 'b1', 'a2']);
  });

  test(
    'drills skip healthy far-future cards but keep near and forgotten ones',
    () {
      final plan = buildRevisionPlan(
        candidates: [
          _candidate(
            id: 'far-healthy',
            stability: 10,
            daysAgo: 1,
            dueInDays: 30,
          ),
          _candidate(id: 'soon', stability: 10, daysAgo: 1, dueInDays: 1),
          _candidate(
            id: 'far-forgotten',
            stability: 1,
            // 120 days at stability 1 is below the 0.5 retrievability cap
            // (60 days is still ~0.53 on the FSRS-6 curve).
            daysAgo: 120,
            dueInDays: 30,
          ),
        ],
        now: _now,
        budgetMinutes: 60,
      );
      final drilled = plan.entries
          .where((entry) => entry.kind == RevisionKind.drill)
          .map((entry) => entry.candidate.id);
      expect(drilled, containsAll(<String>['soon', 'far-forgotten']));
      expect(drilled, isNot(contains('far-healthy')));
    },
  );

  test('the difficulty feature uses the training scale (d/10)', () {
    // The lapse model is trained on FSRS difficulty / 10; the prediction
    // used to normalise a clamped 1-5 value, so the same card meant 0.5 in
    // training and 1.0 at prediction.
    expect(
      revisionFeatures(_candidate(difficulty: 2), _now)[3],
      closeTo(0.2, 1e-9),
    );
    expect(
      revisionFeatures(_candidate(difficulty: 8), _now)[3],
      closeTo(0.8, 1e-9),
    );
  });
}
