import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';

Map<String, Object?> mcqJson({
  String id = 'q1',
  String type = 'MCQ_SINGLE',
  int difficulty = 2,
  Object? answer = 'A',
}) => {
  'id': id,
  'exam': 'JEE_MAIN',
  'examMask': 3,
  'subject': 'PHYSICS',
  'chapterId': 'P-11-02',
  'type': type,
  'difficulty': difficulty,
  'stemJson': {'text': 'What is the SI unit of force?'},
  'optionsJson': [
    {'key': 'A', 'text': 'newton'},
    {'key': 'B', 'text': 'joule'},
    {'key': 'C', 'text': 'watt'},
    {'key': 'D', 'text': 'pascal'},
  ],
  'answerJson': {'correct': answer},
  'solutionJson': {
    'steps': ['Force is measured in newtons.'],
  },
  'tagsJson': ['recall'],
};

void main() {
  group('parseQuestion', () {
    test('parses a valid MCQ', () {
      final q = parseQuestion(mcqJson());
      expect(q.id, 'q1');
      expect(q.type, QuestionType.mcqSingle);
      expect(q.options.length, 4);
      expect(q.answer, isA<OptionAnswer>());
      expect((q.answer as OptionAnswer).keys, ['A']);
      expect(q.solutionSteps, hasLength(1));
      expect(q.tags, ['recall']);
    });

    test('rejects missing id, bad type, bad difficulty, bad answer key', () {
      expect(
        () => parseQuestion(mcqJson()..remove('id')),
        throwsA(isA<QuestionParseException>()),
      );
      expect(
        () => parseQuestion(mcqJson(type: 'NOPE')),
        throwsA(isA<QuestionParseException>()),
      );
      expect(
        () => parseQuestion(mcqJson(difficulty: 9)),
        throwsA(isA<QuestionParseException>()),
      );
      expect(
        () => parseQuestion(mcqJson(answer: 'Z')),
        throwsA(isA<QuestionParseException>()),
      );
    });

    test('MCQ_SINGLE rejects multiple keys, MCQ_MULTI accepts them', () {
      expect(
        () => parseQuestion(mcqJson(answer: ['A', 'B'])),
        throwsA(isA<QuestionParseException>()),
      );
      final multi = parseQuestion(
        mcqJson(type: 'MCQ_MULTI', answer: ['A', 'B']),
      );
      expect((multi.answer as OptionAnswer).keys, ['A', 'B']);
    });

    test('numeric types need a value and keep tolerance', () {
      final json = mcqJson(type: 'NUM_DECIMAL')
        ..['optionsJson'] = null
        ..['answerJson'] = {'value': 9.8, 'tolerance': 0.1};
      final q = parseQuestion(json);
      expect(q.answer, isA<NumericAnswer>());
      expect((q.answer as NumericAnswer).value, 9.8);
      expect((q.answer as NumericAnswer).tolerance, 0.1);

      final bad = Map<String, Object?>.of(json)
        ..['answerJson'] = <String, Object?>{};
      expect(() => parseQuestion(bad), throwsA(isA<QuestionParseException>()));
    });

    test('text answers keep accepted strings and case sensitivity', () {
      final json = mcqJson(type: 'TEXT')
        ..['optionsJson'] = null
        ..['answerJson'] = {
          'accepted': ['  Newton ', 'N'],
        };
      final q = parseQuestion(json);
      expect(q.answer, isA<TextAnswer>());
      expect((q.answer as TextAnswer).accepted, ['  Newton ', 'N']);
      expect((q.answer as TextAnswer).caseSensitive, isFalse);

      final empty = mcqJson(type: 'TEXT')
        ..['optionsJson'] = null
        ..['answerJson'] = {
          'accepted': ['  '],
        };
      expect(
        () => parseQuestion(empty),
        throwsA(isA<QuestionParseException>()),
      );
    });

    test('statement grid parses per-option boolean marks', () {
      final json = mcqJson(type: 'STATEMENT_GRID')
        ..['answerJson'] = {
          'marks': {'A': true, 'B': false, 'C': true, 'D': false},
        };
      final q = parseQuestion(json);
      expect(q.answer, isA<StatementGridAnswer>());
      expect((q.answer as StatementGridAnswer).marks['B'], isFalse);

      final missing = mcqJson(type: 'STATEMENT_GRID')
        ..['answerJson'] = {
          'marks': {'Z': true},
        };
      expect(
        () => parseQuestion(missing),
        throwsA(isA<QuestionParseException>()),
      );
      final notBool = mcqJson(type: 'STATEMENT_GRID')
        ..['answerJson'] = {
          'marks': {'A': 'yes'},
        };
      expect(
        () => parseQuestion(notBool),
        throwsA(isA<QuestionParseException>()),
      );
    });

    test('ordering parses only a full permutation of the options', () {
      final json = mcqJson(type: 'ORDERING')
        ..['answerJson'] = {
          'order': ['C', 'A', 'D', 'B'],
        };
      final q = parseQuestion(json);
      expect(q.answer, isA<OrderedAnswer>());
      expect((q.answer as OrderedAnswer).items, ['C', 'A', 'D', 'B']);

      final short = mcqJson(type: 'ORDERING')
        ..['answerJson'] = {
          'order': ['A', 'B'],
        };
      expect(
        () => parseQuestion(short),
        throwsA(isA<QuestionParseException>()),
      );
      final dup = mcqJson(type: 'ORDERING')
        ..['answerJson'] = {
          'order': ['A', 'A', 'B', 'C'],
        };
      expect(() => parseQuestion(dup), throwsA(isA<QuestionParseException>()));
      final badKey = mcqJson(type: 'ORDERING')
        ..['answerJson'] = {
          'order': ['A', 'B', 'C', 'Z'],
        };
      expect(
        () => parseQuestion(badKey),
        throwsA(isA<QuestionParseException>()),
      );
    });

    test('matrix match parses its mapping', () {
      final json = mcqJson(type: 'MATRIX_MATCH')
        ..['answerJson'] = {
          'mapping': {
            'P': ['1', '2'],
            'Q': ['3'],
          },
        };
      final q = parseQuestion(json);
      expect(q.answer, isA<MatrixAnswer>());
      expect((q.answer as MatrixAnswer).mapping['P'], ['1', '2']);
    });
  });

  group('gradeQuestion', () {
    Question q(String type, Object? answer) =>
        parseQuestion(mcqJson(type: type, answer: answer));

    test('MCQ single exact match', () {
      final question = q('MCQ_SINGLE', 'B');
      expect(
        gradeQuestion(question, const SubmittedAnswer.option(['B'])).correct,
        isTrue,
      );
      expect(
        gradeQuestion(question, const SubmittedAnswer.option(['A'])).correct,
        isFalse,
      );
      expect(
        gradeQuestion(question, const SubmittedAnswer.option([])).correct,
        isFalse,
      );
    });

    test(
      'MCQ multi: exact full credit, correct subset partial, wrong option zero',
      () {
        final question = q('MCQ_MULTI', ['A', 'B', 'C']);
        final exact = gradeQuestion(
          question,
          const SubmittedAnswer.option(['A', 'B', 'C']),
        );
        expect(exact.correct, isTrue);
        expect(exact.score, 1);

        final subset = gradeQuestion(
          question,
          const SubmittedAnswer.option(['A', 'B']),
        );
        expect(subset.correct, isFalse);
        expect(subset.partiallyCorrect, isTrue);
        expect(subset.score, closeTo(2 / 3, 1e-9));

        final wrong = gradeQuestion(
          question,
          const SubmittedAnswer.option(['A', 'D']),
        );
        expect(wrong.score, 0);
      },
    );

    test('numeric within tolerance', () {
      final json = mcqJson(type: 'NUM_INT')
        ..['optionsJson'] = null
        ..['answerJson'] = {'value': 10, 'tolerance': 1};
      final question = parseQuestion(json);
      expect(
        gradeQuestion(question, const SubmittedAnswer.numeric(10)).correct,
        isTrue,
      );
      expect(
        gradeQuestion(question, const SubmittedAnswer.numeric(11)).correct,
        isTrue,
      );
      expect(
        gradeQuestion(question, const SubmittedAnswer.numeric(12)).correct,
        isFalse,
      );
      expect(
        gradeQuestion(question, const SubmittedAnswer.option(['A'])).correct,
        isFalse,
      );
    });

    test('matrix per-row credit', () {
      final json = mcqJson(type: 'MATRIX_MATCH')
        ..['answerJson'] = {
          'mapping': {
            'P': ['1'],
            'Q': ['2'],
          },
        };
      final question = parseQuestion(json);
      final partial = gradeQuestion(
        question,
        const SubmittedAnswer.matrix({
          'P': ['1'],
          'Q': ['3'],
        }),
      );
      expect(partial.score, 0.5);
      expect(partial.partiallyCorrect, isTrue);
      final full = gradeQuestion(
        question,
        const SubmittedAnswer.matrix({
          'P': ['1'],
          'Q': ['2'],
        }),
      );
      expect(full.correct, isTrue);
    });
  });

  group('text grading', () {
    final question = parseQuestion(
      mcqJson(type: 'TEXT')
        ..['optionsJson'] = null
        ..['answerJson'] = {
          'accepted': ['Newton', 'N'],
        },
    );

    test('case and spacing are ignored by default', () {
      expect(
        gradeQuestion(
          question,
          const SubmittedAnswer.text('  newton '),
        ).correct,
        isTrue,
      );
    });

    test('a different string is wrong', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.text('joule'),
      );
      expect(grade.correct, isFalse);
      expect(grade.score, 0);
    });

    test('empty text earns nothing', () {
      expect(
        gradeQuestion(question, const SubmittedAnswer.text('   ')).score,
        0,
      );
    });

    test('caseSensitive answers compare exactly', () {
      final strict = parseQuestion(
        mcqJson(type: 'TEXT')
          ..['optionsJson'] = null
          ..['answerJson'] = {
            'accepted': ['Newton'],
            'caseSensitive': true,
          },
      );
      expect(
        gradeQuestion(strict, const SubmittedAnswer.text('newton')).correct,
        isFalse,
      );
      expect(
        gradeQuestion(strict, const SubmittedAnswer.text('Newton')).correct,
        isTrue,
      );
    });
  });

  group('statement grid grading', () {
    final question = parseQuestion(
      mcqJson(type: 'STATEMENT_GRID')
        ..['answerJson'] = {
          'marks': {'A': true, 'B': false, 'C': true, 'D': false},
        },
    );

    test('all marks right earns full credit', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.statementMarks({
          'A': true,
          'B': false,
          'C': true,
          'D': false,
        }),
      );
      expect(grade.correct, isTrue);
      expect(grade.score, 1);
    });

    test('partial marks earn per-statement credit', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.statementMarks({
          'A': true,
          'B': true,
          'C': true,
          'D': false,
        }),
      );
      expect(grade.correct, isFalse);
      expect(grade.partiallyCorrect, isTrue);
      expect(grade.score, 0.75);
    });

    test('no marks earns nothing', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.statementMarks(<String, bool>{}),
      );
      expect(grade.score, 0);
    });
  });

  group('ordering grading', () {
    final question = parseQuestion(
      mcqJson(type: 'ORDERING')
        ..['answerJson'] = {
          'order': ['B', 'D', 'A', 'C'],
        },
    );

    test('exact order earns full credit', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.ordered(['B', 'D', 'A', 'C']),
      );
      expect(grade.correct, isTrue);
      expect(grade.score, 1);
    });

    test('partial order earns per-position credit', () {
      // Two of four items sit in their correct position (B and D).
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.ordered(['B', 'D', 'C', 'A']),
      );
      expect(grade.correct, isFalse);
      expect(grade.partiallyCorrect, isTrue);
      expect(grade.score, 0.5);
    });

    test('an empty order earns nothing', () {
      final grade = gradeQuestion(
        question,
        const SubmittedAnswer.ordered(<String>[]),
      );
      expect(grade.score, 0);
    });
  });

  group('parseQuestionPack', () {
    test('keeps valid entries and reports bad ones by index', () {
      final pack = jsonEncode({
        'questions': [
          mcqJson(id: 'ok1'),
          mcqJson(id: 'bad')..['difficulty'] = 0,
          mcqJson(id: 'ok1'), // duplicate
          'not an object',
        ],
      });
      final result = parseQuestionPack(pack);
      expect(result.questions.map((q) => q.id), ['ok1']);
      expect(result.errors.keys, containsAll([1, 2, 3]));
    });

    test('invalid JSON and wrong root produce an error, not a throw', () {
      expect(parseQuestionPack('{').questions, isEmpty);
      expect(parseQuestionPack('[]').errors, isNotEmpty);
      expect(parseQuestionPack('{"questions": 3}').errors, isNotEmpty);
    });
  });
}
