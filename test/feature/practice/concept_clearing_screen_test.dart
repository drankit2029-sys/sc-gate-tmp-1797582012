// Concept clearing: steps reveal one by one, the follow-up is graded for real.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/feature/practice/concept_clearing_screen.dart';

Question _q(
  String id, {
  List<String> steps = const ['step one', 'step two'],
  QuestionType type = QuestionType.mcqSingle,
  OptionAnswer answer = const OptionAnswer(['A']),
  String? explanation,
}) => Question(
  id: id,
  exam: 'NEET',
  examMask: 4,
  subject: 'PHYSICS',
  chapterId: 'phy-04-laws-of-motion',
  type: type,
  difficulty: 2,
  stem: 'stem $id',
  options: const [
    QuestionOption(key: 'A', text: 'right'),
    QuestionOption(key: 'B', text: 'wrong'),
  ],
  answer: answer,
  explanation: explanation,
  solutionSteps: steps,
);

void main() {
  testWidgets('steps reveal one at a time, then the follow-up is recorded', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = QuestionRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: ConceptClearingScreen(
          questions: [_q('a'), _q('b')],
          questionsRepo: repo,
          seed: 7,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Worked example'), findsOneWidget);
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('1. step one'), findsOneWidget);
    expect(find.text('2. step two'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('concept-next-step')));
    await tester.pumpAndSettle();

    expect(find.text('2. step two'), findsOneWidget);
    expect(find.byKey(const ValueKey('concept-next-step')), findsNothing);
    expect(find.text('Your turn'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('concept-option-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-check')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('concept-verdict')), findsOneWidget);
    // The graded follow-up is real evidence: a chapter-keyed mastery row.
    final stats = await db.select(db.topicStats).get();
    expect(stats.single.topicId, 'phy-04-laws-of-motion');
    expect(stats.single.correctCount, 1);
    final attempts = await db.select(db.questionAttempts).get();
    expect(attempts.single.mode, 'concept');
  });

  testWidgets('grading reveals the answer key and the explanation', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = QuestionRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: ConceptClearingScreen(
          questions: [
            _q('a', explanation: 'because A is right'),
            _q('b', explanation: 'because A is right'),
          ],
          questionsRepo: repo,
          seed: 7,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-next-step')));
    await tester.pumpAndSettle();

    // Deliberately wrong: the key must still be revealed.
    await tester.tap(find.byKey(const ValueKey('concept-option-B')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-check')));
    await tester.pumpAndSettle();

    // The displayed letter depends on option order, so assert the reveal
    // itself rather than a letter.
    expect(find.byKey(const ValueKey('concept-answer-key')), findsOneWidget);
    expect(find.textContaining('Correct answer:'), findsOneWidget);
    expect(find.text('because A is right'), findsOneWidget);
  });

  testWidgets('a multi-correct follow-up takes every selected option', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = QuestionRepository(db);
    const multi = OptionAnswer(['A', 'B']);

    await tester.pumpWidget(
      MaterialApp(
        home: ConceptClearingScreen(
          questions: [
            _q('a', type: QuestionType.mcqMulti, answer: multi),
            _q('b', type: QuestionType.mcqMulti, answer: multi),
          ],
          questionsRepo: repo,
          seed: 7,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-next-step')));
    await tester.pumpAndSettle();

    // Both taps stick: a multi question toggles instead of replacing.
    await tester.tap(find.byKey(const ValueKey('concept-option-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-option-B')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('concept-check')));
    await tester.pumpAndSettle();

    expect(
      find.text('Correct - that is the concept cleared for today.'),
      findsOneWidget,
    );
    final attempts = await db.select(db.questionAttempts).get();
    expect(attempts.single.correct, isTrue);
  });
}
