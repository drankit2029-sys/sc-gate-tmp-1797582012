import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/mastery.dart';

void main() {
  test('a correct hard answer raises mastery more than an easy one', () {
    const start = MasteryState();
    final easy = applyAttempt(start, score: 1, difficulty: 1, correct: true);
    final hard = applyAttempt(start, score: 1, difficulty: 5, correct: true);
    expect(easy.mastery, greaterThan(start.mastery));
    expect(hard.mastery, greaterThan(easy.mastery));
  });

  test('a wrong answer lowers mastery and counts a wrong streak', () {
    const start = MasteryState(mastery: 0.8, confidence: 0.5, attempts: 10);
    final next = applyAttempt(start, score: 0, difficulty: 3, correct: false);
    expect(next.mastery, lessThan(0.8));
    expect(next.streakWrong, 1);
    expect(next.streakCorrect, 0);
    expect(next.correct, 0);
  });

  test('the learning rate shrinks as evidence accumulates', () {
    const novice = MasteryState(mastery: 0.5);
    const veteran = MasteryState(mastery: 0.5, attempts: 60);
    final noviceStep =
        applyAttempt(novice, score: 1, difficulty: 3, correct: true).mastery -
        0.5;
    final veteranStep =
        applyAttempt(veteran, score: 1, difficulty: 3, correct: true).mastery -
        0.5;
    expect(noviceStep, greaterThan(veteranStep));
  });

  test('confidence grows with attempts and saturates', () {
    var state = const MasteryState();
    for (var i = 0; i < 30; i++) {
      state = applyAttempt(state, score: 1, difficulty: 3, correct: true);
    }
    expect(state.confidence, greaterThan(0.8));
    expect(state.confidence, lessThanOrEqualTo(1));
  });

  test('weakness: a wrong streak flags it, low confident mastery flags it', () {
    expect(const MasteryState(mastery: 0.3, confidence: 0.5).isWeak, isTrue);
    expect(const MasteryState(streakWrong: 2).isWeak, isTrue);
    // Low mastery without evidence is not yet a verdict.
    expect(const MasteryState(mastery: 0.2).isWeak, isFalse);
    expect(const MasteryState(mastery: 0.9, confidence: 0.9).isWeak, isFalse);
  });
}
