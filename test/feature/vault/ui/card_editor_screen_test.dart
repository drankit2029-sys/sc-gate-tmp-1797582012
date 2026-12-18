import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/feature/vault/ui/draft_store.dart';
import 'package:study_companion/feature/vault/ui/vault_card_query.dart';

import 'vault_test_support.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('save is blocked until the front is filled in', (tester) async {
    await pumpEditor(tester, db);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Front is required'), findsOneWidget);
    expect(await allVaultCards(db), isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Now valid',
    );
    await tester.pump();
    expect(find.text('Front is required'), findsNothing);

    await unmount(tester);
  });

  testWidgets('a double tap on Save inserts one card', (tester) async {
    await pumpEditor(tester, db);
    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Only once',
    );
    await tester.enterText(find.byKey(const ValueKey('editor-back')), 'Answer');
    await tester.pump();

    // Two taps before the insert resolves: the second must be inert.
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(await allVaultCards(db), hasLength(1));
  });

  testWidgets('a text card without a back is blocked', (tester) async {
    await pumpEditor(tester, db);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Only a question',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Back is required (or add an image)'), findsOneWidget);
    expect(await allVaultCards(db), isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('editor-back')),
      'Now an answer',
    );
    await tester.pump();
    expect(find.text('Back is required (or add an image)'), findsNothing);

    await unmount(tester);
  });

  testWidgets('a photo-only card saves with a generated front label', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      db,
      initialImagePath: '/tmp/captured-question.jpg',
    );

    // No front typed: the photo is the content, the label is generated.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Front is required'), findsNothing);
    final card = (await allVaultCards(db)).single;
    expect(card.front, 'Photo mistake');
    expect(card.imagePath, '/tmp/captured-question.jpg');

    await unmount(tester);
  });

  testWidgets('photo-only labels carry the cause so they are distinct', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      db,
      initialImagePath: '/tmp/captured-question.jpg',
    );

    await tester.tap(find.text('No cause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A - Application').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final card = (await allVaultCards(db)).single;
    expect(card.front, 'Photo mistake · Application');

    await unmount(tester);
  });

  testWidgets('an unknown chapter id does not trip the dropdown', (
    tester,
  ) async {
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    // OMR-sourced cards can carry paper ids the bundled seed does not know.
    final id = await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'Imported card',
            back: '',
            cardType: 'mistake',
            syllabusItemId: const Value('bogus-paper-id'),
            createdAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          ),
        );
    final card = await (db.select(
      db.cards,
    )..where((t) => t.id.equals(id))).getSingle();

    await pumpEditor(tester, db, card: card, seedLoader: () async => seed);
    await tester.pumpAndSettle();

    // Treated as "no chapter" instead of asserting on a value outside the
    // dropdown's items (round 26 panel).
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('editor-syllabus')), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a chapter can be picked and is saved on the card', (
    tester,
  ) async {
    // A file-based loader resolves without real async I/O: the bundled asset
    // load can outlive the fake clock in a widget test.
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    await pumpEditor(tester, db, seedLoader: () async => seed);
    await tester.pumpAndSettle();

    final picker = find.byKey(const ValueKey('editor-syllabus'));
    expect(picker, findsOneWidget);

    final chapter = seed.items.first;

    await tester.tap(picker);
    await tester.pumpAndSettle();
    final menuItem = find.textContaining(chapter.title).last;
    await tester.ensureVisible(menuItem);
    await tester.pumpAndSettle();
    await tester.tap(menuItem);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Chapter card',
    );
    await tester.enterText(
      find.byKey(const ValueKey('editor-back')),
      'Chapter answer',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final card = (await allVaultCards(db)).single;
    expect(card.syllabusItemId, chapter.id);

    await unmount(tester);
  });

  testWidgets('creates a card with cause and tags', (tester) async {
    await pumpEditor(tester, db);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      '  Forgot the units  ',
    );
    await tester.enterText(
      find.byKey(const ValueKey('editor-back')),
      'Always check units',
    );
    await tester.enterText(
      find.byKey(const ValueKey('editor-tags')),
      'units, physics, units',
    );

    await tester.tap(find.byKey(const ValueKey('editor-cause')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A - Application').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final cards = await allVaultCards(db);
    expect(cards, hasLength(1));
    final card = cards.single;
    expect(card.front, 'Forgot the units');
    expect(card.back, 'Always check units');
    expect(card.cause, 'A');
    expect(decodeTags(card.tagsJson), ['units', 'physics']);
    expect(card.cardType, 'mistake');

    await unmount(tester);
  });

  testWidgets('editing updates the row and its updatedAt', (tester) async {
    final original = await insertVaultCard(
      db,
      front: 'Old front',
      back: 'Old back',
      cause: 'R',
      createdAt: DateTime(2026, 1, 1),
    );

    await pumpEditor(tester, db, card: original);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'New front',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final cards = await allVaultCards(db);
    expect(cards, hasLength(1));
    expect(cards.single.id, original.id);
    expect(cards.single.front, 'New front');
    expect(cards.single.back, 'Old back');
    expect(cards.single.cause, 'R');
    expect(cards.single.updatedAt.isAfter(original.updatedAt), isTrue);

    await unmount(tester);
  });

  testWidgets('draft autosaves and is offered after a simulated kill', (
    tester,
  ) async {
    await pumpEditor(tester, db);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Draft front',
    );
    await tester.enterText(
      find.byKey(const ValueKey('editor-back')),
      'Draft back',
    );
    await tester.enterText(find.byKey(const ValueKey('editor-tags')), 'resume');

    // Past the ~500 ms debounce, then let the database write finish.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    final stored = await DraftStore(SettingsRepository(db)).load(null);
    expect(stored, isNotNull);
    expect(stored!.front, 'Draft front');

    // Simulate a process kill: tear the tree down without saving the card.
    await unmount(tester);
    expect(await allVaultCards(db), isEmpty);

    await pumpEditor(tester, db);
    expect(find.text('Restore draft?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();

    final front = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-front')),
    );
    final back = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-back')),
    );
    final tags = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-tags')),
    );
    expect(front.controller!.text, 'Draft front');
    expect(back.controller!.text, 'Draft back');
    expect(tags.controller!.text, 'resume');

    await unmount(tester);
  });

  testWidgets('discarding a draft stops it being offered again', (
    tester,
  ) async {
    await pumpEditor(tester, db);
    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Throwaway',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    await unmount(tester);
    await pumpEditor(tester, db);
    expect(find.text('Restore draft?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(await DraftStore(SettingsRepository(db)).load(null), isNull);

    await unmount(tester);
    await pumpEditor(tester, db);
    expect(find.text('Restore draft?'), findsNothing);

    await unmount(tester);
  });

  testWidgets('saving clears the draft', (tester) async {
    await pumpEditor(tester, db);
    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Saved card',
    );
    await tester.enterText(
      find.byKey(const ValueKey('editor-back')),
      'Saved answer',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(await DraftStore(SettingsRepository(db)).load(null), isNotNull);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(await DraftStore(SettingsRepository(db)).load(null), isNull);
    expect(await allVaultCards(db), hasLength(1));

    await unmount(tester);
  });
}
