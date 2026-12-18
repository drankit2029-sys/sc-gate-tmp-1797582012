/// Vault query helpers: the tag codec that the SQL filter shares.
///
/// The search/cause filtering itself moved into SQL and is covered against
/// an in-memory database in test/data/vault_query_test.dart.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/vault/ui/vault_card_query.dart';

void main() {
  group('tags', () {
    test('decode tolerates corrupt JSON and non-string entries', () {
      expect(decodeTags('["units"," optics "]'), ['units', 'optics']);
      expect(decodeTags('{not json'), isEmpty);
      expect(decodeTags('"text"'), isEmpty);
      expect(decodeTags('[1, null, "ok"]'), ['ok']);
    });

    test('encode trims, drops empties and dedupes case-insensitively', () {
      expect(
        encodeTags([' units ', 'Units', '', 'physics', 'PHYSICS']),
        '["units","physics"]',
      );
    });
  });
}
