// Burst-drill slices rotate across repeats instead of always taking the
// first N questions.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/burst_slice.dart';

List<PaperQuestion> _questions(int count) => [
  for (var index = 0; index < count; index++)
    PaperQuestion(correctKey: 0, syllabusItemId: 'chapter-$index'),
];

List<String> _chapters(List<PaperQuestion> slice) => [
  for (final question in slice) question.syllabusItemId,
];

void main() {
  test('offset 0 takes the first questions', () {
    expect(_chapters(burstSlice(_questions(25), 0, 10)), [
      for (var index = 0; index < 10; index++) 'chapter-$index',
    ]);
  });

  test('a later offset walks forward', () {
    expect(_chapters(burstSlice(_questions(25), 10, 10)).first, 'chapter-10');
  });

  test('the slice wraps around the end of the paper', () {
    final slice = _chapters(burstSlice(_questions(25), 20, 10));
    expect(slice.take(5), [
      for (var index = 20; index < 25; index++) 'chapter-$index',
    ]);
    expect(slice.skip(5).first, 'chapter-0');
    expect(slice, hasLength(10));
  });

  test('a short paper is fully covered and a huge offset wraps', () {
    expect(burstSlice(_questions(4), 0, 10), hasLength(4));
    expect(burstSlice(_questions(4), 9, 10).first.syllabusItemId, 'chapter-1');
  });

  test('an empty paper yields an empty slice', () {
    expect(burstSlice(const [], 3, 10), isEmpty);
  });
}
