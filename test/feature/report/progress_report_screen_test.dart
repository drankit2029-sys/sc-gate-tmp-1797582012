/// Widget tests for the progress report against an in-memory database.
library;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/report/progress_report_screen.dart';

Future<void> _pumpReport(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: appLightTheme(),
      home: ProgressReportScreen(
        questions: QuestionRepository(db),
        attempts: AttemptRepository(db),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

Future<void> _seedQuestionAttempt(
  AppDatabase db, {
  String? exam,
  String subject = 'PHYSICS',
  String chapterId = 'P-11-02',
  bool correct = true,
  int timeSpentMs = 0,
}) {
  return QuestionRepository(db).insertAttempt(
    QuestionAttemptsCompanion.insert(
      questionId: 'q-1',
      subject: subject,
      chapterId: chapterId,
      type: 'MCQ_SINGLE',
      difficulty: 3,
      correct: correct,
      timeSpentMs: Value(timeSpentMs),
      exam: Value(exam),
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );
}

Future<void> _seedMock(
  AppDatabase db, {
  String examConfig = 'neet-2025/26',
  double? rawScore,
  double maxScore = 720,
}) {
  return AttemptRepository(db).insertAttempt(
    examConfig: examConfig,
    sourceLabel: 'Coaching',
    sittingLabel: 'Mock 1',
    kind: 'in-app',
    durationMin: 200,
    startedAt: DateTime.utc(2026, 1, 1),
    finishedAt: rawScore == null ? null : DateTime.utc(2026, 1, 2),
    rawScore: rawScore,
    maxScore: maxScore,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

String? _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('an empty history says so instead of showing zeroes', (
    tester,
  ) async {
    await _pumpReport(tester, db);

    expect(find.byKey(const ValueKey('progress-report-empty')), findsOneWidget);
    expect(find.text('No progress recorded yet'), findsOneWidget);
    // No exam card is invented for an exam with no attempt.
    for (final id in <String>['neet', 'jeeMain', 'jeeAdvanced', 'other']) {
      expect(
        find.byKey(ValueKey('progress-report-exam-$id')),
        findsNothing,
        reason: id,
      );
    }

    await _unmount(tester);
  });

  testWidgets('recorded attempts render one honest card per exam', (
    tester,
  ) async {
    // Tall viewport: all four cards must be built at once.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // NEET: 3 practice rows (1 correct) and one scored mock.
    await _seedQuestionAttempt(db, exam: 'NEET', timeSpentMs: 60000);
    await _seedQuestionAttempt(
      db,
      exam: 'NEET',
      subject: 'PHYSICS',
      chapterId: 'P-11-02',
      correct: false,
      timeSpentMs: 120000,
    );
    await _seedQuestionAttempt(
      db,
      exam: 'NEET',
      subject: 'CHEMISTRY',
      chapterId: 'P-11-02',
      correct: false,
    );
    await _seedMock(db, rawScore: 500);
    // JEE Main: a mock only, no practice rows.
    await _seedMock(db, examConfig: 'jee-main', rawScore: 120, maxScore: 300);
    // JEE Advanced: one correct practice answer.
    await _seedQuestionAttempt(db, exam: 'JEE_ADV');
    // No exam tag: must land in Other, never a guessed exam.
    await _seedQuestionAttempt(db, exam: null, correct: false);

    await _pumpReport(tester, db);

    for (final id in <String>['neet', 'jeeMain', 'jeeAdvanced', 'other']) {
      expect(
        find.byKey(ValueKey('progress-report-exam-$id')),
        findsOneWidget,
        reason: id,
      );
    }

    // NEET: 1 of 3 correct = 33%; mean time over the two timed rows only.
    expect(_text(tester, 'progress-report-accuracy-neet'), '33%');
    expect(
      _text(tester, 'progress-report-counts-neet'),
      '3 attempted · 1 correct',
    );
    expect(
      _text(tester, 'progress-report-time-neet'),
      'Average 1m 30s per timed question.',
    );
    expect(
      _text(tester, 'progress-report-subjects-neet'),
      'CHEMISTRY 1 · PHYSICS 1',
    );
    expect(find.text('2 wrong'), findsOneWidget);
    expect(
      _text(tester, 'progress-report-mock-best-neet'),
      'Best 500 / 720 (69%)',
    );

    // JEE Main has only a mock: no accuracy is invented for zero questions.
    expect(
      find.byKey(const ValueKey('progress-report-accuracy-jeeMain')),
      findsNothing,
    );
    expect(_text(tester, 'progress-report-mocks-jeeMain'), '1 mock recorded');
    expect(
      _text(tester, 'progress-report-mock-best-jeeMain'),
      'Best 120 / 300 (40%)',
    );

    expect(_text(tester, 'progress-report-accuracy-jeeAdvanced'), '100%');
    expect(
      find.byKey(const ValueKey('progress-report-mocks-jeeAdvanced')),
      findsNothing,
    );

    // Other is labelled and explained, with its real 0% (one wrong answer).
    expect(_text(tester, 'progress-report-accuracy-other'), '0%');
    expect(
      find.text('Attempts with a missing or unrecognised exam tag.'),
      findsOneWidget,
    );

    await _unmount(tester);
  });

  testWidgets('an unscored mock is counted but never shown as best', (
    tester,
  ) async {
    await _seedMock(db);
    await _pumpReport(tester, db);

    expect(_text(tester, 'progress-report-mocks-neet'), '1 mock recorded');
    expect(
      _text(tester, 'progress-report-mock-best-neet'),
      'No scored mock yet.',
    );
    expect(find.textContaining('Best '), findsNothing);

    await _unmount(tester);
  });
}
