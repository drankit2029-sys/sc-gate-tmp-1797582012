/// Shared layout metrics for the feature screens.
///
/// The light-mode critique measured page margins from 11 to 24 px and the same
/// control patterns at different heights across screens. These are the values
/// every feature screen uses so the app stops looking assembled from slightly
/// different versions of itself:
///
/// * [pageHorizontal] - 16 px, the value already used by the dashboard,
///   settings, review, focus and app-picker screens. The theme's cards have
///   zero margin, so a card edge and plain content (headers, buttons) share
///   the same 16 px grid on every screen.
/// * [controlHeight] - 48 px, the Material minimum for a tappable control
///   (primary/secondary buttons, chips, search field).
/// * [filterChipHeight] - 48 px minimum for the vault and syllabus filter-chip
///   rows; the chip's label padding grows the painted pill past 44 px while
///   the Material tap target stays at least this tall.
///
/// Left-rail census (411x891 goldens, both themes, exact-colour masks). A
/// blind report counted nine rails; they are not nine layout decisions:
///
/// * x16 - the page margin and the widget box: header title box, page-level
///   buttons/pills, card outer box, filter rows, page dividers.
/// * x17-18 - AppBar title glyph ink inside its x16 box, and the inner edge
///   of the 2 px card/chip side (box x16, side x16-17, fill x18).
/// * x20, x27, x28 - corner arcs, not rails. A 12-radius card's outline
///   starts x28 on its edge row and reaches x20 a few rows in; a pill
///   button's corner run starts x27 (AA fringe) before its flat top. The
///   light report read the x27 run as a 358 px row at x27-384 - the row is
///   379 px at x16-394, and 358 is just the straight span between its two
///   corner arcs at that row.
/// * x32 - the card content rail: card box x16 + [cardPadding] 16. Glyph
///   ink lands x33-35 by bearing; it is not a second rail.
/// * x74 - a settings ListTile title: leading icon x32-56, 16 px gap, ink
///   x74.
///
/// The syllabus header ring is a 64 px box at x16; Material's 6 px
/// CircularProgressIndicator stroke is centred on the box edge, so its ink
/// starts x13. That is paint overhang, not a layout rail.
///
/// Full-width census of the same goldens (exact-colour masks). A blind
/// report lists five "full-width" values; they are one box sampled at
/// different depths, not five layout decisions:
///
/// * 379 - the widget box: page CTA, card box, filter rows and page rules
///   all span 411 - 2 * [pageHorizontal] (x16-394).
/// * 375 - the card fill: the 2 px card side is painted inside the 379 box,
///   so the fill is x18-392.
/// * 347 - the card content box: 379 - 2 * [cardPadding]; a card-hosted CTA
///   spans it (x32-378).
/// * 367 - not a width: a corner-arc span of a 379 outlined control with
///   rounded corners (dashboard ghost rows, vault header field). The box's
///   exact-colour extent shrinks by the arcs; the box is still 379
///   (x16-394, verified on both sides of the stadium rows and the field).
/// * 377 - not a width: the review progress rail's 2 px frame sampled across
///   its rounded ends (x17-393, inner fill 373 inside the 379 box). It is a
///   progress track, not a separator.
///
/// Primary-action census, by role: page CTA 379 x 48 at x16 (dashboard,
/// review); card CTA 347 x 48 at x32 (focus, OMR, vault empty); FAB 56 x 56
/// (vault populated); the settings reminder-hour dropdown 89 exact / 90
/// logical x 48 at x282-370 (the x281 column is its AA) and the 48-tall
/// review grade buttons (44 fill + 2 px side each way). The 47 px a blind
/// report measured on two card CTAs is a half-pixel sample (47 exact fill
/// rows plus a 50 % AA row at each end = 48 logical px); [controlHeight] is
/// the one height token. Round-43 re-measure: the exact-fill widths are
/// unchanged (379/347/183/89) and every height is 48 logical; only the
/// coordinates below were stale.
///
/// Exact-fill boxes (both themes; a mask of the CTA colour), re-measured
/// round 43:
///
/// * 379 x 48 at x16-394 - dashboard (16,586)-(394,633), review
///   (16,743)-(394,790). A report read dashboard as 378 (x16-393); the exact
///   fill reaches x394 in both themes, so 378 is the corner AA column. (The
///   y526-573 pair this census carried matches no CTA in the current golden:
///   the dashboard action is the y586 box.)
/// * 347 x 48 at x32-378 - vault_empty (32,487)-(378,533), focus_block
///   (32,658)-(378,704), omr_import (32,576)-(378,622). x32 is card box 16 +
///   [cardPadding] 16. The right edge is 378, 14 px from the card fill's 392
///   edge, because the 2 px card side is painted inside the 379 box (fill
///   18-392): it is 16/16 from the box and 14/14 from the fill, not a 14/15
///   inset. The 346 a report lists is the AA column. vault_empty is the
///   half-pixel one: its box is y486.5-534.5, so the exact fill is 47 rows
///   plus one AA row at each end.
/// * 183 x 48 at x212-394 - the omr_attempt Next button, half of a two-button
///   row ((411 - 2*16 - 12) / 2 = 183.5); intentionally right-aligned.
///
/// There is no dark-only half-height CTA. The dark exact-fill bbox is identical
/// to the light one on every screen: vault_empty #8B94C7 (32,487)-(378,533),
/// focus_block (32,658)-(378,704) and omr_import (32,576)-(378,622) (the last
/// two are 47 exact rows + a 50 % AA row at each end = 48 logical). A report
/// measured 24 px bars at (33,513)/(32,681)/(33,603) with the label on the
/// top edge; that is a colour-clustering artifact - the navy label splits the
/// exact fill into pieces - and the label is centred inside the box
/// (vault_empty fill centre y510.5, white label core y504-515 centre 509.5).
///
/// Thin-mark census (round 34). Exact-core components with cap height 3-6 px
/// across the 12 light goldens: 658. They are fragments, not a text style:
/// 557 (85 %) are 1-3 px wide, only 17 are >=10 px (max 34). Every colour is
/// an existing core token (#1B1B21, #46464F, #5A5A65, #676474, #4F598F, ...).
/// The smallest shipped text is 12sp (labelSmall, cap ~8-9 px), so a 3-6 px
/// mark cannot be a whole glyph of any shipped style: it is the stem/AA
/// fragment of a larger glyph, an icon stroke (omr_import's scanner icon has
/// three 15 x 4 #4F598F bars) or a piece of a 1 px rule.
///
/// Control-height census (round 34b), with the owner of each height:
///
/// * Search field 52 -> 48: screen-owned [fieldContentPadding] (12) around
///   the theme's 24 dp icon. The shell golden's 44 is the desktop platform's
///   compact visual density (8 px), not a second field size.
/// * Filter chip fill 48: screen-owned label padding inside the theme's chip
///   geometry ([filterChipHeight] target). The 52-53 side bbox is the theme's
///   2 px chip side painted outside the fill; the shell's 44 fill is density.
/// * In-card buttons 47/48: [controlHeight]. The 47 is exact-fill rows plus
///   one AA row at each end, not a shorter button.
/// * OMR option row 56: [omrOptionRowHeight] (a list row, not a button).
/// * OMR palette rows 48/46/46/37: [omrPaletteBubble] rows in a 200 px
///   viewport that cut row 4 at 38 px; the viewport is now
///   [omrPaletteViewportHeight] for whole rows.
/// * Bottom-bar buttons 48: [controlHeight].
///
/// Screen-owned metric census (round 35), with the owner of each value:
///
/// * Page margin 16, card padding 16, control minimum 48, page/control/
///   section gaps 16/8/24 - screen-owned: [pageHorizontal], [cardPadding],
///   [controlHeight], [pageGap], [controlGap], [sectionGap].
/// * OMR palette bubble 48, pitch 6, ring 2, ring gap 2, radius 12, card
///   padding 12, viewport 218 - screen-owned (omr_screen.dart,
///   jee_cbt_screen.dart): the `omrPalette*` tokens, [omrRadius] and
///   [omrPalettePadding].
/// * OMR option row 56 with a 2 px border reserved in every state, radius
///   12, padding 12/10, 8 px gap - screen-owned: [omrOptionRowHeight],
///   [omrOptionRowBorder], [omrRadius], [omrOptionPaddingH],
///   [omrOptionPaddingV], [omrOptionGap].
/// * OMR timer band 42 = 24 px content + 2 * 8 ([controlGap]) + the 2 px
///   outlineVariant bottom rule (round 52; the band was a fill-only boundary
///   at 1.11:1 against the light page, and the rule is 3.55 / 6.67 there) -
///   screen-owned. Round-59: the round-55 top rule is gone. Since r57 the
///   AppBar carries its own 1 px bottom rule on the same edge, and the two
///   stacked into a 3 px seam (y55 app bar, y56-57 band); the AppBar rule is
///   the shared top edge, so the band is 42 again with the bottom rule only.
/// * OMR bottom bar 16/8/16/12 with a 12 px button gap - screen-owned:
///   [pageHorizontal], [controlGap], [omrBottomBarBottom], [omrBottomBarGap].
/// * Painted button height 46/47/48 - NOT screen-owned. The box is 48
///   ([controlHeight]); the exact-fill census loses one or two rows to the
///   corner AA and the label's AA. Material owns the paint; the screen owns
///   the minimum.
/// * Card radius, chip radius/height, nav pill, search-field radius and
///   outline, FAB 56 and bottom nav 80 - theme/shell-owned (lib/main.dart,
///   outside this layer). A screen must not restate them.
///
/// Round-37 exact counts (OMR goldens, both themes, exact-colour masks):
///
/// * Palette bubble fill: 43x44 exact px unselected vs 47x48 answered - the
///   2 px side was painted inside the 48 box in one state and dropped in the
///   other. One side is now painted in every state, so the fill is 44x44 in
///   all of them and only its colour changes. The 43 (not 44) was the
///   half-pixel column: the centred wrap had 33 px of slack in the 351 px
///   content box (16.5 each). Reserving the odd pixel on the right leaves an
///   even content width, so every bubble row starts on a whole pixel.
/// * Current-question ring: 225 exact px before, with 1 px verticals at
///   x43/x97 - a 2 px stroke at a half-pixel offset paints one exact column
///   plus two 50 % AA columns. On whole pixels the 2 px stroke is fully
///   covered (the ring box stays [omrPaletteBubble] + 2 * ring room and the
///   2 px card gap is unchanged).
/// * Outer insets 16 / 17 / 18 / 32: 16 is [pageHorizontal]; 17-18 are the
///   2 px theme card side painted inside the 379 box (fill x18); 32 is the
///   card content rail ([pageHorizontal] + [cardPadding]). None is a second
///   screen-owned margin.
/// * Inner text edges x27-36: x27-28 are corner arcs (a 12-radius pill starts
///   its top run there), x33-36 are glyph bearings around the x32 content
///   rail ([pageHorizontal] + [cardPadding]) and widget-local paddings
///   (badges, pills). The one card inset is [cardPadding] 16.
///
/// Round-46 gap census (13 goldens per theme, exact-colour masks). Inter-card
/// spacing is one scale read by role, not four rhythms:
///
/// * 16 = [pageGap]: dashboard metric cards, page bands y138-153 / y244-259 /
///   y440-455 in both themes (the fill-to-fill gaps are 20 = 16 + the two 2 px
///   card sides). The focus permission group to the blocker card is the same
///   16: its 2 px side is painted at a half-pixel offset as a three-row
///   #6A6B73/#9798A0/#5E6067 sandwich, so the exact page band is y506-520
///   (15 rows), not a 15 px layout value.
/// * 12 = [omrSectionGap]: OMR palette card to question card, y374-385
///   (12 exact page rows between two 2 px sides; fill-to-fill 16).
/// * 8 = [controlGap]: stacked list rows and controls. Syllabus item cards
///   (explicit 4 px vertical margin each) leave page bands y419-426, y523-530,
///   y627-634, y731-738, y835-842; vault and shell_home cards leave
///   y273-280 and y461-468 (round 53: the filter bar took the 8/8 rhythm,
///   shifting both surfaces' lists 12 px from the r46 y261-268 / y449-456);
///   the two focus permission tiles leave 7 exact page rows y418-424 (same
///   half-pixel sandwich, logical 8); OMR option rows leave 8 card-tone rows
///   y558-565 between their 2 px sides.
///
/// Round-58 note: the syllabus exam tags are 24 px now (they were 48 inside a
/// 56 px reservation), so that card pitch is 72 (it was 104) and the syllabus
/// page bands above shift accordingly. The 8 px inter-card gap itself is
/// unchanged.
///
/// Round-48 re-check of that scale (13 goldens per theme, page-coloured row
/// runs inside x16-394): every band above is identical in both themes and no
/// fifth value appears. The light report's 13 is the same 8 px layout gap
/// measured fill-to-fill (8 + the two 2 px card sides = 12) plus one inclusive
/// row; its 20 is 16 + the two sides. No new owner.
///
/// Round-48 divider-owner census (the dark report's "five recipes" are three
/// owners, not five tokens):
///
/// * Theme Divider, outlineVariant 1 px - #898A92 dark / #676474 light:
///   page width 379 at x16-394 (settings y176 / y466, shell_home and
///   vault_populated y180 - round 53: was y168 before the vault filter bar
///   took the 8/8 rhythm), card-fill width 375 at x18-392 (settings y297 /
///   y667 / y852) and inset 16 at x32-378 (review_front y228, 347 px). The two
///   widths are the parent box (page ListView padding vs card fill), not two
///   insets - see the settings_screen comment.
/// * Theme card side, 2 px #9798A0 dark / #676474 light: every card edge.
/// * Shell nav top border, 2 px outlineVariant: 822 exact px at x0-410,
///   y809-810 (2 rows x 411) on shell_home.
/// * Dashboard bottom tiles, 2 px #AEB0B8 dark / #5A5A65 light: four 48 px
///   outlined tiles at y642-689 / 698-745 / 754-801 / 810-857. Their top and
///   bottom edges are 341-353 exact px runs within x29-381 (the corner arcs
///   reach x17-393); the dark report counted these eight runs as "list
///   rules", but they are the two edges of four controls, not separators.
///
/// Round-46 inset census: x32 and x34 are one rail, not a 2 px jog. The card
/// box is x16-394 (side x16-17 / x393-394, fill x18-392). A card CTA is
/// x32-378: 16 from the box ([pageHorizontal] + [cardPadding]) and 14 from the
/// fill. An OMR option row's BOX is the same x32-378; its exact fill is
/// x34-376 because its own 2 px [omrOptionRowBorder] is painted inside that
/// box (row y520: side #9798A0 x32-33 / x377-378, fill #30323A x34-376). The
/// dashboard cause chip has the same shape (box x32-95, 2 px side x32-33,
/// fill x34-93; r50 only tightens the Wrap spacing 8 -> 4, the box is
/// unchanged). No child is inset 18 from the box or 14 from the fill: the 34
/// is always a child's own side.
///
/// Round-47 card-side census (the "1.5 px border" on focus_block /
/// vault_empty / omr_import). The 2 px side is complete on every edge; only
/// its sub-pixel placement differs. Probed at the middle of each edge:
///
/// * Top edge: three rows, #5E6067 / #9798A0 / #6A6B73 dark and #A8A5B3 /
///   #676474 / #B1AFB9 light - one FULL token row between two half rows (the
///   outer is ~59 % of the side over the page, the inner exactly 50 % over
///   the card). The bottom edge mirrors it (#6A6B73 / #9798A0 / #5E6067).
/// * Left and right edges: two FULL rows (#9798A0 x16-17 and x393-394;
///   #676474 light). Only the vertical position is fractional.
/// * Exact per-screen counts: focus_block #5E6067 2,130 / #9798A0 3,593 /
///   #6A6B73 2,142 (light #A8A5B3 2,130 / #676474 3,590 / #B1AFB9 2,130);
///   vault_empty 710 / 3,379 / 719 (light 710 / 3,382 / 710); omr_import
///   710 / 2,083 / 737 (light 710 / 2,082 / 710). The light half rows are
///   equal by construction; the dark pairs differ by 12 / 9 / 27 px
///   (colour rounding).
/// * Crisp cards (dashboard, review_front, settings, syllabus, vault_populated,
///   shell_home) have two full rows on every edge - the half-row colours are
///   absent (dashboard dark #5E6067 4 px / #6A6B73 3 px, corner arcs only).
///
/// So "1.5 px" is an exact-colour count (1 solid + 2 partial rows), not a
/// thinner stroke: every edge carries a full token row. No placement change.
///
/// Round-47 in-card inset census (from the card FILL edge x18; the box edge
/// is x16). Every content edge resolves to the one 16 px rail, a child's own
/// side, or a glyph bearing - there is no second padding:
///
/// * 14 from the fill = x32 = [pageHorizontal] + [cardPadding] from the box:
///   card CTAs (focus, vault_empty, omr_import), syllabus badges, review
///   chips/phase badge, dashboard tiles, vault chips/buttons and the OMR
///   option-row BOX. This is the 16 token measured from the fill.
/// * 15-16 from the fill = x33-34: the common glyph starts (1-2 px bearing
///   off the x32 box); 17 = x35 for a wider bearing. Not layout.
/// * 10 from the fill = x28 = 12 from the box: the OMR/JEE palette card's
///   [omrPalettePadding] (a report's 9 measures from x19, inside the 2 px
///   side). It is the only sub-16 card inset, and it is a dense
///   grid card, not a content card: its content box is 355 wide
///   (379 - 2 * 12; the header ink spans x28-381 = 354), so the four header
///   items fit on ONE run. At [cardPadding] 16 the box is 347 and the 354 px
///   run no longer fits, so the last legend would wrap to a second run,
///   growing the card.
///   Held at 12 as a deliberate dense-card token; the bubble grid is centred,
///   so its absolute position is unchanged by the choice (first bubble x46
///   either way: 28 + 18 or 32 + 14).
///
/// Round-49 gap census (focus_block and settings, both themes, exact rows
/// inside x16-394; the light and dark renderings are row-identical):
///
/// * focus_block: the three Card boxes are y317-417, y425-505 and y521-721.
///   Exact page bands between them are y301-316 (16 rows = [pageGap]),
///   y418-424 (7 rows = [controlGap]) and y506-520 (15 rows = [pageGap]).
///   The 7 and 15 are the half-pixel card side sandwich (one full token row
///   between two half rows, r47), so they are one logical 8 and 16, not a
///   7/15 rhythm. The blind report's 14 and 22 are fill-to-fill distances
///   (fill ends y414/y502, next fill starts y428/y524): 14 = 8 + 2 * 3 side
///   rows, 22 = 16 + 2 * 3, both plus the inclusive row. There is no 14 or
///   22 layout value.
/// * focus_block in-card: 16 before Choose apps ([pageGap] step), then 8 to
///   Start, 8 to the blocked-reason line and 8 above the elapsed/unlock
///   lines ([controlGap]). The card's 16 is a block gap, not [sectionGap].
/// * settings: the three Card boxes are y225-337, y595-723 and y772-890 (the
///   last is the viewport fold, a documented artifact). The page rules are
///   y176 and y466, one exact row each (height:1 Divider). A section header
///   is [pageGap] above and [controlGap] below its text; with the titleMedium
///   line box (24) between, a header between two cards spans 48 page rows
///   (16 + 24 + 8, measured y723-771). The ListView is inset by
///   [pageHorizontal] and closes with [listBottom] 24. The backup caption is
///   inset 4 inside that rail (x20, on the 4 dp scale, below the 891 fold)
///   with a [controlGap] vertical gap; the progress-to-caption gap was the
///   only off-scale gap (6) and is [controlGap] now. The report's row list
///   70/38/70/54/78/38 matches no surface run: the only full-width card
///   components are 113, 129 and 119 tall.
/// * The blind report's settings values 2/24/53 do not name three layout
///   gaps. 2 is the 2 px card side, not a gap; 24 is [listBottom]
///   (and the composite 16 + 8 header block), not [sectionGap]; 53 does not
///   reproduce - the page-level gaps are 1 (rule), 8 (header to content) and
///   16 (section to section), the card-to-card page spans are 48 (header
///   between) and 257 (header, tile, rule, tile, header), and the longest
///   empty band at the top is 37. No settings or focus gap is a
///   [sectionGap] 24.
abstract final class FeatureMetrics {
  static const double pageHorizontal = 16;

