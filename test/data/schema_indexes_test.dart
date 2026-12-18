// The hot-query indexes exist on fresh and reopened databases.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';

const Set<String> _expected = {
  'idx_cards_due_at',
  'idx_cards_syllabus',
  'idx_reviews_card',
  'idx_attempts_created',
  'idx_question_attempts_question',
  'idx_question_attempts_chapter',
  'idx_question_attempts_session',
  'idx_questions_status_chapter',
  // v5: sampling and the hot order columns.
  'idx_questions_random_key',
  'idx_cards_created_at',
  'idx_reviews_reviewed_at',
  'idx_question_attempts_created',
  'idx_attempts_finished_at',
};

Future<Set<String>> _indexNames(AppDatabase db) async {
  final rows = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index' "
        "AND name LIKE 'idx_%'",
      )
      .get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

void main() {
  test('a fresh database carries every hot-query index', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await _indexNames(db), _expected);
  });

  test('reopening an indexed database does not duplicate anything', () async {
    final dir = Directory.systemTemp.createTempSync('schema_idx_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final first = AppDatabase(NativeDatabase(file));
    await first.customSelect('SELECT 1').get();
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    expect(await _indexNames(second), _expected);
  });
}
