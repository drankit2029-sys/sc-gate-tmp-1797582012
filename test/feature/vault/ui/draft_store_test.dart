import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/vault/ui/draft_store.dart';

void main() {
  late AppDatabase db;
  late DraftStore drafts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    drafts = DraftStore(SettingsRepository(db));
  });

  tearDown(() => db.close());

  test('keys are per card, with one shared slot for new cards', () {
    expect(DraftStore.keyFor(null), 'draft.new');
    expect(DraftStore.keyFor(7), 'draft.7');
  });

  test('round-trips a draft and clears it with JSON null', () async {
    expect(await drafts.load(null), isNull);

    await drafts.save(
      null,
      const CardDraft(
        front: 'Forgot units',
        back: 'Check the unit',
        cause: 'S',
        tags: ['units', 'physics'],
        imagePath: '/tmp/a.jpg',
      ),
    );

    final loaded = await drafts.load(null);
    expect(loaded, isNotNull);
    expect(loaded!.front, 'Forgot units');
    expect(loaded.back, 'Check the unit');
    expect(loaded.cause, 'S');
    expect(loaded.tags, ['units', 'physics']);
    expect(loaded.imagePath, '/tmp/a.jpg');
    expect(loaded.isEmpty, isFalse);

    await drafts.clear(null);
    expect(await drafts.load(null), isNull);
  });

  test('independent slots for different cards', () async {
    await drafts.save(1, const CardDraft(front: 'one'));
    await drafts.save(2, const CardDraft(front: 'two'));

    expect((await drafts.load(1))!.front, 'one');
    expect((await drafts.load(2))!.front, 'two');

    await drafts.clear(1);
    expect(await drafts.load(1), isNull);
    expect((await drafts.load(2))!.front, 'two');
  });

  test('corrupt and empty drafts load as null', () async {
    final settings = SettingsRepository(db);
    await settings.setJson(DraftStore.keyFor(null), '{not json');
    expect(await drafts.load(null), isNull);

    await settings.setJson(
      DraftStore.keyFor(3),
      '{"front":"  ","back":"","tags":[]}',
    );
    expect(await drafts.load(3), isNull);
  });
}
