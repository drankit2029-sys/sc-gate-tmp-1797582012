/// JEE Advanced multi-correct marking scheme (2026).
///
/// Pure Dart with no paper/answer model dependencies, so the table can be
/// tested exhaustively on its own. Option indexes are 0-based; the sets are
/// de-duplicated by construction.
library;

/// Why a multi-key answer earned its marks.
enum MultiKeyOutcome {
  /// Every correct option selected: +4.
  allCorrect,

  /// All four options are correct and exactly three were selected: +3.
  threeOfFour,

  /// At least three options are correct and exactly two were selected: +2.
  twoSelected,

  /// At least two options are correct and exactly one was selected: +1.
  oneSelected,

  /// Nothing selected: 0.
  unattempted,

  /// A wrong option was selected, or a combination the scheme does not
  /// cover: the wrong-option penalty (−1 in 2026; 2025 used −2).
  wrong,
}

/// Marks and the rule that produced them.
typedef MultiKeyGrade = ({int marks, MultiKeyOutcome outcome});

/// The JEE Advanced multi-correct award for [selected] against [keys].
///
/// With k = keys.length, s = selected.length and no wrong option:
/// s = k → +4; k = 4, s = 3 → +3; s = 2 → +2; s = 1 → +1; s = 0 → 0.
/// Selecting any option outside [keys] is the wrong-option penalty, as is any
/// other uncovered combination.
///
/// [wrongOptionPenalty] is a parameter because the official value changed
/// between years (−2 in 2025, −1 in 2026); the default is 2026.
MultiKeyGrade gradeMultiKey(
  Set<int> keys,
  Set<int> selected, {
  int wrongOptionPenalty = -1,
}) {
  if (selected.isEmpty) {
    return (marks: 0, outcome: MultiKeyOutcome.unattempted);
  }
  if (selected.any((option) => !keys.contains(option))) {
    return (marks: wrongOptionPenalty, outcome: MultiKeyOutcome.wrong);
  }
  final correct = keys.length;
  final chosen = selected.length;
  if (chosen == correct) {
    return (marks: 4, outcome: MultiKeyOutcome.allCorrect);
  }
  if (correct == 4 && chosen == 3) {
    return (marks: 3, outcome: MultiKeyOutcome.threeOfFour);
  }
  if (chosen == 2) {
    return (marks: 2, outcome: MultiKeyOutcome.twoSelected);
  }
  if (chosen == 1) {
    return (marks: 1, outcome: MultiKeyOutcome.oneSelected);
  }
  // Defensive: a subset that matched none of the official rows (a 5-option
  // key, for example) is not silently rewarded.
  return (marks: wrongOptionPenalty, outcome: MultiKeyOutcome.wrong);
}
