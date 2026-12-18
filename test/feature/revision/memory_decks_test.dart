// Memory decks: the shipped asset, structural errors, idempotent import.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/revision/memory_decks.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

void main() {
  test('the shipped asset parses and every chapter id is real', () {
    final library = MemoryDeckLibrary.parse(
      File('assets/memory_decks.json').readAsStringSync(),
    );
    expect(library.decks, hasLength(5));
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    final known = {for (final item in seed.items) item.id};
    for (final deck in library.decks) {
      expect(deck.cards, isNotEmpty);
      for (final card in deck.cards) {
        if (card.chapterId != null) {
          expect(known, contains(card.chapterId));
        }
      }
    }
  });

  test('structural errors are named, not half-loaded', () {
    expect(() => MemoryDeckLibrary.parse('{'), throwsFormatException);
    expect(
      () => MemoryDeckLibrary.parse('{"version": 2, "decks": []}'),
      throwsFormatException,
    );

    const duplicate =
        '{"version": 1, "decks": ['
        '{"id": "a", "title": "A", "subject": "S", '
        '"cards": [{"front": "f", "back": "b"}]},'
        '{"id": "a", "title": "B", "subject": "S", '
        '"cards": [{"front": "f", "back": "b"}]}]}';
    expect(
      () => MemoryDeckLibrary.parse(duplicate),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('duplicate deck id'),
        ),
      ),
    );

    const emptyFront =
        '{"version": 1, "decks": [{"id": "a", "title": "A", '
        '"subject": "S", "cards": [{"front": " ", "back": "b"}]}]}';
    expect(
      () => MemoryDeckLibrary.parse(emptyFront),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('front'),
        ),
      ),
    );
  });

  test('import is idempotent and keeps chapter and tags', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final cards = CardRepository(db);
    final deck = MemoryDeckLibrary.parse(
      File('assets/memory_decks.json').readAsStringSync(),
    ).decks.first;

    expect(await importMemoryDeck(deck, cards), deck.cards.length);
    expect(await importMemoryDeck(deck, cards), 0);

    final rows = await db.select(db.cards).get();
    expect(rows, hasLength(deck.cards.length));
    expect(rows.every((row) => row.cardType == 'memory'), isTrue);
    // dueAt null: the card enters the new-card queue like any fresh card.
    expect(rows.every((row) => row.dueAt == null), isTrue);
    final withChapter = rows.firstWhere((row) => row.syllabusItemId != null);
    expect(
      withChapter.syllabusItemId,
      deck.cards.firstWhere((c) => c.chapterId != null).chapterId,
    );
    expect(withChapter.tagsJson, isNot('[]'));
  });

  test('a repeated front inside one deck is imported once', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final cards = CardRepository(db);

    final added = await cards.insertMemoryCards([
      (front: 'Same', back: 'one', syllabusItemId: null, tags: const []),
      (front: 'Same', back: 'two', syllabusItemId: null, tags: const []),
      (front: 'Other', back: 'three', syllabusItemId: null, tags: const []),
    ]);
    expect(added, 2);
    final rows = await db.select(db.cards).get();
    expect(rows.map((row) => row.front).toSet(), {'Same', 'Other'});
  });
}
