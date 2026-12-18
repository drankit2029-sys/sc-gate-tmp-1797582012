// Concept session: readable examples, same-chapter follow-up, step paging.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/concept_session.dart';
import 'package:study_companion/core/question/question.dart';

Question _q(
  String id, {
  String chapter = 'phy-04-laws-of-motion',
  List<String> steps = const ['first', 'second'],
}) => Question(
  id: id,
  exam: 'NEET',
  examMask: 4,
  subject: 'PHYSICS',
  chapterId: chapter,
  type: QuestionType.mcqSingle,
  difficulty: 2,
  stem: 'stem $id',
  options: const [QuestionOption(key: 'A', text: 'a')],
  answer: const OptionAnswer(['A']),
  solutionSteps: steps,
);

Question _numeric(String id) => Question(
  id: id,
  exam: 'NEET',
  examMask: 4,
  subject: 'PHYSICS',
  chapterId: 'phy-04-laws-of-motion',
  type: QuestionType.numInt,
  difficulty: 2,
  stem: 'numeric $id',
  options: const [],
  answer: const NumericAnswer(4),
  solutionSteps: const ['first', 'second'],
);

void main() {
  test('questions with fewer than two steps are never the example', () {
    final session = ConceptSession.start([
      _q('thin', steps: const ['only']),
      _q('full'),
    ], seed: 1)!;
    expect(session.example.id, 'full');
  });

  test('the follow-up is a different question from the same chapter', () {
    final session = ConceptSession.start([
      _q('a'),
      _q('b'),
      _q('other', chapter: 'chem-06-equilibrium'),
    ], seed: 3)!;
    expect(session.followUp, isNotNull);
    expect(session.followUp!.id, isNot(session.example.id));
    expect(session.followUp!.chapterId, session.example.chapterId);
  });

  test('a single-question chapter has no follow-up', () {
    final session = ConceptSession.start([_q('only')], seed: 2)!;
    expect(session.followUp, isNull);
  });

  test('steps reveal one at a time and stop at the last', () {
    final session = ConceptSession.start([
      _q('a', steps: const ['one', 'two', 'three']),
    ], seed: 0)!;
    expect(session.visibleSteps, ['one']);
    expect(session.stepsDone, isFalse);
    session.nextStep();
    expect(session.visibleSteps, ['one', 'two']);
    session.nextStep();
    expect(session.visibleSteps, ['one', 'two', 'three']);
    expect(session.stepsDone, isTrue);
    session.nextStep();
    expect(session.visibleSteps, hasLength(3));
  });

  test('the same seed picks the same session', () {
    final questions = [_q('a'), _q('b'), _q('c')];
    expect(
      ConceptSession.start(questions, seed: 9)!.example.id,
      ConceptSession.start(questions, seed: 9)!.example.id,
    );
  });

  test('nothing readable means no session', () {
    expect(
      ConceptSession.start([
        _q('thin', steps: const ['only']),
      ]),
      isNull,
    );
    expect(ConceptSession.start(const []), isNull);
  });

  test('a numeric sibling is never the follow-up', () {
    // The follow-up is answered through the option list on screen: a numeric
    // question there could never be answered.
    for (var seed = 0; seed < 8; seed++) {
      final session = ConceptSession.start([
        _q('a'),
        _numeric('num'),
      ], seed: seed)!;
      expect(session.followUp?.id, isNot('num'), reason: 'seed $seed');
    }
  });
}
