// Exhaustive table tests for the JEE Advanced multi-correct scheme:
// +4 exact, +3 only for three of four, +2 for two chosen, +1 for one chosen,
// 0 empty, -1 for any wrong option (2026; 2025 was -2).

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/omr/multi_key_scheme.dart';

void main() {
  test('all correct options selected earns +4', () {
    for (final keys in <Set<int>>[
      <int>{0},
      <int>{0, 1},
      <int>{0, 1, 2},
      <int>{0, 1, 2, 3},
    ]) {
      final result = gradeMultiKey(keys, keys);
      expect(result.marks, 4, reason: '$keys');
      expect(result.outcome, MultiKeyOutcome.allCorrect, reason: '$keys');
    }
  });

  test('+3 only when all four are correct and three are chosen', () {
    final result = gradeMultiKey(<int>{0, 1, 2, 3}, <int>{0, 1, 2});
    expect(result.marks, 3);
    expect(result.outcome, MultiKeyOutcome.threeOfFour);

    // With three correct options, choosing all three is full marks, not +3.
    expect(gradeMultiKey(<int>{0, 1, 2}, <int>{0, 1, 2}).marks, 4);
    // ... and choosing two of them is +2, not +3.
    final two = gradeMultiKey(<int>{0, 1, 2}, <int>{0, 1});
    expect(two.marks, 2);
    expect(two.outcome, MultiKeyOutcome.twoSelected);
  });

  test('+2 when at least three are correct and two are chosen', () {
    for (final entry in <(Set<int>, Set<int>)>[
      (<int>{0, 1, 2}, <int>{0, 2}),
      (<int>{0, 1, 2, 3}, <int>{1, 3}),
      (<int>{0, 1, 2, 3}, <int>{2, 3}),
    ]) {
      final result = gradeMultiKey(entry.$1, entry.$2);
      expect(result.marks, 2, reason: '$entry');
      expect(result.outcome, MultiKeyOutcome.twoSelected, reason: '$entry');
    }
  });

  test('+1 when at least two are correct and one is chosen', () {
    for (final entry in <(Set<int>, Set<int>)>[
      (<int>{0, 1}, <int>{1}),
      (<int>{0, 1, 2}, <int>{2}),
      (<int>{0, 1, 2, 3}, <int>{0}),
    ]) {
      final result = gradeMultiKey(entry.$1, entry.$2);
      expect(result.marks, 1, reason: '$entry');
      expect(result.outcome, MultiKeyOutcome.oneSelected, reason: '$entry');
    }
  });

  test('a wrong option is -1 in 2026', () {
    for (final entry in <(Set<int>, Set<int>)>[
      (<int>{0, 1}, <int>{0, 2}),
      (<int>{0}, <int>{1}),
      // Three chosen from a four-key question, one of them wrong: the +3 row
      // does not apply.
      (<int>{0, 1, 2, 3}, <int>{0, 1, 4}),
      (<int>{0, 1, 2, 3}, <int>{0, 1, 2, 4}),
    ]) {
      final result = gradeMultiKey(entry.$1, entry.$2);
      expect(result.marks, -1, reason: '$entry');
      expect(result.outcome, MultiKeyOutcome.wrong, reason: '$entry');
    }
  });

  test('the 2025 penalty is a parameter, not hard-coded', () {
    final result = gradeMultiKey(
      <int>{0, 1},
      <int>{0, 2},
      wrongOptionPenalty: -2,
    );
    expect(result.marks, -2);
    expect(result.outcome, MultiKeyOutcome.wrong);
  });

  test('nothing selected is unattempted', () {
    for (final keys in <Set<int>>[
      <int>{},
      <int>{0},
      <int>{0, 1, 2, 3},
    ]) {
      final result = gradeMultiKey(keys, <int>{});
      expect(result.marks, 0, reason: '$keys');
      expect(result.outcome, MultiKeyOutcome.unattempted, reason: '$keys');
    }
  });

  test('the table holds for every 4-option key/selection pair', () {
    final subsets = <Set<int>>[
      for (var mask = 0; mask < 16; mask++)
        <int>{
          for (var option = 0; option < 4; option++)
            if ((mask & (1 << option)) != 0) option,
        },
    ];

    for (final keys in subsets) {
      for (final selected in subsets) {
        final reason = 'keys=$keys selected=$selected';
        final result = gradeMultiKey(keys, selected);
        final wrong = selected.any((option) => !keys.contains(option));
        final k = keys.length;
        final s = selected.length;

        if (s == 0) {
          expect(result.marks, 0, reason: reason);
        } else if (wrong) {
          expect(result.marks, -1, reason: reason);
        } else if (s == k) {
          expect(result.marks, 4, reason: reason);
        } else if (k == 4 && s == 3) {
          expect(result.marks, 3, reason: reason);
        } else if (s == 2) {
          expect(result.marks, 2, reason: reason);
        } else if (s == 1) {
          expect(result.marks, 1, reason: reason);
        } else {
          fail('uncovered $reason');
        }
      }
    }
  });
}
