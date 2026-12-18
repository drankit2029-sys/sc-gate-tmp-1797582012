import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/common/due_label.dart';

void main() {
  test('shortIntervalLabel stays compact and never reads 0m', () {
    final now = DateTime.utc(2026, 1, 1, 12);
    expect(
      shortIntervalLabel(now.add(const Duration(minutes: 10)), now),
      '10m',
    );
    expect(shortIntervalLabel(now.add(const Duration(hours: 4)), now), '4h');
    expect(shortIntervalLabel(now.add(const Duration(days: 12)), now), '12d');
    expect(shortIntervalLabel(now.add(const Duration(seconds: 20)), now), '1m');
  });
}
