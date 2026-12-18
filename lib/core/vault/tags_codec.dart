/// The tags JSON codec for [CardRow.tagsJson].
///
/// Lives in core so both the data layer (CardRepository) and the Vault UI can
/// use it without the data layer importing a feature.
library;

import 'dart:convert';

/// Tags stored in a card's `tagsJson`, tolerating a corrupt or legacy value.
List<String> decodeTags(String tagsJson) {
  try {
    final decoded = jsonDecode(tagsJson);
    if (decoded is List) {
      return [
        for (final tag in decoded)
          if (tag is String && tag.trim().isNotEmpty) tag.trim(),
      ];
    }
  } on FormatException {
    // Corrupt JSON is treated as "no tags" rather than failing the list.
  }
  return const [];
}

/// JSON for [tags]: trimmed, empties dropped, case-insensitive duplicates
/// removed in first-seen order.
String encodeTags(Iterable<String> tags) {
  final seen = <String>{};
  final clean = <String>[];
  for (final raw in tags) {
    final tag = raw.trim();
    if (tag.isEmpty || !seen.add(tag.toLowerCase())) continue;
    clean.add(tag);
  }
  return jsonEncode(clean);
}
