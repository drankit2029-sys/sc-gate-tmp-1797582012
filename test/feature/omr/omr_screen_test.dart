// Widget tests for the OMR bubbling surface (M5a): import the 180-question
// fixture, answer three questions, submit, see the exact raw score and verify
// the attempt row persisted. Timers are disabled with tickInterval zero so
// pumpAndSettle settles.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:drift/native.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/common/motion.dart';
import 'package:study_companion/feature/omr/omr_mode.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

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
    expect(
      parsed.paper,
      isNotNull,
      reason: parsed.validation.errors.join(', '),
    );
    return parsed.paper!;
  }

  /// One JEE-Advanced-style multi-key question (keys A and C).
  PaperImport multiPaper() => PaperImport(
    paperId: 'multi-paper',
    sourceLabel: 'Multi key',
    examConfig: ExamConfigs.neet,
    sittingLabel: 'Sitting 1',
    durationMin: 10,
    marks: Marks.standard,
    questions: <PaperQuestion>[
      PaperQuestion(
        stemText: 'Which statements are correct?',
        options: const <String>['A', 'B', 'C', 'D'],
        correctKey: 0,
        extraCorrectKeys: const <int>[2],
        syllabusItemId: 'phy-04-laws-of-motion',
      ),
    ],
  );

  Future<void> pumpAttempt(
    WidgetTester tester,
    PaperImport paper, {
    OmrMode mode = OmrMode.full,
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: OmrAttemptView(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          mode: mode,
          tickInterval: Duration.zero,
          seedLoader: () async => SyllabusSeed.parse(
            File('assets/syllabus_seed.json').readAsStringSync(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    final finder = find.byKey(key);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  testWidgets('a paper file that cannot be read is reported', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          seedLoader: () async => SyllabusSeed.parse(
            File('assets/syllabus_seed.json').readAsStringSync(),
          ),
          pickPaperJson: () async => throw const FormatException(
            'paper file is too large (limit 2 MB)',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('omr-import')));
    await tester.pumpAndSettle();

    // Used to be an unhandled async error with no UI change (round 35).
    expect(find.textContaining('Could not read that paper'), findsOneWidget);
  });

  testWidgets('an imported paper is validated against the real seed', (
    tester,
  ) async {
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    // The fixture is a valid paper; one bogus chapter id makes the seed
    // validation matter.
    final paper = jsonDecode(
      File('test/fixtures/neet180_fixture.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final questions = paper['questions'] as List<Object?>;
    questions.cast<Map<String, Object?>>().firstWhere(
      (q) => q['dropped_or_multi_correct'] != true,
    )['syllabus_item_id'] = 'bogus-paper-id';

    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          seedLoader: () async => seed,
          pickPaperJson: () async => jsonEncode(paper),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('omr-import')));
    await tester.pumpAndSettle();

    // With the real ids the unknown-id warning is actionable and shown -
    // it used to be filtered out because the known set was always empty
    // (round 26 panel).
    expect(find.textContaining('unknown_syllabus_item_id'), findsOneWidget);

    // The key can be corrected before starting, without re-importing.
    expect(find.byKey(const ValueKey('omr-edit-key')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('omr-edit-key')));
    await tester.pumpAndSettle();
    expect(find.text('Answer key'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Answer key'), findsNothing);
  });

  testWidgets('a keyless paper imports but cannot start until the key is set', (
    tester,
  ) async {
    final paper = jsonDecode(
      File('test/fixtures/neet180_fixture.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final questions = paper['questions'] as List<Object?>;
    (questions.first as Map<String, Object?>)['correct_key'] = -1;

    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          pickPaperJson: () async => jsonEncode(paper),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-import')));
    await tester.pumpAndSettle();

    // The paper is loaded, the reason is on screen, and starting is blocked.
    expect(find.byKey(const ValueKey('omr-missing-key-note')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('omr-start-full')))
          .onPressed,
      isNull,
    );

    // Supplying the key in the editor unblocks it, no re-import needed.
    await tester.tap(find.byKey(const ValueKey('omr-edit-key')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('answer-key-0-1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('answer-key-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('omr-missing-key-note')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('omr-start-full')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('a submitted burst drill advances the stored rotation', (
    tester,
  ) async {
    final settings = SettingsRepository(db);
    // Injected seed: loading it from the asset bundle is real I/O and never
    // completes inside the test's fake-async zone.
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    final paper = jsonDecode(
      File('test/fixtures/neet180_fixture.json').readAsStringSync(),
    ) as Map<String, Object?>;
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: settings,
          cards: CardRepository(db),
          seedLoader: () async => seed,
          pickPaperJson: () async => jsonEncode(paper),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-import')));
    await tester.pumpAndSettle();
    final burst = find.byKey(const ValueKey('omr-start-burst'));
    await tester.ensureVisible(burst);
    await tester.pump();
    await tester.tap(burst);
    // Fixed pumps: the attempt's per-second ticker never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // R2-12: starting (or abandoning) a drill must NOT advance the
    // rotation - otherwise an abandoned slice is skipped forever.
    final rotationKey = 'omr.burst.${paper['paper_id']}';
    await tester.pump(const Duration(milliseconds: 400));
    expect(await settings.getJson(rotationKey), isNull);

    // Submit the sitting, then leave the attempt view: the rotation
    // advances so the next repeat starts where this slice ended.
    await tester.tap(find.byKey(const ValueKey('omr-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-submit-confirm')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(await settings.getJson(rotationKey), '${BurstDrill.questionCount}');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a failed re-import shows its error beside the loaded paper', (
    tester,
  ) async {
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          seedLoader: () async => seed,
          loadSamplePaper: () async =>
              File('assets/sample-paper.json').readAsStringSync(),
          // The second import is a broken file.
          pickPaperJson: () async => '{not json',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-sample')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('omr-choose-another')));
    await tester.pumpAndSettle();

    // The paper stays loaded and the failure is on screen, not swallowed.
    expect(find.byKey(const ValueKey('omr-import-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-start-full')), findsOneWidget);
  });

  testWidgets('the sample paper loads from the bundled asset', (tester) async {
    final seed = SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          seedLoader: () async => seed,
          loadSamplePaper: () async =>
              File('assets/sample-paper.json').readAsStringSync(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('omr-sample')));
    await tester.pumpAndSettle();

    // The sample opens the attempt surface: no file picker involved.
    expect(find.text('Sample paper'), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-start-full')), findsOneWidget);
  });

  testWidgets('in-card CTA sits on the card content rail', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Student-facing copy: says what the import does and what to tap next,
    // with no internal spec reference.
    expect(find.textContaining('FEATURE_SET'), findsNothing);
    final bodyFinder = find.textContaining(
      'Pick a JSON file: tap Import paper JSON below',
    );
    expect(bodyFinder, findsOneWidget);
    // Round-61 census (omr_import_light): the six body lines were the same
    // #1B1B21 as the heading. They now take the secondary role, still AA on
    // the card.
    final body = tester.widget<Text>(bodyFinder);
    final theme = Theme.of(tester.element(bodyFinder));
    final scheme = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? scheme.surfaceContainer;
    expect(body.style?.color, scheme.onSurfaceVariant);
    expect(_contrast(body.style!.color!, cardColor), greaterThanOrEqualTo(4.5));

    // Exact-fill boxes in the 411 golden: the page CTA is 379x48 at x16-394
    // (dashboard, review) and every card-hosted CTA is 347x48 at x32-378
    // (focus, this landing, vault empty). 16 from the 379 card box on both
    // sides; the 2 px card side is painted inside that box, so it is 14 from
    // the 375 fill. The 346 a blind report lists is the AA column.
    final card = tester.getRect(find.byType(Card).first);
    final cta = tester.getRect(find.byKey(const ValueKey('omr-import')));
    expect(cta.left - card.left, FeatureMetrics.cardPadding);
    expect(card.right - cta.right, FeatureMetrics.cardPadding);
    expect(cta.height, FeatureMetrics.controlHeight);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('import landing leads with the action, not a repeated title', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The AppBar keeps the short product title; the card headline is action
    // copy instead of repeating it.
    expect(find.text('OMR & CBT practice'), findsOneWidget);
    expect(find.text('Import a practice paper'), findsOneWidget);
    expect(find.text('NEET OMR & JEE CBT practice'), findsNothing);
    expect(
      find.textContaining('Pick a JSON file: tap Import paper JSON below'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('import landing is top-anchored below the app bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appBar = tester.getRect(find.byType(AppBar));
    final scroll = tester.getRect(find.byType(SingleChildScrollView));
    final card = tester.getRect(find.byType(Card).first);

    expect(scroll.top, appBar.bottom);
    expect(card.top - scroll.top, FeatureMetrics.pageHorizontal);
    expect(card.top, 72); // 56 app bar + 16 page padding
    // The void is all below the card now: the old centre put the ring at
    // y280-666 (~243 px above / ~225 below). (The card is taller under the
    // test font than in the Roboto golden, so assert the ratio, not an
    // absolute pixel count.)
    expect(891 - card.bottom, greaterThan((card.top - appBar.bottom) * 4));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('footer action pills are complete 48 dp boxes in the list', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());

    // Clear/Mark live inside the question card in the ListView; the pinned
    // bottom bar holds Previous/Next. At offset 0 the 411 golden cuts the
    // card at y822 (the viewport), but each pill is a full 48 px box and
    // scrolls completely into view - the cut is a scroll position, not a
    // short button.
    final viewport = tester.getRect(find.byType(ListView));
    for (final key in <String>['omr-clear', 'omr-mark']) {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.pump();
      final rect = tester.getRect(finder);
      expect(rect.height, FeatureMetrics.controlHeight, reason: key);
      expect(rect.top, greaterThanOrEqualTo(viewport.top), reason: key);
      expect(rect.bottom, lessThanOrEqualTo(viewport.bottom), reason: key);
    }
    expect(find.byKey(const ValueKey('omr-prev')), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-next')), findsOneWidget);
  });

  testWidgets('Clear icon follows its label ink in both states', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture(), theme: appLightTheme());

    final clear = find.byKey(const ValueKey('omr-clear'));
    final icon = find.descendant(
      of: clear,
      matching: find.byIcon(Icons.backspace_outlined),
    );
    final foreground = Theme.of(tester.element(clear))
        .outlinedButtonTheme
        .style!
        .foregroundColor!;
    Color? iconColor() => IconTheme.of(tester.element(icon)).color;

    // Disabled until an answer exists: the icon takes the same explicit
    // disabled token as the label (the M3 38% onSurface wash is replaced by
    // the theme).
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNull);
    expect(iconColor(), foreground.resolve({WidgetState.disabled}));

    // Answering enables Clear; the icon flips to the enabled ink with it.
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNotNull);
    expect(iconColor(), foreground.resolve(<WidgetState>{}));
  });

  testWidgets('stem out-ranks option labels without moving their boxes', (
    tester,
  ) async {
    // Tall surface: all four option rows stay built so every box is measured.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpAttempt(tester, loadFixture(), theme: appLightTheme());

    // Round-54 hierarchy: the stem carries one weight step over the 16 sp
    // bodyLarge option labels (both stay 16 sp, so the line box does not
    // change). Contrast alone ranked the options above the question because
    // their row fill is darker than the card.
    final stem = tester.widget<Text>(find.byKey(const ValueKey('omr-stem')));
    expect(stem.style?.fontSize, 16);
    expect(stem.style?.fontWeight, FontWeight.w600);

    final optionLabel = tester.widget<Text>(find.text('Statement A'));
    expect(optionLabel.style?.fontSize, 16);
    expect(optionLabel.style?.fontWeight, FontWeight.w400);

    // The option boxes are untouched: same 60 px box (56 row + 2 x 2 side) on
    // the card content rail, identical size for every option.
    final cardRect = tester.getRect(
      find.ancestor(
        of: find.byKey(const ValueKey('omr-option-0-0')),
        matching: find.byType(Card),
      ),
    );
    final sizes = <Size>[];
    for (var option = 0; option < 4; option++) {
      final box = tester.getRect(
        find
            .ancestor(
              of: find.byKey(ValueKey('omr-option-0-$option')),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(box.left - cardRect.left, FeatureMetrics.cardPadding);
      expect(cardRect.right - box.right, FeatureMetrics.cardPadding);
      sizes.add(box.size);
    }
    expect(sizes.toSet(), hasLength(1));
    expect(sizes.first.height, 60);
    expect(sizes.first.width, cardRect.width - 2 * FeatureMetrics.cardPadding);
  });

  testWidgets('three correct answers grade to 12 / 720 and save the attempt', (
    tester,
  ) async {
    final paper = loadFixture();
    await pumpAttempt(tester, paper);

    expect(find.text('Question 1 of 180'), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-timer')), findsOneWidget);

    // Fixture keys cycle 0,1,2,3: answer the first three correctly.
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tapKey(tester, const ValueKey('omr-next'));
    await tapKey(tester, const ValueKey('omr-option-1-1'));
    await tapKey(tester, const ValueKey('omr-next'));
    await tapKey(tester, const ValueKey('omr-option-2-2'));

    await tester.tap(find.byKey(const ValueKey('omr-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-submit-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('omr-result-score')), findsOneWidget);
    expect(find.text('12 / 720'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('omr-raw-score-disclaimer')),
      findsOneWidget,
    );
    // The score card is primaryContainer, so every label on it must use its
    // on-colour (the default onSurface fails there).
    final scoreFinder = find.byKey(const ValueKey('omr-result-score'));
    final scoreScheme = Theme.of(tester.element(scoreFinder)).colorScheme;
    expect(
      tester.widget<Text>(scoreFinder).style?.color,
      scoreScheme.onPrimaryContainer,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('omr-raw-score-disclaimer')))
          .style
          ?.color,
      scoreScheme.onPrimaryContainer,
    );
    expect(find.byKey(const ValueKey('omr-chapter-breakdown')), findsOneWidget);
    // The breakdown names the chapter, not its raw syllabus id.
    expect(
      find.text('Units and Measurements'),
      findsOneWidget,
      reason: 'the chapter title from the seed replaces the id',
    );
    expect(find.text('phy-01-units-and-measurements'), findsNothing);

    final rows = await db.select(db.attempts).get();
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(row.kind, 'in-app');
    expect(row.examConfig, 'neet-2025/26');
    expect(row.rawScore, 12);
    expect(row.maxScore, 720);
    expect(row.durationMin, 180);
    expect(row.windowMin, 195);
    expect(row.resultsJson, isNotNull);
    final results = jsonDecode(row.resultsJson!) as Map<String, dynamic>;
    expect(results['raw_score'], 12);
    expect(results['correct'], 3);
    expect((results['per_question'] as List<dynamic>).length, 180);
  });

  testWidgets('a multi-key question toggles options and keeps the mark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpAttempt(tester, multiPaper());

    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tapKey(tester, const ValueKey('omr-option-0-2'));

    // Two rows stay chosen: multi-select is checkbox semantics.
    expect(find.byKey(const ValueKey('omr-option-check-0-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-option-check-0-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-option-check-0-1')), findsNothing);

    // A second tap removes only that option.
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    expect(find.byKey(const ValueKey('omr-option-check-0-0')), findsNothing);
    expect(find.byKey(const ValueKey('omr-option-check-0-2')), findsOneWidget);

    // Marking for review keeps the remaining set.
    await tapKey(tester, const ValueKey('omr-mark'));
    expect(find.text('Marked for review'), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-option-check-0-2')), findsOneWidget);
  });

  testWidgets('a multi-key attempt records every selected option', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpAttempt(tester, multiPaper());
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tapKey(tester, const ValueKey('omr-option-0-2'));

    await tester.tap(find.byKey(const ValueKey('omr-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-submit-confirm')));
    await tester.pumpAndSettle();

    final row = (await db.select(db.attempts).get()).single;
    expect(row.rawScore, 4);
    final results = jsonDecode(row.resultsJson!) as Map<String, dynamic>;
    final question =
        (results['per_question'] as List<dynamic>).single
            as Map<String, dynamic>;
    expect(question['given'], 0);
    expect(question['given_keys'], <int>[0, 2]);
    expect(question['expected_keys'], <int>[0, 2]);
    expect(question['correct'], isTrue);
    // partial stays 0 and is omitted from the payload.
    expect(question['partial'], isNull);
  });

  testWidgets('a single-key question still replaces the option', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());

    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tapKey(tester, const ValueKey('omr-option-0-1'));

    expect(find.byKey(const ValueKey('omr-option-check-0-0')), findsNothing);
    expect(find.byKey(const ValueKey('omr-option-check-0-1')), findsOneWidget);
  });

  testWidgets('burst drill presets 10 questions with a 30-minute timer', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture(), mode: OmrMode.burstDrill);

    expect(find.text('Burst drill'), findsOneWidget);
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-palette-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-palette-10')), findsNothing);

    await tapKey(tester, const ValueKey('omr-option-0-0'));
    await tester.tap(find.byKey(const ValueKey('omr-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('omr-submit-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('4 / 40'), findsOneWidget);
    expect(find.byKey(const ValueKey('omr-burst-review')), findsOneWidget);
  });

  testWidgets('nested-tone text stays AA in dark mode', (tester) async {
    await pumpAttempt(tester, loadFixture(), theme: appDarkTheme());

    // Timer bar on surfaceContainerHighest: the scheme's onSurface role is
    // AA on the shipped tones (#C4BFD2 light / #5E6068 dark).
    final scheme = Theme.of(
      tester.element(find.byKey(const ValueKey('omr-timer'))),
    ).colorScheme;
    final timer = tester.widget<Text>(find.byKey(const ValueKey('omr-timer')));
    expect(timer.style?.color, scheme.onSurface);

    // Unselected option tile body: the tile now sits on the card plane, so
    // the ink is onSurface on the card (AA in both themes).
    final option = tester.widget<Text>(find.text('Statement A'));
    expect(option.style?.color, scheme.onSurface);

    // Unvisited palette bubble label on the same tone.
    final bubble = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-1')),
        matching: find.byType(Text),
      ),
    );
    expect(bubble.style?.color, scheme.onSurface);
    // The numeral is AA on the unselected fill: #F5F3F9 on #5E6068 = 5.69:1
    // dark (#1B1B21 on #C4BFD2 = 9.57 light). The #AEB0B8 a report measured at
    // 2.90 is the 2 px control side, not a glyph.
    expect(
      _contrast(bubble.style!.color!, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('mark-for-review toggles the chip and the button label', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());

    await tapKey(tester, const ValueKey('omr-mark'));
    expect(find.text('Marked for review'), findsOneWidget);
    expect(find.text('Unmark'), findsOneWidget);

    await tapKey(tester, const ValueKey('omr-mark'));
    expect(find.text('Marked for review'), findsNothing);
    expect(find.text('Mark'), findsOneWidget);
  });

  testWidgets('option selection animates with the shared motion token', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());

    final option = find.byKey(const ValueKey('omr-option-0-0'));
    await tapKey(tester, const ValueKey('omr-option-0-0'));

    // The tile paints its fill through an AnimatedContainer so the
    // unselected -> selected change fades instead of snapping.
    final animated = tester.widget<AnimatedContainer>(
      find.ancestor(of: option, matching: find.byType(AnimatedContainer)),
    );
    expect(animated.duration, MotionTokens.selection);
  });

  testWidgets('answered state clears 3:1 in both themes', (tester) async {
    // Tall surface: the palette and the options stay built at the same time,
    // so no scroll can dispose the bubble before it is inspected.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      // A fresh attempt per theme: answers persist in the attempt db, so a
      // second tap on an already-answered option would toggle it back off.
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);
      await tapKey(tester, const ValueKey('omr-option-0-0'));
      // The bubble's fill/border animate; the widget's decoration is the
      // target while its geometry is still interpolating. Measure the
      // settled state.
      await tester.pumpAndSettle(const Duration(milliseconds: 50));

      final scheme = theme.colorScheme;
      final card = theme.cardTheme.color ?? scheme.surfaceContainer;
      final tile = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-option-0-0')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      // Round-46: the row BOX shares the card content rail with the card CTA
      // (x32-378 in the golden = card box 16 + cardPadding). The x34-376 exact
      // fill is the row's own 2 px side painted inside that box, not a second
      // inset.
      final rowRect = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-option-0-0')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final cardRect = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-option-0-0')),
          matching: find.byType(Card),
        ),
      );
      expect(rowRect.left - cardRect.left, FeatureMetrics.cardPadding);
      expect(cardRect.right - rowRect.right, FeatureMetrics.cardPadding);
      final fill = (tile.decoration! as BoxDecoration).color!;
      // One selected/identity pair app-wide (chips use it too), not the seed's
      // pale primaryContainer in light.
      expect(fill, scheme.secondaryContainer);
      // The 2 px side is painted in every state, never transparent: selected
      // takes the identity on-colour (the selected chip side token) so the
      // fill stays inside the same 343 px interior as a sibling's.
      final selectedBorder =
          (tile.decoration! as BoxDecoration).border! as Border;
      expect(selectedBorder.top.color, scheme.onSecondaryContainer);
      expect(selectedBorder.top.width, 2);
      expect(selectedBorder.dimensions, const EdgeInsets.all(2));

      // The siblings stay on the card plane with the control outline: the
      // identity fill is reserved for the one chosen row.
      final sibling = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-option-0-1')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final siblingDecoration = sibling.decoration! as BoxDecoration;
      expect(siblingDecoration.color, scheme.surfaceContainerLow);
      expect(
        (siblingDecoration.border! as Border).top.color,
        scheme.outlineVariant,
      );
      // The row fill is not its boundary. The 2 px outlined side is the
      // control treatment and clears 3:1 against the card in both themes
      // (3.71 dark / 5.54 light); the fill step is 1.20 dark (the 1.37 a
      // blind report quoted does not match its own luminance values) and
      // 1.00 light (the row fill is the card tone there).
      final siblingSide = (siblingDecoration.border! as Border).top;
      expect(_contrast(siblingSide.color, card), greaterThanOrEqualTo(3.0));
      // The option label keeps the AA text role on the card plane.
      final siblingLabel = tester.widget<Text>(find.text('Statement B'));
      expect(siblingLabel.style!.color, scheme.onSurface);
      expect(
        _contrast(siblingLabel.style!.color!, card),
        greaterThanOrEqualTo(4.5),
      );
      // Round-47: the row, not the card, is the label's real backing. The
      // 4.45 a blind report read as a failing label is the 2 px
      // outlineVariant side against the row fill (1,510 exact px per row); the
      // label core is onSurface (73-81 glyph px) at 11.61:1 dark / 16.50:1
      // light on that fill. Assert the label on the surface it is drawn on.
      expect(
        _contrast(siblingLabel.style!.color!, siblingDecoration.color!),
        greaterThanOrEqualTo(4.5),
      );
      expect(siblingLabel.style!.color, isNot(siblingSide.color));
      // The 1-4 avatar disc: a 28 px circle whose exact golden fill is
      // 26x26 / 515 px (the AA rim). On its real backing row the fill is
      // 2.04:1 dark (#5E6068 on #30323A) / 1.72:1 light (#C4BFD2 on #FBFAFF);
      // the numeral core is 14 exact px and AA (5.69 dark / 9.57 light).
      // Round-55 gives the disc the same 2 px scheme.outline side as the
      // palette bubble, so the boundary no longer relies on the AA numeral
      // alone; the numeral assertion stays.
      final avatarFinder = find.descendant(
        of: find.byKey(const ValueKey('omr-option-0-1')),
        matching: find.byType(CircleAvatar),
      );
      final avatar = tester.widget<CircleAvatar>(avatarFinder);
      expect(avatar.radius, 14);
      expect(tester.getSize(avatarFinder), const Size(28, 28));
      final avatarRingFinder = find.byKey(
        const ValueKey('omr-option-avatar-ring-0-1'),
      );
      final avatarRingDecoration =
          tester.widget<Container>(avatarRingFinder).decoration!
              as BoxDecoration;
      expect(avatarRingDecoration.shape, BoxShape.circle);
      final avatarRingSide = (avatarRingDecoration.border! as Border).top;
      expect(avatarRingSide.width, 2);
      expect(avatarRingSide.color, scheme.outline);
      // 2 px border + the 28 px disc = a 32 px ring inside the 36 px content
      // height, so the 60 px row box is unchanged.
      expect(tester.getSize(avatarRingFinder), const Size(32, 32));
      expect(
        _contrast(avatarRingSide.color, siblingDecoration.color!),
        greaterThanOrEqualTo(3.0),
      );
      // The ring is concentric: the disc is inset by exactly the side width.
      final avatarRingRect = tester.getRect(avatarRingFinder);
      final avatarRect = tester.getRect(avatarFinder);
      expect(avatarRect.left - avatarRingRect.left, avatarRingSide.width);
      expect(avatarRingRect.center.dx, moreOrLessEquals(avatarRect.center.dx));
      expect(avatarRingRect.center.dy, moreOrLessEquals(avatarRect.center.dy));
      final avatarLabel = tester.widget<Text>(
        find.descendant(of: avatarFinder, matching: find.byType(Text)),
      );
      expect(avatarLabel.style!.color, scheme.onSurface);
      expect(
        _contrast(avatarLabel.style!.color!, avatar.backgroundColor!),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrast(avatar.backgroundColor!, card), lessThan(3.0));
      // The row fill is the badge's actual backing surface, and the avatar
      // sits one border + one row padding inside the row box.
      expect(
        _contrast(avatar.backgroundColor!, siblingDecoration.color!),
        lessThan(3.0),
      );
      final siblingRowRect = tester.getRect(
        find
            .ancestor(
              of: find.byKey(const ValueKey('omr-option-0-1')),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        tester.getRect(avatarFinder).left - siblingRowRect.left,
        FeatureMetrics.omrOptionRowBorder +
            FeatureMetrics.omrOptionPaddingH +
            avatarRingSide.width,
      );
      // The chosen row is also a selected state for assistive tech, not only
      // a fill + check glyph.
      SemanticsData rowSemantics(int option) => tester
          .getSemantics(find.byKey(ValueKey('omr-option-0-$option')))
          .getSemanticsData();
      expect(rowSemantics(0).flagsCollection.isSelected, Tristate.isTrue);
      expect(rowSemantics(1).flagsCollection.isSelected, Tristate.isFalse);
      expect(
        _contrast(fill, siblingDecoration.color!),
        greaterThanOrEqualTo(3.0),
      );
      // Non-colour carrier: only the chosen row shows the check.
      expect(
        find.byKey(const ValueKey('omr-option-check-0-0')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('omr-option-check-0-1')), findsNothing);
      // Round-53: selection keeps the position numeral as well as adding the
      // check. The avatar inverts the identity pair (on-colour disc, container
      // numeral) instead of emptying to a blank disc, so "which option is
      // this" survives the state change.
      final selectedAvatarFinder = find.descendant(
        of: find.byKey(const ValueKey('omr-option-0-0')),
        matching: find.byType(CircleAvatar),
      );
      final selectedAvatar = tester.widget<CircleAvatar>(selectedAvatarFinder);
      final selectedNumeral = tester.widget<Text>(
        find.descendant(of: selectedAvatarFinder, matching: find.byType(Text)),
      );
      expect(selectedNumeral.data, '1');
      expect(selectedAvatar.backgroundColor, scheme.onSecondaryContainer);
      expect(selectedNumeral.style!.color, scheme.secondaryContainer);
      expect(
        _contrast(
          selectedNumeral.style!.color!,
          selectedAvatar.backgroundColor!,
        ),
        greaterThanOrEqualTo(4.5),
      );

      final label = tester.widget<Text>(find.text('Statement A'));
      expect(_contrast(label.style!.color!, fill), greaterThanOrEqualTo(4.5));

      // The answered palette bubble carries the same pair.
      final bubble = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-palette-0')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final bubbleFill = (bubble.decoration! as BoxDecoration).color!;
      expect(bubbleFill, scheme.secondaryContainer);
      expect(
        _contrast(bubbleFill, scheme.surfaceContainerHighest),
        greaterThanOrEqualTo(3.0),
      );
      // The answered numeral is the same AA ink on the identity fill as the
      // unvisited one is on the nested tone: the fill changes, the label role
      // does not.
      final answeredNumeral = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('omr-palette-0')),
          matching: find.byType(Text),
        ),
      );
      expect(
        _contrast(answeredNumeral.style!.color!, bubbleFill),
        greaterThanOrEqualTo(4.5),
      );
      // The 48 px box is never eaten by the current ring: the ring is a
      // sibling painted outside it. The 2 px control side is reserved in
      // every state too, so the painted fill is 48 - 2*2 whether the bubble
      // is answered or not (before: unselected fill 43x44 vs answered 47x48
      // in both themes - the side existed in one state only).
      final bubbleBorder =
          (bubble.decoration! as BoxDecoration).border! as Border;
      expect(bubbleBorder.top.width, 2);
      expect(bubbleBorder.top.color, scheme.outline);
      expect(bubbleBorder.dimensions, const EdgeInsets.all(2));
      final bubbleRect = tester.getRect(
        find.byKey(const ValueKey('omr-palette-0')),
      );
      // The keyed InkWell is the content box inside the 2 px side, which is
      // painted in every state: 48 outer - 2 * side.
      final side = bubbleBorder.top.width;
      expect(
        bubbleRect.size,
        Size(
          FeatureMetrics.omrPaletteBubble - side * 2,
          FeatureMetrics.omrPaletteBubble - side * 2,
        ),
      );
      final ringFinder = find.byKey(const ValueKey('omr-palette-ring-0'));
      expect(ringFinder, findsOneWidget);
      final ringRect = tester.getRect(ringFinder);
      // Whole-pixel ring: a 2 px stroke at a half-pixel offset paints one
      // exact column plus two 50 % AA columns (the "1 px partial bracket" a
      // blind report measured at x43/x97). The palette wrap reserves the odd
      // content pixel, so the ring's left edge lands on a whole pixel and
      // the stroke is fully covered.
      expect(ringRect.left, ringRect.left.roundToDouble());
      final ringRoom =
          FeatureMetrics.omrPaletteRing + FeatureMetrics.omrPaletteRingGap;
      expect(
        ringRect.size,
        Size(
          FeatureMetrics.omrPaletteBubble + ringRoom * 2,
          FeatureMetrics.omrPaletteBubble + ringRoom * 2,
        ),
      );
      // Round-53: the ring is concentric with the bubble's 48 px box, so the
      // card-coloured clearance is uniform on all four sides (ring room 4 =
      // 2 px gap + 2 px stroke). The pre-fix golden had 0 px on the left and
      // 4 px on the other sides: the scroll viewport shrink-wrapped to the
      // bubble row, so the ring's outboard left stroke was clipped at x28.
      final bubbleBox = Rect.fromCenter(
        center: bubbleRect.center,
        width: FeatureMetrics.omrPaletteBubble,
        height: FeatureMetrics.omrPaletteBubble,
      );
      expect(ringRect.center, bubbleRect.center);
      expect(ringRect.left, bubbleBox.left - ringRoom);
      expect(ringRect.top, bubbleBox.top - ringRoom);
      expect(ringRect.right, bubbleBox.right + ringRoom);
      expect(ringRect.bottom, bubbleBox.bottom + ringRoom);
      // ...and the whole ring is inside the palette viewport, not clipped.
      final gridFinder = find.byKey(const ValueKey('omr-palette-grid'));
      final viewportRect = tester.getRect(
        find
            .descendant(
              of: gridFinder,
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(ringRect.left, greaterThanOrEqualTo(viewportRect.left));
      expect(ringRect.right, lessThanOrEqualTo(viewportRect.right));
      expect(ringRect.top, greaterThanOrEqualTo(viewportRect.top));
      expect(ringRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
      // The bubble row is centred in the full palette content box, not pooled
      // at the left edge. Measure the actual first row (at this test width
      // more than six bubbles fit, so bubble 5 is not the row end) using the
      // OUTER 48 px boxes: the keyed InkWells sit 2 px inside their sides,
      // which would fake a 4 px asymmetry. The reserved odd pixel (r37)
      // explains a one-pixel difference.
      final firstBubble = tester.getRect(
        find.byKey(const ValueKey('omr-palette-0')),
      );
      final gridRect = tester.getRect(gridFinder);
      var rowRight = firstBubble.right;
      for (var i = 1; i < 40; i++) {
        final finder = find.byKey(ValueKey('omr-palette-$i'));
        if (finder.evaluate().isEmpty) continue;
        final rect = tester.getRect(finder);
        if (rect.top != firstBubble.top) break;
        if (rect.right > rowRight) rowRight = rect.right;
      }
      final leftSlack = firstBubble.left - side - gridRect.left;
      final rightSlack = gridRect.right - (rowRight + side);
      expect(leftSlack, greaterThan(0));
      expect(rightSlack, greaterThan(0));
      expect((leftSlack - rightSlack).abs(), lessThanOrEqualTo(1));
      // A card-coloured gap separates the ring from the fill: ring inner
      // edge = bubble edge - gap. Adjacent, the ring is 1.32:1 from the dark
      // answered fill (1.58:1 light) and collapses into it.
      expect(
        ringRect.left + FeatureMetrics.omrPaletteRing,
        bubbleRect.left - side - FeatureMetrics.omrPaletteRingGap,
      );
      expect(
        ringRect.top + FeatureMetrics.omrPaletteRing,
        bubbleRect.top - side - FeatureMetrics.omrPaletteRingGap,
      );
      final ring = tester.widget<DecoratedBox>(ringFinder);
      final ringBox = ring.decoration as BoxDecoration;
      final ringBorder = ringBox.border! as Border;
      expect(ringBorder.top.color, scheme.primary);
      expect(ringBorder.top.width, FeatureMetrics.omrPaletteRing);
      expect(
        ringBox.borderRadius,
        BorderRadius.circular(FeatureMetrics.omrRadius + ringRoom),
      );
      expect(_contrast(ringBorder.top.color, card), greaterThanOrEqualTo(3.0));
      // The ring itself is below 3:1 against the answered fill in both
      // themes (1.58 light / 1.32 dark) - no single ring colour clears 3:1
      // against both the card and that fill. The 2 px card-coloured gap
      // asserted above is what separates the two marks, so the pair must
      // never be adjacent.
      expect(_contrast(ringBorder.top.color, bubbleFill), lessThan(3.0));
      expect(find.byKey(const ValueKey('omr-palette-ring-1')), findsNothing);

      // Unselected bubbles: the nested-tone fill is only 1.72:1 light /
      // 1.70:1 dark against the card, so the 2 px control outline carries the
      // boundary (6.55 light / 4.93 dark on the card, the chip language).
      // The fill and the label are unchanged: AA on the nested tone.
      final unselected = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.byKey(const ValueKey('omr-palette-1')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final unselectedDecoration = unselected.decoration! as BoxDecoration;
      expect(unselectedDecoration.color, scheme.surfaceContainerHighest);
      final unselectedSide = (unselectedDecoration.border! as Border).top;
      expect(unselectedSide.color, scheme.outline);
      expect(unselectedSide.width, 2);
      // The answered bubble carries the same side: the state changes the
      // fill colour, never the fill geometry.
      expect(unselectedSide, bubbleBorder.top);
      // The OUTSIDE edge is the boundary (4.93 dark / 6.55 light on the
      // card); the inside edge (2.90 dark / 3.80 light) is border-to-own-fill,
      // not a component boundary. The fill cannot identify the control on its
      // own, so the side is the only boundary:
      expect(_contrast(unselectedSide.color, card), greaterThanOrEqualTo(3.0));
      expect(_contrast(unselectedDecoration.color!, card), lessThan(3.0));
      final unselectedLabel = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('omr-palette-1')),
          matching: find.byType(Text),
        ),
      );
      expect(
        _contrast(unselectedLabel.style!.color!, unselectedDecoration.color!),
        greaterThanOrEqualTo(4.5),
      );

      // Tear down between themes so the draft debounce cannot outlive it.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
    semantics.dispose();
  });

  testWidgets('palette legend keys are bounded and their markers are legible', (
    tester,
  ) async {
    // Round-51: the legend used to be three bare 10 px dots. The unseen fill is
    // only 1.53:1 dark / 1.72:1 light on the card, and the marker ink was the
    // on-container colour drawn on the card (1.61 dark / 1.04 light). Each key
    // now carries the bubbles' 2 px control side and the marker takes
    // onSurface.
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await pumpAttempt(tester, loadFixture(), theme: theme);
      final scheme = theme.colorScheme;
      final card = theme.cardTheme.color ?? scheme.surfaceContainer;

      BoxDecoration keyOf(String slug) {
        final swatch = tester.widget<Container>(
          find.byKey(ValueKey('omr-legend-swatch-$slug')),
        );
        return swatch.decoration! as BoxDecoration;
      }

      for (final slug in <String>['answered', 'marked', 'unseen']) {
        final swatchFinder = find.byKey(ValueKey('omr-legend-swatch-$slug'));
        expect(swatchFinder, findsOneWidget, reason: slug);
        // Uniform box for every state (the fill census varied 9x8 / 8x8).
        expect(tester.getSize(swatchFinder), const Size(10, 10), reason: slug);
        final side = (keyOf(slug).border! as Border).top;
        expect(side.color, scheme.outline, reason: slug);
        expect(side.width, 2, reason: slug);
        expect(
          _contrast(side.color, card),
          greaterThanOrEqualTo(3.0),
          reason: slug,
        );
      }

      // Unseen is the one fill below 3:1 - its boundary is the side above.
      expect(keyOf('unseen').color, scheme.surfaceContainerHighest);
      expect(_contrast(keyOf('unseen').color!, card), lessThan(3.0));
      // Answered/marked fills clear 3:1 on their own.
      expect(keyOf('answered').color, scheme.secondaryContainer);
      expect(
        _contrast(keyOf('answered').color!, card),
        greaterThanOrEqualTo(3.0),
      );
      expect(keyOf('marked').color, scheme.tertiaryContainer);
      expect(
        _contrast(keyOf('marked').color!, card),
        greaterThanOrEqualTo(3.0),
      );

      // The marker is a label on the card, so it takes onSurface, not the
      // on-container ink that is only legible on its own fill.
      List<Icon> markersOf(String slug) => tester
          .widgetList<Icon>(
            find.descendant(
              of: find.byKey(ValueKey('omr-legend-$slug')),
              matching: find.byType(Icon),
            ),
          )
          .toList();
      final answered = markersOf('answered');
      expect(answered, hasLength(1));
      expect(answered.single.icon, Icons.check);
      final marked = markersOf('marked');
      expect(marked, hasLength(1));
      expect(marked.single.icon, Icons.flag);
      expect(markersOf('unseen'), isEmpty);
      for (final marker in <Icon>[...answered, ...marked]) {
        expect(marker.color, scheme.onSurface);
        expect(_contrast(marker.color!, card), greaterThanOrEqualTo(4.5));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets('palette grid is centred and shows whole bubble rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAttempt(tester, loadFixture());

    final wrapFinder = find.byKey(const ValueKey('omr-palette-wrap'));
    final wrap = tester.widget<Wrap>(wrapFinder);
    expect(wrap.alignment, WrapAlignment.center);
    expect(wrap.spacing, FeatureMetrics.omrPaletteBubbleGap);
    expect(wrap.runSpacing, FeatureMetrics.omrPaletteBubbleGap);

    final viewport = tester.getRect(
      find.byKey(const ValueKey('omr-palette-grid')),
    );
    expect(viewport.height, FeatureMetrics.omrPaletteViewportHeight);
    // The current ring (plus its gap) is inside the viewport at both ends.
    final ringRect = tester.getRect(
      find.byKey(const ValueKey('omr-palette-ring-0')),
    );
    expect(ringRect.top, greaterThanOrEqualTo(viewport.top));
    expect(ringRect.bottom, lessThanOrEqualTo(viewport.bottom));

    // Whole rows: bubble 24 (row 4, last column) ends inside the viewport,
    // bubble 25 (row 5) starts below it - no row is cut in half.
    final lastVisible = tester.getRect(
      find.byKey(const ValueKey('omr-palette-23')),
    );
    final firstHidden = tester.getRect(
      find.byKey(const ValueKey('omr-palette-24')),
    );
    expect(lastVisible.bottom, lessThanOrEqualTo(viewport.bottom));
    expect(firstHidden.top, greaterThanOrEqualTo(viewport.bottom));

    // Symmetric insets: the six columns are centred, so the slack left of
    // column 1 equals the slack right of column 6 (the old start-aligned
    // Wrap pooled all of it on the right: 10 px vs 47 px from the card fill).
    final wrapRect = tester.getRect(wrapFinder);
    final first = tester.getRect(find.byKey(const ValueKey('omr-palette-0')));
    final sixth = tester.getRect(find.byKey(const ValueKey('omr-palette-5')));
    expect(
      first.left - wrapRect.left,
      closeTo(wrapRect.right - sixth.right, 1),
    );
    // The wrap reserves the odd content pixel, so its width is even and the
    // centred row starts on a whole pixel: a half-pixel offset would paint
    // the 2 px current ring as one exact column plus two 50 % AA columns.
    expect(wrapRect.width % 2, 0);
    expect(first.left, first.left.roundToDouble());
    expect(
      tester.getRect(find.byKey(const ValueKey('omr-palette-1'))).left -
          first.left,
      FeatureMetrics.omrPaletteBubble + FeatureMetrics.omrPaletteBubbleGap,
    );
  });

  testWidgets('palette numeral is 14sp w700 and fits the 44px fill at 180', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAttempt(tester, loadFixture());

    // 1 and 180: a single digit and the widest three-digit label.
    for (final index in <int>[0, 179]) {
      final bubble = find.byKey(ValueKey('omr-palette-$index'));
      final numeralFinder = find.descendant(
        of: bubble,
        matching: find.byType(Text),
      );
      final numeral = tester.widget<Text>(numeralFinder);
      expect(numeral.style?.fontSize, 14);
      expect(numeral.style?.fontWeight, FontWeight.w700);

      // The keyed InkWell is the content box inside the 2 px side: growing
      // the glyph must not change the 48 box / 44 fill.
      final fill = tester.getRect(bubble);
      expect(fill.size, const Size(44, 44));

      // No clipping or overflow at the largest index: the glyph box stays
      // inside the fill in both axes.
      final glyph = tester.getRect(numeralFinder);
      expect(glyph.width, lessThanOrEqualTo(fill.width));
      expect(glyph.height, lessThanOrEqualTo(fill.height));
    }
  });

  testWidgets('palette card keeps its dense 12 px content padding', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // The app theme zeroes the Card margin; the default test theme's 4 px
    // margin would measure a 16 px inset instead of the 12 px padding.
    await pumpAttempt(tester, loadFixture(), theme: appLightTheme());

    final gridFinder = find.byKey(const ValueKey('omr-palette-grid'));
    final cardRect = tester.getRect(
      find.ancestor(of: gridFinder, matching: find.byType(Card)).first,
    );
    final gridRect = tester.getRect(gridFinder);
    // The Card's 2 px side does not inset its child, so the content box is the
    // 379 px box minus 2 * padding: 355 at 12 (the golden header ink spans
    // x28-381 = 354). This is the dense-card token, not cardPadding 16; the
    // golden census in FeatureMetrics explains why 12 holds (the 354 px header
    // run would wrap in a 347 px box).
    expect(gridRect.left - cardRect.left, FeatureMetrics.omrPalettePadding);
    final contentWidth = cardRect.width - 2 * FeatureMetrics.omrPalettePadding;
    expect(contentWidth % 2, 1);
    expect(gridRect.width, contentWidth);
    expect(cardRect.right - gridRect.right, FeatureMetrics.omrPalettePadding);
    // The odd content pixel is reserved on the right of the bubble Wrap so the
    // centred row starts on a whole pixel.
    final wrapRect = tester.getRect(
      find.byKey(const ValueKey('omr-palette-wrap')),
    );
    expect(wrapRect.left, gridRect.left);
    expect(gridRect.right - wrapRect.right, greaterThanOrEqualTo(1));
  });

  testWidgets('navigating keeps the current palette bubble in the viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAttempt(tester, loadFixture());

    final viewport = tester.getRect(
      find.byKey(const ValueKey('omr-palette-grid')),
    );
    // Four whole rows fit (24 bubbles): bubble 25 starts below the fold.
    expect(
      tester.getRect(find.byKey(const ValueKey('omr-palette-24'))).top,
      greaterThanOrEqualTo(viewport.bottom),
    );
    expect(find.byKey(const ValueKey('omr-palette-ring-25')), findsNothing);

    // One Next per question, 25 times: question 26 is past the fourth row.
    for (var i = 0; i < 25; i++) {
      await tester.tap(find.byKey(const ValueKey('omr-next')));
      await tester.pumpAndSettle();
    }

    // The current ring moved with _index and the palette followed it: the
    // ring is the shared "current" marker in every answer state, so it must
    // never be left below the fold (it was before the palette scroll).
    final paletteScroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-grid')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(paletteScroll.position.pixels, greaterThan(0));
    final ring = tester.getRect(
      find.byKey(const ValueKey('omr-palette-ring-25')),
    );
    expect(ring.top, greaterThanOrEqualTo(viewport.top));
    // 0.01 absorbs animation sub-pixel landing: the reveal leaves exactly one
    // ring-room of margin at the trailing edge.
    expect(ring.bottom, lessThanOrEqualTo(viewport.bottom + 0.01));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('palette bubbles carry check/flag markers in both themes', (
    tester,
  ) async {
    // Round-61: the marker test used to cover dark only. The answered check
    // had no full-coverage core at 11 px in EITHER theme (light was the
    // worse: 0 exact #FFFFFF in the 11x11 check box, peak 93% coverage), so
    // it is 13 px now and both themes assert the marker, its size, its
    // on-colour and that it stays inside the 44 px fill.
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);

      await tapKey(tester, const ValueKey('omr-option-0-0'));
      final bubble = find.byKey(const ValueKey('omr-palette-0'));
      // The palette sits above the question card, so tapping the option
      // scrolls it out of the viewport. Bring it back before asserting.
      await tester.scrollUntilVisible(
        bubble,
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      final scheme = theme.colorScheme;
      final check = find.descendant(
        of: bubble,
        matching: find.byIcon(Icons.check),
      );
      expect(check, findsOneWidget, reason: theme.brightness.name);
      expect(
        find.descendant(of: bubble, matching: find.byIcon(Icons.flag)),
        findsNothing,
      );
      final checkIcon = tester.widget<Icon>(check);
      expect(checkIcon.size, 13, reason: theme.brightness.name);
      expect(checkIcon.color, scheme.onSecondaryContainer);
      expect(
        _contrast(checkIcon.color!, scheme.secondaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      // The 13 px marker is inset 2 inside the fill, never on the 2 px side
      // or clipped by it.
      final bubbleRect = tester.getRect(bubble);
      final checkRect = tester.getRect(check);
      expect(checkRect.size, const Size(13, 13));
      expect(
        checkRect.right,
        moreOrLessEquals(bubbleRect.right - FeatureMetrics.omrMarkerInset),
      );
      expect(
        checkRect.bottom,
        moreOrLessEquals(bubbleRect.bottom - FeatureMetrics.omrMarkerInset),
      );
      expect(bubbleRect.contains(checkRect.topLeft), isTrue);
      expect(bubbleRect.contains(checkRect.bottomRight), isTrue);

      await tapKey(tester, const ValueKey('omr-mark'));
      await tester.scrollUntilVisible(
        bubble,
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      // The dark scheme collapses the container fills, so both states stay
      // readable through their markers instead of colour alone.
      expect(
        find.descendant(of: bubble, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bubble, matching: find.byIcon(Icons.flag)),
        findsOneWidget,
      );

      // Unmount before the next iteration closes the database.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets('palette current, answered and both states are distinct', (
    tester,
  ) async {
    // Tall surface: the palette stays built while the question card is
    // tapped, so no scroll can dispose a bubble between assertions.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);
      final scheme = theme.colorScheme;

      // (fill, hasRing) for one palette bubble.
      (Color, bool) palette(int index) {
        final bubble = tester.widget<AnimatedContainer>(
          find.ancestor(
            of: find.byKey(ValueKey('omr-palette-$index')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        return (
          (bubble.decoration! as BoxDecoration).color!,
          find.byKey(ValueKey('omr-palette-ring-$index')).evaluate().isNotEmpty,
        );
      }

      // Current only: unvisited fill + ring.
      expect(palette(0), (scheme.surfaceContainerHighest, true));
      // Answered and current: answered fill + ring.
      await tapKey(tester, const ValueKey('omr-option-0-0'));
      expect(palette(0), (scheme.secondaryContainer, true));
      // Answered only (moved away) and current only on the next bubble: the
      // answered bubble keeps its fill but loses the ring.
      await tapKey(tester, const ValueKey('omr-palette-1'));
      expect(palette(0), (scheme.secondaryContainer, false));
      expect(palette(1), (scheme.surfaceContainerHighest, true));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets('current question is marked in the palette semantics', (
    tester,
  ) async {
    // Tall surface: every palette bubble stays built, so the semantics of the
    // current and the neighbouring bubble can be compared directly.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    await pumpAttempt(tester, loadFixture());

    SemanticsData bubble(int index) => tester
        .getSemantics(find.byKey(ValueKey('omr-palette-$index')))
        .getSemanticsData();

    // The 2 px ring is the visual current marker; the same fact is exposed as
    // the selected state plus a spoken state, so the marker is not colour-only
    // (a screen reader otherwise hears just the number).
    expect(bubble(0).flagsCollection.isSelected, Tristate.isTrue);
    expect(bubble(1).flagsCollection.isSelected, Tristate.isFalse);
    expect(bubble(0).label, contains('Question 1'));
    expect(bubble(0).label, contains('current'));

    await tester.tap(find.byKey(const ValueKey('omr-palette-1')));
    await tester.pump();

    // Exactly one bubble is current, and it follows the question index.
    expect(bubble(0).flagsCollection.isSelected, Tristate.isFalse);
    expect(bubble(1).flagsCollection.isSelected, Tristate.isTrue);
    expect(bubble(1).label, contains('Question 2'));
    expect(bubble(1).label, contains('current'));
    expect(bubble(0).label, isNot(contains('current')));

    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('answering does not reflow the option rows', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAttempt(tester, loadFixture());

    Rect rowBox(int option) => tester.getRect(
      find
          .ancestor(
            of: find.byKey(ValueKey('omr-option-0-$option')),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );

    final before = <Rect>[for (var o = 0; o < 4; o++) rowBox(o)];
    await tapKey(tester, const ValueKey('omr-option-0-0'));
    final after = <Rect>[for (var o = 0; o < 4; o++) rowBox(o)];

    // The selected row reserves the same 2 px border as its siblings: no row
    // changes box and nothing below it moves (before: 56 vs 60, 4 px shift).
    for (var o = 0; o < 4; o++) {
      expect(after[o], before[o], reason: 'option row $o moved');
    }
    expect(
      after[0].height,
      FeatureMetrics.omrOptionRowHeight + 2 * FeatureMetrics.omrOptionRowBorder,
    );
    expect(after[0].size, after[1].size);
    // The side is painted, not transparent, so the tappable interior keeps the
    // same width in the selected state as in a sibling - the fill cannot run
    // into the side band and look 2 px wider on each edge.
    final selectedInner = tester.getRect(
      find.byKey(const ValueKey('omr-option-0-0')),
    );
    final siblingInner = tester.getRect(
      find.byKey(const ValueKey('omr-option-0-1')),
    );
    expect(
      selectedInner.width,
      after[0].width - 2 * FeatureMetrics.omrOptionRowBorder,
    );
    expect(selectedInner.width, siblingInner.width);
  });

  testWidgets('the current question is marked by the ring and the panel rail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      final scheme = theme.colorScheme;

      // The palette ring: the complete 2 px box around the current bubble.
      // The golden measurement is 266 exact primary px in a 56 x 56 box with
      // four 58 px sides - a ring, not a one-row underline.
      final ringFinder = find.byKey(const ValueKey('omr-palette-ring-0'));
      expect(ringFinder, findsOneWidget);
      final ringBorder =
          (tester.widget<DecoratedBox>(ringFinder).decoration as BoxDecoration)
                  .border!
              as Border;
      // All four sides: the golden ring is a closed 56x56 box (four 58 px
      // sides plus corner px), not a one-row underline.
      for (final side in <BorderSide>[
        ringBorder.top,
        ringBorder.right,
        ringBorder.bottom,
        ringBorder.left,
      ]) {
        expect(side.color, scheme.primary);
        expect(side.width, FeatureMetrics.omrPaletteRing);
      }
      expect(find.byKey(const ValueKey('omr-palette-ring-1')), findsNothing);
      expect(
        _contrast(
          ringBorder.top.color,
          theme.cardTheme.color ?? scheme.surfaceContainer,
        ),
        greaterThanOrEqualTo(3.0),
      );

      // The panel rail: a 3 px primary edge on the current question's card,
      // inset by the card radius so it never paints past the rounded corners.
      final railFinder = find.byKey(const ValueKey('omr-current-rail-0'));
      expect(railFinder, findsOneWidget);
      // The marker's Stack is exactly the question card's box (its only
      // non-positioned child), so the rail's insets are measured against it.
      final cardRect = tester.getRect(
        find.ancestor(of: railFinder, matching: find.byType(Stack)).first,
      );
      final railRect = tester.getRect(railFinder);
      expect(railRect.left, closeTo(cardRect.left, 0.01));
      expect(railRect.width, FeatureMetrics.omrCurrentRail);
      expect(
        railRect.top,
        closeTo(cardRect.top + FeatureMetrics.omrRadius, 0.01),
      );
      expect(
        railRect.bottom,
        closeTo(cardRect.bottom - FeatureMetrics.omrRadius, 0.01),
      );
      final rail = tester.widget<Container>(railFinder);
      expect(rail.color, scheme.primary);
      expect(
        _contrast(
          rail.color!,
          theme.cardTheme.color ?? scheme.surfaceContainer,
        ),
        greaterThanOrEqualTo(3.0),
      );

      // Both markers follow the question index: moving to question 2 moves
      // the ring and the rail together and leaves no stale marker behind.
      // Settle the question AnimatedSwitcher so the outgoing card (and its
      // rail) is gone before asserting.
      await tester.tap(find.byKey(const ValueKey('omr-palette-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('omr-palette-ring-0')), findsNothing);
      expect(find.byKey(const ValueKey('omr-palette-ring-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('omr-current-rail-0')), findsNothing);
      expect(find.byKey(const ValueKey('omr-current-rail-1')), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets(
    'one answered bubble and one answered row, both on the current question',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
        await db.close();
        db = AppDatabase(NativeDatabase.memory());
        await pumpAttempt(tester, loadFixture(), theme: theme);
        final scheme = theme.colorScheme;

        // Same sequence as the answered golden: pick option 1, then option 3.
        await tapKey(tester, const ValueKey('omr-option-0-0'));
        await tapKey(tester, const ValueKey('omr-option-0-2'));
        await tester.pumpAndSettle(const Duration(milliseconds: 50));

        BoxDecoration rowDecoration(int option) =>
            tester
                    .widget<AnimatedContainer>(
                      find
                          .ancestor(
                            of: find.byKey(ValueKey('omr-option-0-$option')),
                            matching: find.byType(AnimatedContainer),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;

        // Exactly one accent row, and it is the last option picked (2), not
        // the first tap (0): re-picking moves the answer, it does not
        // accumulate.
        final accentRows = <int>[
          for (var option = 0; option < 4; option++)
            if (rowDecoration(option).color == scheme.secondaryContainer)
              option,
        ];
        expect(accentRows, <int>[2]);
        expect(
          find.byKey(const ValueKey('omr-option-check-0-2')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('omr-option-check-0-0')),
          findsNothing,
        );

        // Exactly one accent palette bubble among all 180, and it is the
        // current question's bubble (index 0), still carrying the ring.
        final accentBubbles = <int>[];
        for (var index = 0; index < 180; index++) {
          final bubble = tester.widget<AnimatedContainer>(
            find
                .ancestor(
                  of: find.byKey(ValueKey('omr-palette-$index')),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          );
          if ((bubble.decoration! as BoxDecoration).color ==
              scheme.secondaryContainer) {
            accentBubbles.add(index);
          }
        }
        expect(accentBubbles, <int>[0]);
        expect(
          find.byKey(const ValueKey('omr-palette-ring-0')),
          findsOneWidget,
        );

        // No marked state collides with the answered one: no flag marker on
        // the bubble and no "Marked for review" chip (in dark the marked
        // container is the same tone as the answered one, so the marker - not
        // the fill - is what separates them).
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('omr-palette-0')),
            matching: find.byIcon(Icons.flag),
          ),
          findsNothing,
        );
        expect(find.text('Marked for review'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      }
    },
  );

  testWidgets('timer band keeps only the bottom 3:1 rule', (tester) async {
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);
      final scheme = theme.colorScheme;

      final headerFinder = find.byKey(const ValueKey('omr-timer-header'));
      final header = tester.widget<AnimatedContainer>(headerFinder);
      final decoration = header.decoration! as BoxDecoration;
      expect(decoration.color, scheme.surfaceContainerHighest);
      // Round-59: the AppBar's own 1 px bottom rule is the shared top edge,
      // so the band carries no top rule (a second 2 px rule stacked into a
      // 3 px seam). Only the bottom seam keeps the outlineVariant rule.
      final border = decoration.border! as Border;
      expect(border.top, BorderSide.none);
      expect(border.top.width, 0);
      final rule = border.bottom;
      expect(rule.width, 2);
      expect(rule.color, scheme.outlineVariant);
      // The rule, not the fill, carries the edge: the light band is 1.11:1
      // against the page (dark 3.05), while outlineVariant is 3.55 / 6.67.
      expect(
        _contrast(decoration.color!, scheme.surface),
        lessThan(_contrast(rule.color, scheme.surface)),
      );
      expect(_contrast(rule.color, scheme.surface), greaterThanOrEqualTo(3.0));
      // The shared edge: the band starts where the AppBar ends, so the
      // AppBar rule is directly above it and no page row sits between.
      expect(
        tester.getRect(headerFinder).top,
        tester.getRect(find.byType(AppBar)).bottom,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets('palette bottom fade marks bubbles below and clears at the end', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());
    await tester.pumpAndSettle();

    final fadeHost = find.byKey(const ValueKey('omr-palette-fade'));
    expect(fadeHost, findsOneWidget);
    AnimatedOpacity fade() => tester.widget<AnimatedOpacity>(
      find.descendant(
        of: fadeHost,
        matching: find.byKey(const ValueKey('scroll-edge-fade')),
      ),
    );

    // 180 bubbles = 30 rows, 4 visible: there is more below, so the cue is on
    // and it is the bottom 12 px of the viewport.
    expect(fade().opacity, 1);
    final band = tester.getRect(
      find.descendant(
        of: fadeHost,
        matching: find.byKey(const ValueKey('scroll-edge-fade')),
      ),
    );
    final viewport = tester.getRect(
      find.byKey(const ValueKey('omr-palette-grid')),
    );
    expect(band.height, 12);
    expect(band.bottom, viewport.bottom);

    // Scrolling the palette itself (not the page) to its end hides the cue.
    final palette = find.descendant(
      of: find.byKey(const ValueKey('omr-palette-grid')),
      matching: find.byType(SingleChildScrollView),
    );
    await tester.drag(palette, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(fade().opacity, 0);

    // Back up a little: more content below again, so the cue returns.
    await tester.drag(palette, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(fade().opacity, 1);
  });

  testWidgets('attempt page fade marks the clipped question card', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());
    await tester.pumpAndSettle();

    final fadeHost = find.byKey(const ValueKey('omr-attempt-page-fade'));
    expect(fadeHost, findsOneWidget);
    // The palette's fade nests inside the page list too: the first match in
    // tree order is the page's own.
    AnimatedOpacity fade() => tester.widget<AnimatedOpacity>(
      find
          .descendant(
            of: fadeHost,
            matching: find.byKey(const ValueKey('scroll-edge-fade')),
          )
          .first,
    );

    // The question card is taller than the viewport at rest, so its footer
    // pills are clipped: the cue must be on rather than leaving an
    // open-bottomed card.
    expect(fade().opacity, 1);

    // Jump the page's own scrollable (first in tree order) to its end: the
    // cue clears.
    final pageScrollable = tester.state<ScrollableState>(
      find.descendant(of: fadeHost, matching: find.byType(Scrollable)).first,
    );
    pageScrollable.position.jumpTo(pageScrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(fade().opacity, 0);
  });

  testWidgets('palette advertises its hidden rows with a scrollbar thumb', (
    tester,
  ) async {
    await pumpAttempt(tester, loadFixture());
    await tester.pumpAndSettle();

    final scrollbar = tester.widget<Scrollbar>(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-grid')),
        matching: find.byType(Scrollbar),
      ),
    );
    // 4 of 30 rows are visible: the thumb must be persistent, not
    // appearing only while a drag is in flight.
    expect(scrollbar.thumbVisibility, isTrue);
  });

  testWidgets('palette bottom fade stays hidden when every bubble fits', (
    tester,
  ) async {
    await pumpAttempt(
      tester,
      const PaperImport(
        paperId: 'one-question',
        sourceLabel: 'One question',
        examConfig: ExamConfigs.neet,
        sittingLabel: 'One',
        durationMin: 60,
        questions: <PaperQuestion>[
          PaperQuestion(
            correctKey: 0,
            syllabusItemId: 'phy-01-units-and-measurements',
            stemText: 'Only question',
            options: <String>['A', 'B', 'C', 'D'],
          ),
        ],
        marks: Marks.standard,
      ),
    );
    await tester.pumpAndSettle();

    final fade = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byKey(const ValueKey('omr-palette-fade')),
        matching: find.byKey(const ValueKey('scroll-edge-fade')),
      ),
    );
    expect(fade.opacity, 0);
  });

  testWidgets('Previous side is muted only when disabled', (tester) async {
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await pumpAttempt(tester, loadFixture(), theme: theme);
      final themeSide = theme.outlinedButtonTheme.style!.side!;

      OutlinedButton previous() =>
          tester.widget<OutlinedButton>(find.byKey(const ValueKey('omr-prev')));

      // Question 1: Previous is disabled. Its side keeps the 2 px width but
      // is the muted M3 disabled outline, not the enabled #AEB0B8/#55555F.
      expect(previous().onPressed, isNull);
      final disabledSide = previous().style!.side!.resolve({
        WidgetState.disabled,
      })!;
      final enabledSide = previous().style!.side!.resolve(<WidgetState>{})!;
      expect(disabledSide.width, 2);
      expect(enabledSide, themeSide.resolve(<WidgetState>{}));
      expect(disabledSide.color, isNot(enabledSide.color));
      // The same outlined-action style covers Clear (disabled until an
      // answer exists) and leaves Mark (always enabled) on the theme side.
      final clearSide = tester
          .widget<OutlinedButton>(find.byKey(const ValueKey('omr-clear')))
          .style!
          .side!
          .resolve({WidgetState.disabled})!;
      expect(clearSide, disabledSide);
      final markStyle = tester
          .widget<OutlinedButton>(find.byKey(const ValueKey('omr-mark')))
          .style!;
      // Mark sets no local side: it inherits the theme's (null local side
      // resolves through the theme at paint time).
      final markSide =
          markStyle.side?.resolve(<WidgetState>{}) ??
          themeSide.resolve(<WidgetState>{});
      expect(markSide, themeSide.resolve(<WidgetState>{}));
      // Muted means closer to the page once composited (the token is
      // translucent by design).
      expect(
        _contrast(
          Color.alphaBlend(disabledSide.color, theme.colorScheme.surface),
          theme.colorScheme.surface,
        ),
        lessThan(_contrast(enabledSide.color, theme.colorScheme.surface)),
      );

      // Question 2: Previous is enabled and resolves the untouched theme side.
      await tapKey(tester, const ValueKey('omr-next'));
      expect(previous().onPressed, isNotNull);
      expect(
        previous().style!.side!.resolve(<WidgetState>{}),
        themeSide.resolve(<WidgetState>{}),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });
}

/// WCAG 2.x contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
