// Cause codes: the sets every Vault/quick-log surface reads must agree.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/vault/cause_taxonomy.dart';

void main() {
  test('known, display order and labels describe the same codes', () {
    expect(CauseCodes.displayOrder.toSet(), CauseCodes.known);
    expect(CauseCodes.labels.keys.toSet(), CauseCodes.known);
    expect(CauseCodes.displayOrder.toSet(), hasLength(CauseCodes.known.length));
    for (final label in CauseCodes.labels.values) {
      expect(label.trim(), isNotEmpty);
    }
  });

  test('the canonical codes are exactly A/R/W/S/T', () {
    expect(CauseCodes.known, {'A', 'R', 'W', 'S', 'T'});
  });
}