  static const double controlHeight = 48;

  static const double filterChipHeight = 48;

  /// Label padding inside a filter chip (the shared featureFilterChip).
  /// Off the 4 dp scale on the vertical axis on purpose: 6 px + the chip's own
  /// label line box is what paints the measured 48 px pill.
  static const double filterChipLabelPaddingH = 8;
  static const double filterChipLabelPaddingV = 6;

  /// Gap between two chips in a filter row (vault causes, syllabus
  /// subject/exam). The rows used a literal 8 in three places.
  ///
  /// This is the box-to-box gap (= [controlGap]): round-50 census of the
  /// vault filter row at 411x891 gives AA-inclusive outer extents
  /// 86/46/46/49/45/45 and gaps 8/10/9/9/11. The nominal layout gap is
  /// exactly 8 for every pair (Row + Padding(left: filterChipGap)); a
  /// fill-to-fill reading adds the 2 px chip side on each neighbour ->
  /// 12 = 8 + 2 + 2. A reported "mean 12.4" is that fill gap with ±1 AA
  /// noise, not a second spacing token.
  static const double filterChipGap = 8;

  /// Vertical content padding of a dense text field. With the 24 dp prefix
  /// icon this yields [controlHeight] on a standard-density platform; the
  /// shell golden renders 8 px shorter because its linux platform override
  /// resolves a compact visual density (4 px per density unit), not because
  /// the field is a different size.
  static const double fieldContentPadding = 12;

