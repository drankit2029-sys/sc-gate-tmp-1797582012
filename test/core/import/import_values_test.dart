import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/import_values.dart';

void main() {
  test('non-integral numbers are found anywhere in a JSON tree', () {
    expect(
      hasNonIntegralNumber({
        'a': [1, 2.5],
      }),
      isTrue,
    );
    expect(
      hasNonIntegralNumber({
        'a': [1, 2],
      }),
      isFalse,
    );
    expect(hasNonIntegralNumber(double.infinity), isTrue);
  });

  test('wrong JSON types read as the documented defaults', () {
    expect(asString(3), '');
    expect(asInt('3'), 0);
    expect(asInt(2.9), 2);
  });
}
