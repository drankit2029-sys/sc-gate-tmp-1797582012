/// The pre-decode nesting guard shared by every untrusted JSON import.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/json_depth.dart';

void main() {
  test('a deep document is rejected before decoding', () {
    final deep = '${'[' * 100}${']' * 100}';
    expect(jsonExceedsDepth(deep), isTrue);
  });

  test('a normal document passes', () {
    expect(jsonExceedsDepth('{"paper": {"questions": [1, 2, 3]}}'), isFalse);
  });

  test('brackets inside strings and escapes do not count', () {
    // 70 literal '[' inside a string (with an escaped quote) stay at depth 1.
    final body = '{"note": "${'[' * 70}\\"${'[' * 70}"}';
    expect(jsonExceedsDepth(body), isFalse);
  });

  test('the limit is the shared constant', () {
    final atLimit = '${'[' * maxImportJsonDepth}${']' * maxImportJsonDepth}';
    final overLimit =
        '${'[' * (maxImportJsonDepth + 1)}${']' * (maxImportJsonDepth + 1)}';
    expect(jsonExceedsDepth(atLimit), isFalse);
    expect(jsonExceedsDepth(overLimit), isTrue);
  });
}
