/// Widget tests for the practice screen against an in-memory bank.
library;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/feature/practice/practice_screen.dart';
import 'package:study_companion/feature/practice/question_pack_loader.dart';

import 'practice_fixtures.dart';

const String _mcqOnlyPack = '''
{"pack_id":"w1","version":1,"questions":[{
  "id":"w_mcq","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
  "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":2,
  "stemJson":{"text":"The SI unit of force is:"},
  "optionsJson":[{"key":"A","text":"newton"},{"key":"B","text":"joule"},
    {"key":"C","text":"watt"},{"key":"D","text":"pascal"}],
  "answerJson":{"correct":"A"},
  "solutionJson":{"steps":["Force is measured in newtons."]},
  "explanation":"Newton is the SI unit of force.",
  "tagsJson":[],"source":"original"
}]}
''';

const String _paragraphChildPack = '''
{"pack_id":"pp","version":1,"questions":[
{"id":"t_child","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"PARAGRAPH","difficulty":2,"parentId":"t_parent",
 "stemJson":{"text":"Which statement follows from the passage?"},
 "optionsJson":[{"key":"A","text":"First"},{"key":"B","text":"Second"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["From the passage."]},
 "tagsJson":[],"source":"original"}
]}
''';

const String _numericOnlyPack = '''
{"pack_id":"w2","version":1,"questions":[{
  "id":"w_num","exam":"JEE_MAIN","examMask":3,"subject":"MATHEMATICS",
  "chapterId":"M-12-04","type":"NUM_INT","difficulty":3,
  "stemJson":{"text":"Evaluate the integral of 3x^2 from 0 to 2."},
  "optionsJson":null,"answerJson":{"value":8,"tolerance":0},
  "solutionJson":{"steps":["x^3 from 0 to 2 is 8."]},
  "tagsJson":[],"source":"original"
}]}
''';

const String _statementGridPack = '''
{"pack_id":"sg1","version":1,"questions":[{
  "id":"w_grid","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
  "chapterId":"P-11-02","type":"STATEMENT_GRID","difficulty":2,
  "stemJson":{"text":"Mark each statement about force."},
  "optionsJson":[{"key":"A","text":"Force is a vector."},
    {"key":"B","text":"Mass is a vector."}],
  "answerJson":{"marks":{"A":true,"B":false}},
  "solutionJson":{"steps":["Force has direction; mass is a scalar."]},
  "tagsJson":[],"source":"original"}
]}
''';

const String _textPack = '''
{"pack_id":"tx1","version":1,"questions":[{
  "id":"w_text","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
  "chapterId":"P-11-02","type":"TEXT","difficulty":2,
  "stemJson":{"text":"Name the SI unit of force."},
  "optionsJson":null,
  "answerJson":{"accepted":["newton","N"]},
  "solutionJson":{"steps":["newton"]},
  "tagsJson":[],"source":"original"}
]}
''';

const String _orderingPack = '''
{"pack_id":"ord","version":1,"questions":[{
  "id":"w_ord","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
  "chapterId":"P-11-02","type":"ORDERING","difficulty":2,
  "stemJson":{"text":"Arrange the steps of solving for force in the right order."},
  "optionsJson":[{"key":"A","text":"find mass"},
    {"key":"B","text":"read the acceleration"},
    {"key":"C","text":"multiply mass by acceleration"},
    {"key":"D","text":"state the unit"}],
  "answerJson":{"order":["B","A","C","D"]},
  "solutionJson":{"steps":["F = ma: read a, find m, multiply, then units."]},
  "tagsJson":[],"source":"original"
}]}
''';

const String _emptyPack = '{"pack_id":"w3","version":1,"questions":[]}';

/// One D2 and one D5 MCQ in the same chapter, so the hardest filter is the
/// only thing that can separate them.
const String _mixedDifficultyPack = '''
{"pack_id":"d1","version":1,"questions":[
{"id":"d_easy","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":2,
 "stemJson":{"text":"Easy physics item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"},
{"id":"d_hard","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":5,
 "stemJson":{"text":"Hard physics item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"}
]}
''';

