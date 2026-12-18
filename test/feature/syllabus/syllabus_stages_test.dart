// The stage clamp is pure logic used by the syllabus screen.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/syllabus/syllabus_stages.dart';

void main() {
  test('clamps to the valid stage range at both ends', () {
    expect(clampSyllabusStage(-5), 0);
    expect(clampSyllabusStage(-1), 0);
    expect(clampSyllabusStage(0), 0);
    expect(clampSyllabusStage(3), 3);
    expect(clampSyllabusStage(syllabusStageCount), syllabusStageCount);
    expect(clampSyllabusStage(syllabusStageCount + 1), syllabusStageCount);
  });
}
