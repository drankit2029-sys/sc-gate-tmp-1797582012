import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/content_compiler.dart';
import 'package:study_companion/core/question/question.dart';

Map<String, Object?> projectileTemplate() => <String, Object?>{
  'id': 'tpl_phy_projectile',
  'exam': 'JEE_MAIN',
  'examMask': 3,
  'subject': 'PHYSICS',
  'chapterId': 'P-11-02',
  'topicId': 'kinematics',
  'type': 'NUM_INT',
  'params': {
    'u': {'min': 10, 'max': 40, 'step': 10},
    'theta': {
      'values': [30, 45, 60],
    },
  },
  'constraints': ['u * sin(theta * pi / 180) > 0'],
  'stem':
      'A projectile is launched at {{u}} m/s at {{theta}} degrees. '
      'Find its range in metres (g = 10 m/s^2).',
  'answer': 'round(u * u * sin(2 * theta * pi / 180) / 10)',
  'difficulty': '2 + floor(u / 30)',
  'solution': [
    'Range R = u^2 sin(2θ)/g.',
    'R = {{u}}^2 × sin(2×{{theta}}°) / 10 = {{answer}} m.',
  ],
  'tags': ['kinematics'],
};

Map<String, Object?> mcqTemplate() => <String, Object?>{
  'id': 'tpl_math_square',
  'exam': 'JEE_MAIN',
  'examMask': 3,
  'subject': 'MATHEMATICS',
  'chapterId': 'M-11-03',
  'type': 'MCQ_SINGLE',
  'params': {
    'n': {
      'values': [2, 3, 4],
    },
  },
  'stem': 'The value of {{n}}^2 is:',
  'answer': 'n * n',
  'optionsCorrect': 'n * n',
  'distractors': ['n * n + 1', '2 * n', 'n ^ 3'],
  'difficulty': '1 + (n > 3)',
  'solution': ['{{n}}^2 = {{n * n}}.'],
};