  /// Side of one OMR palette bubble. The bubble keeps this box in every
  /// state: the current-question ring is painted outside it
  /// ([omrPaletteRing]) and the 2 px control side is reserved in every state,
  /// so answering or navigating never changes the painted fill geometry
  /// (48 - 2 * 2 in all states).
  static const double omrPaletteBubble = 48;

  /// Gap between palette bubbles (row pitch 54 = 48 + 6).
  static const double omrPaletteBubbleGap = 6;

  /// Width of the current-question ring painted around a palette bubble.
  static const double omrPaletteRing = 2;

  /// Card-coloured gap between a bubble's fill and the current-question ring.
  ///
  /// The ring cannot be separated from the answered fill by colour alone:
  /// the theme primary ring is 1.32:1 from the dark answered fill (#DCE1FF on
  /// #BCC4EF) and 1.58:1 from the light one (#4F598F on #3E3A66). No single
  /// ring colour clears 3:1 against both the card and the answered fill,
  /// because those two sit on opposite sides of the ring in luminance (dark:
  /// card #3C3E46, fill #BCC4EF; light: card #FBFAFF, fill #3E3A66). Painting
  /// the ring [omrPaletteRingGap] further out makes it a separate mark in
  /// every answer state, and the bubble keeps its [omrPaletteBubble] box.
  ///
  /// Round-38 exact counts (omr_attempt vs omr_answered goldens): the ring is
  /// 266 exact px in the same 56 x 56 box (x42-97, y144-199) in both renders -
  /// bubble 1 is current in both, so the current marker is identical by
  /// design. It is painted only for the current bubble: an answered-only
  /// bubble carries the fill and no ring, so current (ring), answered (fill)
  /// and both (ring + fill) are three distinct marks. The ring sits on the
  /// card (#DCE1FF 8.25:1 dark / #4F598F 6.40:1 light), this gap keeps it off
  /// the answered fill, and the viewport reserves ring + gap at both ends so
  /// it is never clipped.
  ///
  /// Round-53 re-count: the ring had been measured as a 52 x 56 box at
  /// x28-79 (174 exact px) because the palette scroll viewport shrink-wrapped
  /// to the 318 px bubble row and clipped the outboard left stroke; the row
  /// was left-aligned, not centred. With the viewport restored to the full
  /// 355 px content width the ring is the documented 56 x 56 at x42-97
  /// (bubble box x46-93, 2 px gap + 2 px stroke on every side).
  static const double omrPaletteRingGap = 2;

