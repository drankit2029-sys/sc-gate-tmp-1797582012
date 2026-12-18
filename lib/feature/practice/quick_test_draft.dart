/// Draft of an unfinished quick test (R3-16).
///
/// A kill or crash used to leave only a `running` TestSessions row with no way
/// back into the sitting. The draft stores what is needed to rebuild the
/// exact session: the sampled question ids, the current index, the entered
/// answers and the clock. Pure Dart so the expiry and restore maths are
/// unit-testable without Flutter.
library;

import 'dart:convert';

import '../../core/drafts/draft_clock.dart';

/// One unfinished quick-test sitting.
final class QuickTestDraft with DraftClock {
  const QuickTestDraft({
    required this.sessionId,
    required this.questionIds,
    required this.index,
    required this.mcq,
    required this.numeric,
    this.matrix = const {},
    this.statements = const {},
    this.texts = const {},
    required this.startedAt,
    required this.savedAt,
    required this.remainingMs,
  });

  /// Settings key the draft lives under. One sitting at a time: a new test
  /// replaces the old draft (the old session row stays in history).
  static const String storageKey = 'quick.draft.v1';

  final String sessionId;
  final List<String> questionIds;
  final int index;

  /// `question index -> selected option keys`.
  final Map<int, List<String>> mcq;

  /// `question index -> entered numeric text`.
  final Map<int, String> numeric;

  /// `question index -> matrix row -> selected columns` (R3-12).
  final Map<int, Map<String, List<String>>> matrix;

  /// `question index -> statement key -> true/false mark`. Defaults to empty
  /// so drafts saved before the statement grid shipped still parse.
  final Map<int, Map<String, bool>> statements;

  /// `question index -> typed text`. Defaults to empty for old drafts.
  final Map<int, String> texts;
  final DateTime startedAt;

  @override
  final DateTime savedAt;

  @override
  final int remainingMs;

  /// This draft always carries a clock, so the shared nullable result is
  /// narrowed back to a plain int for the callers.
  @override
  int get liveRemainingMs => super.liveRemainingMs ?? 0;

  Map<String, Object?> toJson() => {
    'sessionId': sessionId,
    'questionIds': questionIds,
    'index': index,
    'mcq': {for (final entry in mcq.entries) '${entry.key}': entry.value},
    'numeric': {
      for (final entry in numeric.entries) '${entry.key}': entry.value,
    },
    'matrix': {
      for (final entry in matrix.entries)
        '${entry.key}': {
          for (final row in entry.value.entries) row.key: row.value,
        },
    },
    'statements': {
      for (final entry in statements.entries) '${entry.key}': entry.value,
    },
    'texts': {for (final entry in texts.entries) '${entry.key}': entry.value},
    'startedAt': startedAt.toUtc().toIso8601String(),
    'savedAt': savedAt.toUtc().toIso8601String(),
    'remainingMs': remainingMs,
  };

  String encode() => jsonEncode(toJson());

  /// Parses a stored draft; a corrupt payload is treated as "no draft".
  ///
  /// The whole decode runs under one catch: a well-formed JSON document with
  /// a wrong field type must not crash the test screen.
  static QuickTestDraft? parse(String? raw) {
    if (raw == null) return null;
    try {
      final map = (jsonDecode(raw) as Map).cast<String, Object?>();
      final ids = (map['questionIds'] as List).whereType<String>().toList();
      if (ids.isEmpty) return null;
      final mcq = <int, List<String>>{};
      for (final entry in (map['mcq'] as Map? ?? const {}).entries) {
        final index = int.tryParse('${entry.key}');
        if (index == null || entry.value is! List) continue;
        mcq[index] = (entry.value as List).whereType<String>().toList();
      }
      final numeric = <int, String>{};
      for (final entry in (map['numeric'] as Map? ?? const {}).entries) {
        final index = int.tryParse('${entry.key}');
        if (index == null || entry.value is! String) continue;
        numeric[index] = entry.value as String;
      }
      final matrix = <int, Map<String, List<String>>>{};
      for (final entry in (map['matrix'] as Map? ?? const {}).entries) {
        final index = int.tryParse('${entry.key}');
        if (index == null || entry.value is! Map) continue;
        final rows = <String, List<String>>{};
        for (final row in (entry.value as Map).entries) {
          if (row.value is List) {
            rows['${row.key}'] = (row.value as List)
                .whereType<String>()
                .toList();
          }
        }
        if (rows.isNotEmpty) matrix[index] = rows;
      }
      final statements = <int, Map<String, bool>>{};
      for (final entry in (map['statements'] as Map? ?? const {}).entries) {
        final index = int.tryParse('${entry.key}');
        if (index == null || entry.value is! Map) continue;
        final marks = <String, bool>{};
        for (final mark in (entry.value as Map).entries) {
          if (mark.value is bool) marks['${mark.key}'] = mark.value as bool;
        }
        if (marks.isNotEmpty) statements[index] = marks;
      }
      final texts = <int, String>{};
      for (final entry in (map['texts'] as Map? ?? const {}).entries) {
        final index = int.tryParse('${entry.key}');
        if (index == null || entry.value is! String) continue;
        texts[index] = entry.value as String;
      }
      final rawIndex = map['index'];
      final rawRemaining = map['remainingMs'];
      return QuickTestDraft(
        sessionId: map['sessionId'] is String ? map['sessionId'] as String : '',
        questionIds: ids,
        index: rawIndex is int ? rawIndex : 0,
        mcq: mcq,
        numeric: numeric,
        matrix: matrix,
        statements: statements,
        texts: texts,
        startedAt:
            DateTime.tryParse(map['startedAt'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc(),
        savedAt:
            DateTime.tryParse(map['savedAt'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc(),
        remainingMs: rawRemaining is int ? rawRemaining : 0,
      );
    } catch (_) {
      return null;
    }
  }
}
