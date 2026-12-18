/// Editor drafts persisted in the Settings table so an in-progress card
/// survives a process kill (M3 resume-after-kill).
library;

import 'dart:convert';

import '../../../core/drafts/draft_keys.dart';
import '../../../data/repositories/study_repository.dart';

/// The editable fields of a Vault card, as stored in a draft.
class CardDraft {
  const CardDraft({
    this.front = '',
    this.back = '',
    this.cause,
    this.tags = const [],
    this.imagePath,
    this.syllabusItemId,
  });

  /// Tolerant decode: unknown or corrupt fields fall back to empty values.
  factory CardDraft.fromJson(Object? json) {
    if (json is! Map) return const CardDraft();
    final rawTags = json['tags'];
    return CardDraft(
      front: json['front'] is String ? json['front'] as String : '',
      back: json['back'] is String ? json['back'] as String : '',
      cause: json['cause'] is String ? json['cause'] as String : null,
      tags: rawTags is List
          ? [
              for (final tag in rawTags)
                if (tag is String) tag,
            ]
          : const [],
      imagePath: json['imagePath'] is String
          ? json['imagePath'] as String
          : null,
      syllabusItemId: json['syllabusItemId'] is String
          ? json['syllabusItemId'] as String
          : null,
    );
  }

  final String front;
  final String back;
  final String? cause;
  final List<String> tags;
  final String? imagePath;
  final String? syllabusItemId;

  /// True when nothing worth resuming has been entered.
  bool get isEmpty =>
      front.trim().isEmpty &&
      back.trim().isEmpty &&
      tags.isEmpty &&
      imagePath == null &&
      syllabusItemId == null;

  /// One-line summary shown in the "Restore draft?" prompt.
  String get preview {
    final parts = <String>[
      if (front.trim().isNotEmpty) front.trim(),
      if (back.trim().isNotEmpty) back.trim(),
      if (tags.isNotEmpty) tags.map((tag) => '#$tag').join(' '),
      if (imagePath != null) '[photo]',
    ];
    return parts.isEmpty ? '(empty draft)' : parts.join('\n');
  }

  Map<String, Object?> toJson() => {
    'front': front,
    'back': back,
    'cause': cause,
    'tags': tags,
    'imagePath': imagePath,
    'syllabusItemId': syllabusItemId,
  };
}

/// Reads and writes [CardDraft]s under `draft.<cardId|new>` in the Settings
/// table, one slot per card (and one shared slot for new cards).
class DraftStore {
  DraftStore(this._settings);

  final SettingsRepository _settings;

  static const String _prefix = draftSettingPrefix;

  /// Settings key for [cardId], or the shared new-card slot when null.
  static String keyFor(int? cardId) => '$_prefix${cardId ?? 'new'}';

  /// The stored draft, or null when absent, corrupt or empty.
  Future<CardDraft?> load(int? cardId) async {
    final raw = await _settings.getJson(keyFor(cardId));
    if (raw == null) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map) return null;
    final draft = CardDraft.fromJson(decoded);
    return draft.isEmpty ? null : draft;
  }

  Future<void> save(int? cardId, CardDraft draft) =>
      _settings.setJson(keyFor(cardId), jsonEncode(draft.toJson()));

  /// Clears [cardId]'s draft.
  ///
  /// The row is deleted, not overwritten with JSON `null`: a tombstone would
  /// be swept and exported as if it were content (round 34 panel).
  Future<void> clear(int? cardId) => _settings.removeJson(keyFor(cardId));
}
