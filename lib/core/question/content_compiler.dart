/// The content compiler: turns reviewed question templates into materialized,
/// validated question variants.
///
/// A template is data (JSON): parameter domains, constraints, a stem and
/// solution with `{{expression}}` placeholders, an answer expression, and -
/// for MCQ templates - distractor expressions. Compiling enumerates the
/// parameter space, drops variants that violate a constraint or produce an
/// invalid question (duplicate options, non-distinct distractors, repeated
/// stem+answer), and emits questions in the pack format the app already
/// loads (`parseQuestionPack`).
///
/// Scale is honest: one template yields many variants, and the manifest
/// reports templates and variants separately. Every emitted answer is
/// computed by this compiler from the template's own rule - never typed - so
/// a template is the unit that gets reviewed, and its variants are
/// reproducible from the template id plus the parameter combination index.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'expression.dart';
import 'stable_hash.dart';

/// A compiled, ready-to-store question plus its provenance.
final class CompiledQuestion {
  const CompiledQuestion({
    required this.id,
    required this.templateId,
    required this.exam,
    required this.examMask,
    required this.subject,
    required this.chapterId,
    required this.topicId,
    required this.type,
    required this.difficulty,
    required this.stem,
    required this.options,
    required this.answerJson,
    required this.solutionSteps,
    required this.tags,
  });

  final String id;
  final String templateId;
  final String exam;
  final int examMask;
  final String subject;
  final String chapterId;
  final String? topicId;
  final String type;
  final int difficulty;
  final String stem;
  final List<String> options;
  final Map<String, Object?> answerJson;
  final List<String> solutionSteps;
  final List<String> tags;

  Map<String, Object?> toPackJson() => <String, Object?>{
    'id': id,
    'exam': exam,
    'examMask': examMask,
    'subject': subject,
    'chapterId': chapterId,
    if (topicId != null) 'topicId': topicId,
    'type': type,
    'difficulty': difficulty,
    'stemJson': <String, Object?>{
      'text': stem,
      // The rendered stem is the canonical form for deduplication.
      'canonical': canonicalStem(stem),
    },
    'optionsJson': options.isEmpty
        ? null
        : [
            for (var i = 0; i < options.length; i++)
              <String, Object?>{
                'key': String.fromCharCode(65 + i),
                'text': options[i],
              },
          ],
    'answerJson': answerJson,
    'solutionJson': <String, Object?>{'steps': solutionSteps},
    // The review surfaces show the explanation, not the steps: without
    // this the generated questions would reveal only the number.
    'explanation': solutionSteps.isEmpty ? '' : solutionSteps.last,
    'tagsJson': tags,
    'source': 'generated',
    'isParametric': true,
    'templateId': templateId,
    'canonicalHash': canonicalHash,
    // The reads (listQuestions/count/watch) serve 'published' only: a
    // 'reviewed' status made the whole generated pack invisible.
    'status': 'published',
  };

  /// Normalized text used to reject near-duplicate variants.
  static String canonicalStem(String stem) =>
      stem.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  String get canonicalHash {
    final optionText = options.isEmpty ? '' : '|${options.join('|')}';
    final answer = jsonEncode(answerJson);
    return stableHash('${canonicalStem(stem)}|$answer$optionText')
        .toRadixString(16);
  }
}

/// Compile report for one template.
final class TemplateCompileReport {
  TemplateCompileReport({
    required this.templateId,
    required this.variants,
    required this.skippedConstraint,
    required this.skippedInvalid,
    required this.skippedDuplicate,
    required this.errors,
  });

  final String templateId;
  final List<CompiledQuestion> variants;
  final int skippedConstraint;
  final int skippedInvalid;
  final int skippedDuplicate;
  final List<String> errors;
}

/// Compile report for a whole pack.
final class PackCompileReport {
  PackCompileReport({
    required this.packId,
    required this.templates,
    required this.questions,
    required this.templateReports,
  });

  final String packId;
  final int templates;
  final List<CompiledQuestion> questions;
  final List<TemplateCompileReport> templateReports;