void main() {
  test('compiles a numeric template into verified variants', () {
    final report = compilePack('test_pack', [projectileTemplate()]);
    expect(report.templates, 1);
    expect(report.questions, isNotEmpty);
    // 4 speeds x 3 angles = up to 12 variants; duplicates may be dropped.
    expect(report.questions.length, lessThanOrEqualTo(12));

    for (final q in report.questions) {
      expect(q.type, 'NUM_INT');
      expect(q.answerJson['value'], isA<int>());
      expect(q.templateId, 'tpl_phy_projectile');
      expect(q.id, matches(RegExp(r'-v\d+$')));
      expect(q.difficulty, inInclusiveRange(1, 5));
      expect(q.solutionSteps, hasLength(2));
      expect(q.stem, contains('m/s'));
      expect(q.stem, isNot(contains('{{')));
      expect(q.solutionSteps.join(' '), isNot(contains('{{')));
    }
    // Difficulty follows the expression: u >= 30 gives 3, below gives 2.
    expect(report.questions.map((q) => q.difficulty).toSet(), {2, 3});
  });

  test('duplicate stem+answer variants are dropped', () {
    // A parameter the stem and answer never read produces identical
    // variants for each of its values; only the first is kept.
    final template = <String, Object?>{
      'id': 'tpl_dup',
      'exam': 'JEE_MAIN',
      'examMask': 3,
      'subject': 'PHYSICS',
      'chapterId': 'P-11-02',
      'type': 'NUM_INT',
      'params': {
        'k': {
          'values': [1, 2, 3],
        },
      },
      'stem': 'What is 6 + 4?',
      'answer': '10',
      'solution': ['6 + 4 = 10.'],
    };
    final report = compilePack('dup_pack', [template]);
    expect(report.questions, hasLength(1));
    expect(report.templateReports.single.skippedDuplicate, 2);
    final stems = report.questions.map((q) => q.stem).toList();
    expect(stems.toSet().length, stems.length);
  });

  test('constraints drop disallowed parameter combinations', () {
    final template = projectileTemplate()
      ..['constraints'] = ['u >= 20', 'theta == 45'];
    final report = compilePack('constrained', [template]);
    expect(report.questions, isNotEmpty);
    expect(
      report.questions.every((q) => q.stem.contains('45 degrees')),
      isTrue,
    );
    expect(report.templateReports.single.skippedConstraint, greaterThan(0));
  });

  test('MCQ templates build four distinct shuffled options', () {
    final report = compilePack('mcq_pack', [mcqTemplate()]);
    expect(report.questions, isNotEmpty);
    for (final q in report.questions) {
      expect(q.options, hasLength(4));
      expect(q.options.toSet().length, 4);
      final key = q.answerJson['correct'] as String;
      final index = key.codeUnitAt(0) - 65;
      expect(q.options[index], matches(RegExp(r'^\d+$')));
      expect(q.options[index], isNot(contains('.')));
    }
    // n = 4 gets the harder band via the comparison in the difficulty expr.
    final hard = report.questions.where((q) => q.difficulty == 2);
    expect(hard, isNotEmpty);
  });

  test('invalid templates are reported, not thrown', () {
    final report = compilePack('bad_pack', [
      {'id': 'tpl_bad', 'type': 'MCQ_SINGLE'},
      mcqTemplate(),
    ]);
    expect(report.templateReports.first.errors, isNotEmpty);
    expect(report.questions, isNotEmpty); // the good template still compiles
  });

  test('maxVariants caps the output and the manifest counts honestly', () {
    final report = compilePack('capped', [
      projectileTemplate(),
    ], maxPerTemplateOverride: 3);
    expect(report.questions.length, 3);
    final manifest = report.manifest();
    expect(manifest['templates'], 1);
    expect(manifest['variants'], 3);
    expect((manifest['by_subject']! as Map)['PHYSICS'], 3);
    expect((manifest['by_type']! as Map)['NUM_INT'], 3);
    final byDifficulty = manifest['by_difficulty']! as Map;
    expect(byDifficulty.values.fold<int>(0, (a, b) => a + (b as int)), 3);
  });

  test('the compiled pack is loadable by the app parser', () {
    final report = compilePack('roundtrip', [
      projectileTemplate(),
      mcqTemplate(),
    ]);
    final json = packJson(report);
    final parsed = parseQuestionPack(jsonEncode(json));
    expect(parsed.errors, isEmpty);
    expect(parsed.questions.length, report.questions.length);
    for (final q in parsed.questions) {
      expect(q.tags, contains('generated'));
      expect(q.isParametric, isTrue);
    }
  });

  test('compiled variants are published, not parked as reviewed', () {
    // Every read (listQuestions, counts, the practice screen) serves
    // 'published' rows only: a 'reviewed' status made the whole generated
    // pack dead content with no surface to promote it.
    final report = compilePack('servable', [mcqTemplate()]);
    final json = packJson(report);
    for (final raw in (json['questions']! as List).cast<Map>()) {
      expect(raw['status'], 'published');
    }
  });

  test('a rounded decimal key keeps a half-digit tolerance', () {
    final template = <String, Object?>{
      ...projectileTemplate(),
      'id': 'tpl_decimal',
      'type': 'NUM_DECIMAL',
      // 10/3 = 3.333... is stored as 3.33.
      'params': {
        'k': {
          'values': [1],
        },
      },
      'constraints': const <String>[],
      'stem': 'What is 10/3 as a decimal?',
      'answer': '(10 / 3) * k',
      'solution': ['10/3 = {{answer}}.'],
      'difficulty': '2',
    };
    final report = compilePack('decimal', [template]);
    expect(report.questions, isNotEmpty);
    final raw = report.questions.first.answerJson;
    expect((raw['value']! as num).toDouble(), closeTo(3.33, 1e-9));
    expect(raw['tolerance']! as num, greaterThanOrEqualTo(0.005));

    // Through the real pack format: the student who computes 10/3 exactly
    // is graded right against the rounded key.
    final pack = parseQuestionPack(jsonEncode(packJson(report)));
    final question = pack.questions.first;
    expect(question.answer, isA<NumericAnswer>());
    expect(
      gradeQuestion(question, const SubmittedAnswer.numeric(10 / 3)).correct,
      isTrue,
    );
  });

  test(
    'a huge parameter domain stops at maxVariants without materializing',
    () {
      final template = <String, Object?>{
        ...projectileTemplate(),
        'id': 'tpl_lazy',
        'maxVariants': 3,
        'params': {
          'a': {
            'values': [for (var i = 1; i <= 200; i++) i],
          },
          'b': {
            'values': [for (var i = 1; i <= 200; i++) i],
          },
          'c': {
            'values': [for (var i = 1; i <= 200; i++) i],
          },
        },
        'constraints': const <String>[],
        'stem': 'Value is {{a + b + c}}.',
        'answer': 'a + b + c',
        'solution': ['{{a}} + {{b}} + {{c}} = {{answer}}.'],
        'difficulty': '2',
      };
      // Eight million combinations; the eager product would allocate them all
      // before the cap applied.
      final report = compilePack('lazy', [template]);
      expect(report.questions, hasLength(3));
    },
  );
}
