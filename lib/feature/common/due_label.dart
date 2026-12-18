/// Relative due-time labels shared by Review, Dashboard and the Vault.
///
/// Every function takes [now] so widget tests are deterministic; the callers
/// pass `DateTime.now()` at build time. The strings are intentionally short:
/// they sit in metric footnotes, review strips and 12px vault chips.
library;

/// Earliest due time strictly after [now], or null when nothing is scheduled
/// ahead. Null dues (never-reviewed cards) and already-due cards are ignored.
DateTime? earliestNextDue(Iterable<DateTime?> dues, DateTime now) {
  DateTime? next;
  for (final due in dues) {
    if (due == null || !due.isAfter(now)) continue;
    if (next == null || due.isBefore(next)) next = due;
  }
  return next;
}

/// Humanized distance to [due], e.g. `in 10 min`, `in 3 h`, `tomorrow`,
/// `in 5 days` or `on 2026-12-20`.
String dueInLabel(DateTime due, DateTime now) {
  final delta = due.difference(now);
  if (delta.inMinutes < 1) return 'in less than a minute';
  if (delta.inMinutes < 60) return 'in ${delta.inMinutes} min';
  if (delta.inHours < 24) return 'in ${delta.inHours} h';
  if (delta.inDays == 1) return 'tomorrow';
  if (delta.inDays < 7) return 'in ${delta.inDays} days';
  final local = due.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return 'on ${local.year}-${two(local.month)}-${two(local.day)}';
}

/// The line shown in the Review up-next area after a grade:
/// `Next review in 3 days`.
String nextReviewLabel(DateTime due, DateTime now) =>
    'Next review ${dueInLabel(due, now)}';

/// Compact chip label for a Vault tile, e.g. `Due now`, `Due today`,
/// `Due tomorrow`, `in 3 d`.
String dueChipLabel(DateTime due, DateTime now) {
  if (!due.isAfter(now)) return 'Due now';
  final localDue = due.toLocal();
  final localNow = now.toLocal();
  // Calendar dates in UTC: a local difference across a DST change is 23 or
  // 25 hours, and inDays would call a tomorrow 0 days away (round 35 panel).
  final dueDay = DateTime.utc(localDue.year, localDue.month, localDue.day);
  final today = DateTime.utc(localNow.year, localNow.month, localNow.day);
  final days = dueDay.difference(today).inDays;
  if (days == 0) return 'Due today';
  if (days == 1) return 'Due tomorrow';
  if (days < 7) return 'in $days d';
  return 'Due ${localDue.month}/${localDue.day}';
}

/// Ultra-short interval for grade previews: `10m`, `4h`, `12d`.
///
/// Rounded down and floored at one unit so a preview never reads `0m`.
String shortIntervalLabel(DateTime due, DateTime now) {
  final delta = due.difference(now);
  if (delta.inMinutes < 60) {
    return '${delta.inMinutes < 1 ? 1 : delta.inMinutes}m';
  }
  if (delta.inHours < 24) return '${delta.inHours}h';
  return '${delta.inDays}d';
}
