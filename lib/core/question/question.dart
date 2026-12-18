/// Pure-Dart question bank domain: parsing, validation and grading.
///
/// Kept Flutter-free so it is unit-testable on the VM, like the FSRS core and
/// the OMR engine. The bank is seeded from JSON packs (bundled assets or
/// future downloaded packs) and stored in the Drift `questions` table.
library;

import 'dart:convert';

/// Supported question types (all categories the product promises).
enum QuestionType {
  mcqSingle('MCQ_SINGLE'),
  mcqMulti('MCQ_MULTI'),
  numInt('NUM_INT'),
  numDecimal('NUM_DECIMAL'),
  matrixMatch('MATRIX_MATCH'),
  assertionReason('ASSERTION_REASON'),
  paragraph('PARAGRAPH'),
  ordering('ORDERING'),
  statementGrid('STATEMENT_GRID'),
  textEntry('TEXT');

  const QuestionType(this.code);

  final String code;

  static QuestionType? fromCode(String? code) {
    for (final t in QuestionType.values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

/// Difficulty bands 1 (very easy) .. 5 (very hard).
const int kMinDifficulty = 1;
const int kMaxDifficulty = 5;

/// One MCQ option.
final class QuestionOption {
  const QuestionOption({required this.key, required this.text});

  final String key;
  final String text;

  Map<String, Object?> toJson() => {'key': key, 'text': text};
}

/// A parsed, validated question.
final class Question {
  const Question({
    required this.id,
    required this.exam,
    required this.examMask,
    required this.subject,
    required this.chapterId,
    this.topicId,
    this.conceptId,
    required this.type,
    required this.difficulty,
    required this.stem,
    this.imageAsset,
    this.imageCaption,
    this.imageAlt,
    this.options = const [],
    required this.answer,
    this.solutionSteps = const [],
    this.explanation,
    this.tags = const [],
    this.source = 'original',
    this.isParametric = false,
    this.templateId,
    this.parentId,
    this.status = 'published',
    this.version = 1,
    this.canonicalHash,
  });

  final String id;
  final String exam;
  final int examMask;
  final String subject;
  final String chapterId;
  final String? topicId;
  final String? conceptId;
  final QuestionType type;
  final int difficulty;
  final String stem;

  /// Optional diagram shipped as a bundled asset (e.g. an original figure),
  /// with its caption and the alt text screen readers announce.
  final String? imageAsset;
  final String? imageCaption;
  final String? imageAlt;
  final List<QuestionOption> options;

  /// Correct answer: option key(s) for MCQs, a numeric value for numeric
  /// types, or a mapping for matrix match.
  final QuestionAnswer answer;
  final List<String> solutionSteps;
  final String? explanation;
  final List<String> tags;
  final String source;
  final bool isParametric;
  final String? templateId;
  final String? parentId;
  final String status;
  final int version;
  final String? canonicalHash;
}

/// The correct answer of a question.
sealed class QuestionAnswer {
  const QuestionAnswer();

  Map<String, Object?> toJson();
}

/// One or more correct option keys (one for MCQ single, many for multi).
final class OptionAnswer extends QuestionAnswer {
  const OptionAnswer(this.keys);

  final List<String> keys;

  @override
  Map<String, Object?> toJson() => {'correct': keys};
}

/// Numeric answer with optional tolerance for decimal answers.
final class NumericAnswer extends QuestionAnswer {
  const NumericAnswer(this.value, {this.tolerance = 0});

  final num value;
  final num tolerance;

  @override
  Map<String, Object?> toJson() => {'value': value, 'tolerance': tolerance};
}

/// Matrix-match mapping: row key -> list of matching column keys.
final class MatrixAnswer extends QuestionAnswer {
  const MatrixAnswer(this.mapping);

  final Map<String, List<String>> mapping;

  @override
  Map<String, Object?> toJson() => {'mapping': mapping};
}

/// An ordered sequence of item keys (arrange-in-order formats).
final class OrderedAnswer extends QuestionAnswer {
  const OrderedAnswer(this.items);

  /// The correct order, first to last.
  final List<String> items;

  @override
  Map<String, Object?> toJson() => {'order': items};
}

/// Free-text answer: any of [accepted] normalises to the same string.
final class TextAnswer extends QuestionAnswer {
  const TextAnswer(this.accepted, {this.caseSensitive = false});

  /// Every string that counts as correct, already trimmed.
  final List<String> accepted;

  /// When false (the default), comparison ignores case and spacing.
  final bool caseSensitive;

  @override
  Map<String, Object?> toJson() => {
    'accepted': accepted,
    'caseSensitive': caseSensitive,
  };
}

/// Normalises typed text for comparison: trims, collapses whitespace and,
/// unless the answer is case-sensitive, lowercases.
String normaliseText(String text, {bool caseSensitive = false}) {
  final collapsed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  return caseSensitive ? collapsed : collapsed.toLowerCase();
}

/// Per-statement true/false marks (statement-grid formats).
final class StatementGridAnswer extends QuestionAnswer {
  const StatementGridAnswer(this.marks);

  /// Statement option key -> whether it is true.
  final Map<String, bool> marks;

  @override
  Map<String, Object?> toJson() => {'marks': marks};
}

/// A submitted answer, mirroring [QuestionAnswer].
final class SubmittedAnswer {
  const SubmittedAnswer.option(this.optionKeys)
    : numeric = null,
      mapping = null,
      order = null,
      marks = null,
      text = null;

  const SubmittedAnswer.numeric(this.numeric)
    : optionKeys = null,
      mapping = null,
      order = null,
      marks = null,
      text = null;

  const SubmittedAnswer.matrix(this.mapping)
    : optionKeys = null,
      numeric = null,
      order = null,
      marks = null,
      text = null;

  const SubmittedAnswer.ordered(this.order)
    : optionKeys = null,
      numeric = null,
      mapping = null,
      marks = null,
      text = null;

  const SubmittedAnswer.statementMarks(this.marks)
    : optionKeys = null,
      numeric = null,
      mapping = null,
      order = null,
      text = null;

  const SubmittedAnswer.text(this.text)
    : optionKeys = null,
      numeric = null,
      mapping = null,
      order = null,
      marks = null;

  final List<String>? optionKeys;
  final num? numeric;
  final Map<String, List<String>>? mapping;

  /// The entered order for ordering formats.
  final List<String>? order;

  /// Statement marks for statement-grid formats.
  final Map<String, bool>? marks;

  /// Typed answer for text formats.
  final String? text;

  Map<String, Object?> toJson() => {
    if (optionKeys != null) 'selected': optionKeys,
    if (numeric != null) 'value': numeric,
    if (mapping != null) 'mapping': mapping,
    if (order != null) 'order': order,
    if (marks != null) 'marks': marks,
    if (text != null) 'text': text,
  };
}

/// Graded outcome for one question.
final class QuestionGrade {
  const QuestionGrade({
    required this.correct,
    required this.partiallyCorrect,
    required this.score,
  });

  final bool correct;
  final bool partiallyCorrect;

  /// 0.0 .. 1.0 fraction of credit (1.0 for fully correct).
  final double score;
}

/// Grades [submitted] against the question's answer.
///
/// MCQ single: exact key. MCQ multi: full credit only when the set matches
/// exactly (partial-credit exam schemes are applied by the exam engine on top
/// of [QuestionGrade.partiallyCorrect]). Numeric: within tolerance.
/// Matrix: per-row credit.
QuestionGrade gradeQuestion(Question question, SubmittedAnswer submitted) {
  final answer = question.answer;
  if (answer is OptionAnswer) {
    final selected = submitted.optionKeys ?? const <String>[];
    final selectedSet = selected.toSet();
    final correctSet = answer.keys.toSet();
    if (selectedSet.isEmpty || correctSet.isEmpty) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    if (selectedSet.length == correctSet.length &&
        selectedSet.containsAll(correctSet)) {
      return const QuestionGrade(
        correct: true,
        partiallyCorrect: false,
        score: 1,
      );
    }
    if (question.type == QuestionType.mcqMulti) {
      // In JEE Advanced, choosing any wrong option loses all credit; only a
      // correct subset earns partial marks.
      if (selectedSet.difference(correctSet).isEmpty) {
        final score = selectedSet.length / correctSet.length;
        return QuestionGrade(
          correct: false,
          partiallyCorrect: true,
          score: score,
        );
      }
    }
    return const QuestionGrade(
      correct: false,
      partiallyCorrect: false,
      score: 0,
    );
  }
  if (answer is NumericAnswer) {
    final value = submitted.numeric;
    if (value == null) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    final ok = (value - answer.value).abs() <= answer.tolerance;
    return QuestionGrade(
      correct: ok,
      partiallyCorrect: false,
      score: ok ? 1 : 0,
    );
  }
  if (answer is MatrixAnswer) {
    final mapping = submitted.mapping;
    if (mapping == null || mapping.isEmpty) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    var rows = 0;
    var matched = 0;
    answer.mapping.forEach((row, expected) {
      // An empty expected row is not a question: counting it as matched
      // would hand out free credit.
      final want = expected.toSet();
      if (want.isEmpty) return;
      rows++;
      final given = (mapping[row] ?? const []).toSet();
      if (given.length == want.length && given.containsAll(want)) matched++;
    });
    final score = rows == 0 ? 0.0 : matched / rows;
    return QuestionGrade(
      correct: score == 1,
      partiallyCorrect: score > 0 && score < 1,
      score: score,
    );
  }
  if (answer is OrderedAnswer) {
    final given = submitted.order ?? const <String>[];
    if (given.isEmpty || answer.items.isEmpty) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    if (given.length == answer.items.length) {
      var exact = true;
      for (var i = 0; i < given.length; i++) {
        if (given[i] != answer.items[i]) {
          exact = false;
          break;
        }
      }
      if (exact) {
        return const QuestionGrade(
          correct: true,
          partiallyCorrect: false,
          score: 1,
        );
      }
    }
    // Partial credit is per correctly placed item, like the matrix grader.
    var hits = 0;
    for (var i = 0; i < given.length && i < answer.items.length; i++) {
      if (given[i] == answer.items[i]) hits++;
    }
    final score = hits / answer.items.length;
    return QuestionGrade(
      correct: false,
      partiallyCorrect: score > 0,
      score: score,
    );
  }
  if (answer is StatementGridAnswer) {
    final given = submitted.marks;
    if (given == null || given.isEmpty || answer.marks.isEmpty) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    var matched = 0;
    answer.marks.forEach((key, expected) {
      if (given[key] == expected) matched++;
    });
    final score = matched / answer.marks.length;
    return QuestionGrade(
      correct: score == 1,
      partiallyCorrect: score > 0 && score < 1,
      score: score,
    );
  }
  if (answer is TextAnswer) {
    final typed = submitted.text;
    if (typed == null || typed.trim().isEmpty) {
      return const QuestionGrade(
        correct: false,
        partiallyCorrect: false,
        score: 0,
      );
    }
    final given = normaliseText(typed, caseSensitive: answer.caseSensitive);
    final ok = answer.accepted.any(
      (a) => normaliseText(a, caseSensitive: answer.caseSensitive) == given,
    );
    return QuestionGrade(
      correct: ok,
      partiallyCorrect: false,
      score: ok ? 1 : 0,
    );
  }
  return const QuestionGrade(correct: false, partiallyCorrect: false, score: 0);
}

/// Parses and validates one question from its JSON map.
///
/// Throws [QuestionParseException] with a stable message on invalid input so
/// a bad pack entry can be skipped and reported instead of crashing.
Question parseQuestion(Map<String, Object?> json) {
  String requireString(String key) {
    final v = json[key];
    if (v is String && v.trim().isNotEmpty) return v;
    throw QuestionParseException('missing or empty "$key"');
  }

  final id = requireString('id');
  final subject = requireString('subject');
  final chapterId = requireString('chapterId');
  final typeCode = requireString('type');
  final type = QuestionType.fromCode(typeCode);
  if (type == null) throw QuestionParseException('unknown type "$typeCode"');

  final rawDifficulty = json['difficulty'];
  if (rawDifficulty is! int ||
      rawDifficulty < kMinDifficulty ||
      rawDifficulty > kMaxDifficulty) {
    throw QuestionParseException(
      'difficulty must be $kMinDifficulty..$kMaxDifficulty',
    );
  }

  final stemJson = json['stemJson'];
  final stem = stemJson is Map ? stemJson['text'] : null;
  if (stem is! String || stem.trim().isEmpty) {
    throw QuestionParseException('missing stem text');
  }
  final rawImage = stemJson is Map ? stemJson['image'] : null;
  final imageAsset = rawImage is String ? rawImage : null;
  if (imageAsset != null && !imageAsset.startsWith('assets/')) {
    throw const QuestionParseException(
      'diagram image must be a bundled assets/ path',
    );
  }
  final rawCaption = stemJson is Map ? stemJson['caption'] : null;
  final rawAlt = stemJson is Map ? stemJson['alt'] : null;

  final options = <QuestionOption>[];
  final rawOptions = json['optionsJson'];
  if (rawOptions is List) {
    for (final o in rawOptions) {
      if (o is! Map) throw QuestionParseException('bad option');
      final key = o['key'];
      final text = o['text'];
      if (key is! String || text is! String) {
        throw QuestionParseException('bad option fields');
      }
      options.add(QuestionOption(key: key, text: text));
    }
  }
  if ((type == QuestionType.mcqSingle ||
          type == QuestionType.mcqMulti ||
          type == QuestionType.assertionReason) &&
      options.length < 2) {
    throw QuestionParseException('$typeCode needs at least 2 options');
  }

  final answerJson = json['answerJson'];
  if (answerJson is! Map) throw QuestionParseException('missing answerJson');
  QuestionAnswer answer;
  if (type == QuestionType.numInt || type == QuestionType.numDecimal) {
    final value = answerJson['value'];
    if (value is! num) {
      throw QuestionParseException('numeric answer needs value');
    }
    final tol = answerJson['tolerance'];
    answer = NumericAnswer(value, tolerance: tol is num ? tol : 0);
  } else if (type == QuestionType.matrixMatch) {
    final raw = answerJson['mapping'];
    if (raw is! Map) {
      throw QuestionParseException('matrix answer needs mapping');
    }
    final mapping = <String, List<String>>{};
    raw.forEach((k, v) {
      if (k is String && v is List) {
        final cols = v.whereType<String>().toList();
        // An empty row would count as "matched" against an empty answer
        // (free credit), so it is rejected here.
        if (cols.isEmpty) {
          throw QuestionParseException('matrix row "$k" has no matches');
        }
        mapping[k] = cols;
      }
    });
    if (mapping.isEmpty) throw QuestionParseException('empty matrix mapping');
    answer = MatrixAnswer(mapping);
  } else if (type == QuestionType.ordering) {
    final raw = answerJson['order'];
    final order = raw is List
        ? raw.whereType<String>().toList()
        : const <String>[];
    if (order.isEmpty) {
      throw QuestionParseException('ordering answer needs order');
    }
    final optionKeys = options.map((o) => o.key).toSet();
    for (final k in order) {
      if (!optionKeys.contains(k)) {
        throw QuestionParseException('order key "\$k" is not an option');
      }
    }
    if (order.length != optionKeys.length ||
        order.toSet().length != order.length) {
      throw QuestionParseException(
        'order must place every option exactly once',
      );
    }
    answer = OrderedAnswer(order);
  } else if (type == QuestionType.statementGrid) {
    final raw = answerJson['marks'];
    final marks = <String, bool>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        final key = entry.key;
        final mark = entry.value;
        if (key is String && mark is bool) marks[key] = mark;
      }
    }
    final optionKeys = options.map((o) => o.key).toSet();
    if (marks.isEmpty || !optionKeys.containsAll(marks.keys)) {
      throw const QuestionParseException(
        'statement grid needs a boolean mark for option keys',
      );
    }
    answer = StatementGridAnswer(marks);
  } else if (type == QuestionType.textEntry) {
    final raw = answerJson['accepted'];
    final accepted = raw is List
        ? raw.whereType<String>().where((a) => a.trim().isNotEmpty).toList()
        : const <String>[];
    if (accepted.isEmpty) {
      throw const QuestionParseException(
        'text answer needs at least one accepted string',
      );
    }
    answer = TextAnswer(
      accepted,
      caseSensitive: answerJson['caseSensitive'] == true,
    );
  } else {
    final raw = answerJson['correct'];
    final keys = raw is String
        ? [raw]
        : raw is List
        ? raw.whereType<String>().toList()
        : const <String>[];
    if (keys.isEmpty) {
      throw QuestionParseException('option answer needs correct key(s)');
    }
    final optionKeys = options.map((o) => o.key).toSet();
    for (final k in keys) {
      if (!optionKeys.contains(k)) {
        throw QuestionParseException('answer key "$k" is not an option');
      }
    }
    if (type == QuestionType.mcqSingle && keys.length != 1) {
      throw QuestionParseException('MCQ_SINGLE needs exactly one correct key');
    }
    answer = OptionAnswer(keys);
  }

  final solutionJson = json['solutionJson'];
  final steps = <String>[];
  if (solutionJson is Map && solutionJson['steps'] is List) {
    steps.addAll((solutionJson['steps'] as List).whereType<String>());
  }

  final tags = <String>[];
  final rawTags = json['tagsJson'];
  if (rawTags is List) tags.addAll(rawTags.whereType<String>());

  final exam = requireString('exam');
  final mask = json['examMask'];

  return Question(
    id: id,
    exam: exam,
    examMask: mask is int ? mask : 0,
    subject: subject,
    chapterId: chapterId,
    topicId: json['topicId'] is String ? json['topicId'] as String : null,
    conceptId: json['conceptId'] is String ? json['conceptId'] as String : null,
    type: type,
    difficulty: rawDifficulty,
    stem: stem,
    imageAsset: imageAsset,
    imageCaption: rawCaption is String ? rawCaption : null,
    imageAlt: rawAlt is String ? rawAlt : null,
    options: options,
    answer: answer,
    solutionSteps: steps,
    explanation: json['explanation'] is String
        ? json['explanation'] as String
        : null,
    tags: tags,
    source: json['source'] is String ? json['source'] as String : 'original',
    isParametric: json['isParametric'] == true,
    templateId: json['templateId'] is String
        ? json['templateId'] as String
        : null,
    parentId: json['parentId'] is String ? json['parentId'] as String : null,
    status: json['status'] is String ? json['status'] as String : 'published',
    version: json['version'] is int ? json['version'] as int : 1,
    canonicalHash: json['canonicalHash'] is String
        ? json['canonicalHash'] as String
        : null,
  );
}

/// Parse result for a whole pack: valid questions plus per-entry errors.
final class QuestionPackParseResult {
  const QuestionPackParseResult({
    required this.questions,
    required this.errors,
  });

