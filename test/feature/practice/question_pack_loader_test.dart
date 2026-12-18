import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/practice/question_pack_loader.dart';

import 'practice_fixtures.dart';

void main() {
  late AppDatabase db;
  late QuestionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = QuestionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('load inserts valid entries and reports invalid ones', () async {
    final loader = QuestionPackLoader(
      repository: repo,
      bundle: FakePackBundle(),
    );
    final result = await loader.load();
    expect(result.inserted, 2);
    expect(result.errors.keys, [2]);
    expect(await repo.countQuestions(), 2);

    final mcq = await repo.getQuestion('t_phy_mcq_1');
    expect(mcq, isNotNull);
    expect(mcq!.type, 'MCQ_SINGLE');
    expect(mcq.subject, 'PHYSICS');
    expect(mcq.randomKey, isNot(0));
  });

  test(
    'an unchanged pack is not re-upserted when a stamp store is given',
    () async {
      final settings = SettingsRepository(db);
      final loader = QuestionPackLoader(
        repository: repo,
        bundle: FakePackBundle(),
        settings: settings,
      );

      expect((await loader.load()).inserted, 2);

      // Same content: the seed pack is skipped, so nothing is inserted.
      expect((await loader.load()).inserted, 0);

      // A restored backup carries the stamp while the bank is rebuilt from
      // assets: an empty bank must never be skipped.
      await db.delete(db.questions).go();
      expect((await loader.load()).inserted, 2);

      // A changed pack body is loaded again.
      final changed = QuestionPackLoader(
        repository: repo,
        bundle: FakePackBundle(
          content: testPackJson.replaceAll('newton', 'joule'),
        ),
        settings: settings,
      );
      expect((await changed.load()).inserted, 2);
    },
  );

  test('ensure loads only when the bank is empty', () async {
    final loader = QuestionPackLoader(
      repository: repo,
      bundle: FakePackBundle(),
    );
    final first = await ensureBundledQuestionsLoaded(repo, loader: loader);
    expect(first, isNotNull);
    expect(first!.inserted, 2);
    // Idempotent guard: nothing is re-read once rows are served.
    final second = await ensureBundledQuestionsLoaded(repo, loader: loader);
    expect(second, isNull);
    expect(await repo.countQuestions(), 2);
  });

  test('a missing pack asset is reported per pack, not thrown', () async {
    final loader = QuestionPackLoader(
      repository: repo,
      bundle: FakePackBundle(),
    );
    final result = await loader.load();
    expect(result.inserted, 2);
    // Only the seed pack is served in this test: every other default pack is
    // recorded as unreadable, and the seed still loads.
    expect(
      result.packErrors.keys,
      isNot(contains('assets/question_bank/seed_questions.json')),
    );
    expect(result.packErrors, isNotEmpty);
    expect(await repo.countQuestions(), 2);
  });

  test('reload is idempotent (upsert, no duplicates)', () async {
    final loader = QuestionPackLoader(
      repository: repo,
      bundle: FakePackBundle(),
    );
    await loader.load();
    await loader.load();
    expect(await repo.countQuestions(), 2);
  });
}
