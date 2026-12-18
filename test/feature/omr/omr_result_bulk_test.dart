/// The result view's bulk Vault action: one button, one cause dialog, every
/// wrong question handed to the callback (never the correct ones).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';
import 'package:study_companion/feature/omr/omr_mode.dart';
import 'package:study_companion/feature/omr/omr_result_view.dart';

const PaperImport _paper = PaperImport(
  paperId: 'bulk',
  sourceLabel: 'Sample',
  examConfig: 'neet-2025/26',
  sittingLabel: 'Sitting',
  durationMin: 10,
  marks: Marks.standard,
  questions: [
    PaperQuestion(
      stemText: 'one',
      options: ['a', 'b', 'c', 'd'],
      correctKey: 0,
      syllabusItemId: 'phy-04-laws-of-motion',
    ),
    PaperQuestion(
      stemText: 'two',
      options: ['a', 'b', 'c', 'd'],
      correctKey: 1,
      syllabusItemId: 'chem-06-equilibrium',
    ),
  ],
);

void main() {
  testWidgets('the bulk action passes only the wrong questions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Q1 wrong (picked option 2 for key 1), Q2 correct.
    final result = grade(
      _paper,
      AnswerSheet(const {0: Answer.mcq(1), 1: Answer.mcq(1)}),
    );
    List<QuestionResult>? received;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OmrResultView(
            result: result,
            paper: _paper,
            mode: OmrMode.full,
            timeSpent: const <int, Duration>{},
            onReattempt: () {},
            onDone: () {},
            onAddWrongAnswersToVault: (wrong) async {
              received = wrong;
            },
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('omr-add-wrongs')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('omr-add-wrongs')));
    await tester.pump();

    expect(received, isNotNull);
    expect(received!.map((q) => q.index), [0]);
  });

  testWidgets('the review lists every given and expected key', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const multiPaper = PaperImport(
      paperId: 'multi',
      sourceLabel: 'Sample',
      examConfig: 'neet-2025/26',
      sittingLabel: 'Sitting',
      durationMin: 10,
      marks: Marks.standard,
      questions: <PaperQuestion>[
        PaperQuestion(
          stemText: 'multi',
          options: <String>['a', 'b', 'c', 'd'],
          correctKey: 0,
          extraCorrectKeys: <int>[2],
          syllabusItemId: 'phy-04-laws-of-motion',
        ),
      ],
    );
    const result = OmrResult(
      rawScore: 4,
      maxScore: 4,
      correct: 1,
      wrong: 0,
      unattempted: 0,
      droppedAwarded: 0,
      perQuestion: <QuestionResult>[
        QuestionResult(
          index: 0,
          correct: true,
          given: 0,
          expected: 0,
          givenKeys: <int>[0, 2],
          expectedKeys: <int>[0, 2],
          dropped: false,
          marks: 4,
          syllabusItemId: 'phy-04-laws-of-motion',
        ),
      ],
      chapterBreakdown: <String, ChapterBreakdown>{},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OmrResultView(
            result: result,
            paper: multiPaper,
            mode: OmrMode.full,
            timeSpent: const <int, Duration>{},
            onReattempt: () {},
            onDone: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Question review'));
    await tester.tap(find.text('Question review'));
    await tester.pumpAndSettle();

    expect(find.text('Your answer: 1, 3 · Key: 1, 3'), findsOneWidget);
  });

  testWidgets('no bulk action when every question is correct or unwired', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final allCorrect = grade(
      _paper,
      AnswerSheet(const {0: Answer.mcq(0), 1: Answer.mcq(1)}),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OmrResultView(
            result: allCorrect,
            paper: _paper,
            mode: OmrMode.full,
            timeSpent: const <int, Duration>{},
            onReattempt: () {},
            onDone: () {},
            onAddWrongAnswersToVault: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('omr-add-wrongs')), findsNothing);
  });
}
