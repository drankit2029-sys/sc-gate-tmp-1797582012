// Draft persistence for OMR attempts (UX Stage 2 R11): answers, index and
// marked set survive an unmount and are offered back on the next open, while
// "Start over" discards them.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/omr/omr_mode.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';
import 'package:study_companion/feature/omr/omr_result_view.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  PaperImport loadFixture() {
    final body = File('test/fixtures/neet180_fixture.json').readAsStringSync();
    final parsed = PaperImportParser.parse(
      body,
      knownSyllabusIds: const <String>{},
    );
    return parsed.paper!;
  }

  Future<void> pumpAttempt(WidgetTester tester, PaperImport paper) async {
    await tester.pumpWidget(
      MaterialApp(
        home: OmrAttemptView(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    final finder = find.byKey(key);
    expect(finder, findsOneWidget, reason: 'expected exactly one $key');
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  OmrResult sampleResult() => const OmrResult(
    rawScore: 4,
    maxScore: 8,
    correct: 1,
    wrong: 0,
    unattempted: 0,
    droppedAwarded: 0,
    perQuestion: <QuestionResult>[
      QuestionResult(
        index: 0,
        correct: true,
        given: 1,
        expected: 1,
        dropped: false,
        marks: 4,
        syllabusItemId: 'neet-phy-1',
      ),
    ],
    chapterBreakdown: <String, ChapterBreakdown>{},
  );

  Future<void> pumpResult(
    WidgetTester tester, {
    required bool draftSaved,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OmrResultView(
            result: sampleResult(),
            paper: loadFixture(),
            mode: OmrMode.full,
            timeSpent: const <int, Duration>{},
            onReattempt: () {},
            onDone: () {},
            saveError: 'disk full',
            draftSaved: draftSaved,
          ),
        ),
      ),
    );
    await tester.pump();
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
  }

  testWidgets('a failed save never promises a draft that was not written', (
    tester,
  ) async {
    await pumpResult(tester, draftSaved: false);

    expect(find.textContaining('could not be written'), findsOneWidget);
    expect(find.textContaining('kept as a draft'), findsNothing);
  });

  testWidgets('a failed save still reassures when the draft is kept', (
    tester,
  ) async {
    await pumpResult(tester, draftSaved: true);

    expect(find.textContaining('kept as a draft'), findsOneWidget);
  });

  testWidgets('resume restores index, answers and marks; start over clears', (
    tester,
  ) async {
    final paper = loadFixture();
    await pumpAttempt(tester, paper);

    // Fresh attempt: no draft, so no resume prompt.
    expect(find.text('Resume this attempt?'), findsNothing);

    await tapKey(tester, const ValueKey('omr-option-0-0')); // Q1 answered
    await tapKey(tester, const ValueKey('omr-next'));
    await tester.pumpAndSettle();
    await tapKey(tester, const ValueKey('omr-mark')); // Q2 marked
    await tapKey(tester, const ValueKey('omr-next'));
    await tester.pumpAndSettle();
    await tapKey(tester, const ValueKey('omr-option-2-2')); // Q3 answered

    // Let the debounced draft write land, then leave the screen.
    await tester.pump(const Duration(milliseconds: 500));
    await unmount(tester);

    // Same database: the draft is offered and restores the session.
    await pumpAttempt(tester, paper);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('omr-draft-resume')));
    await tester.pumpAndSettle();

    expect(find.text('Question 3 of 180'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-0')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-1')),
        matching: find.byIcon(Icons.flag),
      ),
      findsOneWidget,
    );

    // Leave again, then discard the draft.
    await tester.pump(const Duration(milliseconds: 500));
    await unmount(tester);
    await pumpAttempt(tester, paper);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('omr-draft-start-over')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 180'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-0')),
        matching: find.byIcon(Icons.check),
      ),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 500));
    await unmount(tester);
  });

  testWidgets('a draft restores only onto the exact paper it was saved for', (
    tester,
  ) async {
    final paper = loadFixture();
    final settings = SettingsRepository(db);
    final draftKey = 'omr.draft.${paper.paperId}.${OmrMode.full.name}';

    await pumpAttempt(tester, paper);
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tester.pump(const Duration(milliseconds: 500));
    await unmount(tester);
    expect(await settings.getJson(draftKey), isNotNull);

    // Same paper: still offered (dismissed here, so the draft survives).
    await pumpAttempt(tester, paper);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    await unmount(tester);

    // Same paper id, one question's key edited: the stored answers are for
    // different questions, so it must not be offered - and is discarded.
    final edited = paper.withQuestions(<PaperQuestion>[
      paper.questions.first.withCorrectKey(
        paper.questions.first.correctKey == 0 ? 1 : 0,
      ),
      ...paper.questions.skip(1),
    ]);
    await pumpAttempt(tester, edited);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsNothing);
    expect(
      await settings.getJson(draftKey),
      isNull,
      reason: 'a draft for an edited paper must be discarded, not kept',
    );
    await unmount(tester);
  });

  testWidgets('a failed attempt save keeps the draft for the next launch', (
    tester,
  ) async {
    final paper = loadFixture();
    await pumpAttempt(tester, paper);

    await tapKey(tester, const ValueKey('omr-option-0-0'));
    // Let the debounced draft write land before submitting.
    await tester.pump(const Duration(milliseconds: 500));

    final settings = SettingsRepository(db);
    final draftKey = 'omr.draft.${paper.paperId}.${OmrMode.full.name}';
    expect(await settings.getJson(draftKey), isNotNull);

    // Simulate a full disk / failed insert at the Attempts boundary.
    await db.customStatement(
      'CREATE TRIGGER fail_attempt_insert BEFORE INSERT ON attempts '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );

    await tester.tap(find.byKey(const ValueKey('omr-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-submit-confirm')));
    // The failed insert completes asynchronously; pump until the error
    // widget lands instead of trusting one settle.
    for (
      var attempt = 0;
      attempt < 20 &&
          find.byKey(const ValueKey('omr-save-error')).evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    // The save-status line is at the END of the result ListView: jump that
    // exact Scrollable to its end so the lazy list builds it.
    final resultScrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('omr-result')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    resultScrollable.position.jumpTo(resultScrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('omr-save-error')), findsOneWidget);
    expect(await db.select(db.attempts).get(), isEmpty);
    expect(
      await settings.getJson(draftKey),
      isNotNull,
      reason: 'the uncommitted attempt must stay resumable',
    );

    await unmount(tester);
  });

  testWidgets('dismissing the resume prompt keeps the stored draft', (
    tester,
  ) async {
    final paper = loadFixture();
    await pumpAttempt(tester, paper);
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tester.pump(const Duration(milliseconds: 500));
    await unmount(tester);

    await pumpAttempt(tester, paper);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);

    // Barrier tap: neither Resume nor Start over.
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsNothing);
    await unmount(tester);

    // The old attempt is still offered: the fresh session's dispose flush
    // must not overwrite it (round 30 panel).
    await pumpAttempt(tester, paper);
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);
    expect(find.textContaining('with 1 answered'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('omr-draft-start-over')));
    await tester.pumpAndSettle();
    await unmount(tester);
  });
}
