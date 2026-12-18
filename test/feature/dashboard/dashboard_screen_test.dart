/// Dashboard aggregate tests: pure streak definition plus a widget test over
/// an in-memory database seeded with cards, reviews and syllabus progress.
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/question_repository.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/dashboard/dashboard_screen.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';
import 'package:study_companion/feature/report/progress_report_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

Future<SyllabusSeed> _realSeed() async =>
    SyllabusSeed.parse(File('assets/syllabus_seed.json').readAsStringSync());

Future<int> _insertCard(
  AppDatabase db, {
  String? cause,
  DateTime? dueAt,
  String cardType = 'mistake',
}) {
  final when = DateTime(2026, 1, 1);
  return db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          front: 'Front',
          back: '',
          cardType: cardType,
          cause: Value(cause),
          dueAt: Value(dueAt),
          createdAt: when,
          updatedAt: when,
        ),
      );
}

Future<void> _insertReview(AppDatabase db, int cardId, DateTime reviewedAt) {
  return db
      .into(db.reviews)
      .insert(
        ReviewsCompanion.insert(
          cardId: cardId,
          reviewedAt: reviewedAt.toUtc(),
          rating: 3,
          elapsedDays: 0,
          scheduledDaysBefore: 0,
          stabilityAfter: 1,
          difficultyAfter: 5,
          stateAfter: '{}',
        ),
      );
}

