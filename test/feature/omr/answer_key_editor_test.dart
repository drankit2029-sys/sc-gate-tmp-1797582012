// Widget tests for the manual answer-key editor: pure view over a paper.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/answer_key_editor.dart';

PaperQuestion _mcq(int key) => PaperQuestion(
  correctKey: key,
  syllabusItemId: 'phy-1',
  stemText: 'Speed of light?',
  options: const <String>['3e8', '3e9', '1', '2'],
);

PaperQuestion _numeric(int key) => PaperQuestion(
  correctKey: key,
  syllabusItemId: 'math-2',
  stemText: 'Evaluate the integral',
);

PaperImport _paper() => PaperImport(
  paperId: 'p1',
  sourceLabel: 'Test paper',
  examConfig: 'jee-main',
  sittingLabel: 'Sitting 1',
  durationMin: 60,
  questions: <PaperQuestion>[_mcq(0), _numeric(42)],
  marks: Marks.standard,
);

void main() {
  /// Opens the editor and returns a holder the pop result lands in.
  Future<List<List<PaperQuestion>?>> openEditor(WidgetTester tester) async {
    final popped = <List<PaperQuestion>?>[null];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                popped[0] = await Navigator.of(context)
                    .push<List<PaperQuestion>>(
                      MaterialPageRoute<List<PaperQuestion>>(
                        builder: (_) => AnswerKeyEditor(paper: _paper()),
                      ),
                    );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return popped;
  }

  testWidgets('editing an MCQ key and saving returns the corrected list', (
    tester,
  ) async {
    final popped = await openEditor(tester);

    expect(find.text('Answer key'), findsOneWidget);
    expect(find.textContaining('Speed of light?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('answer-key-0-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('answer-key-save')));
    await tester.pumpAndSettle();

    // The editor popped: the title is gone from the tree.
    expect(find.text('Answer key'), findsNothing);
    final edited = popped.single;
    expect(edited, isNotNull);
    expect(edited![0].correctKey, 2);
    // Untouched questions keep their key and metadata.
    expect(edited[1].correctKey, 42);
    expect(edited[0].syllabusItemId, 'phy-1');
    expect(edited[0].options, hasLength(4));
  });

  testWidgets('a numeric key must be a whole number before saving', (
    tester,
  ) async {
    final popped = await openEditor(tester);

    await tester.enterText(
      find.byKey(const ValueKey('answer-key-numeric-1')),
      'not a number',
    );
    await tester.tap(find.byKey(const ValueKey('answer-key-save')));
    await tester.pump();

    expect(find.byKey(const ValueKey('answer-key-error')), findsOneWidget);
    expect(find.text('Answer key'), findsOneWidget, reason: 'must not pop');
    expect(popped.single, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('answer-key-numeric-1')),
      '7',
    );
    await tester.tap(find.byKey(const ValueKey('answer-key-save')));
    await tester.pumpAndSettle();
    expect(find.text('Answer key'), findsNothing);
    expect(popped.single![1].correctKey, 7);
  });

  testWidgets('leaving with edits asks before discarding them', (tester) async {
    final popped = await openEditor(tester);

    await tester.tap(find.byKey(const ValueKey('answer-key-0-2')));
    await tester.pump();

    // The back button is intercepted while the key is edited.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard the key edits?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Answer key'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('answer-key-discard')));
    await tester.pumpAndSettle();

    expect(find.text('Answer key'), findsNothing);
    expect(popped.single, isNull);
  });
}
