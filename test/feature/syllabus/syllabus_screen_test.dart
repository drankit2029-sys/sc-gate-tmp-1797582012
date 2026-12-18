/// Widget tests for the syllabus checklist against the real 106-item asset.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/core/lesson/lesson.dart';
import 'package:study_companion/feature/syllabus/lesson_screen.dart';
import 'package:study_companion/feature/syllabus/syllabus_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

Future<SyllabusSeed> _realSeed() async =>
    SyllabusSeed.parse(File('assets/syllabus_seed.json').readAsStringSync());

Future<LessonPack> _realLessons() async => LessonPack.fromJson(
  jsonDecode(File('assets/lessons/lessons_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

Future<void> _pumpSyllabus(
  WidgetTester tester,
  AppDatabase db, {
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? ThemeData(useMaterial3: true),
      home: SyllabusScreen(
        progress: ProgressRepository(db),
        loadSeed: _realSeed,
        loadLessons: _realLessons,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// WCAG 2.x contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Tears the tree down inside the test so drift's stream-cleanup timer fires
/// before the framework's pending-timer invariant runs.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

String? _stageText(WidgetTester tester, String itemId) => tester
    .widget<Text>(find.byKey(ValueKey('syllabus-item-stage-$itemId')))
    .data;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('renders the real seed grouped by subject and shows progress', (
    tester,
  ) async {
    await ProgressRepository(db).setStage('phy-01-units-and-measurements', 6);
    await ProgressRepository(db).setStage('bio-01-the-living-world', 3);
    await _pumpSyllabus(tester, db);

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('syllabus-overall-progress')))
          .data,
      '1/106 chapters',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('syllabus-subject-progress-Physics')),
          )
          .data,
      'Physics 1/28',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('syllabus-subject-progress-Biology')),
          )
          .data,
      'Biology 0/32',
    );

    // Physics is the first group: its header and first chapter are on screen.
    expect(
      find.byKey(const ValueKey('syllabus-subject-Physics')),
      findsOneWidget,
    );
    expect(find.text('Units and Measurements'), findsOneWidget);
    expect(_stageText(tester, 'phy-01-units-and-measurements'), '6/6');

    // Filtering to Mathematics regroups the list without leaving the screen.
    final mathematics = find.byKey(
      const ValueKey('syllabus-subject-filter-Mathematics'),
    );
    // The filter row scrolls horizontally: bring the chip onstage before
    // tapping instead of assuming it fits the test viewport.
    await tester.ensureVisible(mathematics);
    await tester.pumpAndSettle();
    await tester.tap(mathematics);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('syllabus-subject-Mathematics')),
      findsOneWidget,
    );
    expect(find.text('Sets'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('row tap advances a stage and long-press sets one, persisted', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);
    const itemId = 'phy-01-units-and-measurements';
    final row = find.byKey(ValueKey('syllabus-item-$itemId'));

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(_stageText(tester, itemId), '1/6');
    expect((await db.select(db.progress).getSingle()).stageIndex, 1);

    // A row tap rewrites persisted progress: Undo puts it back.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(_stageText(tester, itemId), '0/6');
    expect((await db.select(db.progress).getSingle()).stageIndex, 0);
    // Advance again so the rest of the test starts from the same state.
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect((await db.select(db.progress).getSingle()).stageIndex, 1);

    await tester.longPress(row);
    await tester.pumpAndSettle();
    final stageOption = find.byKey(const ValueKey('syllabus-stage-option-4'));
    await tester.ensureVisible(stageOption);
    await tester.pumpAndSettle();
    await tester.tap(stageOption);
    await tester.pumpAndSettle();
    expect(_stageText(tester, itemId), '4/6');
    expect((await db.select(db.progress).getSingle()).stageIndex, 4);

    // Expanding shows the six app-internal stage checkboxes.
    await tester.tap(find.byKey(ValueKey('syllabus-expand-$itemId')));
    await tester.pumpAndSettle();
    for (var index = 0; index < 6; index++) {
      expect(
        find.byKey(ValueKey('syllabus-stage-$itemId-$index')),
        findsOneWidget,
      );
    }

    // Ticking an unchecked stage checkbox writes that stage too.
    await tester.tap(find.byKey(ValueKey('syllabus-stage-$itemId-4')));
    await tester.pumpAndSettle();
    expect(_stageText(tester, itemId), '5/6');
    expect((await db.select(db.progress).getSingle()).stageIndex, 5);

    await _unmount(tester);
  });

  testWidgets('subject and exam filters narrow the list', (tester) async {
    await _pumpSyllabus(tester, db);

    Future<void> tapFilter(String key) async {
      final finder = find.byKey(ValueKey(key));
      // Both filter rows scroll horizontally; bring each chip onstage first.
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapFilter('syllabus-exam-NEET');

    // Mathematics is JEE-only, so NEET + Mathematics matches nothing.
    await tapFilter('syllabus-subject-filter-Mathematics');
    expect(find.text('No syllabus items match these filters.'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('syllabus-subject-Physics')),
      findsOneWidget,
    );

    // JEE includes Mathematics again.
    await tapFilter('syllabus-exam-JEE');
    await tapFilter('syllabus-subject-filter-Mathematics');
    expect(
      find.byKey(const ValueKey('syllabus-subject-Mathematics')),
      findsOneWidget,
    );

    await _unmount(tester);
  });

  testWidgets('filter chips meet the 48dp tap target', (tester) async {
    await _pumpSyllabus(tester, db);

    for (final key in <String>[
      'syllabus-subject-all',
      'syllabus-subject-filter-Physics',
      'syllabus-exam-all',
      'syllabus-exam-NEET',
    ]) {
      expect(
        tester.getSize(find.byKey(ValueKey(key))).height,
        greaterThanOrEqualTo(48),
        reason: key,
      );
      // The painted chip grows with the label padding, not just the
      // invisible Material tap target. Compare the full insets: the
      // `EdgeInsets.vertical` getter returns top + bottom (12), not per-side.
      expect(
        tester.widget<ChoiceChip>(find.byKey(ValueKey(key))).labelPadding,
        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        reason: key,
      );
    }

    await _unmount(tester);
  });

  testWidgets(
    'filter rows fade their trailing edge until scrolled to the end',
    (tester) async {
      // Narrow surface: both chip rows are wider than the viewport. The 411
      // golden shows the same state for the subject row (row 1: its last chip
      // continues under the 12 dp fade to the x410 edge, no right side at
      // x399); the exam row below fits there (right side x351) and its fade
      // stays at 0. At 320 both rows overflow.
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpSyllabus(tester, db);

      AnimatedOpacity fadeOf(String rowKey) => tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byKey(ValueKey(rowKey)),
          matching: find.byKey(const ValueKey('scroll-edge-fade')),
        ),
      );

      const subjectRow = 'syllabus-subject-filter-fade';
      const examRow = 'syllabus-exam-filter-fade';
      for (final row in <String>[subjectRow, examRow]) {
        expect(fadeOf(row).opacity, 1, reason: row);
      }

      // Scrolling one row to its end retires only that row's fade: the
      // affordance tracks the row's own extentAfter, not a global flag.
      await tester.drag(
        find.byKey(const ValueKey(examRow)),
        const Offset(-2000, 0),
      );
      await tester.pumpAndSettle();
      expect(fadeOf(examRow).opacity, 0);
      expect(fadeOf(subjectRow).opacity, 1);

      await _unmount(tester);
    },
  );

  testWidgets('filter chip rows keep symmetric 16dp scroll padding', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);

    // The x410 cut in the golden is the viewport clipping a horizontal
    // scroller, not a missing right margin: both rows carry the same 16 dp
    // padding on each side, inside the scroll extent, so the trailing inset
    // is simply off-screen at offset 0.
    final rows = tester
        .widgetList<SingleChildScrollView>(
          find.byWidgetPredicate(
            (widget) =>
                widget is SingleChildScrollView &&
                widget.scrollDirection == Axis.horizontal,
          ),
        )
        .toList();
    expect(rows, hasLength(2));
    for (final row in rows) {
      final padding = row.padding! as EdgeInsets;
      expect(padding.left, 16);
      expect(padding.right, 16);
    }

    await _unmount(tester);
  });

  testWidgets('filter chip rows keep the 8 dp vertical rhythm', (tester) async {
    await _pumpSyllabus(tester, db);

    // Round-56 census (both themes): the two chip rows were 4 px apart
    // The 8 px lives in the exam scroller's top scroll-padding, so the fade
    // BOXES are adjacent (gap 0) and the painted CHIPS carry the rhythm:
    // chip outer-box to chip outer-box must be exactly [controlGap].
    final subjectChip = tester.getRect(
      find.byKey(const ValueKey('syllabus-subject-all')),
    );
    final examChip = tester.getRect(
      find.byKey(const ValueKey('syllabus-exam-all')),
    );
    expect(examChip.top - subjectChip.bottom, FeatureMetrics.controlGap);

    await _unmount(tester);
  });

  testWidgets('header stack is compressed to the tightened tokens', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);

    // Round-61: the header used 222 golden rows (ring + title + helper + two
    // subject-progress runs + two chip rows). The ring is not the height
    // driver (the text column is), so the 20 px saving is the gap budget:
    // header top 8 (was 12), bottom 0 (was 4), title/helper 0 (was 2),
    // helper/wrap 4 (was 6), subject top 0 (was 4), exam bottom 4 (was 8).
    final headerFinder = find.byKey(const ValueKey('syllabus-header'));
    final header = tester.widget<Padding>(headerFinder);
    final headerRect = tester.getRect(headerFinder);
    final rowRect = tester.getRect(
      find.byKey(const ValueKey('syllabus-header-row')),
    );
    expect(header.padding, const EdgeInsets.fromLTRB(16, 8, 16, 0));
    expect(headerRect.height, moreOrLessEquals(8 + rowRect.height));
    // The old ring-only floor on this surface was 12 + 64 + 4 = 80; the new
    // budget is 8 + the row, so even a text column taller than the ring
    // stays under it.
    expect(headerRect.height, lessThan(80));

    // The ring is 56 (was 64) and still fits the row; its hole keeps the %
    // label (the arc/label contrast assertions are in the ring test).
    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size(56, 56),
    );
    expect(rowRect.height, greaterThanOrEqualTo(56));

    // The first chip row starts on the header's bottom edge: the subject
    // scroller's top inset is 0.
    final subjectChip = tester.getRect(
      find.byKey(const ValueKey('syllabus-subject-all')),
    );
    expect(subjectChip.top, moreOrLessEquals(headerRect.bottom));

    // The exam row keeps the 8 px control gap above it and sits 4 above the
    // page rule (was 8).
    final examChip = tester.getRect(
      find.byKey(const ValueKey('syllabus-exam-all')),
    );
    expect(examChip.top - subjectChip.bottom, FeatureMetrics.controlGap);
    final divider = tester.getRect(find.byType(Divider).first);
    expect(divider.top - examChip.bottom, 4);

    await _unmount(tester);
  });

  testWidgets('selected filter differs by fill, checkmark and weight', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);

    ChoiceChip chip(String key) =>
        tester.widget<ChoiceChip>(find.byKey(ValueKey(key)));
    final scheme = Theme.of(
      tester.element(find.byKey(const ValueKey('syllabus-subject-all'))),
    ).colorScheme;

    expect(chip('syllabus-subject-all').selected, isTrue);
    expect(
      chip('syllabus-subject-all').labelStyle?.fontWeight,
      FontWeight.w600,
    );
    expect(
      chip('syllabus-subject-all').labelStyle?.color,
      scheme.onSecondaryContainer,
    );
    expect(
      chip('syllabus-subject-all').selectedColor,
      scheme.secondaryContainer,
    );
    expect(
      chip('syllabus-subject-all').checkmarkColor,
      scheme.onSecondaryContainer,
    );
    // The chip side is theme-owned, not overridden by the widget.
    expect(chip('syllabus-subject-all').side, isNull);

    expect(chip('syllabus-subject-filter-Physics').selected, isFalse);
    expect(
      chip('syllabus-subject-filter-Physics').labelStyle?.fontWeight,
      FontWeight.normal,
    );
    expect(
      chip('syllabus-subject-filter-Physics').labelStyle?.color,
      scheme.onSurface,
    );
    expect(
      chip('syllabus-subject-filter-Physics').backgroundColor,
      scheme.surfaceContainerLow,
    );
    expect(chip('syllabus-subject-filter-Physics').side, isNull);

    // The two states must differ measurably, not just by a 1px outline.
    expect(
      chip('syllabus-subject-all').selectedColor,
      isNot(chip('syllabus-subject-filter-Physics').backgroundColor),
    );

    await tester.tap(
      find.byKey(const ValueKey('syllabus-subject-filter-Physics')),
    );
    await tester.pumpAndSettle();

    expect(chip('syllabus-subject-all').selected, isFalse);
    expect(
      chip('syllabus-subject-all').labelStyle?.fontWeight,
      FontWeight.normal,
    );
    expect(chip('syllabus-subject-filter-Physics').selected, isTrue);
    expect(
      chip('syllabus-subject-filter-Physics').labelStyle?.fontWeight,
      FontWeight.w600,
    );

    await _unmount(tester);
  });

  testWidgets('expanded stage checkboxes reserve a 48dp tap target', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);
    const itemId = 'phy-01-units-and-measurements';

    await tester.tap(find.byKey(ValueKey('syllabus-expand-$itemId')));
    await tester.pumpAndSettle();

    for (var index = 0; index < 6; index++) {
      expect(
        tester
            .getSize(find.byKey(ValueKey('syllabus-stage-$itemId-$index')))
            .height,
        greaterThanOrEqualTo(48),
        reason: 'stage $index',
      );
    }

    await _unmount(tester);
  });

  testWidgets('progress ring track clears the page and stays under the arc', (
    tester,
  ) async {
    // The shipped light theme: page #CEC9D9, arc primary #495386.
    await _pumpSyllabus(tester, db, theme: appLightTheme());

    // The dark critic's #5E6068 "tertiary text" is this 68x68 ring track, not
    // a glyph. It is a background tone, never a text ink role.
    final ringFinder = find.byType(CircularProgressIndicator);
    expect(ringFinder, findsOneWidget);
    // Round-61: the ring box is 56 (was 64); the 6 px stroke leaves a 44 px
    // hole for the labelLarge % text.
    expect(tester.getSize(ringFinder), const Size(56, 56));
    final ring = tester.widget<CircularProgressIndicator>(ringFinder);
    final scheme = Theme.of(tester.element(ringFinder)).colorScheme;
    final track = ring.backgroundColor!;
    expect(track, isNot(scheme.onSurface));
    expect(track, isNot(scheme.onSurfaceVariant));

    // Round-50: the old surfaceContainerHighest track was #C4BFD2 on the
    // page = 1.11:1 (invisible). The dedicated tone is 1.51:1 on the page,
    // and the primary arc keeps 3:1 over it, so progress still dominates.
    expect(_contrast(track, scheme.surface), greaterThanOrEqualTo(1.5));
    expect(_contrast(scheme.primary, track), greaterThanOrEqualTo(3));

    // The % label sits in the ring's hole, on the page; it stays AA.
    final labelFinder = find.text('0%');
    expect(labelFinder, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(labelFinder);
    final labelColor = paragraph.text.style?.color ?? scheme.onSurface;
    expect(_contrast(labelColor, scheme.surface), greaterThanOrEqualTo(4.5));

    await _unmount(tester);
  });

  testWidgets('item cards sit on the symmetric 16dp grid', (tester) async {
    await _pumpSyllabus(tester, db);

    final card = find
        .ancestor(
          of: find.byKey(
            const ValueKey('syllabus-item-phy-01-units-and-measurements'),
          ),
          matching: find.byType(Card),
        )
        .first;
    final rect = tester.getRect(card);
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    // The 410px extent the critic measured is the horizontally scrolling chip
    // row (same card fill), not this card.
    expect(rect.left, greaterThan(0));
    expect(rect.left, moreOrLessEquals(width - rect.right));
    // Stacked item cards keep the 8 px list-row rhythm: 4 px vertical margin
    // each (the r46 golden page bands are y419-426, y523-530, ...), zero
    // horizontal so the list's 16 px padding is the card edge.
    expect(
      tester.widget<Card>(card).margin,
      const EdgeInsets.symmetric(vertical: 4),
    );

    await _unmount(tester);
  });

  testWidgets('page rule is inset to the 16dp content grid', (tester) async {
    await _pumpSyllabus(tester, db);

    final divider = tester.widget<Divider>(find.byType(Divider).first);
    expect(divider.indent, 16);
    expect(divider.endIndent, 16);

    await _unmount(tester);
  });

  testWidgets('exam tags are labels, not controls: 24 px, no 48 target', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);

    for (final exam in <String>['NEET', 'JEE']) {
      final badge = find.byKey(
        ValueKey('syllabus-exam-badge-phy-01-units-and-measurements-$exam'),
      );
      expect(badge, findsOneWidget);
      // Round-58: a static tag has no tap target (WCAG 2.5.8 applies to
      // targets), so it owns only its 16 px label line plus 4 px padding each
      // way = 24, not the 48 of every real control.
      expect(tester.getSize(badge).height, 24, reason: exam);
      expect(
        find.descendant(of: badge, matching: find.byType(InkWell)),
        findsNothing,
        reason: exam,
      );
    }

    await _unmount(tester);
  });

  testWidgets('item cards are sized by their text, not their tags', (
    tester,
  ) async {
    await _pumpSyllabus(tester, db);

    final cards = find.byType(Card);
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    // The Card rect includes its 4 px vertical margin: a 64 box (60 fill +
    // the 2 px side each way) + 8 margin = 72 pitch. Before round 58 the
    // 56 px badge reservation made it 96 + 8 = 104.
    expect(first.height, 72);
    expect(second.top - first.top, 72);

    await _unmount(tester);
  });

  testWidgets('expand target shares the card content rail', (tester) async {
    // The app theme (2 px card side insets the fill; zero card margin) is
    // the production geometry — the default test theme's borderless card
    // shape measured 2 px tighter.
    await _pumpSyllabus(tester, db, theme: appLightTheme());
    const itemId = 'phy-01-units-and-measurements';
    final cardFinder = find
        .ancestor(
          of: find.byKey(const ValueKey('syllabus-item-$itemId')),
          matching: find.byType(Card),
        )
        .first;
    final card = tester.getRect(cardFinder);
    final expand = tester.getRect(
      find.byKey(const ValueKey('syllabus-expand-$itemId')),
    );
    // The 48 target is unchanged; its box now ends where the vault menu and
    // settings chevrons end: 16 inside the card's painted box (it used to end
    // on the card fill edge, 2 px from the box). getRect(Card) includes the
    // theme margin, so measure from the painted box edge.
    final cardMargin =
        tester.widget<Card>(cardFinder).margin as EdgeInsets? ??
        EdgeInsets.zero;
    expect(expand.size, const Size(48, 48));
    expect(card.right - cardMargin.right - expand.right, 16);

    await _unmount(tester);
  });

  testWidgets('the 891 golden ends mid-list: the syllabus list scrolls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSyllabus(tester, db);

    final list = find.byType(ListView);
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;
    // The golden is the top of the list and the viewport is the whole body:
    // the row at y890 is a slice of the next chapter card, not a bar laid out
    // past the screen. 106 chapters are taller than the 891 px viewport.
    expect(position.pixels, 0);
    expect(tester.getRect(list).bottom, 891);
    expect(position.maxScrollExtent, greaterThan(0));

    // Scrolling to the end lands on the ListView's 24 px bottom padding: the
    // content was always reachable, never clipped by a missing pad. A drag
    // plus spring settle is non-deterministic here (observed resting
    // 14458.7 vs extent 13426.3), so jump straight to the extent and check
    // the last chapter is on screen.
    // The lazy list's initial extent is an estimate (observed 14458.7) that
    // corrects to the measured 13426.3 once the end rows build, so jump
    // twice: the second landing is exact.
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(position.pixels, position.maxScrollExtent);
    expect(find.text('Probability'), findsOneWidget);
    expect(
      tester.getRect(find.text('Probability')).bottom,
      lessThanOrEqualTo(891),
    );

    await _unmount(tester);
  });

  testWidgets('only a chapter with a lesson offers it', (tester) async {
    // Tall surface: both chapters are laid out, no scrolling needed (the
    // screen has several scrollables, so scrollUntilVisible is ambiguous).
    tester.view.physicalSize = const Size(411, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSyllabus(tester, db);

    final expand = find.byKey(
      const ValueKey('syllabus-expand-phy-01-units-and-measurements'),
    );
    await tester.tap(expand);
    await tester.pumpAndSettle();

    final learn = find.byKey(
      const ValueKey('syllabus-lesson-phy-01-units-and-measurements'),
    );
    expect(learn, findsOneWidget);
    await tester.tap(learn);
    await tester.pumpAndSettle();
    expect(find.byType(LessonScreen), findsOneWidget);
    // Back to the checklist for the negative case.
    await tester.pageBack();
    await tester.pumpAndSettle();

    final noLesson = find.byKey(
      const ValueKey('syllabus-expand-phy-03-motion-in-a-plane'),
    );
    await tester.tap(noLesson);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('syllabus-lesson-phy-03-motion-in-a-plane')),
      findsNothing,
    );

    await _unmount(tester);
  });
}
