import 'dart:convert';

import 'import_values.dart';
import 'json_depth.dart';

import 'paper_import.dart' show ExamConfigs;

import '../vault/cause_taxonomy.dart';

export '../vault/cause_taxonomy.dart' show CauseCodes;

/// The A/R/W/S/T cause taxonomy used by quick-log rows (FEATURE_SET §3-A1).
/// One per-chapter quick-log row: tallies, not per-question transcription.
class QuickLogRow {
  const QuickLogRow({
    required this.syllabusItemId,
    required this.attempted,
    required this.correct,
    required this.wrong,
    required this.causeCounts,
  });

  final String syllabusItemId;
  final int attempted;
  final int correct;
  final int wrong;
  final Map<String, int> causeCounts;

  /// Parser-compatible JSON: the same keys [QuickLogParser] reads, so a
  /// saved log round-trips through [QuickLog.fromJson].
  Map<String, Object?> toJson() => <String, Object?>{
    'syllabus_item_id': syllabusItemId,
    'attempted': attempted,
    'correct': correct,
    'wrong': wrong,
    'cause_counts': causeCounts,
  };
}

/// A quick-log payload for a mock sat elsewhere (FEATURE_SET §3-A2 path 3).
class QuickLog {
  const QuickLog({
    required this.sourceLabel,
    required this.sittingLabel,
    required this.examConfig,
    required this.rows,
  });

  final String sourceLabel;
  final String sittingLabel;
  final String examConfig;
  final List<QuickLogRow> rows;

  /// Parser-compatible JSON: the same keys [QuickLogParser] reads.
  Map<String, Object?> toJson() => <String, Object?>{
    'source_label': sourceLabel,
    'sitting_label': sittingLabel,
    'exam_config': examConfig,
    'rows': [for (final row in rows) row.toJson()],
  };
}

/// Errors and warnings produced by [QuickLogValidator].
class QuickLogValidation {
  const QuickLogValidation({
    this.errors = const <String>[],
    this.warnings = const <String>[],
  });

  final List<String> errors;
  final List<String> warnings;

  bool get isValid => errors.isEmpty;
}

/// Stable validator/parser codes for quick-log.
abstract final class QuickLogCode {
  // Errors.
  static const String malformedJson = 'malformed_json';
  static const String missingRows = 'missing_rows';
  static const String invalidRowEntry = 'invalid_row_entry';
  static const String invalidExamConfig = 'invalid_exam_config';
  static const String missingSourceLabel = 'missing_source_label';
  static const String missingSittingLabel = 'missing_sitting_label';
  static const String negativeCount = 'negative_count';
  static const String negativeCauseCount = 'negative_cause_count';
  static const String correctPlusWrongExceedsAttempted =
      'correct_plus_wrong_exceeds_attempted';
  static const String missingSyllabusItemId = 'missing_syllabus_item_id';

  // Warnings.
  static const String unknownCauseCode = 'unknown_cause_code';
  static const String causeCountSumMismatch = 'cause_count_sum_mismatch';
  static const String unknownSyllabusItemId = 'unknown_syllabus_item_id';
  static const String zeroAttemptedRow = 'zero_attempted_row';
}

/// Pure semantic validation for [QuickLog].
abstract final class QuickLogValidator {
  static QuickLogValidation validate(
    QuickLog log, {
    required Set<String> knownSyllabusIds,
  }) {
    final errors = <String>[];
    final warnings = <String>[];

    if (!ExamConfigs.isKnown(log.examConfig)) {
      errors.add(QuickLogCode.invalidExamConfig);
    }
    if (log.sourceLabel.trim().isEmpty) {
      errors.add(QuickLogCode.missingSourceLabel);
    }
    if (log.sittingLabel.trim().isEmpty) {
      errors.add(QuickLogCode.missingSittingLabel);
    }
    if (log.rows.isEmpty) {
      // An empty log would store an attempt with maxScore 0; paper import
      // rejects an empty question list for the same reason (round 35 panel).
      errors.add(QuickLogCode.missingRows);
    }

    for (final row in log.rows) {
      if (row.syllabusItemId.trim().isEmpty) {
        errors.add(QuickLogCode.missingSyllabusItemId);
      } else if (!knownSyllabusIds.contains(row.syllabusItemId)) {
        warnings.add(QuickLogCode.unknownSyllabusItemId);
      }

      if (row.attempted < 0 || row.correct < 0 || row.wrong < 0) {
        errors.add(QuickLogCode.negativeCount);
      }
      if (row.correct + row.wrong > row.attempted) {
        errors.add(QuickLogCode.correctPlusWrongExceedsAttempted);
      }

      var causeSum = 0;
      for (final entry in row.causeCounts.entries) {
        if (!CauseCodes.known.contains(entry.key)) {
          warnings.add(QuickLogCode.unknownCauseCode);
        }
        if (entry.value < 0) {
          errors.add(QuickLogCode.negativeCauseCount);
        }
        causeSum += entry.value;
      }
      // The taxonomy expects one cause per wrong answer, but older tallies
      // may be incomplete: warn, do not reject the import.
      if (causeSum != row.wrong) {
        warnings.add(QuickLogCode.causeCountSumMismatch);
      }

      if (row.attempted == 0) {
        warnings.add(QuickLogCode.zeroAttemptedRow);
      }
    }

    return QuickLogValidation(
      errors: List<String>.unmodifiable(errors),
      warnings: List<String>.unmodifiable(warnings),
    );
  }
}

