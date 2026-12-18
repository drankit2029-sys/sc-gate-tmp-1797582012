// Today snapshot: honest fractions and copy.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/revision/today_snapshot.dart';

TodaySnapshot _snap({int goalTotal = 0, int completed = 0}) =>
    TodaySnapshot(goalTotal: goalTotal, completed: completed);

void main() {
  test('the fraction fills with completed work and never overflows', () {
    expect(_snap(goalTotal: 20, completed: 5).goalFraction, 0.25);
    expect(_snap(goalTotal: 20, completed: 20).goalFraction, 1);
    expect(_snap(goalTotal: 20, completed: 40).goalFraction, 1);
  });

  test('no goal means no fraction unless something was done', () {
    expect(_snap().goalFraction, 0);
    expect(_snap(completed: 1).goalFraction, 1);
    expect(_snap().isDone, isFalse);
    expect(_snap(completed: 1).isDone, isTrue);
  });

  test('the headline states what is left, without pressure copy', () {
    expect(_snap(goalTotal: 3, completed: 1).headline, '2 reviews left today.');
    expect(_snap(goalTotal: 2, completed: 1).headline, '1 review left today.');
    expect(
      _snap(goalTotal: 3, completed: 3).headline,
      'Today\'s goal is done.',
    );
    expect(_snap().headline, 'Nothing is due today.');
  });

  test('the ring label is plain counts', () {
    expect(_snap(goalTotal: 20, completed: 12).progressLabel, '12 / 20');
  });
}
