/// R6-1 guard: the bundled bank's single-correct keys must stay balanced.
///
/// Runtime display rotates options, but a pack that stores 43% "A" keys
/// still trains guessing and leaks through every surface that forgets to
/// rotate. This test pins the aggregate distribution across all bundled
/// packs so a future merge cannot silently skew it again.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';

void main() {
  const packs = <String>[
    'assets/question_bank/seed_questions.json',
    'assets/question_bank/generated_v1.json',
    'assets/question_bank/generated_v2.json',
    'assets/question_bank/authored_v1.json',
  ];

  test('MCQ_SINGLE correct keys are balanced across A-D', () {
    final counts = <String, int>{'A': 0, 'B': 0, 'C': 0, 'D': 0};
    var total = 0;
    for (final path in packs) {
      final result = parseQuestionPack(File(path).readAsStringSync());
      expect(result.errors, isEmpty, reason: path);
      for (final q in result.questions) {
        if (q.type != QuestionType.mcqSingle) continue;
        final answer = q.answer;
        if (answer is! OptionAnswer || answer.keys.length != 1) continue;
        final key = answer.keys.single;
        if (!counts.containsKey(key)) continue;
        counts[key] = counts[key]! + 1;
        total++;
      }
    }
    expect(total, greaterThan(1000));
    for (final entry in counts.entries) {
      final share = entry.value / total;
      expect(
        share,
        inInclusiveRange(0.20, 0.30),
        reason: '${entry.key} share $share outside 20-30% ($counts)',
      );
    }
  });
}
