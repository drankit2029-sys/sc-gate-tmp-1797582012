/// Guards the bundled generated pack: it parses cleanly, maps to the locked
/// syllabus, has unique ids and every option answer key is a real option.
///
/// The seed and authored packs had guards; generated_v1 shipped with none
/// (r87 panel), so a bad template output could reach students unchallenged.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';

void main() {
  final packText = File('assets/question_bank/generated_v1.json')
      .readAsStringSync();
  final knownIds = {
    for (final item in SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    ).items)
      item.id,
  };

  test('the generated pack parses and maps to the locked syllabus', () {
    final result = parseQuestionPack(packText);
    expect(result.errors, isEmpty);
    expect(result.questions, isNotEmpty);
    final ids = <String>{};
    for (final q in result.questions) {
      expect(ids.add(q.id), isTrue, reason: 'duplicate id ${q.id}');
      expect(knownIds, contains(q.chapterId), reason: q.id);
    }
  });

  test('every option answer key points at one of its options', () {
    final result = parseQuestionPack(packText);
    for (final q in result.questions) {
      final answer = q.answer;
      if (answer is! OptionAnswer) continue;
      final keys = {for (final option in q.options) option.key};
      for (final key in answer.keys) {
        expect(keys, contains(key), reason: q.id);
      }
    }
  });
}
