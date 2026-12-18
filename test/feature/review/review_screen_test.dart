import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/fsrs/fsrs.dart';
import 'package:study_companion/core/lifecycle/tab_visibility.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/common/motion.dart';
import 'package:study_companion/feature/monetization/ad_banner.dart';
import 'package:study_companion/feature/review/review_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

import 'review_test_support.dart';

/// 1x1 transparent PNG, so the review image decodes instead of erroring.
const String _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=';

String _writeTinyPng() {
  final dir = Directory.systemTemp.createTempSync('review_image_test');
  // Left in the OS temp directory: the Image.file read may still be in flight
  // when the test ends.
  final file = File('${dir.path}/review.png')
    ..writeAsBytesSync(base64Decode(_tinyPngBase64));
  return file.path;
}

/// WCAG 2.x contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  double linear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color color) =>
      0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
  final first = luminance(a);
  final second = luminance(b);
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('front only, then show answer, then Good advances to next card', (
    tester,
  ) async {
    final base = DateTime.now().subtract(const Duration(minutes: 5));
    await insertReviewCard(
      db,
      front: 'Question one',
      back: 'Answer one',
      createdAt: base,
    );
    await insertReviewCard(
      db,
      front: 'Question two',
      back: 'Answer two',
      createdAt: base.add(const Duration(minutes: 1)),
    );
    await pumpReview(tester, db);

    // The queue tail is a nested card-like surface, so its rule uses the same
    // card side as Card rather than the weaker/stronger local tokens.
    final upNextFinder = find.byKey(const ValueKey('review-up-next'));
    final upNextDecoration =
        tester.widget<Container>(upNextFinder).decoration as BoxDecoration;
    expect(
      (upNextDecoration.border! as Border).top.color,
      Theme.of(tester.element(upNextFinder)).colorScheme.outlineVariant,
    );
    // The outline groups the strip; no local surface fill sits invisibly on
    // the card.
    expect(upNextDecoration.color, isNull);

    // Attempt-first: only the front is visible.
    expect(find.text('Question one'), findsOneWidget);
    expect(find.text('Answer one'), findsNothing);
    expect(find.byKey(const ValueKey('review-answer')), findsNothing);
    expect(find.byKey(const ValueKey('review-grade-good')), findsNothing);
    expect(find.text('Show answer'), findsOneWidget);

    // The front label is explicitly the theme's onSurface role; the measured
    // #7F8087 stems in the golden are its 1px AA fringe, not a muted token.
    final front = find.byKey(const ValueKey('review-front'));
    expect(
      tester.widget<Text>(front).style?.color,
      Theme.of(tester.element(front)).colorScheme.onSurface,
    );

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();

    expect(find.text('Question one'), findsOneWidget);
    expect(find.text('Answer one'), findsOneWidget);
    // Every grade previews what it would schedule (round 24 panel).
    for (final grade in ['again', 'hard', 'good', 'easy']) {
      expect(
        find.byKey(ValueKey('review-interval-$grade')),
        findsOneWidget,
        reason: 'missing interval preview for $grade',
      );
    }
    expect(find.byKey(const ValueKey('review-grade-good')), findsOneWidget);
    // Two theme hairlines now: meta/prompt and prompt/answer.
    expect(
      find.descendant(of: find.byType(Card), matching: find.byType(Divider)),
      findsNWidgets(2),
    );

    await tester.tap(find.byKey(const ValueKey('review-grade-good')));
    await tester.pumpAndSettle();

    expect(find.text('Question one'), findsNothing);
    expect(find.text('Question two'), findsOneWidget);
    expect(find.text('Answer two'), findsNothing);
    expect(find.text('Show answer'), findsOneWidget);
    // The graded card's next due is shown, not discarded (UX-02).
    expect(find.textContaining('Next review'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('Undo rolls the sitting back and deletes the review', (
    tester,
  ) async {
    await insertReviewCard(
      db,
      front: 'Undo me',
      back: 'Answer',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );
    await pumpReview(tester, db);

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-grade-good')));
    await tester.pumpAndSettle();
    expect(await db.select(db.reviews).get(), hasLength(1));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    // The review row is gone and the card is served again with its grades.
    expect(await db.select(db.reviews).get(), isEmpty);
    expect(find.text('Undo me'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-grade-good')), findsOneWidget);
    // The undone grade's next-due line is cleared too.
    expect(find.textContaining('Next review'), findsNothing);

    await unmount(tester);
  });

  testWidgets('the plan order is served first, the rest keep queue order', (
    tester,
  ) async {
    final base = DateTime.now().subtract(const Duration(minutes: 5));
    final first = await insertReviewCard(
      db,
      front: 'First in queue',
      createdAt: base,
    );
    await insertReviewCard(
      db,
      front: 'Second in queue',
      createdAt: base.add(const Duration(minutes: 1)),
    );
    final last = await insertReviewCard(
      db,
      front: 'Planned card',
      createdAt: base.add(const Duration(minutes: 2)),
    );

    // The revision plan chose the LAST queue card first (and the first one
    // second): that order is what the student saw in the plan.
    await pumpReview(tester, db, plannedCardIds: [last.id, first.id]);

    // The current front (the up-next strip previews the rest, so match the
    // front key, not the text anywhere on screen).
    String currentFront() =>
        tester.widget<Text>(find.byKey(const ValueKey('review-front'))).data!;
    expect(currentFront(), 'Planned card');

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-grade-good')));
    await tester.pumpAndSettle();

    expect(currentFront(), 'First in queue');

    // Dispose the tree so the queue's tick timer is cancelled before the
    // framework's pending-timer check.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a due queue card cannot beat the plan to the cursor', (
    tester,
  ) async {
    // The due card is first in the queue; the planned card is last.
    await insertReviewCard(
      db,
      front: 'Due in queue',
      phase: 'review',
      dueAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    final planned = await insertReviewCard(
      db,
      front: 'Planned card',
      createdAt: DateTime.now().add(const Duration(minutes: 1)),
    );

    final cards = _DelayedPlannedLoad(db);
    await tester.pumpWidget(
      MaterialApp(
        home: ReviewScreen(
          cards: cards,
          reviews: ReviewRepository(db, SettingsRepository(db)),
          plannedCardIds: [planned.id],
        ),
      ),
    );
    // Let the first queue emission arrive while cardsByIds is still held.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    cards.release();
    await tester.pumpAndSettle();

    // The plan's order, not the queue's, decides the first card.
    String currentFront() =>
        tester.widget<Text>(find.byKey(const ValueKey('review-front'))).data!;
    expect(currentFront(), 'Planned card');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a planned drill that is not due is still served', (
    tester,
  ) async {
    // A weak-topic drill scheduled weeks out: the due queue never contains
    // it, but the plan the student saw listed it (r87 panel).
    final later = await insertReviewCard(
      db,
      front: 'Not due yet',
      dueAt: DateTime.now().add(const Duration(days: 30)),
      phase: 'review',
    );

    await pumpReview(tester, db, plannedCardIds: [later.id]);

    String currentFront() =>
        tester.widget<Text>(find.byKey(const ValueKey('review-front'))).data!;
    expect(currentFront(), 'Not due yet');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a card image renders above the front and grading advances', (
    tester,
  ) async {
    final imagePath = _writeTinyPng();
    final base = DateTime(2026, 1, 1);
    await insertReviewCard(
      db,
      front: 'Image question',
      back: 'Image answer',
      imagePath: imagePath,
      createdAt: base,
    );
    await insertReviewCard(
      db,
      front: 'Next question',
      back: 'Next answer',
      createdAt: base.add(const Duration(minutes: 1)),
    );
    await pumpReview(tester, db);

    expect(find.byKey(const ValueKey('review-image')), findsOneWidget);
    expect(find.text('Image question'), findsOneWidget);

    // The small render opens a zoomable full-screen view (round 23 panel).
    await tester.tap(find.byKey(const ValueKey('review-image')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // The answer area stays below the image and starts hidden.
    expect(find.byKey(const ValueKey('review-answer')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();
    expect(find.text('Image answer'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-grade-good')));
    await tester.pumpAndSettle();

    expect(find.text('Next question'), findsOneWidget);
    // The next card has no image, so the panel renders exactly as before.
    expect(find.byKey(const ValueKey('review-image')), findsNothing);

    await unmount(tester);
  });

  testWidgets('empty queue shows all caught up', (tester) async {
    await pumpReview(tester, db);

    expect(find.text('All caught up'), findsOneWidget);
    expect(find.textContaining('No cards are scheduled'), findsOneWidget);
    // Nothing scheduled is not a success: the neutral icon, not the check.
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);

    await unmount(tester);
  });

  testWidgets('empty state names the next scheduled card', (tester) async {
    await insertReviewCard(
      db,
      front: 'Future card',
      phase: 'review',
      dueAt: DateTime.now().add(const Duration(days: 2)),
    );
    await pumpReview(tester, db);

    expect(find.text('All caught up'), findsOneWidget);
    expect(find.textContaining('Next card due'), findsOneWidget);
    // A cleared queue with work scheduled later keeps the success check.
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsNothing);

    await unmount(tester);
  });

  testWidgets('no ad banner is ever mounted on the review route', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Ad-free question', back: 'Ad-free');
    await pumpReview(tester, db);
    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pump();

    // Hard rule: no ad surface may ever be mounted inside a review sitting.
    expect(find.byType(StudyAdBanner), findsNothing);

    await unmount(tester);
  });

  testWidgets('front/answer and action swaps are animated', (tester) async {
    await insertReviewCard(db, front: 'Animated front', back: 'Animated back');
    await pumpReview(tester, db);

    // One switcher for the body state (loading/error/empty/card), one for the
    // card panel, one for the bottom action bar.
    expect(find.byType(AnimatedSwitcher), findsNWidgets(3));
    expect(find.byKey(const ValueKey('review-body-switcher')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedSwitcher), findsNWidgets(3));
    expect(find.text('Animated back'), findsOneWidget);
    // The panel is keyed by card+revealed, so the swap fades and the front key
    // survives.
    expect(find.byKey(const ValueKey('review-front')), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('progress bar animates to its value with the progress token', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Progress front', back: 'Progress back');
    await pumpReview(tester, db);

    final animated = find.byKey(const ValueKey('review-progress-animation'));
    expect(animated, findsOneWidget);
    expect(
      find.descendant(
        of: animated,
        matching: find.byType(LinearProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TweenAnimationBuilder<double>>(animated).duration,
      MotionTokens.progress,
    );

    await unmount(tester);
  });

  testWidgets('count pills differentiate due identity from new nested', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Tone card', back: 'Tone answer');

    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await pumpReview(tester, db, theme: theme);

      final due = find.byKey(const ValueKey('review-due-count'));
      final fresh = find.byKey(const ValueKey('review-new-count'));

      BoxDecoration decorationOf(Finder pill) =>
          tester
                  .widget<Container>(
                    find
                        .descendant(of: pill, matching: find.byType(Container))
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      Text labelOf(Finder pill) => tester.widget<Text>(
        find.descendant(of: pill, matching: find.byType(Text)),
      );

      // Due is the identity role: the selected/answered container pair, with
      // the fill itself carrying the boundary (no side).
      final dueDecoration = decorationOf(due);
      expect(dueDecoration.color, theme.colorScheme.secondaryContainer);
      expect(dueDecoration.border, isNull);
      expect(labelOf(due).style?.color, theme.colorScheme.onSecondaryContainer);
      expect(
        _contrast(labelOf(due).style!.color!, dueDecoration.color!),
        greaterThanOrEqualTo(4.5),
      );

      // New is the nested secondary count: the weak tone plus the outline
      // side, labelled with onSurface.
      final newDecoration = decorationOf(fresh);
      expect(newDecoration.color, theme.colorScheme.surfaceContainerHighest);
      final side = newDecoration.border as Border;
      expect(side.top.color, theme.colorScheme.outlineVariant);
      expect(side.top.width, greaterThanOrEqualTo(1.5));
      // The side is the nested pill's boundary on the page, so it must clear
      // the 3:1 non-text floor there: #676474 on the light page is 3.55 and
      // #9A9BA3 on the dark page is 6.92.
      expect(
        _contrast(side.top.color, theme.colorScheme.surface),
        greaterThanOrEqualTo(3.0),
      );
      expect(labelOf(fresh).style?.color, theme.colorScheme.onSurface);
      expect(
        _contrast(labelOf(fresh).style!.color!, newDecoration.color!),
        greaterThanOrEqualTo(4.5),
      );

      // The two roles are no longer pixel-identical fills that read as tabs.
      expect(dueDecoration.color, isNot(newDecoration.color));

      // Both stay the shared control height and are static labels (no
      // button/ink response inside either pill). Round-59: the bordered pill
      // used to be 52 tall against the identity pill's 48; they are one outer
      // height now (the 2 px side is inside the 48 box).
      for (final pill in <Finder>[due, fresh]) {
        expect(tester.getSize(pill).height, greaterThanOrEqualTo(48));
        expect(
          find.descendant(of: pill, matching: find.byType(InkWell)),
          findsNothing,
        );
      }
      expect(
        tester.getSize(fresh).height,
        tester.getSize(due).height,
        reason: 'one outer height in the count-pill row',
      );

      // The phase badge shares the caption band: a 12sp label plus the 17px
      // vertical padding keeps its painted height past 48.
      final badge = find
          .ancestor(
            of: find.byKey(const ValueKey('review-phase-badge')),
            matching: find.byType(Container),
          )
          .first;
      expect(tester.getSize(badge).height, greaterThanOrEqualTo(48));
      final badgeDecoration =
          tester.widget<Container>(badge).decoration as BoxDecoration;
      expect(
        (badgeDecoration.border as Border).top.color,
        theme.colorScheme.outlineVariant,
      );
      // One badge radius app-wide: the Vault and Syllabus status badges are
      // also 4.
      expect(badgeDecoration.borderRadius, BorderRadius.circular(4));

      // No caption here sets an explicit size below the 12sp legibility floor;
      // inherited sizes stay theme-owned.
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        final size = text.style?.fontSize;
        expect(size == null || size >= 12, isTrue, reason: text.data);
      }

      await unmount(tester);
    }
  });

  testWidgets('progress track keeps a ruled boundary and the nested tone', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Progress card', back: 'Progress answer');

    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await pumpReview(tester, db, theme: theme);

      final track = find.byType(LinearProgressIndicator);
      expect(track, findsOneWidget);
      final indicator = tester.widget<LinearProgressIndicator>(track);
      // The 8px rail is the nested tone, not the page-level Low surface.
      expect(
        indicator.backgroundColor,
        theme.colorScheme.surfaceContainerHighest,
      );
      // The value is the primary accent explicitly (pinned, not inherited):
      // it must stay >=3:1 on the track so a filled rail is never invisible.
      expect(indicator.color, theme.colorScheme.primary);
      expect(
        _contrast(indicator.color!, indicator.backgroundColor!),
        greaterThanOrEqualTo(3.0),
      );
      // ...and its boundary is the outline token, because the fill alone is
      // under 3:1 against the page in both themes.
      final frame = tester.widget<Container>(
        find.ancestor(of: track, matching: find.byType(Container)).first,
      );
      final border =
          (frame.foregroundDecoration as BoxDecoration).border as Border;
      expect(border.top.color, theme.colorScheme.outlineVariant);
      expect(border.top.width, greaterThanOrEqualTo(2));
      expect(
        _contrast(border.top.color, theme.scaffoldBackgroundColor),
        greaterThanOrEqualTo(3.0),
      );

      await unmount(tester);
    }
  });

  testWidgets('progress fill appears only after the first grade', (
    tester,
  ) async {
    final base = DateTime.now().subtract(const Duration(minutes: 5));
    await insertReviewCard(
      db,
      front: 'First front',
      back: 'First back',
      createdAt: base,
    );
    await insertReviewCard(
      db,
      front: 'Second front',
      back: 'Second back',
      createdAt: base.add(const Duration(minutes: 1)),
    );
    await pumpReview(tester, db);

    LinearProgressIndicator indicator() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

    // Captured start state: completed = 0, so the 4 px interior is all track
    // and no fill is drawn for progress that has not happened.
    expect(indicator().value, 0.0);
    expect(find.text('0/2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-grade-good')));
    await tester.pumpAndSettle();

    // One of two graded: the fill is real progress (completed / total), not a
    // frozen track, and keeps the >=3:1 primary-on-track pair.
    expect(indicator().value, 0.5);
    expect(find.text('1/2'), findsOneWidget);
    final scheme = Theme.of(
      tester.element(find.byType(LinearProgressIndicator)),
    ).colorScheme;
    expect(indicator().color, scheme.primary);
    expect(
      _contrast(indicator().color!, indicator().backgroundColor!),
      greaterThanOrEqualTo(3.0),
    );

    await unmount(tester);
  });

  testWidgets('four grade actions share the row equally at phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await insertReviewCard(db, front: 'Grade front', back: 'Grade back');
    await pumpReview(tester, db, theme: appLightTheme());
    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();

    final widths = <double>[
      for (final rating in <String>['again', 'hard', 'good', 'easy'])
        tester.getSize(find.byKey(ValueKey('review-grade-$rating'))).width,
    ];
    // The 8 px gaps sit between the slots, so all four fills are equal; the
    // old Padding inside Expanded made Again 6 px wider than its siblings.
    expect(widths.toSet(), hasLength(1), reason: '$widths');
    // The row still spans the page content box (411 - 2*16 = 379), with the
    // minimum 8 px between targets (round 57; was 6).
    expect(widths.first * 4 + 3 * 8, closeTo(379, 0.01));
    expect(widths.first, closeTo((379 - 3 * 8) / 4, 0.01));

    await unmount(tester);
  });

  testWidgets('grade chips keep AA labels and a >=3:1 control boundary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await insertReviewCard(db, front: 'Grade front', back: 'Grade back');
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await pumpReview(tester, db, theme: theme);
      await tester.tap(find.byKey(const ValueKey('review-show-answer')));
      await tester.pumpAndSettle();

      // The four grade fills are the documented semantic categories, in
      // Rating.values order: lapse / struggled / recalled / effortless.
      // They are not a lightness ramp (light luminances 0.763 / 0.153 /
      // 0.761 / 0.050): the labels and their order carry the scale.
      final expectedFills = <Rating, Color>{
        Rating.again: theme.colorScheme.errorContainer,
        Rating.hard: theme.colorScheme.tertiaryContainer,
        Rating.good: theme.colorScheme.primaryContainer,
        Rating.easy: theme.colorScheme.secondaryContainer,
      };
      const expectedLabels = <Rating, String>{
        Rating.again: 'Again',
        Rating.hard: 'Hard',
        Rating.good: 'Good',
        Rating.easy: 'Easy',
      };
      for (final rating in Rating.values) {
        expect(find.text(expectedLabels[rating]!), findsOneWidget);
        final button = tester.widget<FilledButton>(
          find.byKey(ValueKey('review-grade-${rating.name}')),
        );
        const states = <WidgetState>{};
        final fill = button.style!.backgroundColor!.resolve(states)!;
        final label = button.style!.foregroundColor!.resolve(states)!;
        final side = button.style!.side!.resolve(states)!;
        expect(fill, expectedFills[rating], reason: rating.name);
        // The label stays AA on its own container pair.
        expect(
          _contrast(label, fill),
          greaterThanOrEqualTo(4.5),
          reason: rating.name,
        );
        // Every grade is a control: its 2 px side is a boundary even where
        // the fill alone is 1.13:1 against the page (light Again/Good).
        expect(side.width, 2, reason: rating.name);
        expect(
          _contrast(side.color, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(3.0),
          reason: rating.name,
        );
      }

      await unmount(tester);
    }
  });

  testWidgets('review card wraps its content with the prompt at the top', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await insertReviewCard(db, front: 'Short front', back: 'Short back');
    // The product theme, not a bare ThemeData: the default Card margin (4)
    // would otherwise sit between the card box and its content.
    await pumpReview(tester, db, theme: appLightTheme());

    final card = tester.getRect(find.byType(Card).first);
    final divider = tester.getRect(
      find
          .descendant(of: find.byType(Card), matching: find.byType(Divider))
          .first,
    );
    final front = tester.getRect(find.byKey(const ValueKey('review-front')));

    // The prompt sits on the shared card-content grid: exactly
    // FeatureMetrics.cardPadding from the card box (the 2px side is painted
    // over that box, it does not inset the child).
    expect(front.left - card.left, FeatureMetrics.cardPadding);
    // Directly under the meta rule with the shared 12 px token gap.
    expect(front.top - divider.bottom, 12);
    // Content-sized: the card ends one card padding below its last child, not
    // at the bottom of the viewport. Before round 56 this short front was a
    // 583 px panel (prompt ink y452-501, balanced mid-card).
    expect(card.bottom - front.bottom, FeatureMetrics.cardPadding);
    expect(card.height, lessThan(300));

    await unmount(tester);
  });

  testWidgets('revealing the answer grows the card without moving the prompt', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await insertReviewCard(db, front: 'Stable front', back: 'Stable answer');
    await pumpReview(tester, db, theme: appLightTheme());

    final beforeCard = tester.getRect(find.byType(Card).first);
    final beforePrompt = tester.getRect(
      find.byKey(const ValueKey('review-front')),
    );

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pump();
    // Mid cross-fade both panels are mounted; the old prompt and the new one
    // must sit on the same top edge already, not only after the swap settles.
    await tester.pump(const Duration(milliseconds: 110));
    final midPrompts = find.byKey(const ValueKey('review-front'));
    expect(midPrompts, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final rect = tester.getRect(midPrompts.at(i));
      expect(rect.top, beforePrompt.top);
      expect(rect.left, beforePrompt.left);
    }
    await tester.pumpAndSettle();

    final afterCard = tester.getRect(find.byType(Card).first);
    final afterPrompt = tester.getRect(
      find.byKey(const ValueKey('review-front')),
    );
    final answerLabel = tester.getRect(find.text('Answer'));
    final answer = tester.getRect(find.byKey(const ValueKey('review-answer')));

    // The old centred panel moved the prompt 39 px up on reveal (ink y452-501
    // -> y413-462). The top-aligned switcher must not move it at all.
    expect(afterPrompt.top, beforePrompt.top);
    expect(afterPrompt.left, beforePrompt.left);
    // The card grows downward from the same top edge...
    expect(afterCard.top, beforeCard.top);
    // ...by exactly the answer block (32 px divider + label + 6 + answer).
    expect(
      afterCard.height - beforeCard.height,
      closeTo(32 + answerLabel.height + 6 + answer.height, 0.01),
    );
    // And it is still content-sized: one card padding under the answer.
    expect(afterCard.bottom - answer.bottom, FeatureMetrics.cardPadding);

    await unmount(tester);
  });

  testWidgets('action row is pinned to the bottom in front and revealed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Two cards, so the queue tail is mounted under the card: it must not
    // push the action row away from the bottom edge.
    final base = DateTime.now().subtract(const Duration(minutes: 5));
    await insertReviewCard(
      db,
      front: 'Pinned front',
      back: 'Pinned back',
      createdAt: base,
    );
    await insertReviewCard(
      db,
      front: 'Next front',
      back: 'Next back',
      createdAt: base.add(const Duration(minutes: 1)),
    );
    await pumpReview(tester, db, theme: appLightTheme());

    // The body's last token: 16 px page padding above the viewport bottom.
    const bottom = 891.0 - FeatureMetrics.pageHorizontal;
    final promptBefore = tester.getRect(
      find.byKey(const ValueKey('review-front')),
    );
    final show = tester.getRect(
      find.byKey(const ValueKey('review-show-answer')),
    );
    expect(find.byKey(const ValueKey('review-up-next')), findsOneWidget);
    expect(show.bottom, bottom);
    expect(show.height, FeatureMetrics.controlHeight);

    await tester.tap(find.byKey(const ValueKey('review-show-answer')));
    await tester.pumpAndSettle();

    // The prompt stays pinned at the top through the reveal...
    final promptAfter = tester.getRect(
      find.byKey(const ValueKey('review-front')),
    );
    expect(promptAfter.top, promptBefore.top);
    expect(promptAfter.left, promptBefore.left);
    // ...and the grade row owns the same bottom edge the CTA had. The card
    // grew into the spacer/scroll region, not into the action row.
    for (final rating in Rating.values) {
      final grade = tester.getRect(
        find.byKey(ValueKey('review-grade-${rating.name}')),
      );
      expect(grade.bottom, bottom, reason: rating.name);
      // The interval preview line can make a grade taller than the 48 px
      // minimum, but the touch target must never shrink below it.
      expect(
        grade.height,
        greaterThanOrEqualTo(FeatureMetrics.controlHeight),
        reason: rating.name,
      );
    }

    await unmount(tester);
  });

  testWidgets('the in-card answer divider lands on a solid token row', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Div front', back: 'Div back');
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      await pumpReview(tester, db, theme: theme);
      await tester.tap(find.byKey(const ValueKey('review-show-answer')));
      await tester.pumpAndSettle();

      final dividers = tester
          .widgetList<Divider>(
            find.descendant(
              of: find.byType(Card),
              matching: find.byType(Divider),
            ),
          )
          .toList();
      expect(dividers, hasLength(2));
      // The change is scoped to the answer divider: the meta/prompt rule keeps
      // the theme's single-pixel line.
      final meta = dividers.singleWhere((divider) => divider.height == 1);
      expect(meta.thickness, isNot(2));
      final answer = dividers.singleWhere((divider) => divider.height == 32);

      // At the golden's half-row offset a 1 px line paints two 50% rows and
      // no row carries the solid token (#B1AFB9 light = 2.08:1 on the card,
      // #63646C dark = 1.81). Two px always contains a fully covered row at
      // dpr 1 whatever the offset.
      expect(answer.thickness, 2);
      // Inherited from the theme rule token, not a local colour.
      expect(answer.color, isNull);
      expect(theme.dividerTheme.color, theme.dividerColor);

      final box = tester.getRect(find.byWidget(answer));
      expect(box.height, 32);
      final lineTop = box.top + (box.height - answer.thickness!) / 2;
      // A whole device row [ceil(lineTop), ceil(lineTop) + 1] is covered.
      expect(
        lineTop.ceil() + 1,
        lessThanOrEqualTo(lineTop + answer.thickness!),
      );

      await unmount(tester);
    }
  });

  testWidgets('the app shell opens Review from the bottom navigation', (
    tester,
  ) async {
    await insertReviewCard(db, front: 'Nav card', back: 'Nav answer');
    await pumpApp(tester, db);

    expect(find.text('Mistake Vault'), findsOneWidget);
    // The banner belongs to the Vault/home surface...
    expect(find.byType(StudyAdBanner), findsOneWidget);

    await tester.tap(find.byIcon(Icons.school_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Nav card'), findsOneWidget);
    expect(find.text('Mistake Vault'), findsNothing);
    // ...and collapses with it on the Review tab (the one banner instance
    // stays mounted for the shell's lifetime and only its visibility flips).
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a hidden Review tab stops listening and re-listens when shown', (
    tester,
  ) async {
    await _pumpVisibilityHost(tester, db, reviewVisible: true);
    expect(find.byKey(const ValueKey('review-empty')), findsWidgets);

    // Hide the tab: the queue subscriptions are paused, so a database write
    // must not reach the (still mounted) screen.
    await _pumpVisibilityHost(tester, db, reviewVisible: false);
    await insertReviewCard(db, front: 'While hidden');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('review-empty'), skipOffstage: false),
      findsWidgets,
    );
    expect(find.text('While hidden', skipOffstage: false), findsNothing);

    // Shown again: it re-subscribes and the waiting card arrives.
    await _pumpVisibilityHost(tester, db, reviewVisible: true);
    await tester.pumpAndSettle();
    expect(find.text('While hidden'), findsWidgets);

    await unmount(tester);
  });
}

/// A two-tab host: Review is index 0 and a blank tab is index 1.
Future<void> _pumpVisibilityHost(
  WidgetTester tester,
  AppDatabase db, {
  required bool reviewVisible,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: IndexedStack(
        index: reviewVisible ? 0 : 1,
        children: [
          TabVisibility(
            visible: reviewVisible,
            child: ReviewScreen(
              cards: CardRepository(db),
              reviews: ReviewRepository(db, SettingsRepository(db)),
            ),
          ),
          const SizedBox.shrink(),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Holds [CardRepository.cardsByIds] until the test releases it, so the first
/// queue emission is guaranteed to arrive before the plan's rows.
class _DelayedPlannedLoad extends CardRepository {
  // CardRepository's positional field is private to its library, so it
  // cannot be forwarded as a super parameter.
  // ignore: use_super_parameters
  _DelayedPlannedLoad(AppDatabase db) : super(db);

  final Completer<void> _released = Completer<void>();

  void release() => _released.complete();

  @override
  Future<List<CardRow>> cardsByIds(Iterable<int> ids) async {
    await _released.future;
    return super.cardsByIds(ids);
  }
}
