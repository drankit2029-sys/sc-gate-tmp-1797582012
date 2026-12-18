/// Cross-attempt insights: where marks are lost, by chapter and cause.
///
/// Pure Dart so the aggregation is unit-testable. It reads only real
/// recorded data: per-question results from graded attempts (awarded marks)
/// and the cause tags of Vault cards created from those attempts - nothing
/// is estimated.
library;

import 'dart:convert';

import '../../data/db/app_database.dart';
import 'omr_engine.dart';

/// Lost marks and cause tally for one syllabus chapter.
final class ChapterCauseStat {
  const ChapterCauseStat({
    required this.syllabusItemId,
    required this.wrongCount,
    required this.lostMarks,
    required this.causes,
  });

  final String syllabusItemId;

  /// Wrong or skipped questions across the attempts read.
  final int wrongCount;

  /// Marks given up: a wrong MCQ costs its correct marks plus the penalty
  /// (4 - (-1) = 5); a skipped one costs the correct marks (4).
  final int lostMarks;

  /// Cause code -> count, from the Vault cards linked to these attempts.
  final Map<String, int> causes;
}

/// Aggregates [attempts] (graded OMR/JEE rows) and [cards] (Vault mistakes).
///
/// Only attempts with per-question data contribute marks; cards carry the
/// causes and are matched to chapters by their own syllabus item. Rows are
/// sorted by lost marks, then wrong count, then chapter id - stable output.
List<ChapterCauseStat> summarizeChapterCauses(
  List<AttemptRow> attempts,
  List<CardRow> cards,
) {
  final wrong = <String, int>{};
  final lost = <String, int>{};
  final causes = <String, Map<String, int>>{};

  for (final attempt in attempts) {
    final raw = attempt.resultsJson;
    if (raw == null) {
      // A quick-log row carries per-chapter tallies instead of per-question
      // results: wrong counts and causes are exact, and a wrong MCQ costs
      // 5 marks in both exams (+4 lost, -1 penalty). Without this the
      // cross-source aggregate silently ignored every quick-log attempt.
      if (attempt.kind != 'quick-log' || attempt.summaryJson == null) {
        continue;
      }
      Object? decoded;
      try {
        decoded = jsonDecode(attempt.summaryJson!);
      } catch (_) {
        continue;
      }
      if (decoded is! Map) continue;
      final rowsRaw = decoded['rows'];
      if (rowsRaw is! List) continue;
      for (final entry in rowsRaw) {
        if (entry is! Map) continue;
        final chapter = entry['syllabus_item_id'];
        if (chapter is! String || chapter.isEmpty) continue;
        final wrongHere = entry['wrong'];
        if (wrongHere is int && wrongHere > 0) {
          wrong[chapter] = (wrong[chapter] ?? 0) + wrongHere;
          lost[chapter] = (lost[chapter] ?? 0) + wrongHere * 5;
        }
        final causeCounts = entry['cause_counts'];
        if (causeCounts is! Map) continue;
        for (final cause in causeCounts.entries) {
          final code = cause.key;
          final count = cause.value;
          if (code is! String || count is! int || count <= 0) continue;
          final map = causes.putIfAbsent(chapter, () => <String, int>{});
          map[code] = (map[code] ?? 0) + count;
        }
      }
      continue;
    }
    OmrResult? result;
    try {
      result = OmrResult.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      // A corrupt stored result contributes nothing rather than crashing.
      continue;
    }
    for (final question in result.perQuestion) {
      final chapter = question.syllabusItemId;
      if (chapter.isEmpty) continue;
      if (question.correct == true) continue;
      wrong[chapter] = (wrong[chapter] ?? 0) + 1;
      // Dropped questions award marks to everyone: not a loss.
      if (question.dropped) continue;
      // Wrong: 4 - (-1) = 5 marks gone; skipped: 4 - 0 = 4.
      final lostHere = (4 - question.marks).clamp(0, 5);
      lost[chapter] = (lost[chapter] ?? 0) + lostHere;
    }
  }

  for (final card in cards) {
    final chapter = card.syllabusItemId;
    final cause = card.cause;
    if (chapter == null || cause == null) continue;
    final map = causes.putIfAbsent(chapter, () => <String, int>{});
    map[cause] = (map[cause] ?? 0) + 1;
  }

  final chapters = <String>{...wrong.keys, ...causes.keys};
  final stats = [
    for (final chapter in chapters)
      ChapterCauseStat(
        syllabusItemId: chapter,
        wrongCount: wrong[chapter] ?? 0,
        lostMarks: lost[chapter] ?? 0,
        causes: Map<String, int>.unmodifiable(
          Map<String, int>.from(causes[chapter] ?? const <String, int>{}),
        ),
      ),
  ];
  stats.sort((a, b) {
    final byLost = b.lostMarks.compareTo(a.lostMarks);
    if (byLost != 0) return byLost;
    final byWrong = b.wrongCount.compareTo(a.wrongCount);
    if (byWrong != 0) return byWrong;
    return a.syllabusItemId.compareTo(b.syllabusItemId);
  });
  return stats;
}
