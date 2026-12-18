/// Pure-Dart model for JEE (Main) Section-B integer entry (M5b).
///
/// The real CBT enters an integer with the mouse on an on-screen numeric
/// keypad, rounded to the nearest integer (research/02 §2.2 and §5 `[J25]`).
/// This model owns the append / backspace / clear / sign rules so the keypad
/// is unit-testable without Flutter, and the CBT screen only renders it.
///
/// Leading-zero decision: the entry is the canonical decimal form of the
/// integer, so a leading zero is replaced by the next digit (`0` then `7`
/// becomes `7`) while a lone `0` stays valid. The grading engine compares
/// integers, so `007` and `7` would grade identically; normalising keeps the
/// displayed value and the graded value the same thing.
///
/// Empty text means the question is unanswered. A lone `-` is also
/// unanswered (no integer value yet) but is shown so the student can type a
/// negative answer. There is no exam-mandated digit cap: [maxDigits] is a
/// plain implementation guard against overflow so `int.tryParse` never
/// silently loses a digit.
library;

/// In-progress integer entry for one JEE Section-B question.
final class NumericEntry {
  const NumericEntry._(this.text);

  /// Nothing entered (unanswered).
  static const NumericEntry empty = NumericEntry._('');

  /// Longest magnitude kept (digits only); a 9-digit integer always fits a
  /// 64-bit Dart int. The optional leading `-` does not count toward this.
  static const int maxDigits = 9;

  /// Canonical decimal text, or '' when empty. May be '-' while the student
  /// is mid-entry on a negative number.
  final String text;

  bool get isEmpty => text.isEmpty;

  bool get isNotEmpty => text.isNotEmpty;

  bool get _negative => text.startsWith('-');

  String get _digits => _negative ? text.substring(1) : text;

  /// Entered value, or null when empty / a lone '-' / unparsable.
  int? get value {
    if (text.isEmpty || text == '-') return null;
    return int.tryParse(text);
  }

  /// Appends [digit] (0-9), replacing a leading zero first.
  NumericEntry appendDigit(int digit) {
    if (digit < 0 || digit > 9) {
      throw ArgumentError.value(digit, 'digit', 'must be 0-9');
    }
    final digits = _digits;
    if (digits.length >= maxDigits) return this;
    if (digits == '0') {
      // Replace a lone zero (or "-0") with the digit.
      return NumericEntry._('${_negative ? '-' : ''}$digit');
    }
    return NumericEntry._('$text$digit');
  }

  /// Toggles the leading minus sign. '-' alone is shown but has no value.
  NumericEntry toggleSign() {
    if (text.isEmpty) return const NumericEntry._('-');
    if (text == '-') return empty;
    if (_negative) return NumericEntry._(_digits);
    return NumericEntry._('-$text');
  }

  /// Removes the last character; empty stays empty.
  NumericEntry backspace() =>
      text.isEmpty ? this : NumericEntry._(text.substring(0, text.length - 1));

  /// Clears the entry.
  NumericEntry clear() => empty;

  @override
  bool operator ==(Object other) => other is NumericEntry && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'NumericEntry($text)';
}
