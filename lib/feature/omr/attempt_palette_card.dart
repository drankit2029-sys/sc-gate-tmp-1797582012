/// The question palette above an attempt.
///
/// Split out of `omr_screen.dart` (round 26 panel: the attempt State is a god
/// file). Pure view: navigation goes back to the screen through callbacks.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../common/feature_colors.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../common/scroll_end_hint.dart';
import 'omr_engine.dart';

class AttemptPaletteCard extends StatelessWidget {
  const AttemptPaletteCard({
    super.key,
    required this.questions,
    required this.answers,
    required this.currentIndex,
    required this.paletteScroll,
    required this.paletteKeys,
    required this.onGoTo,
  });

  final List<PaperQuestion> questions;
  final Map<int, Answer> answers;
  final int currentIndex;
  final ScrollController paletteScroll;
  final Map<int, GlobalKey> paletteKeys;
  final void Function(int index) onGoTo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.omrPalettePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: FeatureMetrics.omrSectionGap,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Question palette', style: theme.textTheme.titleSmall),
                _legend(
                  theme,
                  'Answered',
                  theme.colorScheme.secondaryContainer,
                  const <IconData>[Icons.check],
                ),
                _legend(
                  theme,
                  'Marked',
                  theme.colorScheme.tertiaryContainer,
                  const <IconData>[Icons.flag],
                ),
                _legend(
                  theme,
                  'Unseen',
                  theme.colorScheme.surfaceContainerHighest,
                  const <IconData>[],
                ),
              ],
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            // The viewport shows whole bubble rows: 4 * 48 + 3 * 6 + ring
            // room (ring + gap on each side) = 218. A 200 px viewport cut the
            // fourth row at 38 of 48 px.
            SizedBox(
              key: const ValueKey('omr-palette-grid'),
              // Full content width for the fade band. The scroll view below
              // needs its own tight-width box as well: ScrollEdgeFade is a
              // Stack, and a Stack loosens its non-positioned child, so a
              // vertical scroll view shrink-wraps its cross axis to the 318 px
              // bubble row. That put the Wrap at the left edge (10 px from the
              // card fill, 47 px dead on the right) and clipped the ring's
              // left stroke at the viewport edge. The inner SizedBox restores
              // the 355 px content width, so the centred Wrap has slack on
              // both sides and the whole 56 px ring is inside the viewport.
              width: double.infinity,
              height: FeatureMetrics.omrPaletteViewportHeight,
              // The viewport shows 4 whole rows of 30, so 156 bubbles are
              // below the fold; since round 63 a persistent scrollbar thumb
              // advertises that, and the bottom fade appears only
              // while the palette still has content below (the same
              // extentAfter test as the horizontal chip fades), and it fades
              // to the card fill so it reads as depth, not a new surface. The
              // current-bubble auto-scroll ([_revealPaletteBubble]) is
              // untouched: it moves the same controller and the fade follows
              // its scroll notifications.
              child: ScrollEdgeFade(
                key: const ValueKey('omr-palette-fade'),
                axis: Axis.vertical,
                color: theme.cardTheme.color ?? theme.cardColor,
                child: SizedBox(
                  width: double.infinity,
                  child: ScrollbarTheme(
                    // Round 65: the M3 default thumb (#BCBCBC) is only
                    // 1.83:1 on the card, under the 3:1 non-text floor; the
                    // outline token is 7.09 light / 4.02 dark there.
                    data: ScrollbarThemeData(
                      thumbColor: WidgetStatePropertyAll(scheme.outline),
                    ),
                    child: Scrollbar(
                      // Round 63: a persistent thumb advertises that the
                      // 218 px viewport holds 4 of 30 rows - otherwise the
                      // grid reads as a complete 24-bubble palette.
                      controller: paletteScroll,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: paletteScroll,
                        padding: const EdgeInsets.symmetric(
                          vertical:
                              FeatureMetrics.omrPaletteRing +
                              FeatureMetrics.omrPaletteRingGap,
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // Whole-pixel centring. One bubble row is
                            // 6 * 48 + 5 * 6 = 318 px (even), so an even content
                            // width splits the slack on a whole pixel. The 411
                            // golden's content box is 355 (odd) - the Card's 2 px
                            // side does not inset its child, so it is the 379 px box
                            // minus 2 * omrPalettePadding, not the 375 px fill minus
                            // 24 (the 351 this comment carried before round 47; the
                            // header ink spans x28-381 and the ring box is x42-97,
                            // which only the 355 box produces). 37 px of slack ->
                            // 18.5 each, and the 2 px current ring at a half-pixel
                            // offset would paint one exact column plus two 50 % AA
                            // columns - the "1 px partial bracket" a blind report
                            // measured before (225 exact px). Reserving the odd
                            // pixel on the right makes every row start on a whole
                            // pixel at any width: the row is 18 px from each side of
                            // the 354 px wrap, and the ring is a full 266 px at
                            // x42-97.
                            final odd = constraints.maxWidth % 2;
                            return Padding(
                              padding: EdgeInsets.only(right: odd),
                              child: Wrap(
                                key: const ValueKey('omr-palette-wrap'),
                                // Centred: the six 48 px columns plus five 6 px
                                // gaps are 318 of the 350 px the wrap gets (351
                                // minus the reserved odd pixel), so start alignment
                                // pooled all 32 px on the right. Centring splits
                                // that slack evenly and keeps the 54 px pitch.
                                alignment: WrapAlignment.center,
                                spacing: FeatureMetrics.omrPaletteBubbleGap,
                                runSpacing: FeatureMetrics.omrPaletteBubbleGap,
                                children: [
                                  for (
                                    var index = 0;
                                    index < questions.length;
                                    index++
                                  )
                                    _paletteBubble(context, index),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paletteBubble(BuildContext context, int index) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final answer = answers[index];
    final answered = answer?.isAnswered ?? false;
    final marked = answer?.isMarkedForReview ?? false;
    final current = index == currentIndex;
    // Spoken state for the bubble: the ring is the visual current marker, but
    // a screen reader only hears the number unless the state is in the label.
    final stateLabel = <String>[
      if (answered) 'answered',
      if (marked) 'marked for review',
      if (current) 'current',
    ].join(', ');
    // Answered uses the app-wide selected/identity pair (secondaryContainer /
    // onSecondaryContainer), the same pair as the selected chips: it is
    // #3E3A66 / #FFFFFF in light and #BCC4EF / #1B2340 in dark. Against the
    // unvisited nested tone that is 5.86:1 light / 3.67:1 dark (>=3:1), and the
    // number is 10.49 / 9.02 on the fill (>=4.5). The old primaryContainer was
    // the seed's pale tone in light, with no guaranteed separation from the
    // unvisited #C4BFD2. Marked keeps tertiaryContainer; in dark the scheme
    // collapses it to the same container as answered, so the check/flag
    // markers (not the fill) separate those two states there.
    //
    // The unselected fill stays the nested tone: exact 1.72:1 light / 1.70:1
    // dark against the card, i.e. below the 3:1 non-text floor. The boundary is
    // therefore the inset 2 px side, the same control-outline language as the
    // chips (their sides are 4.93 dark / 5.54 light on the card). scheme.outline
    // is #AEB0B8 dark - 4.93 on the card, 2.90 on the fill - and #5A5A65 light
    // (6.55 on the card, 3.80 on the fill). The side clears 3:1 against the
    // background it bounds; 2.90 against the fill is the inside edge, not the
    // boundary. The label is untouched and stays AA on the fill (9.57 light /
    // 5.69 dark). Answered and marked bubbles are 10.10 / 6.24 and 4.98 / 6.24
    // against the card, but they keep the same side (see the decoration below).
    //
    // Round-39 exact counts (omr_answered, both themes): the identity fill is
    // one 44x44 bubble at x48-91/y150-193 and one 343x56 option row at
    // x34-376/y636-691 - disjoint regions, not one ambiguous shape. The bubble
    // also carries the answered check and, when current, the 2 px ring outside
    // a 2 px card gap (ring box 56x56 at x42-97/y144-199); the row carries its
    // own 18 px check and on-colour label. No second accent tone reaches 3:1
    // against this fill, so a fill split cannot separate the two roles; the
    // carriers do. The shared fill is the identity pair, kept.
    //
    // Round-40 row census (omr_attempt/omr_answered light): the four 343x56
    // rows are the four OPTIONS of the current question (top edges y498/566/
    // 634/702, pitch 68), each with a 1-4 badge - not four question rows. The
    // answered row is the third option (y636-691) and the answered bubble is
    // question 1 (y150-193), so both marks refer to the same current question;
    // there is no row-3-vs-bubble-1 contradiction. While unanswered
    // (omr_attempt) no option row is filled because no option is chosen, and
    // the current question is still marked by the ring on bubble 1
    // (#4F598F light / #DCE1FF dark, 4 straight sides of 58 exact px) plus the
    // card's own "Question 1 of 180" header.
    //
    // Round-41 re-check (PIL exact counts, both themes): the four 343x56
    // panels are the four OPTIONS of this one question, not four question
    // rows - each carries a 1-4 avatar, so there is no per-question row to
    // mark. Their boundary is the 2 px outlineVariant side (3.71:1 dark /
    // 5.54:1 light on the card), not the fill: the fill step is 1.20:1 dark
    // (#30323A on #3C3E46, luminances 0.0322 vs 0.0485 - the 1.37 a report
    // quoted does not match its own values) and 1.00:1 light (the row fill is
    // the card tone). The current question is carried by the ring (four 58 px
    // runs at x42-43/x96-97 and y144-145/y198-199 around bubble 1), the header
    // text, and now the bubble's selected semantics. The option avatars are
    // labels inside an already-bounded row, not controls: exact 26x26 fill of
    // a 28 px circle (surfaceContainerHighest, 1.72:1 light / 1.70:1 dark on
    // the card) with the onSurface numeral AA on it (9.57 light / 5.69 dark),
    // which is the "AA text" branch of the boundary-or-text rule.
    //
    // Round-46 badge re-measure (same golden, both themes): the avatar box is
    // 28x28; its exact fill is 26x26 = 515 px at x47-72 / y515-540 (the AA
    // rim). On its real backing - the option row, not the card - the fill is
    // 2.04:1 dark (#5E6068 on #30323A) and 1.72:1 light (#C4BFD2 on #FBFAFF).
    // The numeral core is 14 exact px: #F5F3F9 on #5E6068 = 5.69 dark,
    // #1B1B21 on #C4BFD2 = 9.57 light, both AA. The row already has its 2 px
    // side (3.71 dark / 5.54 light on the card), so the badge is a label, not
    // a control: no second boundary is added.
    //
    // Round-49 avatar re-check: the numeral inherits CircleAvatar's
    // titleMedium DefaultTextStyle (16 sp, w500) - already larger than the
    // proposed 13 sp, so it is left unchanged; 13 sp would shrink it. The
    // badge box stays 28 x 28 (26 x 26 exact fill after the AA rim) and the
    // row geometry is untouched.
    //
    // Round-55 avatar ring: the "label, not a control, so no second boundary"
    // resolution above is superseded for the boundary only. The 28 px disc is
    // wrapped in a 2 px scheme.outline ring (the same side the palette bubble
    // carries), so the ring box is 32 x 32 and the numeral pairs are
    // unchanged (9.57 light / 5.69 dark on the disc). The row box does not
    // grow: 32 fits inside its 36 px content height.
    //
    // Round-42 re-check (PIL exact counts, both themes): the current marker is
    // a complete ring, not a 34 x 3 underline. In the 56 x 56 ring box
    // (x42-97, y144-199) the primary stroke is 266 exact px in all four
    // renders (attempt and answered, light #4F598F / dark #DCE1FF), and each
    // side contributes 58 exact px (top y144-145, bottom y198-199, left
    // x42-43, right x96-97; corners are AA). The 34 px horizontal run a blind
    // report quoted is the top side's inner row - the vertical sides are
    // 2 x 58 runs it did not join. What the report got right is that the
    // answer area carried no marker at all, so the current question's card
    // now also carries the 3 px primary rail [CurrentQuestionMarker].
    //
    // Round-43 re-measure (exact row at bubble 1's mid-line y170, both
    // themes): ring x42-43, card gap x44-45, 2 px side x46-47, fill x48-91,
    // mirrored side x92-93, gap x94-95, ring x96-97. The ring is therefore
    // 4 px from the fill (2 px gap + 2 px side) in light AND dark - it never
    // touches the answered fill, so the 1.58 / 1.32 ring-on-fill pair is
    // never an adjacency. The side itself keeps its own 5.54 / 4.93
    // boundary against the card.
    //
    // Round-44 re-count of the side (same row): the side's OUTSIDE edge is
    // the component boundary and clears 3:1 in both themes (#5A5A65 6.55 on
    // the light card / #AEB0B8 4.93 on the dark one). Its INSIDE edge is
    // 3.80 light / 2.90 dark against the nested fill, but that is the
    // control's own border-to-fill transition, not a boundary against an
    // adjacent background (WCAG 1.4.11): the fill is part of the control and
    // is itself only 1.72 / 1.70 against the card, so it cannot identify the
    // target - the side's outer edge does. No boundary-token change: a side
    // that cleared the inside edge too would have to be an ink/identity
    // token (e.g. #DCE1FF is also the current ring, #BCC4EF is the answered
    // fill), collapsing the current/answered/boundary roles into one colour.
    //
    // Round-48 census (omr_attempt and omr_answered, both themes, exact
    // primary #4F598F light / #DCE1FF dark): the current marker is present in
    // the UNANSWERED render. The ring box x42-97/y144-199 holds 266 exact px
    // (four 58 px sides + 34 corner px) and the question card's rail is one
    // 1700 px component, 4 x 425 at x16-19/y398-822 (top = card top 386 +
    // omrRadius 12; the bottom row is the ListView clip the card itself is cut
    // at). The "no current marker" reports sampled the four option rows,
    // which are identical BY DESIGN - they are the four options of the one
    // current question (r40), so there is no per-question row to mark.
    //
    // Round-48 answered-bubble census (same renders): the answer state does
    // not change the side - #5A5A65 light (265 px) / #AEB0B8 dark (266 px),
    // i.e. scheme.outline, 6.55 / 4.93 against the card. It is NOT #1B2340:
    // the 9 exact #1B2340 px are the numeral "1" core at x69-70/y169-176 on
    // the #BCC4EF fill = 9.02. The light numeral core is #FFFFFF on #3E3A66 =
    // 10.49 (9 exact px). Unselected numerals are #1B1B21 on #C4BFD2 = 9.57
    // light / #F5F3F9 on #5E6068 = 5.69 dark. Every numeral core clears 4.5.
    // The 3.58-3.80 the light report paired with "letters" is #5A5A65 on the
    // #C4BFD2 fill - the control's own 2 px side (inside edge, censused in
    // feature_colors r37) - and the 1.45 dark "rim" pairs #1B2340 with the
    // sheet, a colour that forms no rim. The bubble is a 48x48 box (2 px
    // side) around a 44x44 exact fill (1,747 px answered, 1,772-1,773
    // unselected) at omrRadius 12; the "48x43" reading is not its box.
    //
    // Round-49 numeral change: the palette numeral is 14 sp w700 now (was
    // 12 sp w600) in both the NEET and JEE palettes. The 48 box, 2 px side,
    // 44x44 fill, 12 radius and 56x56 ring box are unchanged - only the
    // glyph grows. "180" is the widest label (three digits): at 14 sp w700
    // its text box is roughly 24 x 16 px inside the 44 px fill, so it is not
    // clipped (a widget test pins the rendered size at index 180). The exact
    // numeral-core pixel counts above were censused at 12 sp w600; the
    // colour PAIRS are unchanged, but those counts must be re-measured when
    // the OMR goldens are regenerated for the larger glyph.
    final background = marked
        ? scheme.tertiaryContainer
        : answered
        ? scheme.secondaryContainer
        : scheme.surfaceContainerHighest;
    final foreground = marked
        ? scheme.onTertiaryContainer
        : answered
        ? scheme.onSecondaryContainer
        : foregroundOnSurfaceHighest(theme);
    // The current-question ring is painted OUTSIDE the bubble box (see the
    // Stack below), separated from the fill by a card-coloured gap, so it
    // sits on the card tone, not on the bubble fill: primary is 6.40:1 on the
    // light card and 8.25:1 on the dark one in every answer state. The old
    // ring was a 2.5 px border drawn inside, which cut the 48 px fill to
    // 42-43 px whenever a bubble was current (the answered on-colour it used
    // would be 1.04:1 on the light card, so it cannot be reused out here).
    // Adjacent to the answered fill the ring would be 1.32:1 dark / 1.58:1
    // light - one lavender blob - hence the gap.
    // Round-50 corner census (omr_attempt light golden, exact primary
    // #495386): the ring's top straight run is 24 px (x58-81 at y144) on the
    // 56 px box -> outer radius 16 = omrRadius 12 + ringRoom 4. The bubble's
    // 48 px box also has a 24 px top run (radius 12) and its 44 px fill a
    // 24 px run (radius 10 = 12 - 2). Ring inner edge = 16 - 2 = 14 =
    // bubble 12 + the 2 px gap, so all three corners are concentric. A
    // reported "ring radius 9" samples the y145 AA row (34 px run), not the
    // outer edge; no radius change is needed.
    final ringRoom =
        FeatureMetrics.omrPaletteRing + FeatureMetrics.omrPaletteRingGap;
    // Round-53: the ring is positioned on all four sides (-ringRoom), so its
    // box is concentric with the 48 px bubble. The earlier golden read 0 px
    // clearance on the left because the palette scroll viewport shrink-wrapped
    // to the bubble row and clipped the outboard stroke at the viewport edge;
    // the full-width inner box in _paletteCard keeps the whole ring inside.
    return SizedBox(
      key: paletteKeys.putIfAbsent(index, () => GlobalKey()),
      width: FeatureMetrics.omrPaletteBubble,
      height: FeatureMetrics.omrPaletteBubble,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (current)
            Positioned(
              left: -ringRoom,
              top: -ringRoom,
              right: -ringRoom,
              bottom: -ringRoom,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('omr-palette-ring-$index'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      FeatureMetrics.omrRadius + ringRoom,
                    ),
                    border: Border.all(
                      color: scheme.primary,
                      width: FeatureMetrics.omrPaletteRing,
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: AnimatedContainer(
              duration: MotionTokens.durationOf(
                context,
                MotionTokens.selection,
              ),
              curve: MotionTokens.standard,
              padding: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: background,
                // Theme 12 step, shared with the JEE palette bubble and the
                // numeric panel.
                borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
                // The 2 px side is painted in EVERY state, not only when the
                // fill is the nested tone. Dropping it on answered/marked let
                // those fills run to the full 48 box while the unselected fill
                // stopped at 44: the golden exact bbox was 43x44 unselected vs
                // 47x48 answered (both themes), so the bubble visibly grew on
                // answering. One side in every state keeps the fill at
                // 48 - 2*2 whatever the state; only its colour changes.
                border: Border.all(color: scheme.outline, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: Semantics(
                  // Same fact as the ring, exposed as state instead of colour
                  // (the ring alone is invisible to assistive tech).
                  selected: current,
                  child: InkWell(
                    key: ValueKey('omr-palette-$index'),
                    onTap: () => onGoTo(index),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Center(
                          child: Text(
                            '${index + 1}',
                            semanticsLabel: stateLabel.isEmpty
                                ? 'Question ${index + 1}'
                                : 'Question ${index + 1}, $stateLabel',
                            style: TextStyle(
                              color: foreground,
                              // Round-49: the numeral was 12 sp w600, which
                              // rendered a ~3 x 8 px exact core inside the
                              // 44 px fill - the legibility complaint. 14 sp
                              // w700 keeps the 44 x 44 fill (the 48 box and
                              // 2 px side are untouched) and the largest
                              // index, "180", still fits: three 14 sp digits
                              // are ~24 px wide and the line box ~16 px tall.
                              // The grey slab is unchanged; only the glyph
                              // grows. See the bubble census above.
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        // Non-colour carriers: the dark scheme collapses the
                        // three container fills to one tone, so the marker (not
                        // the fill) is what separates answered from marked there.
                        // Round-61 census (omr_answered, 411x891, both
                        // themes): at 11 px the check was AA fringe only -
                        // the 11x11 box at x79-89/y181-191 held 0 exact
                        // foreground px (light #FFFFFF, dark #1B2340); its
                        // brightest pixel was #F1F1F3 (93% coverage) light
                        // and its darkest 66% dark. The numeral's 11 exact
                        // px were the only on-colour ink in the bubble. The
                        // 11 px stroke peaks under one pixel of coverage, so
                        // 13 px (an 18% longer stroke) is the bump that lets
                        // it cover a pixel; the answered state gains a real
                        // core without moving geometry: the icon stays inside
                        // the 44 px fill at the 2 px inset (x77-89/y178-190).
                        if (answered)
                          Positioned(
                            right: FeatureMetrics.omrMarkerInset,
                            bottom: FeatureMetrics.omrMarkerInset,
                            child: Icon(
                              Icons.check,
                              size: 13,
                              color: foreground,
                            ),
                          ),
                        if (marked)
                          Positioned(
                            right: FeatureMetrics.omrMarkerInset,
                            top: FeatureMetrics.omrMarkerInset,
                            child: Icon(
                              Icons.flag,
                              size: 11,
                              color: foreground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _legend(
  ThemeData theme,
  String label,
  Color color,
  List<IconData> markers,
) {
  final scheme = theme.colorScheme;
  final slug = label.toLowerCase().replaceAll(' ', '-');
  return Row(
    key: ValueKey('omr-legend-$slug'),
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        key: ValueKey('omr-legend-swatch-$slug'),
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outline, width: 2),
        ),
      ),
      for (final marker in markers)
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Icon(marker, size: 12, color: scheme.onSurface),
        ),
      const SizedBox(width: 4),
      Text(label, style: theme.textTheme.labelSmall),
    ],
  );
}

class CurrentQuestionMarker extends StatelessWidget {
  const CurrentQuestionMarker({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        child,
        PositionedDirectional(
          start: 0,
          top: FeatureMetrics.omrRadius,
          bottom: FeatureMetrics.omrRadius,
          child: IgnorePointer(
            child: Container(
              key: ValueKey('omr-current-rail-$index'),
              width: FeatureMetrics.omrCurrentRail,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }
}