  final List<Question> questions;

  /// `index -> error message` for entries that failed validation.
  final Map<int, String> errors;
}

/// Parses a JSON pack string (see `assets/question_bank/seed_questions.json`).
QuestionPackParseResult parseQuestionPack(String jsonText) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonText);
  } on FormatException catch (e) {
    return QuestionPackParseResult(
      questions: const [],
      errors: {0: 'invalid JSON: ${e.message}'},
    );
  }
  if (decoded is! Map<String, Object?>) {
    return const QuestionPackParseResult(
      questions: [],
      errors: {0: 'pack root must be an object'},
    );
  }
  final raw = decoded['questions'];
  if (raw is! List) {
    return const QuestionPackParseResult(
      questions: [],
      errors: {0: 'missing questions array'},
    );
  }
  final questions = <Question>[];
  final errors = <int, String>{};
  final seen = <String>{};
  for (var i = 0; i < raw.length; i++) {
    final entry = raw[i];
    if (entry is! Map<String, Object?>) {
      errors[i] = 'entry is not an object';
      continue;
    }
    try {
      final q = parseQuestion(entry);
      if (!seen.add(q.id)) {
        errors[i] = 'duplicate id "${q.id}"';
        continue;
      }
      questions.add(q);
    } on QuestionParseException catch (e) {
      errors[i] = e.message;
    }
  }
  return QuestionPackParseResult(questions: questions, errors: errors);
}

/// Stable validation failure with a human-readable reason.
final class QuestionParseException implements Exception {
  const QuestionParseException(this.message);

  final String message;

  @override
  String toString() => 'QuestionParseException: $message';
}