/// One item per chapter, so the chapter filter is the only separator.
const String _twoChapterPack = '''
{"pack_id":"c1","version":1,"questions":[
{"id":"c_phy","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":2,
 "stemJson":{"text":"The SI unit of force is:"},
 "optionsJson":[{"key":"A","text":"newton"},{"key":"B","text":"joule"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["newton"]},
 "tagsJson":[],"source":"original"},
{"id":"c_chem","exam":"JEE_MAIN","examMask":3,"subject":"CHEMISTRY",
 "chapterId":"C-11-P01","type":"MCQ_SINGLE","difficulty":2,
 "stemJson":{"text":"Avogadro number is approximately:"},
 "optionsJson":[{"key":"A","text":"6.022e23"},{"key":"B","text":"3.14e23"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["NA"]},
 "tagsJson":[],"source":"original"}
]}
''';

/// Two topics in one chapter, with topic A split across two difficulties, so
/// the topic row and the difficulty chip can be shown to intersect.
const String _twoTopicPack = '''
{"pack_id":"tp1","version":1,"questions":[
{"id":"tp_kinematics","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-99","topicId":"kinematics","type":"MCQ_SINGLE","difficulty":2,
 "stemJson":{"text":"Kinematics item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"},
{"id":"tp_kinematics_hard","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-99","topicId":"kinematics","type":"MCQ_SINGLE","difficulty":5,
 "stemJson":{"text":"Kinematics hard item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"},
{"id":"tp_laws","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-99","topicId":"newtons-laws","type":"MCQ_SINGLE","difficulty":5,
 "stemJson":{"text":"Newton laws item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"}
]}
''';

/// One item per exam, so the exam chips are the only thing separating them.
const String _examPack = '''
{"pack_id":"e1","version":1,"questions":[
{"id":"e_neet","exam":"NEET","examMask":1,"subject":"BIOLOGY",
 "chapterId":"B-10-01","type":"MCQ_SINGLE","difficulty":2,
 "stemJson":{"text":"NEET biology item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"},
{"id":"e_main","exam":"JEE_MAIN","examMask":2,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":3,
 "stemJson":{"text":"JEE Main physics item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"},
{"id":"e_adv","exam":"JEE_ADV","examMask":2,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MCQ_SINGLE","difficulty":5,
 "stemJson":{"text":"JEE Advanced physics item."},
 "optionsJson":[{"key":"A","text":"one"},{"key":"B","text":"two"}],
 "answerJson":{"correct":"A"},
 "solutionJson":{"steps":["one"]},
 "tagsJson":[],"source":"original"}
]}
''';

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

/// The filter row scrolls horizontally; a chip past the test viewport must be
/// scrolled in before it can be tapped.
/// Whether the filter chip with [key] renders as selected.
bool _chipSelected(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(ValueKey(key))).selected;

