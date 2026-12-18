/// Guards the bundled seed pack: it parses cleanly and every diagram it
/// references actually ships.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/feature/practice/practice_session.dart';
import 'package:study_companion/feature/practice/question_pack_loader.dart';

import 'practice_fixtures.dart';

void main() {
  final packText = File('assets/question_bank/seed_questions.json')
      .readAsStringSync();
  final knownIds = {
    for (final item in SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    ).items)
      item.id,
  };

  test('the seed pack parses and maps to the locked syllabus', () {
    final result = parseQuestionPack(packText);
    expect(result.errors, isEmpty);
    expect(result.questions.length, greaterThanOrEqualTo(22));
    for (final q in result.questions) {
      expect(knownIds, contains(q.chapterId), reason: q.id);
    }
  });

  test('every referenced diagram is a real bundled asset', () {
    final result = parseQuestionPack(packText);
    final withDiagrams = result.questions
        .where((q) => q.imageAsset != null)
        .toList();
    expect(withDiagrams, isNotEmpty);
    for (final q in withDiagrams) {
      expect(
        File(q.imageAsset!).existsSync(),
        isTrue,
        reason: '${q.id} references a missing diagram ${q.imageAsset}',
      );
      expect(q.imageCaption, isNotNull, reason: '${q.id} has no caption');
      expect(q.imageAlt, isNotNull, reason: '${q.id} has no alt text');
    }
  });

  test('diagram questions are stored and read back with the image', () async {
    // Really store the pack and read the row back: asserting the asset path
    // on the parsed question proved nothing about persistence (r87 panel).
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = QuestionRepository(db);
    await QuestionPackLoader(
      repository: repository,
      bundle: FakePackBundle(
        content: packText,
        path: 'assets/question_bank/seed_questions.json',
      ),
    ).load();

    final diagram = parseQuestionPack(packText).questions
        .firstWhere((q) => q.imageAsset != null);
    final row = await repository.getQuestion(diagram.id);
    expect(row, isNotNull);
    final readBack = questionFromRow(row!)!;
    expect(readBack.imageAsset, diagram.imageAsset);
    expect(readBack.imageCaption, diagram.imageCaption);
    expect(readBack.imageAlt, diagram.imageAlt);
  });
}
