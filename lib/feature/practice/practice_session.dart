/// Session logic for the practice screen: row -> domain conversion,
/// deterministic question selection and result tallies.
///
/// Pure Dart (no widgets) so the rules are unit-testable on the VM.
library;

import 'dart:convert';
import 'dart:math';

import '../../core/question/question.dart';
import '../../data/db/app_database.dart';

/// Rebuilds the domain [Question] from a persisted bank row.
///
/// Returns null when the row is corrupt (bad JSON) so the caller can skip it
/// instead of crashing.
Question? questionFromRow(QuestionRow row) {
  try {
    final stemMap = _decodeMap(row.stemJson);
    final stem = stemMap?['text'];
    if (stem is! String) return null;
    final imageAsset = stemMap?['image'];
    final imageCaption = stemMap?['caption'];
    final imageAlt = stemMap?['alt'];
    final answer = _decodeMap(row.answerJson);
    if (answer == null) return null;
    final options = <QuestionOption>[];
    if (row.optionsJson != null) {
      final raw = jsonDecode(row.optionsJson!);
      if (raw is List) {
        for (final o in raw) {
          if (o case {'key': final String key, 'text': final String text}) {
            options.add(QuestionOption(key: key, text: text));
          }
        }
      }
    }
    final steps = <String>[];
    if (row.solutionJson != null) {
      final raw = jsonDecode(row.solutionJson!);
      if (raw is Map && raw['steps'] is List) {
        steps.addAll((raw['steps'] as List).whereType<String>());
      }
    }
    final tags = <String>[];
    final rawTags = jsonDecode(row.tagsJson);
    if (rawTags is List) tags.addAll(rawTags.whereType<String>());

    final type = QuestionType.fromCode(row.type);
    if (type == null) return null;

    QuestionAnswer parsedAnswer;
    if (type == QuestionType.numInt || type == QuestionType.numDecimal) {
      final value = answer['value'];
      if (value is! num) return null;
      final tol = answer['tolerance'];
      parsedAnswer = NumericAnswer(value, tolerance: tol is num ? tol : 0);
    } else if (type == QuestionType.matrixMatch) {
      final raw = answer['mapping'];
      if (raw is! Map) return null;
      final mapping = <String, List<String>>{};
      raw.forEach((k, v) {
        if (k is String && v is List) {
          mapping[k] = v.whereType<String>().toList();
        }
      });
      parsedAnswer = MatrixAnswer(mapping);
    } else if (type == QuestionType.ordering) {
      final raw = answer['order'];
      final order = raw is List
          ? raw.whereType<String>().toList()
          : const <String>[];
      if (order.isEmpty) return null;
      parsedAnswer = OrderedAnswer(order);
    } else if (type == QuestionType.textEntry) {
      final raw = answer['accepted'];
      final accepted = raw is List
          ? raw.whereType<String>().where((a) => a.trim().isNotEmpty).toList()
          : const <String>[];
      if (accepted.isEmpty) return null;
      parsedAnswer = TextAnswer(
        accepted,
        caseSensitive: answer['caseSensitive'] == true,
      );
    } else if (type == QuestionType.statementGrid) {
      final raw = answer['marks'];
      final marks = <String, bool>{};
      if (raw is Map) {
        raw.forEach((k, v) {
          if (k is String && v is bool) marks[k] = v;
        });
      }
      if (marks.isEmpty) return null;
      parsedAnswer = StatementGridAnswer(marks);
    } else {
      final raw = answer['correct'];
      final keys = raw is String
          ? [raw]
          : raw is List
          ? raw.whereType<String>().toList()
          : const <String>[];
      if (keys.isEmpty) return null;
      parsedAnswer = OptionAnswer(keys);
    }

    return Question(
      id: row.id,
      exam: row.exam,
      examMask: row.examMask,
      subject: row.subject,
      chapterId: row.chapterId,
      topicId: row.topicId,
      conceptId: row.conceptId,
      type: type,
      difficulty: row.difficulty,
      stem: stem,
      imageAsset: imageAsset is String ? imageAsset : null,
      imageCaption: imageCaption is String ? imageCaption : null,
      imageAlt: imageAlt is String ? imageAlt : null,
      options: options,
      answer: parsedAnswer,
      solutionSteps: steps,
      explanation: row.explanation,
      tags: tags,
      source: row.source,
      isParametric: row.isParametric,
      templateId: row.templateId,
      parentId: row.parentId,
      status: row.status,
      version: row.version,
      canonicalHash: row.canonicalHash,
    );
  } on FormatException {
    return null;
  }
}

Map<String, Object?>? _decodeMap(String text) {
  try {
    final raw = jsonDecode(text);
    return raw is Map<String, Object?> ? raw : null;
  } on FormatException {
    return null;
  }
}

/// Picks [count] questions for a practice run.
///
/// Deterministic for a given [seed] and input order: shuffles by
/// `randomKey`-style hashing so repeated runs with the same seed are
/// reproducible in tests. Unparseable rows are skipped.
List<Question> selectPracticeQuestions(
  List<QuestionRow> rows, {
  int count = 20,
  int seed = 0,
}) {
  if (rows.isEmpty) return const [];
  // Shuffle ROW indices first and decode only the chosen ones: decoding the
  // whole bank (1M rows at scale) to keep 20 questions was the practice
  // screen's memory and jank hot spot.
  final rng = Random(seed);
  final order = List<int>.generate(rows.length, (index) => index)..shuffle(rng);
  final wanted = count.clamp(1, rows.length);
  final selected = <Question>[];
  // At most this many variants of one parametric template per run: the
  // generated packs hold thousands of variants of each archetype, and a
  // session of 20 near-identical items teaches nothing (r89 panel). A
  // second pass fills the session if the cap left it short.
  const perTemplate = 2;
  final seenTemplates = <String, int>{};
  final leftover = <Question>[];
  for (final index in order) {
    final question = questionFromRow(rows[index]);
    if (question == null) continue; // Corrupt rows are skipped, not fatal.
    final template = question.templateId;
    if (template != null && (seenTemplates[template] ?? 0) >= perTemplate) {
      leftover.add(question);
      continue;
    }
    if (template != null) {
      seenTemplates[template] = (seenTemplates[template] ?? 0) + 1;
    }
    selected.add(question);
    if (selected.length == wanted) return selected;
  }
  for (final question in leftover) {
    selected.add(question);
    if (selected.length == wanted) break;
  }
  return selected;
}

/// Tally of one practice run.
final class PracticeTally {
  const PracticeTally({
    required this.attempted,
    required this.correct,
    required this.partiallyCorrect,
  });

  final int attempted;
  final int correct;
  final int partiallyCorrect;

  int get wrong => attempted - correct;

  /// Rounded whole-percent accuracy; 0 when nothing was attempted.
  int get accuracyPercent =>
      attempted == 0 ? 0 : ((correct * 100) / attempted).round();

  PracticeTally plus(QuestionGrade grade) => PracticeTally(
    attempted: attempted + 1,
    correct: correct + (grade.correct ? 1 : 0),
    partiallyCorrect: partiallyCorrect + (grade.partiallyCorrect ? 1 : 0),
  );
}
