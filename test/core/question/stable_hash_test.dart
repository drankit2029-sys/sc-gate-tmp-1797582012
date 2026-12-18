/// Stable hash: pinned values so a change that breaks cross-run identity is
/// caught here, not by a duplicate slipping into a future pack.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/stable_hash.dart';

void main() {
  test('matches the FNV-1a 32-bit reference values', () {
    // Reference values computed independently (FNV-1a over UTF-8 bytes).
    expect(stableHash(''), 0x811c9dc5);
    expect(stableHash('hello'), 0x4f9f2cab);
    expect(stableHash('q1'), 0x9c4c9197);
  });

  test('is deterministic and distinguishes inputs', () {
    expect(stableHash('question-1'), stableHash('question-1'));
    expect(stableHash('question-1'), isNot(stableHash('question-2')));
  });
}