  /// The honest inventory: templates and materialized variants reported
  /// separately, with the distribution across every required axis.
  Map<String, Object?> manifest() {
    Map<String, int> countBy(String Function(CompiledQuestion q) key) {
      final counts = <String, int>{};
      for (final q in questions) {
        counts[key(q)] = (counts[key(q)] ?? 0) + 1;
      }
      return Map.fromEntries(
        counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );
    }

    return <String, Object?>{
      'pack_id': packId,
      'templates': templates,
      'variants': questions.length,
      'by_exam': countBy((q) => q.exam),
      'by_subject': countBy((q) => q.subject),
      'by_type': countBy((q) => q.type),
      'by_difficulty': countBy((q) => 'D${q.difficulty}'),
      'skipped': <String, int>{
        'constraint': templateReports.fold(
          0,
          (n, r) => n + r.skippedConstraint,
        ),
        'invalid': templateReports.fold(0, (n, r) => n + r.skippedInvalid),
        'duplicate': templateReports.fold(0, (n, r) => n + r.skippedDuplicate),
      },
      'errors': [
        for (final r in templateReports)
          for (final e in r.errors) '${r.templateId}: $e',
      ],
    };
  }
}

/// Parsed template from JSON.
final class QuestionTemplate {
  QuestionTemplate._({
    required this.id,
    required this.exam,
    required this.examMask,
    required this.subject,
    required this.chapterId,
    required this.topicId,
    required this.type,
    required this.params,
    required this.constraints,
    required this.stem,
    required this.answerExpr,
    required this.tolerance,
    required this.optionsCorrectExpr,
    required this.distractorExprs,
    required this.solutionExprs,
    required this.difficultyExpr,
    required this.maxVariants,
    required this.tags,
  });

  final String id;
  final String exam;
  final int examMask;
  final String subject;
  final String chapterId;
  final String? topicId;
  final String type;
  final Map<String, List<num>> params;
  final List<String> constraints;
  final String stem;
  final String answerExpr;
  final num tolerance;
  final String? optionsCorrectExpr;
  final List<String> distractorExprs;
  final List<String> solutionExprs;
  final String difficultyExpr;
  final int maxVariants;
  final List<String> tags;

  /// Parses a template; throws [FormatException] naming the bad field.
  factory QuestionTemplate.fromJson(Map<String, Object?> json) {
    String requireString(String key) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value;
      throw FormatException('template "$key" must be a non-empty string');
    }

    final rawParams = json['params'];
    if (rawParams is! Map || rawParams.isEmpty) {
      throw const FormatException('template needs a "params" object');
    }
    final params = <String, List<num>>{};
    rawParams.forEach((name, spec) {
      if (name is! String || spec is! Map) {
        throw const FormatException('every param needs a name and a spec');
      }
      final values = spec['values'];
      if (values is List && values.isNotEmpty) {
        params[name] = values.whereType<num>().toList();
        if (params[name]!.length != values.length) {
          throw FormatException('param "$name" has non-numeric values');
        }
        return;
      }
      final min = spec['min'];
      final max = spec['max'];
      final step = spec['step'] ?? 1;
      if (min is! num ||
          max is! num ||
          step is! num ||
          step <= 0 ||
          min > max) {
        throw FormatException('param "$name" needs values or min/max/step');
      }
      final list = <num>[];
      for (var v = min; v <= max + 1e-9; v += step) {
        list.add(v);
      }
      params[name] = list;
    });

    final rawConstraints = json['constraints'];
    final constraints = rawConstraints is List
        ? rawConstraints.whereType<String>().toList()
        : const <String>[];

    final rawDistractors = json['distractors'];
    final distractors = rawDistractors is List
        ? rawDistractors.whereType<String>().toList()
        : const <String>[];

    final rawSolution = json['solution'];
    final solution = rawSolution is List
        ? rawSolution.whereType<String>().toList()
        : const <String>[];

    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.whereType<String>().toList()
        : const <String>[];

    final type = requireString('type');
    if (type != 'MCQ_SINGLE' && type != 'NUM_INT' && type != 'NUM_DECIMAL') {
      throw FormatException(
        'template type "$type" is not supported by the compiler yet',
      );
    }
    if (type == 'MCQ_SINGLE' && distractors.length < 3) {
      throw const FormatException(
        'MCQ templates need 3 distractor expressions',
      );
    }
    if (type != 'MCQ_SINGLE' && distractors.isNotEmpty) {
      throw const FormatException('distractors only apply to MCQ_SINGLE');
    }

