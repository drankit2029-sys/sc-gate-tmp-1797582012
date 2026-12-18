import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/vault/capture/capture_flow.dart';
import 'package:study_companion/feature/vault/ui/vault_list_screen.dart';
import 'package:study_companion/core/theme/app_theme.dart';

import 'vault_test_support.dart';

/// Types into the search field and lets the 250 ms debounce fire.
Future<void> searchFor(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('vault-search')), text);
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pumpAndSettle();
}

/// A CardRepository whose card stream always fails, for the error-state test.
class _FailingCards extends CardRepository {
  // The super parameter would be the private _db, unreachable from this
  // library, so the positional pass-through stays explicit.
  // ignore: use_super_parameters
  _FailingCards(AppDatabase db) : super(db);

  @override
  Stream<List<CardRow>> watchVaultCards({
    String query = '',
    String? cause,
    int limit = CardRepository.defaultVaultLimit,
  }) =>
      // The real repository's watch stream is broadcast (the vault body and
      // the FAB both listen); mirror that instead of a single-subscription
      // error stream.
      Stream<List<CardRow>>.error(StateError('boom')).asBroadcastStream();
}

/// 1x1 transparent PNG, so the thumbnail decodes instead of erroring.
const String _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=';

String _writeTinyPng() {
  final dir = Directory.systemTemp.createTempSync('vault_ui_test');
  // Deliberately left in the OS temp directory: the Image.file read can still
  // be in flight when the test ends, and deleting the file would turn that
  // into an unhandled async error.
  final file = File('${dir.path}/mistake.png')
    ..writeAsBytesSync(base64Decode(_tinyPngBase64));
  return file.path;
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('memory-deck cards stay out of the Mistake Vault', (
    tester,
  ) async {
    await insertVaultCard(db, front: 'Real mistake');
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            front: 'Memory card',
            back: 'Answer',
            cardType: 'memory',
            createdAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          ),
        );
    await pumpVault(tester, db);

    expect(find.text('Real mistake'), findsOneWidget);
    expect(find.text('Memory card'), findsNothing);

    // Dispose the tree so the screen's minute-tick timer is cancelled before
    // the framework's pending-timer check.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('search filters front, back and tags case-insensitively', (
    tester,
  ) async {
    await insertVaultCard(
      db,
      front: 'Alpha mistake',
      back: 'forgot units',
      tags: ['kinematics'],
    );
    await insertVaultCard(
      db,
      front: 'Beta mistake',
      back: 'sign flip',
      tags: ['Optics'],
    );
    await pumpVault(tester, db);

    expect(find.text('Alpha mistake'), findsOneWidget);
    expect(find.text('Beta mistake'), findsOneWidget);
    // A non-empty vault keeps the FAB as the add affordance.
    expect(find.byType(FloatingActionButton), findsOneWidget);
    // Round-53: the 56 px FAB carries the M3 standard 24 px icon box. The
    // golden's 14 x 14 plus is the add glyph's ink inside that box, not a
    // shrunken icon (24/56 is the standard ratio).
    expect(
      tester.getSize(find.byType(FloatingActionButton)),
      const Size(56, 56),
    );
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(FloatingActionButton),
          matching: find.byType(Icon),
        ),
      ),
      const Size(24, 24),
    );

    await searchFor(tester, 'ALPHA');
    expect(find.text('Alpha mistake'), findsOneWidget);
    expect(find.text('Beta mistake'), findsNothing);

    await searchFor(tester, 'UNITS');
    expect(find.text('Alpha mistake'), findsOneWidget);
    expect(find.text('Beta mistake'), findsNothing);

    await searchFor(tester, 'optics');
    expect(find.text('Alpha mistake'), findsNothing);
    expect(find.text('Beta mistake'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('cause chips filter the list', (tester) async {
    await insertVaultCard(db, front: 'Application card', cause: 'A');
    await insertVaultCard(db, front: 'Retention card', cause: 'R');
    await insertVaultCard(db, front: 'Uncaused card');
    await pumpVault(tester, db);

    await tester.tap(find.byKey(const ValueKey('cause-filter-A')));
    await tester.pumpAndSettle();
    expect(find.text('Application card'), findsOneWidget);
    expect(find.text('Retention card'), findsNothing);
    expect(find.text('Uncaused card'), findsNothing);

    ChoiceChip chip(String key) =>
        tester.widget<ChoiceChip>(find.byKey(ValueKey(key)));
    expect(chip('cause-filter-A').labelStyle?.fontWeight, FontWeight.w600);
    expect(chip('cause-filter-all').labelStyle?.fontWeight, FontWeight.normal);

    await tester.tap(find.byKey(const ValueKey('cause-filter-all')));
    await tester.pumpAndSettle();
    expect(find.text('Application card'), findsOneWidget);
    expect(find.text('Retention card'), findsOneWidget);
    expect(find.text('Uncaused card'), findsOneWidget);
    expect(chip('cause-filter-all').labelStyle?.fontWeight, FontWeight.w600);
    expect(chip('cause-filter-A').labelStyle?.fontWeight, FontWeight.normal);

    await unmount(tester);
  });

  testWidgets(
    'cause chips are 48dp tall and carry an explicit selected state',
    (tester) async {
      await insertVaultCard(db, front: 'One card');
      await pumpVault(tester, db);

      final all = find.byKey(const ValueKey('cause-filter-all'));
      final causeA = find.byKey(const ValueKey('cause-filter-A'));
      expect(tester.getSize(all).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(causeA).height, greaterThanOrEqualTo(48));

      final scheme = Theme.of(tester.element(all)).colorScheme;
      // The chip side is theme-owned: no local override in either state.
      expect(tester.widget<ChoiceChip>(all).side, isNull);
      expect(tester.widget<ChoiceChip>(causeA).side, isNull);
      expect(
        tester.widget<ChoiceChip>(all).selectedColor,
        scheme.secondaryContainer,
      );
      expect(
        tester.widget<ChoiceChip>(all).checkmarkColor,
        scheme.onSecondaryContainer,
      );
      // Selection is fill + weight, not just a border.
      expect(
        tester.widget<ChoiceChip>(all).labelStyle?.fontWeight,
        FontWeight.w600,
      );
      expect(
        tester.widget<ChoiceChip>(causeA).labelStyle?.fontWeight,
        FontWeight.normal,
      );
      expect(
        tester.widget<ChoiceChip>(causeA).backgroundColor,
        scheme.surfaceContainerLow,
      );

      await tester.tap(causeA);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(all).selected, isFalse);
      expect(tester.widget<ChoiceChip>(causeA).selected, isTrue);
      expect(
        tester.widget<ChoiceChip>(causeA).selectedColor,
        scheme.secondaryContainer,
      );

      await unmount(tester);
    },
  );

  testWidgets('filter chips keep the 8 dp box rhythm with a 12 px fill gap', (
    tester,
  ) async {
    await insertVaultCard(db, front: 'One card');
    await pumpVault(tester, db);

    final all = tester.getRect(find.byKey(const ValueKey('cause-filter-all')));
    final causeA = tester.getRect(find.byKey(const ValueKey('cause-filter-A')));
    // The layout gap is the shared 8 token (= controlGap). A report's mean
    // 12.4 is measured fill-to-fill: 8 + the 2 px chip side on each
    // neighbour = 12, plus AA noise.
    expect(causeA.left - all.right, FeatureMetrics.filterChipGap);
    expect(FeatureMetrics.filterChipGap, FeatureMetrics.controlGap);

    await unmount(tester);
  });

  testWidgets('page rule is inset to the 16dp content grid', (tester) async {
    await pumpVault(tester, db);

    // Empty vault: no chip row, so no page rule under the search field - the
    // field's own outline is the only boundary there (the two rules read as a
    // double border when both were drawn).
    expect(find.byType(Divider), findsNothing);

    await insertVaultCard(db, front: 'Rule card');
    await pumpVault(tester, db);

    final divider = tester.widget<Divider>(find.byType(Divider).first);
    expect(divider.indent, 16);
    expect(divider.endIndent, 16);

    // Round-53 rhythm: the chip row is one [controlGap] below the search
    // field and one [controlGap] above the divider. Before, the field sat
    // 4 px above the chips and the chip ring fused with the divider (0 px).
    final searchRect = tester.getRect(
      find.byKey(const ValueKey('vault-search')),
    );
    final chipRect = tester.getRect(
      find.byKey(const ValueKey('cause-filter-all')),
    );
    final dividerRect = tester.getRect(find.byType(Divider).first);
    expect(chipRect.top - searchRect.bottom, FeatureMetrics.controlGap);
    expect(dividerRect.top - chipRect.bottom, FeatureMetrics.controlGap);

    await unmount(tester);
  });

  testWidgets('search field and empty-state CTA meet the 48dp target', (
    tester,
  ) async {
    await pumpVault(tester, db);

    final search = find.byKey(const ValueKey('vault-search'));
    expect(tester.getSize(search).height, greaterThanOrEqualTo(48));
    final cta = find.byKey(const ValueKey('vault-empty-add'));
    expect(tester.getSize(cta).height, greaterThanOrEqualTo(48));
    // The CTA is full-width inside its card, matching the wide CTAs on the
    // focus/OMR/review screens.
    expect(
      tester.getSize(cta).width,
      tester
          .getSize(find.ancestor(of: cta, matching: find.byType(Column)).first)
          .width,
    );
    // The empty state is anchored on a card surface, not the raw page.
    expect(find.ancestor(of: cta, matching: find.byType(Card)), findsOneWidget);
    // ...and it is the only primary add action: the FAB is hidden while the
    // empty card carries the same action.
    expect(find.byType(FloatingActionButton), findsNothing);

    // No widget-local border: the shared input decoration theme owns the
    // field boundary.
    expect(tester.widget<TextField>(search).decoration?.border, isNull);

    await unmount(tester);
  });

  testWidgets('empty state is top-anchored below the search field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: VaultListScreen(
          cards: CardRepository(db),
          settings: SettingsRepository(db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final search = tester.getRect(find.byKey(const ValueKey('vault-search')));
    final list = tester.getRect(find.byType(ListView));
    final card = tester.getRect(find.byType(Card).first);

    // The search field's 4 px empty-state composition inset, then the page
    // token at the top of the scrollable column.
    expect(list.top - search.bottom, 4);
    expect(card.top - list.top, FeatureMetrics.pageHorizontal);
    expect(card.top, 132); // 56 app bar + 8 + 48 field + 4 + 16 list padding
    // The void is all below the card now: the old upper-third anchor put the
    // ring at y289-563 (173 px above / 328 below).
    expect(891 - card.bottom, greaterThan(400));

    await unmount(tester);
  });

  testWidgets('delete asks first, then undo reinserts card and reviews', (
    tester,
  ) async {
    final card = await insertVaultCard(db, front: 'Delete me', back: 'bye');
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: card.id,
            reviewedAt: DateTime(2026, 1, 2),
            rating: 3,
            elapsedDays: 0,
            scheduledDaysBefore: 0,
            stabilityAfter: 1.5,
            difficultyAfter: 5,
            stateAfter: 'review',
          ),
        );
    await pumpVault(tester, db);

    // Cancel keeps the card.
    await tester.tap(find.byTooltip('Card actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this mistake?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete me'), findsOneWidget);

    // Confirm removes it and offers undo.
    await tester.tap(find.byTooltip('Card actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete me'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Delete me'), findsOneWidget);
    final restoredCards = await allVaultCards(db);
    expect(restoredCards, hasLength(1));
    final restoredReviews = await db.select(db.reviews).get();
    expect(restoredReviews, hasLength(1));
    expect(restoredReviews.single.cardId, restoredCards.single.id);
    expect(
      restoredReviews.single.cardId,
      isNot(card.id),
      reason: 'undo reinserts the card under a new auto-increment id',
    );
    // The reinserted tile enters through the shared motion tokens instead of
    // popping into the list.
    expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('capture hands the image to the editor, which saves it', (
    tester,
  ) async {
    final imagePath = _writeTinyPng();
    var started = 0;
    await pumpVault(
      tester,
      db,
      captureFlow: (context) async {
        started++;
        return CaptureOutcome.image(imagePath);
      },
    );

    // Empty vault: the card CTA is the single add affordance (no FAB).
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.byKey(const ValueKey('vault-empty-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(started, 1);
    // The editor is the single save point: nothing is inserted yet.
    expect(find.text('New mistake'), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-image')), findsOneWidget);
    expect(await allVaultCards(db), isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('editor-front')),
      'Photo mistake',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final cards = await allVaultCards(db);
    expect(cards, hasLength(1));
    expect(cards.single.imagePath, imagePath);
    expect(find.text('Photo mistake'), findsOneWidget);
    expect(find.text('Photo'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('no cards and no search matches use different copy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpVault(tester, db);
    expect(find.text('No mistakes logged yet'), findsOneWidget);
    // The empty state hides the FAB, so the copy must point at the in-card CTA.
    expect(
      find.text(
        'Tap Add your first mistake to capture one, then review it from the '
        'Review tab.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Tap +'), findsNothing);
    // A totally empty vault hides the cause filters and offers a CTA.
    expect(find.byKey(const ValueKey('cause-filter-all')), findsNothing);
    expect(find.byKey(const ValueKey('vault-empty-add')), findsOneWidget);

    await insertVaultCard(db, front: 'Only card');
    await tester.pumpAndSettle();
    // Once a card exists the chips come back for filtering.
    expect(find.byKey(const ValueKey('cause-filter-all')), findsOneWidget);

    await searchFor(tester, 'zzz');
    expect(find.text('No matching mistakes'), findsOneWidget);
    expect(find.text('No mistakes logged yet'), findsNothing);
    // The body is one keyed cross-fade, so every state change is animated.
    expect(find.byKey(const ValueKey('vault-body-switcher')), findsOneWidget);

    // The only recovery action is a real 48 px control, not the 73x11 ink
    // run the round-52 golden measured (x169-241, y582-592, both themes):
    // it keeps the outlined-button language of the vault card actions and
    // takes the control height and the full column width, so it is as
    // tappable - and as visibly bounded - as the empty state's CTA.
    final clear = find.byKey(const ValueKey('vault-no-matches-clear'));
    final clearSize = tester.getSize(clear);
    expect(
      clearSize.height,
      greaterThanOrEqualTo(FeatureMetrics.controlHeight),
    );
    // On the page rail, matching the search field above it: 379 px wide
    // (x16-394 inclusive), not the old 363 px (x24-386) - round-57 counts.
    final clearRect = tester.getRect(clear);
    expect(clearRect.left, FeatureMetrics.pageHorizontal);
    expect(clearRect.right, 411 - FeatureMetrics.pageHorizontal);
    expect(clearRect.width, 411 - 2 * FeatureMetrics.pageHorizontal);
    expect(
      tester
          .widget<OutlinedButton>(clear)
          .style!
          .minimumSize!
          .resolve(<WidgetState>{})!
          .height,
      FeatureMetrics.controlHeight,
    );
    // A painted boundary, not just ink: the button's Material carries an
    // outlined shape with a solid, non-zero side, so the 48 px box is the
    // visible affordance (round 56; before it was a transparent text run).
    final buttonMaterial = tester.widget<Material>(
      find.descendant(of: clear, matching: find.byType(Material)).first,
    );
    final border = (buttonMaterial.shape! as OutlinedBorder).side;
    expect(border.style, BorderStyle.solid);
    expect(border.width, greaterThanOrEqualTo(1));
    expect(border.color.a, greaterThan(0));

    await tester.tap(find.text('Clear filters'));
    // One SQL round-trip: the cleared filters re-subscribe, the fresh list
    // arrives on the next emission.
    await tester.pumpAndSettle();
    expect(find.text('Only card'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a failing card stream shows an error state with Retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: VaultListScreen(
          cards: _FailingCards(db),
          settings: SettingsRepository(db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load the vault'), findsOneWidget);
    expect(find.byKey(const ValueKey('vault-error-retry')), findsOneWidget);
    expect(find.byKey(const ValueKey('vault-body-switcher')), findsOneWidget);

    // Retry re-subscribes; the fake keeps failing, so the error state stays.
    await tester.tap(find.byKey(const ValueKey('vault-error-retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load the vault'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('empty state scrolls instead of overflowing when short', (
    tester,
  ) async {
    // The app shell can leave the vault a very short content area (storage
    // banner + bottom navigation at 800x600); the Card must scroll, not throw.
    tester.view.physicalSize = const Size(800, 220);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpVault(tester, db);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('vault-empty-add')), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a scheduled card shows its due chip on the tile', (
    tester,
  ) async {
    await insertVaultCard(
      db,
      front: 'Scheduled card',
      dueAt: DateTime.now().add(const Duration(days: 3)),
    );
    await pumpVault(tester, db);

    expect(find.byKey(const ValueKey('vault-due-chip')), findsOneWidget);
    expect(find.text('in 3 d'), findsOneWidget);

    // The due chip is a Highest fill, which is only 1.72:1 on the light card;
    // its boundary comes from the outline token, not the fill.
    final chip = find.byKey(const ValueKey('vault-due-chip'));
    final scheme = Theme.of(tester.element(chip)).colorScheme;
    final decoration =
        tester
                .widget<Container>(
                  find
                      .ancestor(of: chip, matching: find.byType(Container))
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, scheme.surfaceContainerHighest);
    expect((decoration.border as Border).top.color, scheme.outlineVariant);

    await unmount(tester);
  });

  testWidgets('a never-reviewed card shows a New chip', (tester) async {
    await insertVaultCard(db, front: 'Fresh card');
    await pumpVault(tester, db);

    // No due date yet: the tile says New instead of showing nothing, so a
    // just-logged card does not look scheduled (round 24 panel).
    expect(find.byKey(const ValueKey('vault-new-chip')), findsOneWidget);
    expect(find.byKey(const ValueKey('vault-due-chip')), findsNothing);

    await unmount(tester);
  });

  testWidgets('cause and due tags are compact labels, not 48 px pills', (
    tester,
  ) async {
    await insertVaultCard(
      db,
      front: 'Tagged card',
      cause: 'A',
      dueAt: DateTime.now().add(const Duration(days: 3)),
    );
    await pumpVault(tester, db);

    // Round-58: non-interactive tags are 24 tall (16 px label line + 2 * 4
    // padding), not the 48 of a control. The due tag adds its 2 px boundary
    // on each side, so its box is 28.
    final cause = find.ancestor(
      of: find.text('A Application'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(cause.first).height, 24);

    final due = find.ancestor(
      of: find.byKey(const ValueKey('vault-due-chip')),
      matching: find.byType(Container),
    );
    expect(tester.getSize(due.first).height, 28);

    await unmount(tester);
  });

  testWidgets('AppBar action icon lands on the 16 rail', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpVault(tester, db);

    final info = find.byIcon(Icons.info_outline);
    // The 24 px icon box ends at pixel 394 = the 16 px rail (411 - 16), the
    // same rail the cards, search field and FAB end on.
    expect(tester.getRect(info).right, 411 - 16);
    // The 48 px target keeps the M3-standard 4 px inset from the page edge
    // (IconButton centres the icon 12 px in: 4 + 12 = 16).
    final action = tester.getRect(
      find.ancestor(of: info, matching: find.byType(IconButton)).first,
    );
    expect(action.size, const Size(48, 48));
    expect(action.right, 411 - 4);

    await unmount(tester);
  });

  testWidgets('card overflow target ends on the 16 rail with a 48 px box', (
    tester,
  ) async {
    await insertVaultCard(db, front: 'Rail card');
    await pumpVault(tester, db);

    final cardFinder = find
        .ancestor(of: find.text('Rail card'), matching: find.byType(Card))
        .first;
    final card = tester.getRect(cardFinder);

    final tile = tester.widget<ListTile>(
      find
          .ancestor(of: find.text('Rail card'), matching: find.byType(ListTile))
          .first,
    );
    // M3's default end inset is 24; the card's content rail is 16 on both
    // sides, so the trailing box shares it with the leading content.
    expect(
      tile.contentPadding,
      const EdgeInsetsDirectional.only(start: 16, end: 16),
    );

    final overflow = tester.getRect(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    // The 48 px target is preserved; only its box moves onto the rail.
    expect(overflow.size, const Size(48, 48));
    expect(card.right - overflow.right, 16);

    await unmount(tester);
  });

  testWidgets('vault list starts one token below the filter divider', (
    tester,
  ) async {
    await insertVaultCard(db, front: 'Spaced card');
    await pumpVault(tester, db);

    final divider = tester.getRect(find.byType(Divider).first);
    final cardFinder = find
        .ancestor(of: find.text('Spaced card'), matching: find.byType(Card))
        .first;
    final card = tester.getRect(cardFinder);
    final margin = tester.widget<Card>(cardFinder).margin! as EdgeInsets;
    // List top padding [FeatureMetrics.controlGap] plus the card's own 4 px
    // vertical margin: the painted ring is 12 px below the 1 px rule (it was
    // 4). getRect(Card) includes the margin, so the ring is at top + margin.
    expect(
      card.top + margin.top - divider.bottom,
      FeatureMetrics.controlGap + margin.top,
    );

    await unmount(tester);
  });

  testWidgets('tapping a card opens the editor', (tester) async {
    await insertVaultCard(db, front: 'Open me', cause: 'T');
    await pumpVault(tester, db);

    // The row is a card surface, so the populated vault is not a flat field.
    final rowCard = find
        .ancestor(of: find.text('Open me'), matching: find.byType(Card))
        .first;
    expect(rowCard, findsOneWidget);
    // Symmetric page grid: the list pads 16 and the card keeps its horizontal
    // margin, so both insets match.
    final rowRect = tester.getRect(rowCard);
    final viewWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(rowRect.left, greaterThan(0));
    expect(rowRect.left, moreOrLessEquals(viewWidth - rowRect.right));
    // 4 px vertical margin each = the 8 px list-row rhythm shared with the
    // syllabus (r46 exact page bands y261-268 / y449-456; the vault's are
    // y273-280 / y461-468 since round 53 moved its filter bar to the 8/8
    // rhythm); zero horizontal so the list padding is the card edge.
    expect(
      tester.widget<Card>(rowCard).margin,
      const EdgeInsets.symmetric(vertical: 4),
    );
    // The list footer explains the row gestures instead of ending in a void.
    expect(find.byKey(const ValueKey('vault-list-footer')), findsOneWidget);
    expect(
      find.textContaining('tap to edit, swipe left to delete'),
      findsOneWidget,
    );

    await tester.tap(find.text('Open me'));
    await tester.pumpAndSettle();

    expect(find.text('Edit mistake'), findsOneWidget);
    final front = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-front')),
    );
    expect(front.controller!.text, 'Open me');

    await unmount(tester);
  });

  testWidgets('the due chip re-evaluates as the day rolls over', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 16, 23, 59, 30);
    await insertVaultCard(
      db,
      front: 'Due tomorrow morning',
      back: 'answer',
      dueAt: DateTime(2026, 12, 17, 10),
    );
    await pumpVault(tester, db, clock: () => now);

    expect(find.text('Due tomorrow'), findsOneWidget);

    // The chip is computed at build time: without the minute tick it would
    // still say "Due tomorrow" after midnight (round 30 panel).
    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 1));

    expect(find.text('Due today'), findsOneWidget);
    expect(find.text('Due tomorrow'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
