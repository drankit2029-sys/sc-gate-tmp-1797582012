import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/core/import/quick_log.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';

void main() {
  late Set<String> knownIds;
  late String firstKnownId;

  setUpAll(() {
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    knownIds = seed.items.map((item) => item.id).toSet();
    firstKnownId = seed.items.first.id;
  });

  Map<String, dynamic> mcqJson({
    String stem = 'Which of the following statements is correct?',
    List<String> options = const <String>['A', 'B', 'C', 'D'],
    int correctKey = 0,
    String? syllabusItemId,
  }) {
    return <String, dynamic>{
      'stem_text': stem,
      'options': options,
      'correct_key': correctKey,
      'syllabus_item_id': syllabusItemId ?? firstKnownId,
      'dropped_or_multi_correct': false,
    };
  }

  Map<String, dynamic> numericJson({
    String stem = 'Enter the numerical value.',
    int correctKey = 5,
    String? syllabusItemId,
  }) {
    return <String, dynamic>{
      'stem_text': stem,
      'options': null,
      'correct_key': correctKey,
      'syllabus_item_id': syllabusItemId ?? firstKnownId,
      'dropped_or_multi_correct': false,
    };
  }

  Map<String, dynamic> paperJson({
    String paperId = 'paper-1',
    String sourceLabel = 'Coaching Mock',
    String examConfig = ExamConfigs.neet,
    String sittingLabel = 'Sitting 1',
    int durationMin = 180,
    int? windowMin,
    List<Map<String, dynamic>>? questions,
    Map<String, int>? marks,
  }) {
    return <String, dynamic>{
      'paper_id': paperId,
      'source_label': sourceLabel,
      'exam_config': examConfig,
      'sitting_label': sittingLabel,
      'duration_min': durationMin,
      'window_min': ?windowMin,
      'questions':
          questions ??
          <Map<String, dynamic>>[
            mcqJson(),
            mcqJson(stem: 'Second question stem.'),
          ],
      'marks':
          marks ?? <String, int>{'correct': 4, 'wrong': -1, 'unattempted': 0},
    };
  }

  PaperImportParseResult parsePaper(Map<String, dynamic> json) {
    return PaperImportParser.parse(
      jsonEncode(json),
      knownSyllabusIds: knownIds,
    );
  }

  Map<String, dynamic> rowJson({
    String? syllabusItemId,
    int attempted = 10,
    int correct = 6,
    int wrong = 4,
    Map<String, int>? causeCounts,
  }) {
    return <String, dynamic>{
      'syllabus_item_id': syllabusItemId ?? firstKnownId,
      'attempted': attempted,
      'correct': correct,
      'wrong': wrong,
      'cause_counts':
          causeCounts ?? <String, int>{'A': 1, 'R': 1, 'W': 1, 'S': 1},
    };
  }

  Map<String, dynamic> quickLogJson({
    String examConfig = ExamConfigs.neet,
    List<Map<String, dynamic>>? rows,
  }) {
    return <String, dynamic>{
      'source_label': 'Coaching Mock',
      'sitting_label': 'Sitting 3',
      'exam_config': examConfig,
      'rows': rows ?? <Map<String, dynamic>>[rowJson()],
    };
  }

  QuickLogParseResult parseQuickLog(Map<String, dynamic> json) {
    return QuickLogParser.parse(jsonEncode(json), knownSyllabusIds: knownIds);
  }

  group('fractional numbers are rejected, not truncated', () {
    test('a paper with a fractional duration is malformed', () {
      final json = paperJson();
      // Not a whole number: 90.5 used to truncate silently, and -0.9 used
      // to become 0 and evade the negative check.
      json['duration_min'] = 90.5;
      final result = parsePaper(json);
      expect(result.paper, isNull);
      expect(result.validation.errors, <String>[PaperImportCode.malformedJson]);
    });

    test('a quick log with a fractional count is malformed', () {
      final json = quickLogJson(
        rows: <Map<String, dynamic>>[
          <String, dynamic>{
            'syllabus_item_id': firstKnownId,
            'attempted': -0.9,
            'correct': 0,
            'wrong': 0,
            'cause_counts': <String, int>{},
          },
        ],
      );
      final result = parseQuickLog(json);
      expect(result.log, isNull);
      expect(result.validation.errors, <String>[QuickLogCode.malformedJson]);
    });

    test('a non-finite number is malformed, not a crash', () {
      // 1e400 decodes as infinity; toInt() throws on it.
      final body =
          '{"paper_id":"p","source_label":"s","exam_config":"neet",'
          '"sitting_label":"x","duration_min":1e400,"questions":[],'
          '"marks":{"correct":4,"wrong":-1,"unattempted":0}}';
      final result = PaperImportParser.parse(body, knownSyllabusIds: knownIds);
      expect(result.paper, isNull);
      expect(result.validation.errors, <String>[PaperImportCode.malformedJson]);
    });

    test('integral doubles written as decimals still parse', () {
      final json = paperJson();
      json['duration_min'] = 180.0;
      final result = parsePaper(json);
      expect(result.validation.errors, isEmpty);
      expect(result.paper!.durationMin, 180);
    });
  });

  group('paper fixtures', () {
    test('valid NEET-180 fixture parses and validates clean', () {
      final body = File('test/fixtures/neet180_fixture.json')
          .readAsStringSync();
      final result = PaperImportParser.parse(body, knownSyllabusIds: knownIds);

      expect(result.validation.errors, isEmpty);
      expect(result.validation.warnings, isEmpty);
      expect(result.paper, isNotNull);

      final paper = result.paper!;
      expect(paper.examConfig, ExamConfigs.neet);
      expect(paper.questions.length, 180);
      expect(paper.questions.every((q) => q.type == QuestionType.mcq), isTrue);
      expect(paper.durationMin, 180);
      expect(paper.windowMin, 195);
      expect(paper.marks, Marks.standard);
    });

    test('the bundled sample paper parses with only the partial-count '
        'warning', () {
      final body = File('assets/sample-paper.json').readAsStringSync();
      final result = PaperImportParser.parse(body, knownSyllabusIds: knownIds);

      expect(result.validation.errors, isEmpty);
      // Deliberately 6 of a NEET paper's 180: the sample demonstrates OMR
      // without pretending to be a full mock.
      expect(result.validation.warnings, <String>[
        PaperImportCode.questionCountMismatch,
      ]);
      expect(result.paper, isNotNull);
      expect(result.paper!.questions, hasLength(6));
      expect(
        result.paper!.questions.every((q) => q.type == QuestionType.mcq),
        isTrue,
      );
    });

    test('valid JEE-75 fixture is 60 MCQ + 15 numeric and clean', () {
      final body = File('test/fixtures/jee75_fixture.json').readAsStringSync();
      final result = PaperImportParser.parse(body, knownSyllabusIds: knownIds);

      expect(result.validation.errors, isEmpty);
      expect(result.validation.warnings, isEmpty);
      expect(result.paper, isNotNull);

      final questions = result.paper!.questions;
      expect(questions.length, 75);
      expect(questions.where((q) => q.type == QuestionType.mcq).length, 60);
      expect(questions.where((q) => q.type == QuestionType.numeric).length, 15);
      expect(
        questions
            .where((q) => q.type == QuestionType.numeric)
            .every((q) => q.correctKey >= 0),
        isTrue,
      );
    });
  });

  group('paper import parsing', () {
    test('MCQ letter keys A-D normalise to 0-3', () {
      final question = mcqJson()..['correct_key'] = 'C';
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(result.validation.errors, isEmpty);
      expect(result.paper!.questions.single.correctKey, 2);
    });
  });

  group('multi-key paper questions', () {
    test('an int correct_key stays the single-key case', () {
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[mcqJson(correctKey: 2)]),
      );

      final question = result.paper!.questions.single;
      expect(question.correctKey, 2);
      expect(question.extraCorrectKeys, isEmpty);
      expect(question.answerKeys, <int>[2]);
      expect(question.answerKeySet, <int>{2});
    });

    test('a list correct_key carries the full key set', () {
      final question = mcqJson()..['correct_key'] = <int>[0, 2];
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(result.validation.errors, isEmpty);
      final parsed = result.paper!.questions.single;
      expect(parsed.correctKey, 0);
      expect(parsed.extraCorrectKeys, <int>[2]);
      expect(parsed.answerKeys, <int>[0, 2]);
      expect(parsed.answerKeySet, <int>{0, 2});
    });

    test('a list of letters under correct parses too', () {
      final question = mcqJson()
        ..remove('correct_key')
        ..['correct'] = <String>['A', 'C'];
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(result.validation.errors, isEmpty);
      expect(result.paper!.questions.single.answerKeys, <int>[0, 2]);
    });

    test('int and list keys round-trip through toJson', () {
      for (final key in <Object>[
        1,
        <int>[0, 3],
      ]) {
        final question = mcqJson()..['correct_key'] = key;
        final first = parsePaper(
          paperJson(questions: <Map<String, dynamic>>[question]),
        ).paper!;
        final again = PaperImportParser.parse(
          jsonEncode(first.toJson()),
          knownSyllabusIds: knownIds,
        ).paper!;

        expect(
          again.questions.single.answerKeys,
          first.questions.single.answerKeys,
          reason: '$key',
        );
        expect(again.questions.single.toJson()['correct_key'], key);
      }
    });

    test('a one-element list normalises to the single-key shape', () {
      final question = mcqJson()..['correct_key'] = <int>[2];
      final parsed = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      ).paper!.questions.single;

      expect(parsed.correctKey, 2);
      expect(parsed.extraCorrectKeys, isEmpty);
      expect(parsed.toJson()['correct_key'], 2);
    });

    test('a duplicate key collapses and order is kept', () {
      final question = mcqJson()..['correct_key'] = <int>[2, 0, 2];
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(result.paper!.questions.single.answerKeys, <int>[2, 0]);
    });

    test('a numeric question cannot carry a key list', () {
      final question = numericJson()..['correct_key'] = <int>[1, 2];
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(
        result.validation.errors,
        contains(PaperImportCode.correctKeyOutOfRange),
      );
    });

    test('an out-of-range key in a list is an error', () {
      final question = mcqJson()..['correct_key'] = <int>[0, 5];
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[question]),
      );

      expect(
        result.validation.errors,
        contains(PaperImportCode.correctKeyOutOfRange),
      );
    });
  });

  group('manual key entry', () {
    test('withCorrectKey keeps the other keys of a multi-key question', () {
      const question = PaperQuestion(
        correctKey: 1,
        extraCorrectKeys: <int>[2],
        syllabusItemId: 'phy-chapter-1',
      );

      expect(question.withCorrectKey(0).answerKeys, <int>[0, 2]);
      // Setting the key that was already an extra collapses the duplicate.
      expect(question.withCorrectKey(2).answerKeys, <int>[2]);
    });

    test('withQuestions and withCorrectKey preserve everything else', () {
      final body = File('test/fixtures/neet180_fixture.json')
          .readAsStringSync();
      final paper = PaperImportParser.parse(
        body,
        knownSyllabusIds: knownIds,
      ).paper!;
      final original = paper.questions.first;

      final corrected = original.withCorrectKey(3);
      expect(corrected.correctKey, 3);
      expect(corrected.syllabusItemId, original.syllabusItemId);
      expect(corrected.stemText, original.stemText);
      expect(corrected.options, original.options);
      expect(corrected.droppedOrMultiCorrect, original.droppedOrMultiCorrect);

      final edited = paper.withQuestions(<PaperQuestion>[corrected]);
      expect(edited.questions.single.correctKey, 3);
      expect(edited.paperId, paper.paperId);
      expect(edited.sourceLabel, paper.sourceLabel);
      expect(edited.examConfig, paper.examConfig);
      expect(edited.sittingLabel, paper.sittingLabel);
      expect(edited.durationMin, paper.durationMin);
      expect(edited.windowMin, paper.windowMin);
      expect(edited.marks, paper.marks);
    });
  });

  group('paper import errors', () {
    test('unknown exam config', () {
      final result = parsePaper(paperJson(examConfig: 'neet-2025/27'));
      expect(result.paper, isNotNull);
      expect(
        result.validation.errors,
        contains(PaperImportCode.invalidExamConfig),
      );
    });

    test('a parsed paper round-trips through toJson', () {
      final body = File('test/fixtures/neet180_fixture.json')
          .readAsStringSync();
      final first = PaperImportParser.parse(body, knownSyllabusIds: knownIds);
      expect(first.validation.errors, isEmpty);
      final again = PaperImportParser.parse(
        jsonEncode(first.paper!.toJson()),
        knownSyllabusIds: knownIds,
      );
      expect(again.validation.errors, isEmpty);
      // Stable output: parsing the serialized form reproduces the same
      // paper, so a stored bank mock reopens identically.
      expect(again.paper!.toJson(), first.paper!.toJson());
    });

    test('a hostile explanation is capped like a stem', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            <String, dynamic>{
              ...mcqJson(correctKey: 0),
              'explanation': 'x' * (PaperImportLimits.maxTextLength + 100),
              'solution_steps': <Object?>[
                'ok',
                7,
                '',
                'y' * (PaperImportLimits.maxTextLength + 100),
                for (var i = 0; i < 100; i++) 'step $i',
              ],
            },
          ],
        ),
      );

      final question = result.paper!.questions.single;
      expect(question.explanation, hasLength(PaperImportLimits.maxTextLength));
      // Non-strings and empties are skipped; the count and each step are
      // bounded.
      expect(question.solutionSteps.length, lessThanOrEqualTo(50));
      expect(question.solutionSteps.first, 'ok');
      expect(
        question.solutionSteps[1],
        hasLength(PaperImportLimits.maxTextLength),
      );
    });

    test('toJson keeps a missing key as -1 for the editor', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            mcqJson(correctKey: -1),
            numericJson(correctKey: 7),
          ],
        ),
      );
      final again = PaperImportParser.parse(
        jsonEncode(result.paper!.toJson()),
        knownSyllabusIds: knownIds,
      );
      expect([for (final q in again.paper!.questions) q.correctKey], [-1, 7]);
    });

    test('MCQ with three options', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            mcqJson(options: const <String>['A', 'B', 'C']),
          ],
        ),
      );
      expect(
        result.validation.errors,
        contains(PaperImportCode.mcqOptionsNotFour),
      );
    });

    test('MCQ correct key out of range', () {
      final result = parsePaper(
        paperJson(questions: <Map<String, dynamic>>[mcqJson(correctKey: 4)]),
      );
      expect(
        result.validation.errors,
        contains(PaperImportCode.correctKeyOutOfRange),
      );
    });

    test('numeric correct key below zero', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[numericJson(correctKey: -2)],
        ),
      );
      expect(
        result.validation.errors,
        contains(PaperImportCode.correctKeyOutOfRange),
      );
    });

    test('a keyless paper imports with a missing-key warning', () {
      // A paper snapshot often has no key: the editor exists to supply it,
      // so the import must not reject the whole paper.
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            mcqJson(correctKey: -1),
            numericJson(correctKey: -1),
          ],
        ),
      );
      expect(result.validation.isValid, isTrue);
      expect(
        result.validation.warnings,
        contains(PaperImportCode.missingAnswerKey),
      );
      expect(
        result.validation.errors,
        isNot(contains(PaperImportCode.correctKeyOutOfRange)),
      );
    });

    test('unsupported marks block', () {
      final result = parsePaper(
        paperJson(
          marks: <String, int>{'correct': 4, 'wrong': 0, 'unattempted': 0},
        ),
      );
      expect(
        result.validation.errors,
        contains(PaperImportCode.unsupportedMarkingScheme),
      );
    });
  });

  group('paper import warnings', () {
    test('short 30-question drill imports with a count warning only', () {
      final questions = List<Map<String, dynamic>>.generate(
        30,
        (index) => mcqJson(stem: 'Drill question $index'),
      );
      final result = parsePaper(paperJson(questions: questions));

      expect(result.validation.errors, isEmpty);
      expect(
        result.validation.warnings,
        contains(PaperImportCode.questionCountMismatch),
      );
      expect(result.paper!.questions.length, 30);
    });

    test('unknown syllabus id warns but does not reject', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            mcqJson(syllabusItemId: 'not-a-seed-id'),
          ],
        ),
      );
      expect(result.validation.errors, isEmpty);
      expect(
        result.validation.warnings,
        contains(PaperImportCode.unknownSyllabusItemId),
      );
    });

    test('duplicate stems warn', () {
      final result = parsePaper(
        paperJson(
          questions: <Map<String, dynamic>>[
            mcqJson(stem: 'Repeated stem'),
            mcqJson(stem: 'Repeated stem'),
          ],
        ),
      );
      expect(
        result.validation.warnings,
        contains(PaperImportCode.duplicateStem),
      );
    });
  });

  group('quick log', () {
    test('a log with no rows is rejected', () {
      final result = parseQuickLog(
        quickLogJson(rows: <Map<String, dynamic>>[]),
      );

      expect(result.validation.errors, contains(QuickLogCode.missingRows));
      expect(result.log, isNull);
    });

    test('valid sample parses and validates clean', () {
      final result = parseQuickLog(quickLogJson());

      expect(result.validation.errors, isEmpty);
      expect(result.validation.warnings, isEmpty);
      expect(result.log, isNotNull);
      expect(result.log!.rows.length, 1);
      expect(result.log!.examConfig, ExamConfigs.neet);
    });

    test('a saved log round-trips through toJson -> parser', () {
      final first = parseQuickLog(
        quickLogJson(
          rows: <Map<String, dynamic>>[
            rowJson(causeCounts: <String, int>{'A': 2, 'T': 2}),
          ],
        ),
      );
      final log = first.log!;
      final again = QuickLogParser.parse(
        jsonEncode(log.toJson()),
        knownSyllabusIds: knownIds,
      );

      expect(again.log, isNotNull);
      expect(again.validation.errors, isEmpty);
      expect(again.log!.sourceLabel, log.sourceLabel);
      expect(again.log!.sittingLabel, log.sittingLabel);
      expect(again.log!.examConfig, log.examConfig);
      final row = again.log!.rows.single;
      expect(row.syllabusItemId, log.rows.single.syllabusItemId);
      expect(row.attempted, log.rows.single.attempted);
      expect(row.correct, log.rows.single.correct);
      expect(row.wrong, log.rows.single.wrong);
      expect(row.causeCounts, log.rows.single.causeCounts);
    });

    test('negative counts are errors', () {
      final result = parseQuickLog(
        quickLogJson(
          rows: <Map<String, dynamic>>[
            rowJson(
              attempted: 10,
              correct: -1,
              wrong: 0,
              causeCounts: const <String, int>{},
            ),
          ],
        ),
      );
      expect(result.validation.errors, contains(QuickLogCode.negativeCount));
    });

    test('correct + wrong greater than attempted is an error', () {
      final result = parseQuickLog(
        quickLogJson(
          rows: <Map<String, dynamic>>[
            rowJson(
              attempted: 5,
              correct: 3,
              wrong: 3,
              causeCounts: const <String, int>{'A': 3},
            ),
          ],
        ),
      );
      expect(
        result.validation.errors,
        contains(QuickLogCode.correctPlusWrongExceedsAttempted),
      );
    });

    test('cause-count sum not equal to wrong warns', () {
      final result = parseQuickLog(
        quickLogJson(
          rows: <Map<String, dynamic>>[
            rowJson(
              attempted: 10,
              correct: 6,
              wrong: 2,
              causeCounts: const <String, int>{'A': 1},
            ),
          ],
        ),
      );
      expect(result.validation.errors, isEmpty);
      expect(
        result.validation.warnings,
        contains(QuickLogCode.causeCountSumMismatch),
      );
    });

    test('unknown exam config is an error', () {
      final result = parseQuickLog(quickLogJson(examConfig: 'unknown'));
      expect(
        result.validation.errors,
        contains(QuickLogCode.invalidExamConfig),
      );
    });
  });
}