/// Parse result for [QuickLogParser]. `log` is null only for malformed JSON
/// or a missing/non-list `rows` field.
class QuickLogParseResult {
  const QuickLogParseResult({required this.log, required this.validation});

  final QuickLog? log;
  final QuickLogValidation validation;
}

/// Pure-Dart JSON parser for [QuickLog].
abstract final class QuickLogParser {
  static QuickLogParseResult parse(
    String jsonBody, {
    required Set<String> knownSyllabusIds,
  }) {
    if (jsonExceedsDepth(jsonBody)) {
      return const QuickLogParseResult(
        log: null,
        validation: QuickLogValidation(
          errors: <String>[QuickLogCode.malformedJson],
        ),
      );
    }
    Object? decoded;
    try {
      decoded = jsonDecode(jsonBody);
    } on FormatException {
      return const QuickLogParseResult(
        log: null,
        validation: QuickLogValidation(
          errors: <String>[QuickLogCode.malformedJson],
        ),
      );
    }

    if (decoded is! Map<String, dynamic> || hasNonIntegralNumber(decoded)) {
      return const QuickLogParseResult(
        log: null,
        validation: QuickLogValidation(
          errors: <String>[QuickLogCode.malformedJson],
        ),
      );
    }

    final rowsRaw = decoded['rows'];
    if (rowsRaw is! List) {
      return const QuickLogParseResult(
        log: null,
        validation: QuickLogValidation(
          errors: <String>[QuickLogCode.missingRows],
        ),
      );
    }

    final errors = <String>[];
    final rows = <QuickLogRow>[];
    for (final entry in rowsRaw) {
      if (entry is! Map<String, dynamic>) {
        errors.add(QuickLogCode.invalidRowEntry);
        continue;
      }
      rows.add(
        QuickLogRow(
          syllabusItemId: asString(entry['syllabus_item_id']),
          attempted: asInt(entry['attempted']),
          correct: asInt(entry['correct']),
          wrong: asInt(entry['wrong']),
          causeCounts: _parseCauseCounts(entry['cause_counts']),
        ),
      );
    }

    final log = QuickLog(
      sourceLabel: asString(decoded['source_label']),
      sittingLabel: asString(decoded['sitting_label']),
      examConfig: asString(decoded['exam_config']),
      rows: List<QuickLogRow>.unmodifiable(rows),
    );
    final validation = QuickLogValidator.validate(
      log,
      knownSyllabusIds: knownSyllabusIds,
    );

    if (errors.isEmpty && validation.isValid) {
      // The log is only returned when it can be acted on: the round-34 rule
      // below was only enforced for row-level errors, so a log failing the
      // validator (negative counts, no rows) still came back non-null.
      return QuickLogParseResult(log: log, validation: validation);
    }
    return QuickLogParseResult(
      // Null like PaperImportParser: a caller that only checks `log != null`
      // must not act on a log that failed validation (round 34 panel).
      log: null,
      validation: QuickLogValidation(
        errors: List<String>.unmodifiable(<String>[
          ...errors,
          ...validation.errors,
        ]),
        warnings: validation.warnings,
      ),
    );
  }
}

Map<String, int> _parseCauseCounts(Object? value) {
  if (value is! Map<String, dynamic>) {
    return const <String, int>{};
  }
  return Map<String, int>.unmodifiable(<String, int>{
    for (final entry in value.entries) entry.key: asInt(entry.value),
  });
}
