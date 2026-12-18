/// Shared limits for JSON parsed from untrusted import files.
library;

/// Ceiling on JSON container nesting accepted from an import file.
///
/// The JSON decoder and the import validators both recurse once per level,
/// so an absurdly nested file (a few hundred kilobytes of `[[[[…`) can
/// exhaust the stack before any size cap matters. 64 is far beyond any real
/// paper, backup or quick-log document.
const int maxImportJsonDepth = 64;

/// Whether [source] nests arrays/objects deeper than [maxDepth].
///
/// A cheap scan of the raw text - bracket depth outside strings, with string
/// escapes respected - run BEFORE decoding, so the recursive decoder never
/// sees a hostile depth.
bool jsonExceedsDepth(String source, {int maxDepth = maxImportJsonDepth}) {
  var depth = 0;
  var inString = false;
  var escaped = false;
  for (final unit in source.codeUnits) {
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (unit == 0x5C) {
        escaped = true;
      } else if (unit == 0x22) {
        inString = false;
      }
      continue;
    }
    if (unit == 0x22) {
      inString = true;
    } else if (unit == 0x5B || unit == 0x7B) {
      depth++;
      if (depth > maxDepth) return true;
    } else if (unit == 0x5D || unit == 0x7D) {
      depth--;
    }
  }
  return false;
}