  /// Bubble rows visible in the palette viewport. The viewport is sized for
  /// whole rows (a half-row at the fold reads as a clipped control), plus
  /// the ring's outboard room at top and bottom.
  static const int omrPaletteVisibleRows = 4;

  /// Height of an OMR option row (number avatar + option text), border
  /// excluded.
  static const double omrOptionRowHeight = 56;

  /// OMR option-row / palette-bubble corner radius (one scale step).
  static const double omrRadius = 12;

  /// OMR palette card inner padding.
  static const double omrPalettePadding = 12;

  /// OMR option-row border. The box is reserved and painted in *every*
  /// state: a selected row keeps the 2 px side in the identity on-colour
  /// instead of making it transparent, so answering never changes the row's
  /// height (before: selected 56, siblings 60, every row below shifted by
  /// 4 px) or the painted fill width (a transparent side let the selected
  /// fill run 2 px further on each side than a sibling's interior).
  static const double omrOptionRowBorder = 2;

  /// Horizontal/vertical padding inside an OMR option row.
  static const double omrOptionPaddingH = 12;
  static const double omrOptionPaddingV = 10;

  /// Gap between OMR option rows.
  static const double omrOptionGap = 8;

  /// Gap between OMR elements: stacked card blocks, an icon and its label,
  /// or a row's avatar and its text.
  static const double omrSectionGap = 12;

