// Unpractised mastery fades; recent evidence does not.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/mastery.dart';

void main() {
  final now = DateTime.utc(2026, 12, 17);

  test('no last-seen time means no decay', () {
    expect(decayedMastery(0.8, null, now), 0.8);
  });

  test('mastery halves after one half-life and quarters after two', () {
    expect(
      decayedMastery(0.8, now.subtract(const Duration(days: 21)), now),
      closeTo(0.4, 1e-9),
    );
    expect(
      decayedMastery(0.8, now.subtract(const Duration(days: 42)), now),
      closeTo(0.2, 1e-9),
    );
  });

  test('recent or future timestamps keep the value', () {
    expect(
      decayedMastery(0.8, now.subtract(const Duration(hours: 5)), now),
      closeTo(0.8, 0.02),
    );
    expect(decayedMastery(0.8, now.add(const Duration(days: 1)), now), 0.8);
  });
}
