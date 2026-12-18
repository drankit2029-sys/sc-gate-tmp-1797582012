/// Anki-style memory decks: front/back cards that must be memorised.
///
/// Parsed from `assets/memory_decks.json` and imported into the SAME FSRS
/// review queue as the Vault cards - no second scheduler, no second review
/// UI. Import is idempotent: a front that already exists as a memory card is
/// skipped, so re-importing a deck never duplicates it.
///
/// Technique: active recall (front asks, back answers) over spaced repetition
/// is the best-supported memorisation combination; see
/// revision-planner-brief.md.
library;

import 'dart:convert';

import '../../data/repositories/study_repository.dart';

/// One front/back memory item.
final class MemoryCard {
  const MemoryCard({
    required this.front,
    required this.back,
    this.chapterId,
    this.tags = const <String>[],
  });

  final String front;
  final String back;

  /// Syllabus item the fact belongs to, when it maps to one.
  final String? chapterId;
  final List<String> tags;
}

/// A named group of memory cards.
final class MemoryDeck {
  const MemoryDeck({
    required this.id,
    required this.title,
    required this.subject,
    required this.cards,
  });

  final String id;
  final String title;
  final String subject;
  final List<MemoryCard> cards;
}

/// The parsed `assets/memory_decks.json`.
final class MemoryDeckLibrary {
  const MemoryDeckLibrary(this.decks);

  final List<MemoryDeck> decks;

  /// Parses and validates the deck asset.
  ///
  /// Throws [FormatException] naming the deck/card on any structural error,
  /// so a broken asset fails loudly instead of half-loading.
  static MemoryDeckLibrary parse(String source) {
    final Object? raw;
    try {
      raw = jsonDecode(source);
    } on FormatException catch (error) {
      throw FormatException('memory decks: invalid JSON (${error.message})');
    }
    if (raw is! Map<String, Object?>) {
      throw const FormatException('memory decks: root must be an object');
    }
    if (raw['version'] != 1) {
      throw FormatException(
        'memory decks: unsupported version ${raw['version']}',
      );
    }
    final deckList = raw['decks'];
    if (deckList is! List || deckList.isEmpty) {
      throw const FormatException(
        'memory decks: "decks" must be a non-empty list',
      );
    }
    final ids = <String>{};
    final decks = <MemoryDeck>[];
    for (var d = 0; d < deckList.length; d++) {
      final entry = deckList[d];
      if (entry is! Map<String, Object?>) {
        throw FormatException('memory decks: deck $d must be an object');
      }
      final id = _text(entry['id'], 'deck $d id');
      if (!ids.add(id)) {
        throw FormatException('memory decks: duplicate deck id "$id"');
      }
      final title = _text(entry['title'], 'deck "$id" title');
      final subject = _text(entry['subject'], 'deck "$id" subject');
      final cardList = entry['cards'];
      if (cardList is! List || cardList.isEmpty) {
        throw FormatException('memory decks: deck "$id" needs cards');
      }
      final cards = <MemoryCard>[];
      for (var c = 0; c < cardList.length; c++) {
        final card = cardList[c];
        if (card is! Map<String, Object?>) {
          throw FormatException(
            'memory decks: "$id" card $c must be an object',
          );
        }
        final chapter = card['chapterId'];
        if (chapter != null && (chapter is! String || chapter.trim().isEmpty)) {
          throw FormatException(
            'memory decks: "$id" card $c chapterId must be a non-empty string',
          );
        }
        final tagsRaw = card['tags'];
        final tags = <String>[];
        if (tagsRaw != null) {
          if (tagsRaw is! List) {
            throw FormatException(
              'memory decks: "$id" card $c tags must be a list',
            );
          }
          for (final tag in tagsRaw) {
            if (tag is! String || tag.trim().isEmpty) {
              throw FormatException(
                'memory decks: "$id" card $c has an empty tag',
              );
            }
            tags.add(tag);
          }
        }
        cards.add(
          MemoryCard(
            front: _text(card['front'], '"$id" card $c front'),
            back: _text(card['back'], '"$id" card $c back'),
            chapterId: chapter as String?,
            tags: List<String>.unmodifiable(tags),
          ),
        );
      }
      decks.add(
        MemoryDeck(
          id: id,
          title: title,
          subject: subject,
          cards: List<MemoryCard>.unmodifiable(cards),
        ),
      );
    }
    return MemoryDeckLibrary(List<MemoryDeck>.unmodifiable(decks));
  }

  static String _text(Object? value, String what) {
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('memory decks: $what must be a non-empty string');
    }
    return value;
  }
}

/// Imports one deck into the review queue in one transaction; returns how
/// many cards were added (already-present fronts are skipped).
Future<int> importMemoryDeck(MemoryDeck deck, CardRepository cards) {
  return cards.insertMemoryCards([
    for (final card in deck.cards)
      (
        front: card.front,
        back: card.back,
        syllabusItemId: card.chapterId,
        tags: card.tags,
      ),
  ]);
}
