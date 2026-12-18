// Option display order: stable per id, spread across ids, grading untouched.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/option_order.dart';
import 'package:study_companion/core/question/question.dart';

Question _question(String id, {int optionCount = 4}) => parseQuestionPack(
  jsonEncode({
    'pack_id': 'p',
    'version': 1,
    'questions': [
      {
        'id': id,
        'exam': 'JEE_MAIN',
        'examMask': 3,
        'subject': 'PHYSICS',
        'chapterId': 'P-11-02',
        'type': 'MCQ_SINGLE',
        'difficulty': 2,
        'stemJson': {'text': 'stem'},
        'optionsJson': [
          for (var i = 0; i < optionCount; i++)
            {'key': String.fromCharCode(65 + i), 'text': 'opt $i'},
        ],
        'answerJson': {'correct': 'A'},
        'solutionJson': {
          'steps': ['step'],
        },
        'tagsJson': <String>[],
        'source': 'original',
      },
    ],
  }),
).questions.single;

void main() {
  test('rotation is a stable permutation of the same options', () {
    final first = displayOptions(_question('q1'))
        .map((o) => o.option.key)
        .toList();
    expect(first.toSet(), {'A', 'B', 'C', 'D'});
    expect(
      displayOptions(_question('q1')).map((o) => o.option.key).toList(),
      first,
      reason: 'the same question must always show the same order',
    );
  });

  test('different ids spread across every starting key', () {
    final starts = {
      for (var i = 0; i < 40; i++)
        displayOptions(_question('question-$i')).first.option.key,
    };
    // The authored pack is A-biased; rotation must put every key first
    // somewhere, or the bias would survive display.
    expect(starts, {'A', 'B', 'C', 'D'});
  });

  test('a single option is never rotated', () {
    // The parser rejects a one-option MCQ, so exercise the guard on a
    // hand-built question (the function must stay total for odd data).
    const question = Question(
      id: 'q1',
      exam: 'JEE_MAIN',
      examMask: 3,
      subject: 'PHYSICS',
      chapterId: 'P-11-02',
      type: QuestionType.mcqSingle,
      difficulty: 2,
      stem: 'stem',
      options: [QuestionOption(key: 'A', text: 'only')],
      answer: OptionAnswer(['A']),
    );
    expect(displayOptions(question).single.option.key, 'A');
  });

  test('labels follow the display position, not the authored key', () {
    final options = displayOptions(_question('q1'));
    expect(options.map((o) => o.label).toList(), ['A', 'B', 'C', 'D']);
    // The underlying identity is unchanged: grading still sees authored keys.
    expect(options.map((o) => o.option.key).toSet(), {'A', 'B', 'C', 'D'});
  });
}
