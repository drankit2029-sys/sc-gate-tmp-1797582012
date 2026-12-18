// Widget tests for the JEE CBT (M5b): import the 75-question fixture, answer
// one MCQ and one Section-B integer through the keypad, submit, see the exact
// 8 / 300 score and verify the persisted jee-main attempt row. Timers are
// disabled with tickInterval zero so pumpAndSettle settles.

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/omr/jee_cbt_screen.dart';
import 'package:study_companion/feature/omr/jee_palette_card.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  PaperImport loadFixture(String path) {
    final body = File(path).readAsStringSync();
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

  /// One multi-key MCQ (A and C) and one Section-B integer.
  PaperImport multiJeePaper() => PaperImport(
    paperId: 'jee-multi',
    sourceLabel: 'JEE Multi',
    examConfig: ExamConfigs.jeeMain,
    sittingLabel: 'Session 1',
    durationMin: 60,
    marks: Marks.standard,
    questions: <PaperQuestion>[
      PaperQuestion(
        stemText: 'Multi MCQ',
        options: const <String>['A', 'B', 'C', 'D'],
        correctKey: 0,
        extraCorrectKeys: const <int>[2],
        syllabusItemId: 'phy-04-laws-of-motion',
      ),
      PaperQuestion(
        stemText: 'Integer',
        correctKey: 5,
        syllabusItemId: 'math-01-sets-and-relations',
      ),
    ],
  );

  Future<void> tapKey(WidgetTester tester, Key key) async {
    final finder = find.byKey(key);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  String numericValue(WidgetTester tester) {
    final text = tester.widget<Text>(
      find.byKey(const ValueKey('jee-numeric-value')),
    );
    return text.data ?? '';
  }

  testWidgets('MCQ + keypad numeric grade to 8 / 300 and save the attempt', (
    tester,
  ) async {
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Question 1 of 75'), findsOneWidget);
    expect(find.byKey(const ValueKey('jee-timer')), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Section A · MCQ'), findsOneWidget);

    // Q1 is an MCQ whose key is option A (index 0).
    await tapKey(tester, const ValueKey('jee-option-0-0'));

    // Q61 is the first Section-B integer question (key 0).
    await tapKey(tester, const ValueKey('jee-palette-60'));
    // Jumping from the palette leaves the list scrolled past the question
    // card (it is the first list item), so bring the header back into view
    // before asserting the switch.
    await tester.scrollUntilVisible(
      find.text('Question 61 of 75'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Question 61 of 75'), findsOneWidget);
    expect(find.text('Section B · Integer'), findsOneWidget);

    // Keypad: append, backspace, then the correct zero.
    await tapKey(tester, const ValueKey('jee-key-1'));
    expect(numericValue(tester), '1');
    await tapKey(tester, const ValueKey('jee-key-backspace'));
    expect(numericValue(tester), 'Enter an integer with the keypad');
    await tapKey(tester, const ValueKey('jee-key-0'));
    expect(numericValue(tester), '0');

    // Every keypad target is at least 48dp tall.
    expect(
      tester.getSize(find.byKey(const ValueKey('jee-key-5'))).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.byKey(const ValueKey('jee-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('jee-submit-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('omr-result-score')), findsOneWidget);
    expect(find.text('8 / 300'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('omr-raw-score-disclaimer')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('omr-question-review')), findsOneWidget);

    final rows = await db.select(db.attempts).get();
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(row.examConfig, 'jee-main');
    expect(row.kind, 'in-app');
    expect(row.sourceLabel, 'Fixture JEE Main Mock');
    expect(row.rawScore, 8);
    expect(row.maxScore, 300);
    expect(row.durationMin, 180);
    expect(row.windowMin, isNull);
    final results = jsonDecode(row.resultsJson!) as Map<String, dynamic>;
    expect(results['raw_score'], 8);
    expect(results['max_score'], 300);
    expect(results['dropped_awarded'], 0);
    expect((results['per_question'] as List<dynamic>).length, 75);
  });

  testWidgets('a multi-key JEE MCQ toggles options and saves the set', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: JeeCbtScreen(
          paper: multiJeePaper(),
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    await tapKey(tester, const ValueKey('jee-option-0-0'));
    await tapKey(tester, const ValueKey('jee-option-0-2'));

    AnimatedContainer tile(int option) => tester.widget<AnimatedContainer>(
      find
          .ancestor(
            of: find.byKey(ValueKey('jee-option-0-$option')),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    final scheme = Theme.of(
      tester.element(find.byKey(const ValueKey('jee-option-0-0'))),
    ).colorScheme;
    // Both selected tiles keep the identity fill; the untouched one does not.
    for (final option in <int>[0, 2]) {
      expect(
        (tile(option).decoration! as BoxDecoration).color,
        scheme.primaryContainer,
      );
    }
    expect(
      (tile(1).decoration! as BoxDecoration).color,
      scheme.surfaceContainerHighest,
    );

    await tester.tap(find.byKey(const ValueKey('jee-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('jee-submit-confirm')));
    await tester.pumpAndSettle();

    final row = (await db.select(db.attempts).get()).single;
    expect(row.rawScore, 4);
    final results = jsonDecode(row.resultsJson!) as Map<String, dynamic>;
    final question =
        (results['per_question'] as List<dynamic>).first
            as Map<String, dynamic>;
    expect(question['given_keys'], <int>[0, 2]);
    expect(question['expected_keys'], <int>[0, 2]);
    expect(question['correct'], isTrue);
  });

  testWidgets('the JEE result can send wrong answers to the Vault', (
    tester,
  ) async {
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    // Q1's key is A; answering B makes exactly one question wrong.
    await tapKey(tester, const ValueKey('jee-option-0-1'));

    await tester.tap(find.byKey(const ValueKey('jee-submit')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('jee-submit-confirm')));
    await tester.pumpAndSettle();

    // Same bulk action as the NEET result: one cause dialog, then cards.
    // The button lives below the fold of the result ListView.
    final add = find.byKey(const ValueKey('omr-add-wrongs'));
    await tester.scrollUntilVisible(add, 200);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('attempt-cause-A')));
    await tester.pumpAndSettle();

    expect(await db.select(db.cards).get(), isNotEmpty);
  });

  testWidgets('nested-tone text stays AA in dark mode', (tester) async {
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        theme: appDarkTheme(),
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    // Timer bar on surfaceContainerHighest: the scheme's onSurface role is
    // AA on the shipped tones (#C4BFD2 light / #64666E dark).
    final scheme = Theme.of(
      tester.element(find.byKey(const ValueKey('jee-timer'))),
    ).colorScheme;
    final timer = tester.widget<Text>(find.byKey(const ValueKey('jee-timer')));
    expect(timer.style?.color, scheme.onSurface);

    // Unselected option tile body on the same tone (read before scrolling:
    // the question card is the first child and onstage at first pump).
    final option = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('jee-option-0-0')),
        matching: find.text('Option A'),
      ),
    );
    expect(option.style?.color, scheme.onSurface);

    // Not-visited palette bubble label on the same tone. The palette sits
    // below the question card, so it starts offstage in the sliver cache;
    // finders skip offstage children, so scroll it into view first.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('jee-palette-1')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    final bubble = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('jee-palette-1')),
        matching: find.byType(Text),
      ),
    );
    expect(bubble.style?.color, scheme.onSurface);

    // Every palette state carries the 2 px control outline (the NEET palette
    // uses the same side): the not-visited fill is the nested tone, only
    // 1.70:1 dark / 1.72:1 light against the card, and the outline is
    // 4.93 / 6.55 there. Keeping it in every state keeps the fill geometry
    // identical whatever the state.
    final bubbleBox = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.byKey(const ValueKey('jee-palette-1')),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final bubbleDecoration = bubbleBox.decoration! as BoxDecoration;
    final bubbleSide = (bubbleDecoration.border! as Border).top;
    expect(bubbleSide.color, scheme.outline);
    expect(bubbleSide.width, 2);
    expect(
      _contrast(bubbleSide.color, scheme.surfaceContainerLow),
      greaterThanOrEqualTo(3.0),
    );
  });

  testWidgets('stem out-ranks option labels without moving their boxes', (
    tester,
  ) async {
    // Tall surface: the whole question card stays built.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    // Same hierarchy rule as the NEET card: 16 sp stem at w600 over 16 sp
    // bodyLarge option labels at w400.
    final stem = tester.widget<Text>(find.byKey(const ValueKey('jee-stem')));
    expect(stem.style?.fontSize, 16);
    expect(stem.style?.fontWeight, FontWeight.w600);

    final optionLabel = tester.widget<Text>(find.text('Option A'));
    expect(optionLabel.style?.fontSize, 16);
    expect(optionLabel.style?.fontWeight, FontWeight.w400);

    // The option boxes are untouched: every row keeps the 56 px row height
    // and the card content rail.
    final cardRect = tester.getRect(
      find.ancestor(
        of: find.byKey(const ValueKey('jee-option-0-0')),
        matching: find.byType(Card),
      ),
    );
    final sizes = <Size>[];
    for (var option = 0; option < 4; option++) {
      final box = tester.getRect(
        find
            .ancestor(
              of: find.byKey(ValueKey('jee-option-0-$option')),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(box.left - cardRect.left, FeatureMetrics.cardPadding);
      expect(cardRect.right - box.right, FeatureMetrics.cardPadding);
      sizes.add(box.size);
    }
    expect(sizes.toSet(), hasLength(1));
    expect(sizes.first.height, FeatureMetrics.omrOptionRowHeight);
    expect(sizes.first.width, cardRect.width - 2 * FeatureMetrics.cardPadding);

    // Round-55: the letter disc carries the same 2 px scheme.outline ring as
    // the NEET option avatar; the ring box is 32 px, inside the 56 px row.
    final scheme = Theme.of(
      tester.element(find.byKey(const ValueKey('jee-option-0-0'))),
    ).colorScheme;
    final ringFinder = find.byKey(const ValueKey('jee-option-avatar-ring-0-0'));
    final ringDecoration =
        tester.widget<Container>(ringFinder).decoration! as BoxDecoration;
    expect(ringDecoration.shape, BoxShape.circle);
    final ringSide = (ringDecoration.border! as Border).top;
    expect(ringSide.width, 2);
    expect(ringSide.color, scheme.outline);
    expect(tester.getSize(ringFinder), const Size(32, 32));
    final rowBox = tester.widget<AnimatedContainer>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('jee-option-0-0')),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    final rowFill = (rowBox.decoration! as BoxDecoration).color!;
    expect(_contrast(ringSide.color, rowFill), greaterThanOrEqualTo(3.0));
    final avatarFinder = find.descendant(
      of: ringFinder,
      matching: find.byType(CircleAvatar),
    );
    final avatar = tester.widget<CircleAvatar>(avatarFinder);
    expect(avatar.radius, 14);
    expect(tester.getSize(avatarFinder), const Size(28, 28));
    final numeral = tester.widget<Text>(
      find.descendant(of: avatarFinder, matching: find.byType(Text)),
    );
    expect(numeral.style!.color, scheme.onSurface);
    expect(
      _contrast(numeral.style!.color!, avatar.backgroundColor!),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('landing copy offers NEET OMR and JEE CBT; only JEE branches', (
    tester,
  ) async {
    final jee = loadFixture('test/fixtures/jee75_fixture.json');
    final neet = loadFixture('test/fixtures/neet180_fixture.json');

    expect(opensJeeCbt(jee), isTrue);
    expect(opensJeeCbt(neet), isFalse);

    await tester.pumpWidget(
      MaterialApp(
        home: OmrScreen(
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          cards: CardRepository(db),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Import a practice paper'), findsOneWidget);
    expect(find.textContaining('NEET papers'), findsOneWidget);
    expect(find.textContaining('JEE Main papers'), findsOneWidget);
    // The landing controls sit on an elevated surface, not the raw page.
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('omr-import')),
        matching: find.byType(Card),
      ),
      findsOneWidget,
    );
  });

  test('subject derives only from known syllabus prefixes', () {
    expect(jeeSubjectFor('phy-01-units-and-measurements'), JeeSubject.physics);
    expect(jeeSubjectFor('chem-01-some-basic-concepts'), JeeSubject.chemistry);
    expect(jeeSubjectFor('math-01-sets'), JeeSubject.mathematics);
    // Unknown or absent ids are never guessed into a subject.
    expect(jeeSubjectFor('bio-01'), JeeSubject.general);
    expect(jeeSubjectFor(''), JeeSubject.general);
  });

  testWidgets('palette bubbles carry check/flag markers in both themes', (
    tester,
  ) async {
    // Round-61: same census as the NEET palette - the 11 px check had no
    // full-coverage core, so it is 13 px and both themes assert it.
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      final paper = loadFixture('test/fixtures/jee75_fixture.json');
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: JeeCbtScreen(
            paper: paper,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
          ),
        ),
      );
      await tester.pump();

      await tapKey(tester, const ValueKey('jee-option-0-0'));
      final bubble = find.byKey(const ValueKey('jee-palette-0'));
      await tester.scrollUntilVisible(
        bubble,
        100,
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
      expect(checkIcon.color, scheme.onPrimaryContainer);
      expect(
        _contrast(checkIcon.color!, scheme.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      final bubbleRect = tester.getRect(bubble);
      final checkRect = tester.getRect(check);
      expect(checkRect.size, const Size(13, 13));
      expect(bubbleRect.contains(checkRect.topLeft), isTrue);
      expect(bubbleRect.contains(checkRect.bottomRight), isTrue);

      await tapKey(tester, const ValueKey('jee-mark'));
      await tester.scrollUntilVisible(
        bubble,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      // Answered and marked share one collapsed dark fill; the check plus flag
      // keep the two states distinguishable without colour.
      expect(
        find.descendant(of: bubble, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bubble, matching: find.byIcon(Icons.flag)),
        findsOneWidget,
      );
      expect(tester.widget<Icon>(check).color, scheme.onSecondaryContainer);

      // Unmount before the next iteration closes the database.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });

  testWidgets('an unfinished CBT resumes its index and answers', (
    tester,
  ) async {
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    Future<void> open() async {
      await tester.pumpWidget(
        MaterialApp(
          home: JeeCbtScreen(
            paper: paper,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> leave() async {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }

    await open();
    expect(find.text('Resume this attempt?'), findsNothing);

    await tapKey(tester, const ValueKey('jee-option-0-0')); // Q1 answered
    await tapKey(tester, const ValueKey('jee-palette-2')); // jump to Q3
    await leave();

    await open();
    await tester.pumpAndSettle();
    expect(find.text('Resume this attempt?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('jee-draft-resume')));
    await tester.pumpAndSettle();

    expect(find.text('Question 3 of 75'), findsOneWidget);
    // The palette sits below the question in a lazy list: bring it into view
    // before asserting the restored answered marker.
    final bubble = find.byKey(const ValueKey('jee-palette-0'));
    await tester.scrollUntilVisible(
      bubble,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: bubble, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );

    await leave();
  });

  testWidgets('current-question ring is separated from the bubble fill', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    final bubbleFinder = find.byKey(const ValueKey('jee-palette-0'));
    await tester.ensureVisible(bubbleFinder);
    await tester.pump();
    final bubble = tester.getRect(bubbleFinder);
    final ring = tester.getRect(
      find.byKey(const ValueKey('jee-palette-ring-0')),
    );
    final room =
        FeatureMetrics.omrPaletteRing + FeatureMetrics.omrPaletteRingGap;
    // The keyed bubble is the content box inside the 2 px control side, and
    // the ring sits one ring+gap outside the OUTER bubble box.
    const side = 2.0;
    expect(
      ring.size,
      Size(
        bubble.width + side * 2 + room * 2,
        bubble.height + side * 2 + room * 2,
      ),
    );
    // Card-coloured gap between the fill and the ring's inner edge.
    expect(
      ring.left + FeatureMetrics.omrPaletteRing,
      bubble.left - side - FeatureMetrics.omrPaletteRingGap,
    );
    expect(
      ring.top + FeatureMetrics.omrPaletteRing,
      bubble.top - side - FeatureMetrics.omrPaletteRingGap,
    );
    // Whole-pixel ring: the wrap reserves the odd content pixel so its width
    // is even and the centred row starts on a whole pixel (a half-pixel
    // offset paints one exact column plus two 50 % AA columns).
    final wrapRect = tester.getRect(
      find.byKey(const ValueKey('jee-palette-wrap')),
    );
    expect(wrapRect.width % 2, 0);
    expect(ring.left, ring.left.roundToDouble());
  });

  testWidgets('palette numeral is 14sp w700 and fits the 44px fill', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    await tester.pumpWidget(
      MaterialApp(
        home: JeeCbtScreen(
          paper: paper,
          attempts: AttemptRepository(db),
          settings: SettingsRepository(db),
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pump();

    // 75 is the largest index in this paper.
    final bubble = find.byKey(const ValueKey('jee-palette-74'));
    await tester.ensureVisible(bubble);
    await tester.pump();
    final numeralFinder = find.descendant(
      of: bubble,
      matching: find.byType(Text),
    );
    final numeral = tester.widget<Text>(numeralFinder);
    expect(numeral.style?.fontSize, 14);
    expect(numeral.style?.fontWeight, FontWeight.w700);

    // The keyed InkWell is the content box inside the 2 px side: the fill
    // stays 44 x 44 whatever the glyph size.
    final fill = tester.getRect(bubble);
    expect(fill.size, const Size(44, 44));
    final glyph = tester.getRect(numeralFinder);
    expect(glyph.width, lessThanOrEqualTo(fill.width));
    expect(glyph.height, lessThanOrEqualTo(fill.height));
  });

  testWidgets('palette legend keys are bounded in both themes', (tester) async {
    // Tall surface: the whole palette card stays built, so no key is disposed
    // between the theme passes.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: JeeCbtScreen(
            paper: paper,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
          ),
        ),
      );
      // MaterialApp animates theme changes (~200ms): settle so the second
      // pass reads the dark palette, not the light one's tail frame.
      await tester.pumpAndSettle();

      final scheme = theme.colorScheme;
      final card = theme.cardTheme.color ?? scheme.surfaceContainer;
      await tester.ensureVisible(
        find.byKey(const ValueKey('omr-legend-answered')),
      );
      await tester.pump();

      // Every key carries the bubbles' 2 px control side, so the boundary
      // exists even for a fill that is a calm step on the card.
      const slugs = <String>[
        'answered',
        'not-answered',
        'not-visited',
        'marked',
        'answered-&-marked',
      ];
      for (final slug in slugs) {
        final swatch = tester.widget<Container>(
          find.byKey(ValueKey('omr-legend-swatch-$slug')),
        );
        final side =
            ((swatch.decoration! as BoxDecoration).border! as Border).top;
        expect(side.color, scheme.outline, reason: slug);
        expect(side.width, 2, reason: slug);
        expect(
          _contrast(side.color, card),
          greaterThanOrEqualTo(3.0),
          reason: slug,
        );

        // The marker is a label on the card: onSurface, never the
        // on-container ink that is only legible on its own fill.
        for (final marker in tester.widgetList<Icon>(
          find.descendant(
            of: find.byKey(ValueKey('omr-legend-$slug')),
            matching: find.byType(Icon),
          ),
        )) {
          expect(marker.color, scheme.onSurface, reason: slug);
          expect(
            _contrast(marker.color!, card),
            greaterThanOrEqualTo(4.5),
            reason: slug,
          );
        }
      }
    }
  });

  testWidgets('timer band keeps only the bottom 3:1 rule', (tester) async {
    final paper = loadFixture('test/fixtures/jee75_fixture.json');
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: JeeCbtScreen(
            paper: paper,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
          ),
        ),
      );
      // MaterialApp animates theme changes: settle so the second pass reads
      // the dark decoration, not the light one's tail frame.
      await tester.pumpAndSettle();

      final headerFinder = find.byKey(const ValueKey('jee-timer-header'));
      final header = tester.widget<AnimatedContainer>(headerFinder);
      final decoration = header.decoration! as BoxDecoration;
      expect(decoration.color, theme.colorScheme.surfaceContainerHighest);
      // Round-59: only the bottom seam keeps the outlineVariant rule - the
      // AppBar's 1 px bottom rule is the shared top edge, so a second rule
      // would stack into a 3 px seam.
      final border = decoration.border! as Border;
      expect(border.top, BorderSide.none);
      expect(border.top.width, 0);
      final rule = border.bottom;
      expect(rule.width, 2);
      expect(rule.color, theme.colorScheme.outlineVariant);
      expect(
        _contrast(rule.color, theme.colorScheme.surface),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        tester.getRect(headerFinder).top,
        tester.getRect(find.byType(AppBar)).bottom,
      );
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
