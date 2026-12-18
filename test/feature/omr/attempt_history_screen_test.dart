/// Widget tests for the attempt history screen: empty state, expanding a
/// saved result, adding a wrong answer to the Vault and deleting an attempt.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/omr/attempt_history_screen.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

const PaperImport _paper = PaperImport(
  paperId: 'p-history',
  sourceLabel: 'Sample paper',
  examConfig: 'neet-2025/26',
  sittingLabel: 'Sample sitting',
  durationMin: 10,
  marks: Marks.standard,
  questions: [
    // Options make these MCQs; a paper question without options is a
    // JEE Section-B numeric, whose labels are raw numbers.
    PaperQuestion(
      stemText: 'Q one',
      options: ['a', 'b', 'c', 'd'],
      correctKey: 0,
      syllabusItemId: 'phy-04-laws-of-motion',
    ),
    PaperQuestion(
      stemText: 'Q two',
      options: ['a', 'b', 'c', 'd'],
      correctKey: 1,
      syllabusItemId: 'chem-unit',
    ),
  ],
);

/// Q1 wrong (answered option 2, key option 1), Q2 correct.
final OmrResult _result = grade(
  _paper,
  AnswerSheet(const {0: Answer.mcq(1), 1: Answer.mcq(1)}),
);

Future<int> _seedAttempt(AppDatabase db) {
  return AttemptRepository(db).insertAttempt(
    examConfig: 'neet-2025/26',
    sourceLabel: 'Sample paper',
    sittingLabel: 'Sample sitting',
    kind: 'in-app',
    durationMin: 10,
    startedAt: DateTime.utc(2026, 1, 2, 10),
    finishedAt: DateTime.utc(2026, 1, 2, 10, 15),
    maxScore: _result.maxScore.toDouble(),
    rawScore: _result.rawScore.toDouble(),
    resultsJson: jsonEncode(_result.toJson()),
  );
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pump(WidgetTester tester, {int pageSize = 50}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: AttemptHistoryScreen(
          attempts: AttemptRepository(db),
          cards: CardRepository(db),
          pageSize: pageSize,
          // Real seed from disk: the insight shows chapter titles.
          seedLoader: () async => SyllabusSeed.parse(
            File('assets/syllabus_seed.json').readAsStringSync(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty history says what will appear here', (tester) async {
    await pump(tester);
    expect(find.text('No attempts saved yet.'), findsOneWidget);
    expect(find.textContaining('Finish an OMR or JEE attempt'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('a saved attempt expands to its wrong answers and can add one '
      'to the Vault', (tester) async {
    await _seedAttempt(db);
    await pump(tester);

    // Score line: 3 of 8 (one +4, one -1).
    expect(find.text('3 / 8'), findsOneWidget);

    // Cross-attempt insight: the wrong question lost 5 marks (4 + 1 penalty)
    // and is titled by its syllabus chapter.
    expect(find.byKey(const ValueKey('attempt-insights')), findsOneWidget);
    expect(find.text('Where marks go'), findsOneWidget);
    expect(find.text('Laws of Motion'), findsOneWidget);
    expect(find.text('-5 marks'), findsOneWidget);

    // The list stream carries no result payload: unopened rows build no
    // per-question detail.
    expect(find.textContaining('Q1: answered'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('attempt-1')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Q1: answered option 2'), findsOneWidget);
    expect(find.textContaining('key option 1'), findsOneWidget);
    // Q2 was correct: it is not in the wrong list.
    expect(find.textContaining('Q2:'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('attempt-1-add-0')));
    await tester.pumpAndSettle();
    expect(find.text('Why did this go wrong?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('attempt-cause-R')));
    await tester.pumpAndSettle();

    expect(find.text('Added to the Vault'), findsOneWidget);
    final cards = await db.select(db.cards).get();
    expect(cards, hasLength(1));
    expect(cards.single.cause, 'R');
    expect(cards.single.sourceAttemptId, 1);
    expect(cards.single.syllabusItemId, 'phy-04-laws-of-motion');
    expect(cards.single.front, contains('OMR Q1'));
    expect(cards.single.back, contains('Correct answer: option 1'));

    await _unmount(tester);
  });

  testWidgets('an attempt can be deleted after a confirmation', (tester) async {
    await _seedAttempt(db);
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('attempt-1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('attempt-1-delete')));
    await tester.tap(find.byKey(const ValueKey('attempt-1-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this attempt?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('attempt-1-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Attempt deleted'), findsOneWidget);
    expect(await db.select(db.attempts).get(), isEmpty);
    expect(find.text('No attempts saved yet.'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('the history loads one page and grows it on demand', (
    tester,
  ) async {
    await _seedAttempt(db);
    await _seedAttempt(db);
    await _seedAttempt(db);
    await pump(tester, pageSize: 2);

    // Newest page only: ids 3 and 2, with the oldest still unloaded.
    expect(find.byKey(const ValueKey('attempt-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('attempt-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('attempt-1')), findsNothing);
    expect(find.byKey(const ValueKey('attempt-load-more')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('attempt-load-more')));
    await tester.tap(find.byKey(const ValueKey('attempt-load-more')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('attempt-1')), findsOneWidget);
    // Three rows fit in the widened page: nothing more to load.
    expect(find.byKey(const ValueKey('attempt-load-more')), findsNothing);

    await _unmount(tester);
  });
}
