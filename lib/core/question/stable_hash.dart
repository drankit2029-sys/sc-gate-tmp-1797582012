/// One stable string hash for identity that outlives a process.
///
/// FNV-1a 32-bit: stable across runs, platforms and Dart versions.
/// `String.hashCode` is not guaranteed stable (and is randomised in some
/// runtimes), so it must never be persisted or drive user-visible order.
library;

/// FNV-1a 32-bit hash of [text].
int stableHash(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}