    final rawMask = json['examMask'];
    final rawMax = json['maxVariants'];
    final rawTolerance = json['tolerance'];

    return QuestionTemplate._(
      id: requireString('id'),
      exam: requireString('exam'),
      examMask: rawMask is int ? rawMask : 0,
      subject: requireString('subject'),
      chapterId: requireString('chapterId'),
      topicId: json['topicId'] is String ? json['topicId'] as String : null,
      type: type,
      params: params,
      constraints: constraints,
      stem: requireString('stem'),
      answerExpr: requireString('answer'),
      tolerance: rawTolerance is num ? rawTolerance : 0,
      optionsCorrectExpr: json['optionsCorrect'] is String
          ? json['optionsCorrect'] as String
          : null,
      distractorExprs: distractors,
      solutionExprs: solution,
      difficultyExpr: json['difficulty'] is String
          ? json['difficulty'] as String
          : '3',
      maxVariants: rawMax is int && rawMax > 0 ? rawMax : 100,
      tags: tags,
    );
  }
}

/// Compiles one template into variants.
TemplateCompileReport compileTemplate(QuestionTemplate template) {
  final variants = <CompiledQuestion>[];
  final seen = <String>{};
  final errors = <String>[];
  var skippedConstraint = 0;
  var skippedInvalid = 0;
  var skippedDuplicate = 0;

  final names = template.params.keys.toList();
  final combos = _cartesian(template.params);

  for (final combo in combos) {
    if (variants.length >= template.maxVariants) break;
    final variables = <String, num>{
      for (var i = 0; i < names.length; i++) names[i]: combo[i],
    };
    try {
      var allowed = true;
      for (final constraint in template.constraints) {
        if (evalExpression(constraint, variables) == 0) {
          allowed = false;
          break;
        }
      }
      if (!allowed) {
        skippedConstraint++;
        continue;
      }

      final answer = evalExpression(template.answerExpr, variables);
      variables['answer'] = answer;

      final difficulty = evalExpression(
        template.difficultyExpr,
        variables,
      ).round().clamp(1, 5);

      final stem = _renderText(template.stem, variables);
      final solution = [
        for (final step in template.solutionExprs) _renderText(step, variables),
      ];

      List<String> options = const [];
      Map<String, Object?> answerJson;
      if (template.type == 'MCQ_SINGLE') {
        // Option rules are expressions (not placeholder text): each one is
        // evaluated with the parameters and rendered as a number.
        final correctText = _evalToText(
          template.optionsCorrectExpr ?? template.answerExpr,
          variables,
        );
        final texts = <String>[correctText];
        for (final expr in template.distractorExprs) {
          final text = _evalToText(expr, variables);
          if (!texts.contains(text)) texts.add(text);
          if (texts.length == 4) break;
        }
        if (texts.length < 4) {
          skippedInvalid++;
          continue;
        }
        // Deterministic permutation so the correct option is not always A.
        final order = List<int>.generate(4, (i) => i)
          ..shuffle(
            math.Random(combo.fold<int>(0, (a, b) => a * 31 + b.round())),
          );
        final shuffled = [for (final i in order) texts[i]];
        final correctIndex = shuffled.indexOf(correctText);
        options = shuffled;
        answerJson = <String, Object?>{
          'correct': String.fromCharCode(65 + correctIndex),
        };
      } else {
        final isInteger = template.type == 'NUM_INT';
        if (isInteger && (answer - answer.roundToDouble()).abs() > 1e-9) {
          skippedInvalid++;
          continue;
        }
        // A decimal key is stored at 2 dp: an exact answer like 9.876 is
        // kept as 9.88, so it needs half a last digit of tolerance or the
        // student who computes it exactly is marked wrong.
        final tolerance = isInteger
            ? template.tolerance
            : math.max(template.tolerance, 0.005);
        answerJson = <String, Object?>{
          'value': isInteger ? answer.round() : _round2(answer),
          if (tolerance > 0) 'tolerance': tolerance,
        };
      }

      final id = '${template.id}-v${variants.length + 1}';
      final candidate = CompiledQuestion(
        id: id,
        templateId: template.id,
        exam: template.exam,
        examMask: template.examMask,
        subject: template.subject,
        chapterId: template.chapterId,
        topicId: template.topicId,
        type: template.type,
        difficulty: difficulty,
        stem: stem,
        options: options,
        answerJson: answerJson,
        solutionSteps: solution,
        tags: ['generated', ...template.tags],
      );
      if (!seen.add(candidate.canonicalHash)) {
        skippedDuplicate++;
        continue;
      }
      variants.add(candidate);
    } on FormatException catch (e) {
      errors.add('params $variables: ${e.message}');
    }
  }

  return TemplateCompileReport(
    templateId: template.id,
    variants: variants,
    skippedConstraint: skippedConstraint,
    skippedInvalid: skippedInvalid,
    skippedDuplicate: skippedDuplicate,
    errors: errors,
  );
}

