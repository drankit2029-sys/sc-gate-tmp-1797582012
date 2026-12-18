/// Small JSON readers shared by the paper and quick-log import schemas.
///
/// Both validators accept the same shapes and apply the same integer-only
/// rule; one copy keeps them from drifting apart.
library;

String asString(Object? value) => value is String ? value : '';

int asInt(Object? value) => value is num ? value.toInt() : 0;

/// True when any number in [value] is not a whole number.
///
/// The import schema is integer-only: a fractional number such as -0.9 used
/// to truncate to 0 and slip past the negative checks, and 2.9 silently
/// became 2 (round 30 panel). JSON integers decode as int; only a written
/// decimal becomes a double.
bool hasNonIntegralNumber(Object? value) {
  // Non-finite (1e400 decodes as infinity) is invalid too: it used to pass
  // the truncation test and then throw on toInt().
  if (value is double) {
    return !value.isFinite || value != value.truncateToDouble();
  }
  if (value is List) return value.any(hasNonIntegralNumber);
  if (value is Map) return value.values.any(hasNonIntegralNumber);
  return false;
}
