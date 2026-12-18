/// Guards the handcrafted authored pack: it must parse cleanly, use real
/// syllabus ids, and honor the difficulty ceilings per exam.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';

void main() {
  final packText = File('assets/question_bank/authored_v1.json')
      .readAsStringSync();
  final seed = SyllabusSeed.parse(
    File('assets/syllabus_seed.json').readAsStringSync(),
  );
  final knownIds = {for (final item in seed.items) item.id};

  test('every authored question parses', () {
    final result = parseQuestionPack(packText);
    expect(result.errors, isEmpty);
    expect(result.questions.length, greaterThanOrEqualTo(810));
  });

  test('every chapter maps to the locked syllabus seed', () {
    final result = parseQuestionPack(packText);
    final unknown = [
      for (final q in result.questions)
        if (!knownIds.contains(q.chapterId)) '${q.id}: ${q.chapterId}',
    ];
    expect(unknown, isEmpty);
  });

  test('ids are unique and difficulty stays in the exam ceiling', () {
    final result = parseQuestionPack(packText);
    final ids = result.questions.map((q) => q.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final q in result.questions) {
      expect(q.difficulty, inInclusiveRange(1, 5));
      if (q.exam == 'NEET') {
        expect(
          q.difficulty,
          lessThanOrEqualTo(4),
          reason: '${q.id}: NEET stays below JEE\'s hardest band',
        );
      }
    }
  });

  test('all categories appear and every option answer is a real option', () {
    final result = parseQuestionPack(packText);
    final types = result.questions.map((q) => q.type).toSet();
    expect(
      types,
      containsAll([
        QuestionType.mcqSingle,
        QuestionType.mcqMulti,
        QuestionType.numInt,
        QuestionType.assertionReason,
      ]),
    );
    for (final q in result.questions) {
      final answer = q.answer;
      if (answer is OptionAnswer) {
        final keys = q.options.map((o) => o.key).toSet();
        for (final k in answer.keys) {
          expect(keys, contains(k), reason: '${q.id}: answer $k not an option');
        }
      }
    }
  });

  test('no two authored questions repeat a stem together with options', () {
    // The rounds were authored independently; a shared question would make
    // the bank inflate without new practice value. Boilerplate stems
    // ("Select ALL the correct statements:") only collide when the options
    // also match, so the canonical key includes both.
    final result = parseQuestionPack(packText);
    final seen = <String, String>{};
    final duplicates = <String>[];
    for (final q in result.questions) {
      final canonical = [
        q.stem,
        for (final option in q.options) option.text,
      ].join('|').toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      final first = seen[canonical];
      if (first != null) {
        duplicates.add('${q.id} repeats $first');
      } else {
        seen[canonical] = q.id;
      }
    }
    expect(duplicates, isEmpty);
  });

  test('the pack is valid JSON with a stable pack id', () {
    final decoded = jsonDecode(packText) as Map<String, Object?>;
    expect(decoded['pack_id'], 'authored_v1');
  });
}