  /// Gap between the two buttons of the OMR bottom bar.
  static const double omrBottomBarGap = 12;

  /// Bottom inset of the OMR bottom bar (above the safe area).
  static const double omrBottomBarBottom = 12;

  /// Inset of a bubble's check/flag marker from its corner.
  static const double omrMarkerInset = 2;

  /// Width of the accent rail painted on the current question's card.
  ///
  /// Round-42: the palette ring alone marked the current question (a complete
  /// 56 x 56 ring, see [omrPaletteRingGap]); the answer panel below it carried
  /// no state at all, so the screen read as "24 identical bubbles and four
  /// identical rows". The rail is the panel half of the marker: a 3 px
  /// theme-primary edge down the card's left side, inset by the card's 12 px
  /// radius so it begins and ends on the straight edge. Primary is 6.40:1 on
  /// the light card (#4F598F on #FBFAFF) and 8.25:1 on the dark one (#DCE1FF
  /// on #3C3E46), so the cue is far above the 3:1 non-text floor in both
  /// themes, and it is a shape (a full-height edge), not a colour-only dot.
  /// It sits in a Stack over the card so it never changes the content box.
  ///
  /// Round-59 census (omr_attempt/omr_answered, both themes, exact primary):
  /// the rail was 1,684 px = 4 columns x 421 rows at x16-19. That was 80.8% of
  /// every dark accent pixel (1,684 of 2,083 #DCE1FF: ring 266, enabled chip
  /// label 75, app bar text 58) - the reading edge outweighed every other
  /// accent on the screen. At 3 px it is 1,263 px at x16-18, 76.0% of the
  /// remaining 1,662. Light shares the rail token with the CTA (#444E7C), so
  /// its whole-screen share is 16.4% -> 12.9%, but on the reading card the
  /// rail is the only accent. The ring is untouched: it is sized by
  /// [omrPaletteRing] + [omrPaletteRingGap], not by this token, so its 56 x 56
  /// box and 266 exact px are unchanged.
  static const double omrCurrentRail = 3;

  /// Palette viewport: four whole bubble rows plus the ring room (ring plus
  /// its separating gap on each side).
  static const double omrPaletteViewportHeight =
      omrPaletteBubble * omrPaletteVisibleRows +
      omrPaletteBubbleGap * (omrPaletteVisibleRows - 1) +
      (omrPaletteRing + omrPaletteRingGap) * 2;

  /// Gap between stacked cards/sections on the page grid.
  static const double pageGap = 16;

  /// Inner padding of a card.
  static const double cardPadding = 16;

  /// Gap between stacked controls (buttons, fields).
  static const double controlGap = 8;

  /// Gap between major sections.
  static const double sectionGap = 24;

  /// Bottom padding of a list without a floating action button.
  static const double listBottom = 24;

  /// Bottom clearance of a list under a FAB.
  static const double fabClearance = 88;
}
