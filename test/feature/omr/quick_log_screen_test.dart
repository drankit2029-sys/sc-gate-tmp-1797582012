// Widget tests for the quick-log entry screen: form -> validated AttemptRow.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/quick_log.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/omr/quick_log_screen.dart';

void main() {
  late AppDatabase db;
  late AttemptRepository attempts;
  late SyllabusSeed seed;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    attempts = AttemptRepository(db);
    seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
  });

  tearDown(() => db.close());

  Future<void> pumpScreen(
    WidgetTester tester, {
    QuestionRepository? questions,
  }) async {
    // Tall surface so the whole form (and its Save button) is built.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: QuickLogScreen(
          attempts: attempts,
          settings: SettingsRepository(db),
          questions: questions,
          seedLoader: () async => seed,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Picks the first chapter visible in the menu and returns its id.
  ///
  /// The menu is a lazy list of 106 chapters, so a specific one may not be
  /// built; the first visible entry is deterministic (sorted by subject).
  Future<String> pickChapter(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('quick-row-0-chapter')));
    await tester.pumpAndSettle();
    final item = find.textContaining(' · ').first;
    final label = tester.widget<Text>(item).data!;
    await tester.tap(item);
    await tester.pumpAndSettle();
    return seed.items
        .firstWhere((entry) => '${entry.subject} · ${entry.title}' == label)
        .id;
  }

  testWidgets('chemistry and maths items are offered, not only chapters', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('quick-row-0-chapter')));
    await tester.pumpAndSettle();

    // Chemistry is stored as unit-items and Maths as topics: a filter on
    // kind 'chapter' used to hide both entirely (round 36 panel).
    // Subject order in the sorted menu: Biology, Chemistry, Mathematics,
    // Physics - scroll down once through both, one unique title each.
    for (final label in <String>[
      'Chemistry · Some Basic Concepts of Chemistry',
      'Mathematics · Sets',
    ]) {
      final entry = find.text(label);
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(entry, findsOneWidget);
    }
  });

  testWidgets('a filled row saves a quick-log attempt', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.byKey(const ValueKey('quick-log-source')),
      'Coaching mock',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick-log-sitting')),
      'Sitting 3',
    );
    final chapterId = await pickChapter(tester);

    // attempted 1, correct 2 (attempted follows), wrong 1 (attempted follows).
    for (final key in [
      'quick-row-0-attempted-plus',
      'quick-row-0-correct-plus',
      'quick-row-0-correct-plus',
      'quick-row-0-wrong-plus',
    ]) {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
    }
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quick-row-0-attempted-value')),
          )
          .data,
      '3',
    );

    // Tag the one wrong answer.
    await tester.tap(find.byKey(const ValueKey('quick-row-0-causes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cause-R-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cause-save')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick-log-save')));
    await tester.pumpAndSettle();

    // The screen popped and the attempt is stored with its tallies.
    expect(find.text('Quick log'), findsNothing);
    final rows = await db.select(db.attempts).get();
    expect(rows, hasLength(1));
    final saved = rows.single;
    expect(saved.kind, 'quick-log');
    expect(saved.sourceLabel, 'Coaching mock');
    expect(saved.sittingLabel, 'Sitting 3');
    expect(saved.rawScore, 4.0 * 2 - 1);
    expect(saved.maxScore, 4.0 * 3);
    final log = QuickLogParser.parse(
      saved.summaryJson!,
      knownSyllabusIds: const <String>{},
    ).log!;
    final row = log.rows.single;
    expect(row.syllabusItemId, chapterId);
    expect(row.attempted, 3);
    expect(row.correct, 2);
    expect(row.wrong, 1);
    expect(row.causeCounts, <String, int>{'R': 1});
  });

  testWidgets('lowering attempted clamps correct instead of failing save', (
    tester,
  ) async {
    await pumpScreen(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(
        find.byKey(const ValueKey('quick-row-0-attempted-plus')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('quick-row-0-correct-plus')));
      await tester.pump();
    }

    // attempted 3 -> 1: correct cannot stay above it, or the validator
    // rejects the row and Save fails with a raw code.
    for (var i = 0; i < 2; i++) {
      await tester.tap(
        find.byKey(const ValueKey('quick-row-0-attempted-minus')),
      );
      await tester.pump();
    }

    String value(String key) =>
        tester.widget<Text>(find.byKey(ValueKey(key))).data!;
    expect(value('quick-row-0-attempted-value'), '1');
    expect(value('quick-row-0-correct-value'), '1');
    expect(value('quick-row-0-wrong-value'), '0');
  });

  testWidgets('a saved log updates topic mastery for the coach', (
    tester,
  ) async {
    await pumpScreen(tester, questions: QuestionRepository(db));

    await tester.enterText(
      find.byKey(const ValueKey('quick-log-source')),
      'Coaching mock',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick-log-sitting')),
      'Sitting 4',
    );
    final chapterId = await pickChapter(tester);

    for (final key in [
      'quick-row-0-attempted-plus',
      'quick-row-0-wrong-plus',
    ]) {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('quick-log-save')));
    await tester.pumpAndSettle();

    // The attempt is stored AND the chapter's mastery got the evidence: a
    // logged mock now reaches the weak-topic coach instead of dying in JSON.
    expect(await db.select(db.attempts).get(), hasLength(1));
    final stats = await db.select(db.topicStats).get();
    expect(stats, hasLength(1));
    expect(stats.single.topicId, chapterId);
    expect(stats.single.attemptsCount, 1);
    expect(stats.single.streakWrong, 1);
  });

  testWidgets('edits autosave before any pause or close', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(
      find.byKey(const ValueKey('quick-log-source')),
      'Coaching mock',
    );
    await tester.tap(find.byKey(const ValueKey('quick-row-0-attempted-plus')));
    // Debounce window only - the screen stays open, nothing pauses it.
    await tester.pump(const Duration(milliseconds: 500));

    final raw = await SettingsRepository(db).getJson(QuickLogScreen.draftKey);
    expect(raw, isNotNull, reason: 'the draft was written without a pause');
    expect(raw, contains('Coaching mock'));
  });

  testWidgets('an unfinished log is offered back after the screen closes', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.enterText(
      find.byKey(const ValueKey('quick-log-source')),
      'Coaching mock',
    );
    final chapterId = await pickChapter(tester);
    final chapter = seed.items.firstWhere((entry) => entry.id == chapterId);
    await tester.tap(find.byKey(const ValueKey('quick-row-0-attempted-plus')));
    await tester.pump();

    // Leave without saving: the dispose flush keeps the draft.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));

    // Reopen: every field comes back.
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Restore the unfinished quick log?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quicklog-draft-restore')));
    await tester.pumpAndSettle();

    expect(find.text('Coaching mock'), findsOneWidget);
    expect(find.text('${chapter.subject} · ${chapter.title}'), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quick-row-0-attempted-value')),
          )
          .data,
      '1',
    );

    // Discarding clears it for good.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quicklog-draft-discard')));
    await tester.pumpAndSettle();
    expect(find.text('Coaching mock'), findsNothing);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quick-row-0-attempted-value')),
          )
          .data,
      '0',
    );
  });

  testWidgets('dismissing the restore prompt keeps the draft', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(
      find.byKey(const ValueKey('quick-log-source')),
      'Coaching mock',
    );
    await tester.pump(const Duration(milliseconds: 500));

    // Leave without saving: the dispose flush keeps the draft.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));

    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Restore the unfinished quick log?'), findsOneWidget);
    // Dismiss the prompt (barrier tap), then leave the still-empty form.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));

    // A dismissal is not a discard: the stored draft is the only copy.
    expect(
      await SettingsRepository(db).getJson(QuickLogScreen.draftKey),
      isNotNull,
    );

    // It is still offered on the next open, and the explicit discard clears it.
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Restore the unfinished quick log?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quicklog-draft-discard')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('an empty source is refused by the validator', (tester) async {
    await pumpScreen(tester);
    await pickChapter(tester);

    await tester.tap(find.byKey(const ValueKey('quick-log-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick-log-error')), findsOneWidget);
    expect(find.textContaining('missing_source_label'), findsOneWidget);
    expect(await db.select(db.attempts).get(), isEmpty);
  });
}
