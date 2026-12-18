/// Resume-clock maths shared by every unfinished-attempt draft.
///
/// The OMR/JEE draft and the quick-test draft each carried their own copy
/// of this (r89 code-structure panel), so every resume fix had to be made
/// twice and would drift.
library;

/// A draft timestamped when it was saved and holding a remaining clock.
///
/// A kill is not a free pause for a timed attempt: resuming debits the wall
/// time the process was dead from the remaining clock.
mixin DraftClock {
  /// When the draft was written (UTC).
  DateTime get savedAt;

  /// Milliseconds left when it was saved; null when the draft carries no
  /// clock at all.
  int? get remainingMs;

  /// Wall time the process was dead since the save.
  ///
  /// Clamped at zero: a stored save time in the future (clock skew or a
  /// device clock change) must never credit the attempt extra time.
  int get deadMs {
    final dead = DateTime.now().toUtc().difference(savedAt).inMilliseconds;
    return dead < 0 ? 0 : dead;
  }

  /// Time left if resumed now; null when there is no clock to debit.
  int? get liveRemainingMs {
    final remaining = remainingMs;
    if (remaining == null) return null;
    final left = remaining - deadMs;
    return left < 0 ? 0 : left;
  }

  /// A draft with no time left would auto-submit on the first tick.
  bool get isExpired {
    final left = liveRemainingMs;
    return left != null && left <= 0;
  }
}
