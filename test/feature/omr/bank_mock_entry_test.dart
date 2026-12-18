// The OMR home can build a full mock from the stored question bank.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> seedQuestions() async {
    final repo = QuestionRepository(db);
    await repo.upsertQuestions([
      QuestionsCompanion.insert(
        id: 'q1',
        exam: 'NEET',
        examMask: const Value(4),
        subject: 'PHYSICS',
        chapterId: 'phy-04-laws-of-motion',
        type: 'MCQ_SINGLE',
        difficulty: 2,
        stemJson: jsonEncode({'text': 'The SI unit of force is:'}),
        optionsJson: Value(
          jsonEncode([
            {'key': 'A', 'text': 'newton'},
            {'key': 'B', 'text': 'joule'},
            {'key': 'C', 'text': 'watt'},
            {'key': 'D', 'text': 'pascal'},
          ]),
        ),
        answerJson: jsonEncode({'correct': 'A'}),
        solutionJson: Value(
          jsonEncode({
            'steps': ['Force is in newtons.'],
          }),
        ),
        createdAt: DateTime.utc(2026, 1, 2),
      ),
      QuestionsCompanion.insert(
        id: 'q2',
        exam: 'NEET',
        examMask: const Value(4),
        subject: 'BOTANY',
        chapterId: 'bio-08-cell-the-unit-of-life',
        type: 'MCQ_SINGLE',
        difficulty: 3,
        stemJson: jsonEncode({'text': 'Powerhouse of the cell?'}),
        optionsJson: Value(
          jsonEncode([
            {'key': 'A', 'text': 'mitochondria'},
            {'key': 'B', 'text': 'ribosome'},
            {'key': 'C', 'text': 'nucleus'},
            {'key': 'D', 'text': 'wall'},
          ]),
        ),
        answerJson: jsonEncode({'correct': 'A'}),
        solutionJson: Value(
          jsonEncode({
            'steps': ['Mitochondria make ATP.'],
          }),
        ),
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    ]);
  }

  Future<void> pump(
    WidgetTester tester, {
    Future<void> Function()? ensureBankLoaded,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          questions: QuestionRepository(db),
          seedLoader: () async => SyllabusSeed.parse(
            File('assets/syllabus_seed.json').readAsStringSync(),
          ),
          pickPaperJson: () async => null,
          loadSamplePaper: () async => '{}',
          ensureBankLoaded: ensureBankLoaded,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a bank mock opens the attempt and reports the shortfall', (
    tester,
  ) async {
    await seedQuestions();
    await pump(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('omr-bank-mock-neet')),
    );
    await tester.tap(find.byKey(const ValueKey('omr-bank-mock-neet')));
    await tester.pumpAndSettle();

    // Two bank questions cannot fill a 180-question paper: it opens with what
    // exists and says so instead of pretending.
    expect(find.byKey(const ValueKey('omr-attempt')), findsOneWidget);
    expect(find.textContaining('The bank is short by'), findsOneWidget);

    // Unmount so the attempt's timers are disposed inside the test.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a fresh bank is pre-loaded before the mock is built', (
    tester,
  ) async {
    var preloads = 0;
    await pump(
      tester,
      ensureBankLoaded: () async {
        preloads++;
        await seedQuestions();
      },
    );

    await tester.tap(find.byKey(const ValueKey('omr-bank-mock-neet')));
    // The attempt's countdown never settles: bounded pumps.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Practice used to be the only place that loaded the bundled packs, so a
    // mock started here first read an empty bank on a fresh install.
    expect(preloads, 1);
    expect(find.byKey(const ValueKey('omr-attempt')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a bank with no usable rows still says so', (tester) async {
    // Published but unmappable rows: the guard sees a non-empty bank, and
    // the honest message must still appear instead of a blank paper.
    await QuestionRepository(db).upsertQuestions([
      QuestionsCompanion.insert(
        id: 'bad',
        exam: 'NEET',
        subject: 'PHYSICS',
        chapterId: 'phy-04-laws-of-motion',
        type: 'MCQ_SINGLE',
        difficulty: 2,
        stemJson: '{not json',
        answerJson: '{}',
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    ]);
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('omr-bank-mock-neet')));
    await tester.pumpAndSettle();

    expect(
      find.text('The bank has no questions this paper can use yet.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('omr-attempt')), findsNothing);
  });
}