Future<void> _pumpDashboard(
  WidgetTester tester,
  AppDatabase db, {
  VoidCallback? onStartReview,
  VoidCallback? onAddMistake,
  VoidCallback? onOpenSyllabus,
  QuestionRepository? questions,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? ThemeData(useMaterial3: true),
      home: DashboardScreen(
        reviews: ReviewRepository(db, SettingsRepository(db)),
        attempts: AttemptRepository(db),
        settings: SettingsRepository(db),
        cards: CardRepository(db),
        progress: ProgressRepository(db),
        questions: questions,
        onStartReview: onStartReview,
        onAddMistake: onAddMistake,
        onOpenSyllabus: onOpenSyllabus,
        loadSeed: _realSeed,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  test('streak counts consecutive days ending today or yesterday', () {
    final now = DateTime(2026, 3, 10, 9);

    expect(studyStreakDays(const <DateTime>[], now: now), 0);
    // Only two days ago: the chain already broke.
    expect(studyStreakDays([DateTime(2026, 3, 8, 23, 59)], now: now), 0);
    // Nothing today yet: the run ending yesterday still counts.
    expect(
      studyStreakDays([
        DateTime(2026, 3, 9, 20),
        DateTime(2026, 3, 8, 1),
      ], now: now),
      2,
    );
    // Same-day duplicates collapse; today extends the run to 3.
    expect(
      studyStreakDays([
        DateTime(2026, 3, 10, 0, 5),
        DateTime(2026, 3, 9, 20),
        DateTime(2026, 3, 8, 1),
        DateTime(2026, 3, 8, 22),
      ], now: now),
      3,
    );
  });

  group('DashboardScreen', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    testWidgets('never-reviewed cards are named under the due count', (
      tester,
    ) async {
      await _insertCard(db, cardType: 'custom');
      await _pumpDashboard(tester, db);

      // A new card has no due date, so the literal count is 0 - the footnote
      // must say why instead of leaving "Due today 0" unexplained (round 24).
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('dashboard-due-count')))
            .data,
        '0',
      );
      expect(find.textContaining('1 new card waiting'), findsOneWidget);

      await _unmount(tester);
    });

    testWidgets('the new-card note names the review batch size', (
      tester,
    ) async {
      for (var i = 0; i < CardRepository.newCardLimit + 1; i++) {
        await _insertCard(db, cardType: 'custom');
      }
      await _pumpDashboard(tester, db);

      // Review serves new cards in batches; the dashboard must not promise
      // more at once than the queue shows (round 27 panel).
      expect(
        find.textContaining(
          '${CardRepository.newCardLimit} new cards in the next batch, '
          '1 more queued',
        ),
        findsOneWidget,
      );

      await _unmount(tester);
    });

    testWidgets('aggregates due cards, causes, streak and syllabus percent', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      DateTime day(int offset) =>
          DateTime(now.year, now.month, now.day - offset, 12);

      final dueId = await _insertCard(db, cause: 'A', dueAt: day(1));
      final secondAId = await _insertCard(db, cause: 'A');
      await _insertCard(db, cause: 'R');
      await _insertCard(db, cardType: 'custom');
      await _insertReview(db, dueId, day(0));
      await _insertReview(db, secondAId, day(1));
      await _insertReview(db, dueId, day(2));

      final progress = ProgressRepository(db);
      await progress.setStage('phy-01-units-and-measurements', 6);
      await progress.setStage('phy-02-motion-in-a-straight-line', 3);

      var reviewTaps = 0;
      var mistakeTaps = 0;
      var syllabusTaps = 0;
      await _pumpDashboard(
        tester,
        db,
        onStartReview: () => reviewTaps++,
        onAddMistake: () => mistakeTaps++,
        onOpenSyllabus: () => syllabusTaps++,
      );

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('dashboard-due-count')))
            .data,
        '1',
      );
      // Header and chips describe the same set: A 2 + R 1 = 3 with a cause of
      // the 4 cards (the custom card has none).
      expect(find.text('3 of 4 with a cause'), findsOneWidget);
      expect(find.text('A 2'), findsOneWidget);
      expect(find.text('R 1'), findsOneWidget);
      expect(find.text('W 0'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('dashboard-streak')))
            .data,
        '3',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('dashboard-syllabus-percent')),
            )
            .data,
        '1%',
      );
      expect(find.textContaining('1/106'), findsOneWidget);

      // Quick actions share the page grid: full width inside the 16px margin.
      final listWidth = tester.getSize(find.byType(ListView)).width;
      for (final key in <String>[
        'dashboard-action-review',
        'dashboard-action-mistake',
        'dashboard-action-omr',
        'dashboard-action-syllabus',
      ]) {
        expect(
          tester.getSize(find.byKey(ValueKey(key))).width,
          listWidth - 32,
          reason: key,
        );
      }

      // One primary action: Start review is accent-filled, Add mistake is the
      // secondary outlined action, 8px below it. Navigation stays outlined.
      final scheme = Theme.of(
        tester.element(find.byKey(const ValueKey('dashboard-action-review'))),
      ).colorScheme;
      Material actionSurface(String key) => tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(actionSurface('dashboard-action-review').color, scheme.primary);
      expect(
        tester.widget(find.byKey(const ValueKey('dashboard-action-mistake'))),
        isA<OutlinedButton>(),
      );
      final mistakeTop = tester.getTopLeft(
        find.byKey(const ValueKey('dashboard-action-mistake')),
      );
      final reviewBottom = tester.getBottomLeft(
        find.byKey(const ValueKey('dashboard-action-review')),
      );
      expect(mistakeTop.dy - reviewBottom.dy, 8);

      // The stacked quick actions can extend below the 600px test viewport;
      // scroll each one into view before tapping.
      Future<void> tapAction(String key) async {
        final finder = find.byKey(ValueKey(key));
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
      }

      await tapAction('dashboard-action-review');
      await tapAction('dashboard-action-mistake');
      await tapAction('dashboard-action-syllabus');
      await tester.pump();
      expect(reviewTaps, 1);
      expect(mistakeTaps, 1);
      expect(syllabusTaps, 1);

      // OMR practice is a pushed route on the OmrScreen contract.
      await tapAction('dashboard-action-omr');
      await tester.pumpAndSettle();
      expect(find.byType(OmrScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await _unmount(tester);
    });

    testWidgets('metric cards keep the pageGap rhythm', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _insertCard(db, cause: 'A');
      // The app theme has zero card margin, so the measured gap is exactly the
      // SizedBox rhythm (round-46 golden page bands y138-153 / y244-259 /
      // y440-455 between the 2 px card sides).
      await _pumpDashboard(
        tester,
        db,
        theme: appLightTheme(),
        onStartReview: () {},
      );

      final cards = find.byType(Card);
      // Due today, Today goal, Streak, Cause breakdown, Syllabus completion.
      expect(cards, findsNWidgets(5));
      for (var i = 1; i < 5; i++) {
        final above = tester.getRect(cards.at(i - 1));
        final below = tester.getRect(cards.at(i));
        expect(
          below.top - above.bottom,
          FeatureMetrics.pageGap,
          reason: 'gap above metric card $i',
        );
      }
      // The section heading takes the 24 px section gap, then the actions
      // stack on the 8 px control gap.
      final title = tester.getRect(find.text('Quick actions'));
      expect(
        title.top - tester.getRect(cards.at(4)).bottom,
        FeatureMetrics.sectionGap,
      );
      expect(
        tester
                .getRect(find.byKey(const ValueKey('dashboard-action-review')))
                .top -
            title.bottom,
        FeatureMetrics.controlGap,
      );

      // Round-59: the metric leading icons use an explicit onSurface token,
      // not material_ui's package default (#212122 light / #FFFFFF dark).
      final scheme = Theme.of(tester.element(cards.first)).colorScheme;
      for (final icon in <IconData>[
        Icons.schedule,
        Icons.local_fire_department_outlined,
        Icons.category_outlined,
        Icons.menu_book_outlined,
      ]) {
        final finder = find.descendant(
          of: find.byType(Card),
          matching: find.byIcon(icon),
        );
        expect(finder, findsOneWidget, reason: '$icon');
        // Effective painted colour: the icon's own color if set, else the
        // ambient IconTheme (the dashboard wraps its icons in onSurface).
        final effectiveColor =
            tester.widget<Icon>(finder).color ??
            IconTheme.of(tester.element(finder)).color;
        expect(effectiveColor, scheme.onSurface, reason: '$icon');
      }

      await _unmount(tester);
    });

    testWidgets('cause chips sit on the card plane with the AA label role', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _insertCard(db, cause: 'A');
      await _pumpDashboard(tester, db);

      final chip = find.byKey(const ValueKey('dashboard-cause-A'));
      expect(chip, findsOneWidget);
      final scheme = Theme.of(tester.element(chip)).colorScheme;
      // RawChip's Material otherwise falls back to canvasColor (the page), so
      // a chip nested in a card read as a hole in it. It must use the card
      // tone, with the theme side as its boundary, and the AA label role.
      final chipWidget = tester.widget<Chip>(chip);
      expect(chipWidget.backgroundColor, scheme.surfaceContainerLow);
      expect(chipWidget.labelStyle?.color, scheme.onSurfaceVariant);

      // Equal cells: the five chips are one set, so their outer boxes must be
      // identical (text-hugging widths jittered 57/55/59/55/55).
      final widths = <double>{
        for (final code in <String>['A', 'R', 'W', 'S', 'T'])
          tester.getSize(find.byKey(ValueKey('dashboard-cause-$code'))).width,
      };
      expect(widths, hasLength(1), reason: 'cause chip widths: $widths');

      await _unmount(tester);
    });

    testWidgets('five equal cause cells fit one row at the 411 width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _insertCard(db, cause: 'A');
      // The shipped theme: zero card margin, so the card box is the 379 px
      // column and the content is 379 - 2*16 = 347.
      await _pumpDashboard(tester, db, theme: appLightTheme());

      final rects = <Rect>[
        for (final code in <String>['A', 'R', 'W', 'S', 'T'])
          tester.getRect(find.byKey(ValueKey('dashboard-cause-$code'))),
      ];
      // Equal cells (r34) on one row: the 4 px Wrap spacing is box-to-box
      // (the 8 px fill-to-fill gap is 4 + the 2 px side on each neighbour).
      expect(rects.map((r) => r.top).toSet(), hasLength(1));
      expect(rects.map((r) => r.width).toSet(), hasLength(1));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left - rects[i - 1].right, 4);
      }
      // The set fits the card's 347 px content (5 * 64 + 4 * 4 = 336), so the
      // fifth chip no longer wraps to a second row.
      final card = tester.getRect(
        find
            .ancestor(
              of: find.byKey(const ValueKey('dashboard-cause-A')),
              matching: find.byType(Card),
            )
            .first,
      );
      expect(5 * rects.first.width + 4 * 4, lessThanOrEqualTo(card.width - 32));

      await _unmount(tester);
    });

    testWidgets('cause header count ends on the card content rail', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _insertCard(db, cause: 'A');

      // Round-59: the header used to leave the count 47 px short of the rail
      // (ink ended x331 against the x378 content edge at 411). The narrow
      // width forces both header texts to ellipsise, so this also pins the
      // r50 hardening: no overflow, and the count still ends on the rail.
      for (final width in <double>[411, 240]) {
        tester.view.physicalSize = Size(width, 891);
        await _pumpDashboard(tester, db, theme: appLightTheme());

        final count = find.byKey(const ValueKey('dashboard-card-total'));
        final card = tester.getRect(
          find.ancestor(of: count, matching: find.byType(Card)).first,
        );
        expect(
          tester.getRect(count).right,
          closeTo(card.right - FeatureMetrics.cardPadding, 0.01),
          reason: 'count right edge is the content rail at width $width',
        );
        for (final text in <Finder>[find.text('Cards by cause'), count]) {
          final widget = tester.widget<Text>(text);
          expect(widget.maxLines, 1, reason: 'one line at width $width');
          expect(
            widget.overflow,
            TextOverflow.ellipsis,
            reason: 'ellipsis, not overflow, at width $width',
          );
        }

        await _unmount(tester);
      }
    });

    testWidgets('the progress report action opens the report', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _pumpDashboard(tester, db, questions: QuestionRepository(db));

      final action = find.byKey(const ValueKey('dashboard-action-report'));
      expect(action, findsOneWidget);
      await tester.ensureVisible(action);
      await tester.pump();
      await tester.tap(action);
      await tester.pumpAndSettle();

      expect(find.byType(ProgressReportScreen), findsOneWidget);

      await _unmount(tester);
    });

    testWidgets('due card names the earliest next due', (tester) async {
      final now = DateTime.now();
      // Two future cards; the nearer one must win. The offsets stay away from
      // hour/day boundaries so the humanized label is not clock-race brittle.
      await _insertCard(db, dueAt: now.add(const Duration(days: 5)));
      await _insertCard(db, dueAt: now.add(const Duration(days: 3, hours: 2)));

      await _pumpDashboard(tester, db);

      final next = tester.widget<Text>(
        find.byKey(const ValueKey('dashboard-next-due')),
      );
      expect(next.data, contains('Next review'));
      expect(next.data, contains('in 3 days'));

      await _unmount(tester);
    });
  });
}