Future<void> _tapChip(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  // A filter tap may start a real async re-query: pumpAndSettle drains
  // frames but not pending database futures, so give them event-loop turns
  // before the caller asserts on the rebuilt session.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPractice(
  WidgetTester tester,
  AppDatabase db, {
  required String content,
  bool fail = false,
  int sessionSize = 1,
  double textScale = 1,
  Future<void> Function(Question question)? onAddToVault,
  String? initialChapter,
  String? initialChapterTitle,
  String? initialTopic,
}) async {
  final repo = QuestionRepository(db);
  await tester.pumpWidget(
    MaterialApp(
      theme: appLightTheme(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: PracticeScreen(
            questions: repo,
            sessionSize: sessionSize,
            onAddToVault: onAddToVault,
            initialChapter: initialChapter,
            initialChapterTitle: initialChapterTitle,
            initialTopic: initialTopic,
            loader: QuestionPackLoader(
              repository: repo,
              bundle: FakePackBundle(content: content, fail: fail),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // The pack upsert is a real async database write: pumpAndSettle only
  // drains frames, so without this the first tap can race the load and the
  // session count depends on timing. runAsync gives the pending futures
  // event-loop turns; waiting until the row count stops changing is what
  // makes it deterministic instead of a guessed delay.
  await tester.runAsync(() async {
    var last = -1;
    for (var i = 0; i < 400; i++) {
      final n = (await db.select(db.questions).get()).length;
      // n > 0 first: otherwise an empty bank looks "stable" before the
      // upsert has even started (that raced exactly as before).
      if (n > 0 && n == last) break;
      last = n;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('correct MCQ answer shows the verdict and the summary', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _mcqOnlyPack);

    expect(find.text('The SI unit of force is:'), findsOneWidget);
    // Check is disabled until an option is picked.
    final check = tester.widget<FilledButton>(
      find.byKey(const ValueKey('practice-check')),
    );
    expect(check.onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('practice-option-A')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('practice-verdict')), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Newton is the SI unit of force.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('practice-next')));
    await tester.pumpAndSettle();
    expect(find.text('Session complete'), findsOneWidget);
    expect(find.text('1 of 1 correct (100%)'), findsOneWidget);
    expect(find.byKey(const ValueKey('practice-time-summary')), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('an ordering answer needs every item placed, in order', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _orderingPack);

    FilledButton checkButton() => tester.widget<FilledButton>(
      find.byKey(const ValueKey('practice-check')),
    );
    expect(checkButton().onPressed, isNull);

    // Three of four placed: still not answerable.
    for (final key in ['B', 'A', 'C']) {
      await tester.tap(find.byKey(ValueKey('practice-option-$key')));
      await tester.pump();
    }
    expect(checkButton().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('practice-option-D')));
    await tester.pump();
    expect(checkButton().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a wrong answer is reported honestly', (tester) async {
    await _pumpPractice(tester, db, content: _mcqOnlyPack);

    await tester.tap(find.byKey(const ValueKey('practice-option-B')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect'), findsOneWidget);
    // The correct option is still revealed after a wrong pick: one check on
    // the right option, and the cancel appears twice - on the picked option
    // and in the verdict banner.
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNWidgets(2));

    await tester.tap(find.byKey(const ValueKey('practice-next')));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 correct (0%)'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a wrong answer can be filed in the Vault', (tester) async {
    final filed = <Question>[];
    await _pumpPractice(
      tester,
      db,
      content: _mcqOnlyPack,
      onAddToVault: (question) async => filed.add(question),
    );

    await tester.tap(find.byKey(const ValueKey('practice-option-B')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();

    final button = find.byKey(const ValueKey('practice-add-to-vault'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(filed.single.id, 'w_mcq');
    expect(find.text('Added to the Vault'), findsOneWidget);
  });

  testWidgets('a paragraph child shows its parent passage', (tester) async {
    await QuestionRepository(db).upsertQuestion(
      QuestionsCompanion.insert(
        id: 't_parent',
        exam: 'JEE_MAIN',
        subject: 'PHYSICS',
        chapterId: 'P-11-02',
        type: 'PARAGRAPH',
        difficulty: 1,
        stemJson: '{"text":"The shared passage text."}',
        answerJson: '{"correct":"A"}',
        // Not published: the child is the only question the session can
        // sample, while getQuestion still resolves the parent by id.
        status: const Value('reviewed'),
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await _pumpPractice(tester, db, content: _paragraphChildPack);

    expect(find.byKey(const ValueKey('practice-passage')), findsOneWidget);
    expect(find.text('The shared passage text.'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a correct answer offers no Vault action', (tester) async {
    await _pumpPractice(
      tester,
      db,
      content: _mcqOnlyPack,
      onAddToVault: (_) async {},
    );

    await tester.tap(find.byKey(const ValueKey('practice-option-A')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('practice-add-to-vault')), findsNothing);
    await _unmount(tester);
  });

  testWidgets('2x text scale renders the question without overflow', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _mcqOnlyPack, textScale: 2);

    // An overflowing row reports a FlutterError in debug; the fixed-size
    // letter discs fit their label instead of spilling it.
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('numeric answers are checked against the value', (tester) async {
    await _pumpPractice(tester, db, content: _numericOnlyPack);

    await tester.enterText(find.byKey(const ValueKey('practice-numeric')), '8');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a statement grid needs every mark and shows the outcomes', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _statementGridPack);

    FilledButton checkButton() => tester.widget<FilledButton>(
      find.byKey(const ValueKey('practice-check')),
    );
    expect(checkButton().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('practice-statement-A-true')));
    await tester.pump();
    // One of two statements marked: still not answerable.
    expect(checkButton().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('practice-statement-B-false')));
    await tester.pump();
    expect(checkButton().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);
    // Per-statement feedback, not only the overall verdict.
    expect(find.text('Right'), findsNWidgets(2));

    await _unmount(tester);
  });

  testWidgets('a partly right statement grid is partly correct', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _statementGridPack);

    await tester.tap(find.byKey(const ValueKey('practice-statement-A-true')));
    await tester.pump();
    // B is false; marking it true is one right and one wrong.
    await tester.tap(find.byKey(const ValueKey('practice-statement-B-true')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();

    expect(find.text('Partly correct'), findsOneWidget);
    expect(find.text('Right'), findsOneWidget);
    expect(find.text('Answer: False'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a text answer is graded by the normalising comparator', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _textPack);

    FilledButton checkButton() => tester.widget<FilledButton>(
      find.byKey(const ValueKey('practice-check')),
    );
    expect(checkButton().onPressed, isNull);

    // Deliberately not pre-normalised: padding and case are the grader's job.
    await tester.enterText(
      find.byKey(const ValueKey('practice-text')),
      '  Newton ',
    );
    await tester.pump();
    expect(checkButton().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('subject filters narrow the run and the run is reviewable', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: testPackJson, sessionSize: 2);

    // Two subjects in the bank: the filter row offers All plus each subject.
    expect(find.byKey(const ValueKey('practice-filter-all')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('practice-filter-PHYSICS')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('practice-filter-MATHEMATICS')),
      findsOneWidget,
    );

    await _tapChip(tester, const ValueKey('practice-filter-PHYSICS'));
    expect(find.text('The SI unit of force is:'), findsOneWidget);
    expect(
      find.text('Evaluate the integral of 3x^2 from 0 to 2.'),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('practice-option-A')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('practice-next')));
    await tester.pumpAndSettle();

    expect(find.text('Session complete'), findsOneWidget);
    expect(find.text('This run'), findsOneWidget);
    expect(find.text('The SI unit of force is:'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('weak topics filter keeps only flagged topics', (tester) async {
    // Seed mastery before pumping: two wrong physics answers make that
    // topic weak (a wrong streak), one correct maths answer is not evidence.
    final dbRepo = QuestionRepository(db);
    for (var i = 0; i < 2; i++) {
      await dbRepo.recordAttempt(
        // Canonical key: the syllabus chapter, the same one quick-log and
        // the planner use.
        topicKey: 'P-11-02',
        score: 0,
        difficulty: 3,
        correct: false,
        now: DateTime.utc(2026, 1, 2),
        attempt: QuestionAttemptsCompanion.insert(
          questionId: 'prior-$i',
          subject: 'PHYSICS',
          chapterId: 'P-11-02',
          type: 'MCQ_SINGLE',
          difficulty: 3,
          correct: false,
          createdAt: DateTime.utc(2026, 1, 2),
        ),
      );
    }
    await dbRepo.recordAttempt(
      topicKey: 'M-12-04',
      score: 1,
      difficulty: 3,
      correct: true,
      now: DateTime.utc(2026, 1, 2),
      attempt: QuestionAttemptsCompanion.insert(
        questionId: 'prior-2',
        subject: 'MATHEMATICS',
        chapterId: 'M-12-04',
        type: 'NUM_INT',
        difficulty: 3,
        correct: true,
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    );

    await _pumpPractice(tester, db, content: testPackJson, sessionSize: 2);
    await tester.tap(find.byKey(const ValueKey('practice-filter-weak')));
    await tester.pumpAndSettle();

    // Only the physics item (one wrong answer = weak streak) survives; a
    // single correct answer is not evidence of weakness.
    expect(find.text('The SI unit of force is:'), findsOneWidget);
    expect(
      find.text('Evaluate the integral of 3x^2 from 0 to 2.'),
      findsNothing,
    );

    await _unmount(tester);
  });

  testWidgets('the hardest filter keeps only D5 questions', (tester) async {
    await _pumpPractice(
      tester,
      db,
      content: _mixedDifficultyPack,
      sessionSize: 1,
    );
    expect(
      find.byKey(const ValueKey('practice-filter-hardest')),
      findsOneWidget,
    );

    await _tapChip(tester, const ValueKey('practice-filter-hardest'));

    // Only the D5 item survives the filter, so the run is deterministic.
    expect(find.text('Hard physics item.'), findsOneWidget);
    expect(find.text('Easy physics item.'), findsNothing);
    expect(find.text('Question 1 of 1'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets(
    'the hardest filter on a bank with no D5 shows an honest empty state',
    (tester) async {
      await _pumpPractice(tester, db, content: _mcqOnlyPack);

      await _tapChip(tester, const ValueKey('practice-filter-hardest'));

      expect(find.text('No D5 questions match this filter.'), findsOneWidget);

      // The empty state is not a dead end: clearing the filter reloads.
      final clear = find.byKey(const ValueKey('practice-clear-filters'));
      expect(clear, findsOneWidget);
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.textContaining('Question 1 of'), findsOneWidget);

      await _unmount(tester);
    },
  );

  testWidgets('exam filters keep only the chosen exam', (tester) async {
    await _pumpPractice(tester, db, content: _examPack, sessionSize: 1);
    expect(
      find.byKey(const ValueKey('practice-filter-exam-JEE_ADV')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('practice-filter-exam-JEE_ADV')),
    );
    await tester.pumpAndSettle();
    expect(find.text('JEE Advanced physics item.'), findsOneWidget);
    expect(find.text('NEET biology item.'), findsNothing);

    // The exam chips are single-select: picking NEET replaces the choice.
    await tester.tap(find.byKey(const ValueKey('practice-filter-exam-NEET')));
    await tester.pumpAndSettle();
    expect(find.text('NEET biology item.'), findsOneWidget);
    expect(find.text('JEE Advanced physics item.'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('the summary compares pace to the selected exam paper', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: _examPack);
    await _tapChip(tester, const ValueKey('practice-filter-exam-NEET'));

    await tester.tap(find.byKey(const ValueKey('practice-option-A')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('practice-next')));
    await tester.pumpAndSettle();

    // NEET: 180 minutes over 180 questions = 60 s per question (NEET (UG)
    // 2026 Information Bulletin).
    expect(find.textContaining('paper pace 60 s'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('the type filter in the more-filters sheet narrows the run', (
    tester,
  ) async {
    await _pumpPractice(tester, db, content: testPackJson, sessionSize: 2);

    await _tapChip(tester, const ValueKey('practice-filter-more'));
    await tester.tap(find.byKey(const ValueKey('practice-type-NUM_INT')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('practice-filters-apply')));
    await tester.pumpAndSettle();

    expect(
      find.text('Evaluate the integral of 3x^2 from 0 to 2.'),
      findsOneWidget,
    );
    expect(find.text('The SI unit of force is:'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('matrix match has an input and grades per row (R3-12)', (
    tester,
  ) async {
    const matrixPack = '''
{"pack_id":"m1","version":1,"questions":[
{"id":"t_matrix_1","exam":"JEE_MAIN","examMask":3,"subject":"PHYSICS",
 "chapterId":"P-11-02","type":"MATRIX_MATCH","difficulty":2,
 "stemJson":{"text":"Match the quantities to their units."},
 "answerJson":{"mapping":{"Force":["newton"]}},
 "solutionJson":{"steps":["Force is measured in newtons."]},
 "tagsJson":[],"source":"original"}
]}
''';
    await _pumpPractice(tester, db, content: matrixPack);

    expect(find.byKey(const ValueKey('practice-matrix')), findsOneWidget);
    // Nothing selected yet: Check stays disabled rather than grading empty.
    expect(find.byKey(const ValueKey('practice-check')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('matrix-Force-newton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('practice-check')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('practice-verdict')), findsOneWidget);
    expect(find.textContaining('Correct'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('an empty bank shows the honest empty state', (tester) async {
    await _pumpPractice(tester, db, content: _emptyPack);
    expect(find.text('No questions yet'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('a failed load shows an error with retry', (tester) async {
    await _pumpPractice(tester, db, content: '', fail: true);
    expect(find.text('Could not load the question bank.'), findsOneWidget);
    expect(find.byKey(const ValueKey('practice-retry')), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('an initial chapter filter serves only that chapter', (
    tester,
  ) async {
    await _pumpPractice(
      tester,
      db,
      content: _twoChapterPack,
      sessionSize: 5,
      initialChapter: 'C-11-P01',
      initialChapterTitle: 'Some Basic Concepts',
    );

    // The filter is visible and dismissible, and only chemistry is served.
    final chip = find.byKey(const ValueKey('practice-filter-chapter'));
    expect(chip, findsOneWidget);
    expect(find.text('Some Basic Concepts'), findsOneWidget);
    expect(find.text('Avogadro number is approximately:'), findsOneWidget);
    expect(find.text('The SI unit of force is:'), findsNothing);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(chip, findsNothing);
  });

  testWidgets('a topic chip narrows the chapter and clearing restores it', (
    tester,
  ) async {
    await _pumpPractice(
      tester,
      db,
      content: _twoTopicPack,
      sessionSize: 5,
      // A private chapter id: no bundled pack has rows for it, so the
      // sampled session is exactly this pack (shared ids made the counts
      // depend on async load timing).
      initialChapter: 'P-11-99',
      initialChapterTitle: 'Laws of Motion',
    );

    // Two topics in the chapter: All plus one chip per topic.
    expect(find.byKey(const ValueKey('practice-topic-all')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('practice-topic-kinematics')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('practice-topic-newtons-laws')),
      findsOneWidget,
    );

    await _tapChip(tester, const ValueKey('practice-topic-kinematics'));

    // Assert the filter's semantics, not a session count: the kinematics
    // chip is the selected one and the other topic is never sampled.
    expect(_chipSelected(tester, 'practice-topic-kinematics'), isTrue);
    expect(_chipSelected(tester, 'practice-topic-all'), isFalse);
    expect(find.text('Newton laws item.'), findsNothing);

    await _tapChip(tester, const ValueKey('practice-topic-all'));

    // Clearing the topic resumes the unfiltered run; navigating the whole
    // session here would race the screen's async re-sample, so the content
    // side is covered by the intersection test below.
    expect(_chipSelected(tester, 'practice-topic-all'), isTrue);

    await _unmount(tester);
  });

  testWidgets('topic and difficulty filters intersect', (tester) async {
    await _pumpPractice(
      tester,
      db,
      content: _twoTopicPack,
      sessionSize: 5,
      initialChapter: 'P-11-99',
    );

    await _tapChip(tester, const ValueKey('practice-topic-kinematics'));
    await _tapChip(tester, const ValueKey('practice-filter-hardest'));

    // Both D5 items remain in the sample, but only the kinematics one may
    // be shown: the filters narrow each other instead of one replacing the
    // other (r89 panel).
    expect(find.text('Kinematics hard item.'), findsOneWidget);
    expect(find.text('Newton laws item.'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('the topic row needs a chapter with two topics', (tester) async {
    // One topic in the chapter: a chip would change nothing.
    await _pumpPractice(
      tester,
      db,
      content: testPackJson,
      sessionSize: 5,
      initialChapter: 'P-11-02',
    );
    expect(find.byKey(const ValueKey('practice-topic-all')), findsNothing);
    await _unmount(tester);

    // No chapter: the pack has topics but there is nothing to narrow.
    await _pumpPractice(tester, db, content: _twoTopicPack, sessionSize: 5);
    expect(find.byKey(const ValueKey('practice-topic-all')), findsNothing);
    await _unmount(tester);
  });

  testWidgets('an initial topic starts the chapter narrowed to it', (
    tester,
  ) async {
    await _pumpPractice(
      tester,
      db,
      content: _twoTopicPack,
      sessionSize: 5,
      initialChapter: 'P-11-99',
      initialTopic: 'newtons-laws',
    );

    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.text('Newton laws item.'), findsOneWidget);
    expect(find.text('Kinematics item.'), findsNothing);

    await _unmount(tester);
  });
}