/// Compiles a whole pack from template JSON maps.
PackCompileReport compilePack(
  String packId,
  List<Map<String, Object?>> templateJson, {
  int maxPerTemplateOverride = 0,
}) {
  final reports = <TemplateCompileReport>[];
  final questions = <CompiledQuestion>[];
  for (final json in templateJson) {
    try {
      final template = QuestionTemplate.fromJson(json);
      final effective = maxPerTemplateOverride > 0
          ? QuestionTemplate._(
              id: template.id,
              exam: template.exam,
              examMask: template.examMask,
              subject: template.subject,
              chapterId: template.chapterId,
              topicId: template.topicId,
              type: template.type,
              params: template.params,
              constraints: template.constraints,
              stem: template.stem,
              answerExpr: template.answerExpr,
              tolerance: template.tolerance,
              optionsCorrectExpr: template.optionsCorrectExpr,
              distractorExprs: template.distractorExprs,
              solutionExprs: template.solutionExprs,
              difficultyExpr: template.difficultyExpr,
              maxVariants: maxPerTemplateOverride,
              tags: template.tags,
            )
          : template;
      final report = compileTemplate(effective);
      reports.add(report);
      questions.addAll(report.variants);
    } on FormatException catch (e) {
      final id = json['id'] is String ? json['id'] as String : '<unknown>';
      reports.add(
        TemplateCompileReport(
          templateId: id,
          variants: const [],
          skippedConstraint: 0,
          skippedInvalid: 0,
          skippedDuplicate: 0,
          errors: [e.message],
        ),
      );
    }
  }
  return PackCompileReport(
    packId: packId,
    templates: reports.where((r) => r.errors.isEmpty).length,
    questions: questions,
    templateReports: reports,
  );
}

/// The pack JSON the app's own loader understands.
Map<String, Object?> packJson(PackCompileReport report, {String? source}) {
  return <String, Object?>{
    'pack_id': report.packId,
    'version': 1,
    'source': source ?? 'Generated from reviewed templates (content compiler).',
    'questions': [for (final q in report.questions) q.toPackJson()],
  };
}

/// Every combination of the parameter domains, lazily.
///
/// Mixed-radix by index: the caller stops at maxVariants, so a large domain
/// (the million-variant target) must not be materialized first - the old
/// eager product allocated every combination before the cap helped.
Iterable<List<num>> _cartesian(Map<String, List<num>> params) sync* {
  final domains = params.values.toList();
  final total = domains.fold<int>(
    1,
    (product, values) => product * values.length,
  );
  for (var index = 0; index < total; index++) {
    var rest = index;
    final combo = List<num>.filled(domains.length, 0);
    for (var i = domains.length - 1; i >= 0; i--) {
      final values = domains[i];
      combo[i] = values[rest % values.length];
      rest ~/= values.length;
    }
    yield combo;
  }
}

/// Replaces `{{expression}}` placeholders with their computed value.
///
/// Numbers render without a trailing `.0` and to at most two decimals, so a
/// stem reads like a printed paper.
String _renderText(String source, Map<String, num> variables) {
  return source.replaceAllMapped(RegExp(r'\{\{(.+?)\}\}'), (match) {
    final value = evalExpression(match.group(1)!, variables);
    return formatTemplateNumber(value);
  });
}

String _evalToText(String expression, Map<String, num> variables) =>
    formatTemplateNumber(evalExpression(expression, variables));

/// Human-readable number for rendered stems and options.
String formatTemplateNumber(num value) {
  if ((value - value.roundToDouble()).abs() < 1e-9) {
    return value.round().toString();
  }
  final text = value.toStringAsFixed(2);
  return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
}

num _round2(num value) => (value * 100).roundToDouble() / 100;
