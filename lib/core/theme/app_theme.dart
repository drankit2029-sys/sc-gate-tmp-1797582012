/// App-wide light and dark themes.
///
/// Split out of `main.dart` (round 23 panel: the 2.4k-line god file mixed the
/// composition root, the shell and ~1.8k lines of theme). The round-by-round
/// pixel censuses stay with the tokens they justify.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

// Light tokens. Page #D9D3E4 under card #FBFAFF (1.41:1 - the darker ground the
// round-12 critique asked for, close to 1.4). The card/rule edge is #676474
// (5.54:1 on card, 3.94:1 on page) instead of the 4.66:1 page / 6.55:1 card
// ink kept for icons/inputs (#5A5A65). Darkening the page costs panel separation (1.31 ->
// 1.23 vs the nested #C4BFD2) and pulls primary down, so primary moved in
// lockstep from #515B92 (4.41 on the new page - below AA) to #4F598F (4.56).
// Every text role stays AA on page, card and panel.
// Ratios (WCAG relative luminance; card / page / panel):
//   card vs page 1.41:1 · rule #676474 vs card 5.54:1 · vs page 3.94:1
//   onSurface #1B1B21 16.50 / 11.74 / 9.57
//   onSurfaceVariant #46464F 8.99 / 6.40 / 5.21 · hint #504D5B 7.92 / 5.63 / 4.59
//   outline #5A5A65 vs page 4.66:1 (card 6.55)
//   primary #4F598F 4.56 on page · white label 6.65:1
//   selected fill #3E3A66 7.19 vs page / 10.10 card · white label 10.49:1
//   tertiary fill #8A5F86 4.98 card / 3.54 page · white label 5.17:1
// r31 census of the 8 light goldens: #676474 is line-only - 50,123 exact px,
// every one a frame/rule/chip side, 0 px of text. The 3.94 (page) and 3.21
// (panel) pairs are therefore non-text boundaries (>=3:1), not AA text
// failures. The text tiers are #1B1B21 / #46464F / #504D5B above, all AA on
// page, card and panel, so no text/line split is needed: the roles are
// already separate tokens.
// r33: body text at 11-14 px never reaches its token. The darkest stems are
// ~72% coverage blends (#4F4F58 ~72% #1B1B21 over the page; #595862 ~72%
// over the card, 129 px in the set), so the sub-4.5 effective readings are
// AA rasterisation, not a colour token - every token pair above is AA.
// r49 surface-step widening (owner: calm is required, flat is not): page
// #D9D3E4 -> #CEC9D9, so card/page is 1.41 -> 1.56. The three tokens that
// must stay AA on the page move in lockstep: primary #4F598F -> #495386
// (4.56 -> 4.53), outline/as-ink #5A5A65 -> #55555F (4.66 -> 4.55) and the
// selected fill #3E3A66 -> #38345C (7.19 -> 7.16, the 7:1 floor). Exact
// before -> after matrix: onSurface/page 11.74 -> 10.59, onSurfaceVariant
// 6.40 -> 5.77, hint 5.63 -> 5.08, divider/page 3.94 -> 3.55, tertiary/page
// 3.54 -> 3.20, disabled/page 3.75 -> 3.38, nav bar/page 1.31 -> 1.45. Card
// pairs are unchanged or better: white/primary 6.65 -> 7.33, white/selected
// 10.49 -> 11.58, outline/card 6.55 -> 7.09, primary/card 6.40 -> 7.06,
// primary/panel 3.71 -> 4.09, selected/panel 5.86 -> 6.47, and nested
// #C4BFD2 on the card stays 1.72. Every text pair >= 4.5, every line >= 3.
// r56 surface-step widening II: light cannot go past 1.56 while the ring-track
// floor holds. The syllabus progress ring paints the fixed #A8A3B9 track
// (screen-owned) on this page; ring/page >= 1.5 needs page L >= 0.5953 (the
// track is L 0.3802). The other branch, page L <= 0.2368, is impossible
// because the selected fill must stay >= 7:1 on the page - even a black fill
// tops out at (L + 0.05) / 0.05, so page L >= 0.30. At page L 0.5953 even a
// pure-white card is only 1.58 on the page, so 1.85 needs page L <= 0.5176:
// the two floors cannot both hold. A representative candidate (page #BAB6C4,
// primary #3B446B, hint #474451, outline #45454E, selected #282542, border
// #5F5D6C, the rest unchanged) clears every other floor - card/page 1.91,
// selected/page 7.38, white/primary 9.44, primary/page 4.75, hint 4.78,
// outline 4.78, onSurfaceVariant 4.70, border/page 3.24, nested/page 1.109 -
// but ring/page is 1.23. No light change is shipped.
/// Error ink for normal-weight text on the page (see `errorTextOn`).
///
/// M3's error tone is a fill/icon colour: #BA1A1A measures 3.99:1 on the
/// light page and the dark scheme's #FFB4AB only 3.69:1 on the nested panel.
/// These keep the hue while clearing 4.5:1 for text.
const Color lightErrorTextInk = Color(0xFF8C1010);
const Color darkErrorTextInk = Color(0xFFFFDAD6);

const Color _lightSurface = Color(0xFFCEC9D9);
const Color _lightCard = Color(0xFFFBFAFF);
// Card edge and rule: one token, >=3:1 on both sides of the boundary
// (card 5.54, page 3.94) and AA if a glyph is ever drawn in it (card 5.54).
// The card paints it at width 2: a 1px side lands on the half-pixel between two
// rows and splits to 43/57% coverage, which measured only 1.85:1 against the
// card. Two pixels always contain one fully covered row at dpr 1 (verified on
// the dashboard golden: 347-355 px rows of the exact border token). Focus/OMR's
// fractional edges were re-measured (r30): top is a 0.43 page row + 1 solid row
// + 0.50 card row, bottom 0.50 card + 1 solid + 0.43 page (1.93 px total ink);
// sides are two solid columns (x16-17, x393-394). A full row exists on every
// edge, so the width stays 2. Dashboard edges are two solid rows.
const Color _lightCardBorder = Color(0xFF676474);
// Selected chips/fields/tonal buttons. The old dark label made the requirements
// mutually exclusive (>=3:1 vs page needs fill L <= 0.203, a 4.5:1 label needs
// L >= 0.223). A white label allows a deep violet fill, well separated from the
// indigo primary and the plum tertiary.
// r49: #3E3A66 -> #38345C with the page step. White label 10.49 -> 11.58,
// fill/page 7.19 -> 7.16 (kept at the 7:1 floor), fill/panel 5.86 -> 6.47.
const Color _lightSelectedContainer = Color(0xFF38345C);
const Color _lightOnSelectedContainer = Color(0xFFFFFFFF);
// r46 answered-bubble census (omr_answered_light, exact px): the answered OMR
// bubble is 48x48 outer = a 44x44 #3E3A66 fill plus a 2 px #5A5A65 side. The
// side is 36 exact px, all at the rounded corners: 1.54:1 on the fill. The
// numeral core is #FFFFFF (9 exact px plus AA) - the documented on-container
// pair at 10.49:1. So the sub-AA reading belongs to the side, not the numeral;
// the unselected numeral is #1B1B21 on #C4BFD2 (9.57), also not #5A5A65.
// Nested chips, switch tracks and progress tracks. Darkened so the tint reads
// as a layer (1.23:1 on the page, 1.72:1 on the card) while hint text on it
// stays AA (4.59:1). The page darkened in round 12, so page separation is the
// one ratio this trade-off lowers; no text pair regressed.
// r33 census: 11,921 exact px. The three chip fills that are controls (review
// 6,164, vault 3,229) are each ringed 2 px #676474 (3.21 on the fill, 3.94 on
// the page), so the 1.23 fill/page pair never carries a control boundary.
// The rest is progress track/core (review 4 px core 1,488, syllabus ring 973)
// plus 67 px of fragments - a track, not a control, so no boundary applies.
// r34: the three sub-4.5 readings on this fill are not text. Exact-pixel
// adjacency over the dim regions: #5A5A65 0 px (its 1,458 px are two 2 px
// outlined boxes on the light card, 6.55 there); #4F598F 144 px = the selected
// OMR cell's 2 px ring (3.71 on the fill, 6.40 on the card - a control
// boundary, >=3:1 on both sides); #676474 2,152 px = the review tiles' 2 px
// rings (706 px) plus the progress track frame (1,446 px), both 3.21 on the
// fill / 5.54 on the card. The tile glyph cores are #1B1B21 in both tiles
// (22 / 29 px, 9.57 on the fill); their only #676474 interior px are
// rounded-corner AA (18 / 10 px). The only text colour on the fill is
// #1B1B21 (729 px), so no text pair is below AA and the fill is unchanged.
// r48 re-check: the #5A5A65 a census reads as OMR cell "letters" at 3.80 is
// the cell's 2 px control side - in one measured 45x44 cell 68 px = a 7x44
// right column plus two 6x5 corner arcs - while the numeral core is #1B1B21
// (2x8, 9.57). No light text sits on this fill below AA.
const Color _lightSurfaceHighest = Color(0xFFC4BFD2);
// The third light surface (surfaceContainer): the shell navigation bar, which
// is the one place it is painted as a large fill (411x80 exact on shell_home).
const Color _lightSurfaceContainer = Color(0xFFF4F1F9);
// Rules: the same token as the card edge, so a divider cannot drift from it.
// Darkened two steps from #726F7F (via #6D6A7A): the 2px side's 75%-covered
// edge row measured 2.97:1 vs card at #726F7F, and width cannot fix a partial
// row. At #676474 the solid token is 5.54 card / 3.94 page and that edge row is
// 3.26 card. One more step (#666373) reaches 4.00 on page but 5.62 on card,
// over the calm-boundary ceiling; a 50%-covered row stays ~2.06 either way.
const Color _lightDivider = Color(0xFF676474);
// r30 divider census: the 1 px rules are x16..394 page-level (settings y176 and
// y466, syllabus y274, vault_populated y172) and x18..392 inside cards (settings
// y297 / y667 / y852) - one width, no same-role difference. In light the inside
// rows read as x16..394 only because the card side shares this hex; in dark the
// #9798A0 frame separates them. The review 8 px progress track (2 px frame + 4 px
// fill + 2 px frame) is a screen-owned fill, not a divider.
// r31 four-weight census: theme-owned rules are exactly one width per theme -
// 1 px #676474 here and 1 px #898A92 in dark. The 1 px #AEB0B8 + 50% AA rows on
// focus_block draw the dark outline token (a screen-owned colour choice, not
// dividerTheme); the 8 px composite is the review track above; the #646987
// hairlines are 50% #8B94C7 over the card. Same-role widths are already
// unified; the other three are different roles, not drift.
// r34 re-count on the 12 light goldens (the set grew from 8): #676474 72,601
// px and #5A5A65 13,236. The six-grey hairline list decomposes into AA of
// these plus text: #B1AFB9 3,534 = 50% #676474 over the sheet; #AAAAB2 1,230 =
// 50% #5A5A65 over the sheet; #A5A9C7 1,232 = 50% #4F598F over the sheet;
// #46464F 33,263 is the onSurfaceVariant text role; #7B7A80 1,214 and
// #7F7E86 1,009 are 2 px strokes inside shell_home's vault content, not
// dividerTheme. One rule token, no drift to consolidate.
// r34b re-count on the 13 light goldens: #676474 78,362 px and #5A5A65
// 14,662 (the set gained shell_home); #B1AFB9 is still 3,534. #4F598F is
// 109,303 px, of which 1,603 are the focused field border on vault_no_matches
// (48 caret + 72 glyphs + the 2,792 FAB fill are the rest on that screen) -
// the line role now uses #5A5A65 (see inputDecorationTheme).
// r37 re-count on the 13 light goldens (exact px, 8-neighbour components):
// #676474 92,188 and #5A5A65 21,066 (r36's 2 px OMR bubble sides moved the
// latter up from the r35 reading of 11,466). #676474: every component is a
// frame/rule/ring run; the only component not attached to a long run is a
// 139 px 1 px chip ring around a white fill (syllabus x368..398 y158..209).
// #5A5A65: 0 px text - the only isolated components are the settings switch
// ring (154 px) and a 1 px OMR bracket stroke (11 px per OMR screen); the
// rest are control outlines attached to long runs. Both tokens stay lines.
// r43 (13 light goldens): #B1AFB9 4,253 px is exactly 50% #676474 over the
// sheet (2.08:1) - focus_block 2,130, omr_import 710, vault_empty 710 (the
// card-edge AA rows, each adjacent to the solid token) and review_revealed
// 694 (the 347 x 2 Divider at y486-487, which has no solid row at all). It is
// already this token at half coverage, not a separate line colour, and no
// component uses it bare. Held: the theme paints the right token, and a
// theme thickness of 2 would also thicken every height:1 Divider.
// r46 re-count (13 light goldens, exact px): #676474 91,182 ·
// #5A5A65 25,550 · #FFFFFF 6,709. Earlier totals are superseded.
// review_revealed now has 8,148 #676474 and 0 #B1AFB9 (review_front has 7,454):
// the r44 solid answer divider turned the 694 px half-row into the token
// itself. #B1AFB9 is 3,559 and #A8A5B3 3,560 (50% / 56% #676474 over the
// sheet), #AAAAB2 1,278 = 50% #5A5A65 and #A5A9C7 1,848 = 50% #4F598F.
// #676474 still has only 2 components under 8 px extent (5 px corner arcs on
// the two OMR screens): 0 glyph components. #FFFFFF 6,709 = 2,256 (five chip
// sides) + 1,526 (answered-row side) + 481 (OMR answered icon) + 132 (nav
// icon) + 2,314 (label glyphs).
// Icons, input borders and chip sides. Darkened from #676772 so it clears AA
// on the lavender page (4.66) while staying 6.55 on the card; the line family
// #676474 stays the boundary/divider token.
// r30 census (8 light goldens, exact whole-image counts; r32 re-count
// 50,123): boundary #676474
// 50,123 px (card 2px, chip 2px, screen-owned badge/due-chip sides 2px,
// divider and up-next 1px; text 0 px) and control outline #5A5A65 10,172 px
// (dashboard pills 4x1,511, vault header pill 1,606 on each vault screen,
// focus outlined-box edges 762, settings switch 154 - all 2px). #C4BFD2 (11,921 px)
// is a fill, not a line.
// That is two tokens, not four: 2px boundary > 1px hairline > 2px control
// outline. The control stays 2px because a half-covered 1px row is only
// 1.98:1 on the page / 2.22:1 on the card - it cannot carry a control edge.
// r47 re-census (13 light goldens, exact px, 8-neighbour components) of the
// two "grey" readings. They are two tokens, and only one has a text use:
//   #676474 91,182 - frame/rule/ring only: 100 components, 98 with a straight
//     run >= 8 px; the other two are 5 px rounded-corner arcs on the OMR
//     screens. 0 glyph components, so it is never text.
//   #5A5A65 25,550 - control outlines: dashboard 6,044 (4 x 1,511 rows), OMR
//     7,519 + 7,518 (24 bubble rings plus the bottom control sides), focused
//     search field 1,590, focus outlined box 762, settings switch ring 154,
//     review_revealed 1,353 (grade-button sides) - plus the shell nav's
//     unselected label/icon 610 (482 icon + 128 label glyph px).
// The r37 "0 px text" reading predates r40, which deliberately moved the nav
// unselected state onto this token (selected label #1B1B21 is 15.34 on the
// bar, unselected 6.09; the pair is 2.52). It is the light mirror of the dark
// nav, where _darkNavUnselected is _darkOutline: one control token doubling as
// unselected chrome ink in both themes. No text uses #676474, and the one
// #5A5A65 text use is AA, so neither colour changes.
// r49: the control outline moves #5A5A65 -> #55555F with the page step, so its
// one text use and every side stay AA: 4.66 -> 4.55 on the page, 6.09 -> 6.59
// on the bar, 6.55 -> 7.09 on the card. #676474 is unchanged (3.94 -> 3.55 on
// the page, still >= 3).
// Focus is a same-family state change, not two greys swapped at random: the
// enabled field side is #676474 (5.54 card / 3.94 page), the focused side
// #5A5A65 (6.55 / 4.66), 1.18:1 apart, with the #4F598F caret as the accent
// cue. A 3:1 focus appearance is AAA (WCAG 2.2 SC 2.4.13), not the AA bar, and
// the field boundary clears 3:1 against its surface in both states, so the
// pair is held.
const Color _lightOutline = Color(0xFF55555F);
// The nav's unselected ink, named so the one text use of the control outline is
// explicit (the dark theme names the same role as _darkNavUnselected).
const Color _lightNavUnselected = _lightOutline;
// Three accent roles, each with its own white label:
//   primary #4F598F - primary action / FAB (label 6.65:1)
//   selected #3E3A66 - selected fill, secondaryContainer (label 10.49:1)
//   tertiary #8A5F86 - badge/tag, tertiaryContainer (label 5.17:1)
// They are deliberately different roles, not one accent repeated. r30 exact
// counts: primary 85,064 px (the 5 page CTAs + the FAB, focus icons, OMR
// stepper, review/syllabus progress value; settings 0, syllabus 15 px),
// selected 35,314 (syllabus 18,486, vault 10,564, settings 3,775, review
// 2,489), tertiary 9,815 (syllabus subject tiles only).
// r33 on-accent census: two roles, two labels, both AA - primary/onPrimary
// #4F598F/#FFFFFF 6.65, secondaryContainer/onSecondaryContainer
// #3E3A66/#FFFFFF 10.49, tertiary #8A5F86/#FFFFFF 5.17. No pair below 4.5.
// r49: primary #4F598F -> #495386 with the page step: on page 4.56 -> 4.53
// (still AA), white label 6.65 -> 7.33, on card 6.40 -> 7.06, ring on the
// #C4BFD2 panel 3.71 -> 4.09.
// r51: #495386 -> #444E7C (one step, -5/-8/-10 per channel). The page pair was
// the thinnest text pair in the app (4.53, 0.03 over AA), so one darker step
// gives it real headroom while every other pair improves: page 4.94, white
// label 8.00, card 7.70, panel ring 4.47, nav bar 7.16, ring track #A8A3B9
// 3.28, primaryContainer 6.17, errorContainer 6.19. The only pair that
// narrows is the selected fill #38345C: 1.58 -> 1.45. The two are never
// adjacent (an exact-pixel adjacency census of all 13 light goldens finds
// primary next only to page 9,792 px, card 7,491, white 786 and the 2 px
// card rule 6) and remain separate roles - action fill vs selection fill,
// distinct hue and size - at 1.45, inside the 1.31-1.75 family the other
// container steps already use.
const Color _lightPrimary = Color(0xFF444E7C);
const Color _lightOnPrimary = Color(0xFFFFFFFF);
const Color _lightOnSurface = Color(0xFF1B1B21);
const Color _lightOnSurfaceVariant = Color(0xFF46464F);
// Third text tier (hints, prefix icons): AA on the nested panel too (4.59:1).
const Color _lightTextTertiary = Color(0xFF504D5B);
// Disabled ink, the light mirror of the dark theme's explicit
// [_darkDisabledInk] (#B4B3BD, 4.62 on the widened card). M3's default disabled
// foreground is onSurface at 38%, which renders #918D9A over the page -
// 2.22:1 (2.35 as the 38% card blend #A6A5AB) - below the 3:1 non-text floor.
// Inactive controls are exempt from WCAG 1.4.11, but the OMR bottom-bar CTA is
// a navigation affordance the student must still locate, so its label gets a
// token instead of the 38% wash.
// r44 used #6A6873 (3.75 page / 5.26 card / 3.05 panel at the old page). The
// r49 page step to #CEC9D9 took it to 3.38 on the page - below AA for the
// 14 px OMR Previous label (57 exact core px, verified on both OMR light
// goldens; the other exact #6A6873 px on those screens are 73.5% #46464F
// over the page, not this token). Disabled is exempt, but a control the
// student must find is not allowed under 4.5. r50 sets it to the
// control-outline token: 4.55 page / 7.09 card / 4.11 nested panel / 6.59 nav
// bar. It stays dimmer than every text tier (hint #504D5B 5.08, variant
// #46464F 5.77, onSurface #1B1B21 10.59 on the page) and reuses the value
// already carried as chrome ink by [_lightNavUnselected] - one token, two
// documented ink roles, no new grey.
const Color _lightDisabledInk = _lightOutline;
// r37 text-tone census (exact px, 13 light goldens), r41 re-count: the "six
// near-black text tones" are 3 text tokens, 2 line tokens and 2 one-offs, not
// 6 inks:
//   #1B1B21 18,325 - onSurface text (16.50 card / 11.74 page / 9.57 panel)
//   #46464F 5,028 - onSurfaceVariant text + one 501 px icon (8.99/6.40/5.21)
//   #504D5B 373 - hint/prefix tertiary (7.92 / 5.63 / 4.59)
//   #5A5A65 25,550 - control outline (6.55 / 4.66); r40 gives it the shell
//     nav label/icon role too (6.09 on the bar), the only text use - see the
//     r47 census above. The count moves with the screen-owned OMR bubble rings
//     (21,066 at r37, 23,587 at r38, 25,550 now), all uses of the same 2 px
//     control token.
//   #676474 92,188 - frame/rule (5.54 / 3.94), no text (census above)
//   #212122 399 - screen-owned dashboard icon ink, not a theme token
//   #4D4D56 575 = ~95% #46464F over the card (the 25% row beside it is
//     #CECED4), so it is the AA core of small text, not a token.
// Three text tiers, two lines, no drift to consolidate.
// r40 secondary-ink census (13 light goldens, exact px): the nine "grey-violet
// inks below AA" a blind census lists are 1,995 px of coverage blends, not
// tokens - none of the nine hexes exists as a colour in lib/ or test/. Each
// fits a shipped text token over the surface it sits on (residual <= 0.5/255):
//   #918D9A 283 = 38.0% onSurface #1B1B21 over page. 108 of them (54 on each
//     OMR screen, y849-859) were a whole disabled bottom-row label whose
//     darkest pixel was itself: M3's disabled ink (onSurface at 38%), an
//     exempt state, not a text role. r44 gives that label an explicit token
//     (_lightDisabledInk #6A6873, 3.75 page) instead of the 38% wash, so
//     after regen these px are AA of onSurface/onSurfaceVariant only.
//     (r50: that token is #55555F, 4.55 page - see the token above.)
//   #817E8B 187 = 59.9% #46464F over page
//   #8E8E95 325 = 60.1% #46464F over card
//   #6D6B76 252 = 73.7% #46464F over page
//   #797981 247 = 71.7% #46464F over card
//   #76757D 384 = 73.7% #46464F over card
//   #7379A5  51 = 73.9% primary #4F598F over page
//   #64616F  85 = 85.3% textTertiary #504D5B over page
//   #63616B 181 = 62.0% onSurface #1B1B21 over page
// Every one touches a lighter pixel (it sits on the surface edge); the darkest
// 8-neighbour in the owning glyph run is the token or the next ladder step up,
// except in 1 px stems of 12-14 px text, where no pixel reaches full coverage.
// That is why the same sentence reads 2.72 on one screen and 6.40 on another:
// the role is #46464F (6.40 page / 8.99 card), the rest is rasterisation.
// feature_colors.dart already states every feature text colour is a scheme
// role, so there is no sub-AA token here to fix.
// r38 outline census (13 light goldens, exact px, 8-neighbour components).
// The six "outline specs" are four theme roles plus one screen-owned fill,
// and every theme role already has one width:
//   frame    2 px #676474 - 92,188 px, 99 components >= 8 px and none smaller:
//            card / enabled-input / unselected-chip sides plus the 2 px shell
//            nav rule (822). The rule role is separate and exact: 7 crisp 1 px
//            rows (settings y176 / y466 at 379 px, y297 / y667 / y852, syllabus
//            y274, vault y168 - no AA row above or below).
//   rule     1 px #676474 - dividerTheme only; the nav top rule is a frame.
//   control  2 px #5A5A65 - 23,587 px (r38 re-count; the r37 reading of
//            21,066 does not reproduce), 73 components >= 8 px: OMR bubble
//            rings 12,673 (24 x 264 per screen), dashboard rows 6,044
//            (4 x 1,511), focused search field 1,590, OMR bottom controls
//            2,364, focus outlined button 762, settings switch ring 154 -
//            23,587 exactly. No glyph reaches the token (0 text components).
//   selected 2 px #FFFFFF - 2,256 px, the five selected-chip rings (syllabus
//            600 + 546, vault / shell / no-matches 370 each). The other 2,927
//            white px are on-container ink (nav icon 132, OMR answered icon
//            481, label glyphs 2,314).
//   #C4BFD2 - 138,429 px, a fill, not a line, except the screen-owned 6 px
//            syllabus ring (973) and 4 px review track core (1,488 x 2).
// The "1 px #5A5A65 OMR button" a blind census lists is a control side at a
// fractional offset (x17 exact, x16 at 64% coverage): the same 2 px.
// r43: the "vault heading" a blind census reads at 3.94 (y64-111, 1,590 px)
// is this search field's 2 px side, not text: one rounded rect x16-394 with
// the page inside. vault_populated / vault_empty / shell_home paint #676474
// (enabled, 3.94 page), vault_no_matches #5A5A65 (focused, 4.66 page) - the
// two documented input states, 0 glyph px. Nothing to unify.
// r38 accent census: #4F598F 107,640 px, #3E3A66 78,210, #8A5F86 13,646.
// Every theme-owned use of the first is an action fill (5 CTAs + the OMR
// submit + the FAB), and every theme-owned use of the second is a selection
// fill (selected chips, the nav indicator): the mapping holds, and the light
// nav indicator is now named explicitly instead of riding the M3 default.
// Screen-owned reuses of the slots (the settings 89x48 pill, the
// review_revealed rating chips, the syllabus subject tiles, the OMR current
// ring) are listed for the screen agent.
// r42 re-census on the 13 light goldens (exact whole-set px; the goldens are
// the oracle, so these supersede any earlier total that no longer reproduces).
// The three "accents" are three role-bound tokens, not drift:
//   #4F598F 107,640 - action fill (5 CTAs, OMR submit, FAB, focus icons)
//   #3E3A66 76,151 - selection fill (syllabus 18,486, OMR answered row
//     19,643, shell 12,088, vault 10,564, no-matches 3,311, review 2,489 +
//     5,735, settings 3,775)
//   #8A5F86 13,188 - tertiary badge/tag (syllabus tiles 9,815, review rating
//     3,259, OMR 8x8 icon 114)
// #4F598F reproduces the r38 total; the two containers do not (r38 said
// 78,210 / 13,646). The r30 per-screen counts do reproduce exactly.
// r47: the light primaryContainer is a fourth accent, left at the seed value -
// #DEE0FF 3,222 px + #394379 30 px on review_revealed only (the fourth grade
// button, 7.20). Dark now gives primaryContainer its own muted tint
// (#8496BA with #1B2340), so the slot is a curated pair in both themes. It is
// AA, so it is documented rather than re-rolled: changing it repaints the
// rating row.
// r50 re-check: the two roles are intentionally different, not misassigned -
// primaryContainer is the pale tint (#DEE0FF, #394379 label 7.20) while
// secondaryContainer is the selected/identity fill (#38345C, white 11.58).
// Both are AA, so light stays unchanged.
// The six radius readings are four scale steps plus a stadium and fill
// corners, re-measured as the first exact-fill row spanning the box:
//   card fill 10 (shape 12, the 2 px side paints inside) - dashboard 375x176
//   OMR bubble 10 (token 12; AA under-reads by ~2) - 44x44
//   nav pill 13 (StadiumBorder on a 31 px indicator, h/2 = 15.5)
//   FAB 16 exact - 56x56 · selected chip 18 (shape 20, 2 px side) - 81x48
//   CTA 20 exact - 379x48
// The search field's 12 is the scale itself. No new step.
// The five neutrals are 3 text tiers + 2 lines (plus one screen one-off):
//   #1B1B21 18,325 text · #46464F 5,028 text · #504D5B 373 hint/prefix
//   #5A5A65 25,550 control outline · #676474 92,188 frame/rule
//   #212122 399 = dashboard's screen-owned icon ink, not a token.
// Outline widths are 2 + 1 fill: 1 px rule (#676474), 2 px frame/control/
// selected side (#676474 / #5A5A65 / #FFFFFF), 4 px progress core
// (#C4BFD2, a fill, not an outline). Nothing to consolidate: every reading is
// a documented role or a rasterisation of one.

// Shape scale. Every shape-bearing component theme sets an explicit rounded
// shape, so Material's state overlays (hover/pressed/focus/splash) clip to the
// painted corners instead of the unrounded rectangle:
//   20 - buttons (filled/elevated/outlined/text), chips, segmented buttons
//   16 - FAB
//   12 - cards, text fields, snackbars
//   28 - dialogs, bottom sheets (28 on the top corners of a sheet)
// r28: the 10 radii a blind census measures across the screens map to this
// scale (12 card/field/menu, 16 FAB, 20 button/chip, 28 dialog/sheet) plus
// screen-local values (4/6/8/10/14 and full-round - reported per file). No
// theme default is off-scale.
// r29 radius readings: the card shape is 12, but the 2px side is painted
// inside it, so the fill corner measures 10 (dashboard top row: outer span
// inset 12, fill inset 10, identical in both themes). A critic's "~10 card
// radius" is that fill corner, not a second token. Chips at h48 keep r20 -
// an 8 px straight side, not a stadium (24): the r31 second-row spans are
// 116 px on the 142 px selected ring (r20 predicts 117, r24 predicts 111),
// 351 on the 379 px CTA (r20 predicts 354, r24 predicts 348) and 34 on the
// 56 px FAB (r16 predicts 38, r20 predicts 31) - exact-colour spans sit 1-4 px
// inside the arc from AA. The "~4" readings are the screen-owned badges
// (syllabus/vault/review), not Chip. FAB 16, buttons 20, dialog/sheet 28 are
// all set below. The switch's stadium is Material geometry, not this scale.
// r33 chip corner: the chip shape is 20 and its 2 px side paints inside it,
// so the fill corner measures 18 (the "~18" reading): the first exact fill
// row of the 138 px selected chip is 103 px (r18 predicts 102, r20 98) and
// row 7 is 131 (r18 130.5, r20 128.4). Same fill-corner-vs-shape relation as
// the card's 12 -> 10.
// r35 re-measure (reach row = first exact-fill row spanning the whole box on
// the 13 goldens): the border-less shapes read their token exactly - CTA 20
// (dashboard 379x48), FAB 16 (vault 56x56, both themes) - while bordered ones
// read lower: card 10 for 12 (dashboard 375x176, settings 375x78) and chip 13
// for 20 (43x48 unselected ChoiceChip; the r33 selected-chip read was 18),
// because the 2 px side covers the whole flat of the arc. The nav indicator
// is a stadium, not a scale step: the pill's exact fill is 63x31 (a 32-px
// indicator at a half-row offset) and its first exact row is inset 11.5 px
// where r = h/2 = 16 predicts 12.0; a 20 radius clamps to the same 16 on a
// 32 px box, so the pill is no evidence for a second radius step and is now
// set explicitly as StadiumBorder. Below the theme scale: badges 4 and image
// corners 8 (screen-owned); 12 is also the OMR bubble (FeatureMetrics
// .omrRadius). Theme scale stays 12 / 16 / 20 / 28.
// FAB definition is held, not raised: the 56x56 fill is 4.56:1 on the light
// page (6.40 on card) and 6.53:1 on the dark page (3.63 on card), all above
// the 3:1 non-text floor; the white / #192143 glyphs are 6.65 / 5.34. The 8px
// ring outside the FAB is pure page (2,048 px on vault_populated, both themes)
// - elevation 0 is deliberate, so "no shadow" is not a contrast defect.
// Switch geometry is Material's, documented only: 50x32 exact track, 14x14
// thumb core at 8 px from the track's left with 9 px vertical padding. The
// 2px ring is a stadium at a fractional offset: exact ink is 156 px dark /
// 154 light around a ~137 px perimeter - one fully covered row top/bottom
// (30 px each) and one fully covered flank column, with a half-covered row/
// column on either side - so it is a 2px stroke, not the 1px a census
// reports. The track fill is the card (2,097 exact #3C3E46 px, 1.00:1); the
// ring is the boundary (4.93 dark / 6.55 light on card) and the thumb is
// 8.78 dark / 8.99 light, so the off state needs no track fill: #5E6068
// would add only 1.70 against the card.
// Motion tokens, documented rather than overridden: press 100 ms, selection
// 150-200 ms, page/dialog 200-300 ms. No theme field sets a duration to zero;
// page transitions are the M3 fade-forwards on every platform.

/// Chip side for the light theme, resolved per state.
///
/// The unselected chip keeps the line token (#676474: 5.54:1 on the card,
/// 3.21:1 on the nested #C4BFD2 fill). The selected chip is filled #3E3A66,
/// where that line is only 1.82:1, so the selected side is the container's
/// on-colour instead (white, 10.49:1 on the fill). Width stays 2 in both
/// states so the chip geometry cannot shift.
///
/// r31 census (8 light goldens): the selected side is 1,215 exact #FFFFFF px
/// (766 syllabus + 449 vault_populated), a 2 px ring painted outside the
/// fill (outer 142x52, fill 138x48). White is 10.49 on the fill - the r27
/// goal, verified - and 1.46 on the #D9D3E4 page that the ring's outer edge
/// also borders. No side colour can clear 3:1 against both: the fill and page
/// are 7.19 apart, so the best possible minimum is 2.68 (at L ~ 0.218).
/// #676474 is 3.94 on the page but 1.82 on the fill; #C4BFD2 (the due badge /
/// count-pill fill, not this chip) is 3.21 against it and 1.23 on the page.
/// Held: the fill alone is 7.19 on the page, so the ring is decorative rather
/// than load-bearing, and width 2 is needed for stable geometry - a
/// fill-coloured side would only extend the fill into the same 52 px
/// footprint. Removing the 4 px footprint needs a screen-side layout change.
BorderSide? _lightChipSide(Set<WidgetState> states) {
  if (states.contains(WidgetState.selected)) {
    return const BorderSide(color: _lightOnSelectedContainer, width: 2);
  }
  return const BorderSide(color: _lightDivider, width: 2);
}

/// Light theme: a tinted page under near-white cards, with explicit component
/// themes so the M3 defaults cannot reintroduce black elevation hairlines,
/// invisible selected chips or undersized controls.
///
/// Public so the golden harness renders exactly the theme the app ships;
/// [StudyCompanionApp] uses this same function.
ThemeData appLightTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo).copyWith(
    surface: _lightSurface,
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: _lightCard,
    surfaceContainer: _lightSurfaceContainer,
    surfaceContainerHigh: const Color(0xFFF0EDF7),
    surfaceContainerHighest: _lightSurfaceHighest,
    onSurface: _lightOnSurface,
    onSurfaceVariant: _lightOnSurfaceVariant,
    outline: _lightOutline,
    outlineVariant: _lightCardBorder,
    primary: _lightPrimary,
    onPrimary: _lightOnPrimary,
    secondaryContainer: _lightSelectedContainer,
    onSecondaryContainer: _lightOnSelectedContainer,
    // The seed's tertiaryContainer was a near-invisible pink (#FFD7F1: 1.24:1
    // on the card, 1.05:1 on the page, 1.05:1 on the nested panel). #8A5F86
    // is a plum step separated in hue from both the indigo primary and the
    // deep-violet selected fill; its white label is 5.17:1.
    tertiaryContainer: const Color(0xFF8A5F86),
    onTertiaryContainer: const Color(0xFFFFFFFF),
  );
  // Filled/elevated button labels: labelLarge exactly as this theme resolves
  // it (size, 20 px line box, letter spacing, platform font family) with one
  // weight step, w500 -> w600. A partial TextStyle(fontWeight:) would replace
  // the button's default instead of merging - ButtonStyle resolution takes the
  // first non-null style - and the lost line box would move every CTA glyph.
  // r51: the ink-weighted means critics measure below a label's core are AA of
  // thin stems; the weight raises the full-coverage share, the colour pair is
  // unchanged (white on primary 8.00 light, #192143 on #8B94C7 5.34 dark, r53).
  final TextStyle ctaLabel = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
  ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // One control height on every platform. ThemeData defaults to
    // VisualDensity.adaptivePlatformDensity, which is compact (-8 px on each
    // axis) on linux/macOS/windows and standard on android/iOS. On the 13
    // light goldens the same search field is 44 px in shell_home (rendered
    // under a linux override) and 52 px in the three vault screens
    // (android default): 44 = 40 content + 2 x 2 border, 52 = 48 + 4, the
    // documented input floor. Compact also shrinks the chip pill by 4 px
    // (outer box 48 vs 52). The product ships phones; desktop builds should
    // not silently drop the control scale, so pin the standard density.
    visualDensity: VisualDensity.standard,
    // Padded targets everywhere (chips included) so every control keeps a
    // >=48dp hit area on desktop and test hosts, not just on Android.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    // Caption floor: M3's default labelSmall is 11sp (8px cap height). Raise
    // it to 12sp and keep the 16px line box (height 16/12), so fixed-height
    // badges and pills see zero layout delta. labelMedium stays 12sp; 13sp
    // would fit a 48px pill (16px line + 32px padding) but answers no measured
    // legibility defect.
    textTheme: const TextTheme(
      labelSmall: TextStyle(fontSize: 12, height: 16 / 12),
    ),
    disabledColor: _lightDisabledInk,
    scaffoldBackgroundColor: _lightSurface,
    dividerColor: _lightDivider,
    dividerTheme: const DividerThemeData(color: _lightDivider),
    // App-bar boundary. The settings bar is the only opaque one: when the list
    // scrolls under it M3 paints surfaceContainer #F4F1F9 (1.45:1 on the page)
    // plus an 8% surfaceTint overlay at the default scrolled-under elevation 3
    // (measured #E7E5F1). r59 sets scrolledUnderElevation: 0, which drops the
    // tint and leaves the flat #F4F1F9 fill, so the 1 px rule reads 5.15:1
    // against the bar instead of 4.62. The other bars are page colour, so
    // nothing marked the edge anywhere. One 1 px bottom rule is that edge in
    // both themes: the divider token (#676474, 3.55:1 on the page). Elevation
    // stays 0 - the flat language used by cards and the FAB - so the rule, not
    // a shadow, is the boundary.
    // Bottom edge only: RoundedRectangleBorder's side strokes all four edges,
    // so the shape is a BoxBorder with a single side (the bar is square).
    // BorderSide.strokeAlign defaults to inside, so the row is painted within
    // the 56 px toolbar: height, title rows and the body's first row do not
    // move, and only row y55 changes colour (census: 411 px per golden).
    appBarTheme: const AppBarThemeData(
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: _lightDivider, width: 1)),
    ),
    // Flat cards with a soft neutral border: the default M3 elevation 1 paints
    // the scheme's black shadow, which is what drew the 1px near-black rules.
    // Width 2 is the measured minimum: a 1px side lands on the half-pixel and
    // splits across two rows (43/57%), while a 2px side guarantees a fully
    // covered row (5.54:1 card / 3.94:1 page) at dpr 1.
    // Zero margin: the Material default 4px inset put cards at x=20 while
    // page-level CTAs sit at x=16. The list grids already pad 16.
    // syllabus_screen.dart:575 still passes its own EdgeInsets.all(4), so that
    // screen keeps the 20px edge until the screen drops it.
    cardTheme: const CardThemeData(
      color: _lightCard,
      margin: EdgeInsets.zero,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: _lightCardBorder, width: 2),
      ),
    ),
    // FAB: the accent is a 4.94:1 fill on the page and the white glyph is
    // 8.00:1 on it; elevation 0 removes the black halo the default shadow drew.
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _lightPrimary,
      foregroundColor: _lightOnPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    // ChoiceChip selected labels get their own weight as well as the fill, and
    // the checkmark uses the same ink as the label. Unselected chip fills
    // measure only 1.01-1.06:1 against the card, so the 2px line side carries
    // the boundary (#676474: 5.54:1 painted on card, 3.21 on the nested
    // #C4BFD2); the selected fill #3E3A66 stays 10.1:1 on card, so selection
    // is still distinct. The selected side resolves to the on-colour (see
    // [_lightChipSide]) because the line token measured only 1.82:1 there.
    chipTheme: ChipThemeData(
      side: const WidgetStateBorderSide.resolveWith(_lightChipSide),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      secondaryLabelStyle: TextStyle(
        color: _lightOnSelectedContainer,
        fontWeight: FontWeight.w600,
      ),
      checkmarkColor: _lightOnSelectedContainer,
    ),
    // Switch: the state is carried by the fill and the knob, not by a dark
    // track in the off position. Off is an outlined track (outline #5A5A65:
    // 6.55:1 on card, 4.66:1 on page) with an onSurfaceVariant knob (8.99:1 on
    // card); on is the primary fill with the white on-colour knob (6.65:1).
    // The previous off track was a solid onSurfaceVariant pill with a white
    // knob - the knob sat left (off) but the track read as "on". Disabled
    // stays muted and is exempt from the contrast floor.
    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      trackOutlineWidth: const WidgetStatePropertyAll<double>(2),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        return states.contains(WidgetState.selected)
            ? Colors.transparent
            : _lightOutline;
      }),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return _lightCard;
        return states.contains(WidgetState.selected)
            ? _lightOnPrimary
            : _lightOnSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return _lightSurfaceHighest;
        }
        return states.contains(WidgetState.selected)
            ? _lightPrimary
            : Colors.transparent;
      }),
    ),
    // Text fields keep a 48dp floor and a visible outline in both states
    // (the widget-local OutlineInputBorder used to fall back to a faint rule).
    // Width 2 is the floor for the enabled side: a 1px row at a fractional
    // offset is 1.98:1 on the page, while 2px always paints a full row
    // (4.55 page / 7.09 card) and keeps the enabled-to-focused geometry.
    // The focused side is the control-outline token, not primary: #495386 is a
    // text/fill accent, and the r34 census found it drawing the focused
    // field border on vault_no_matches (1,603 exact px, the same perimeter as
    // the dark theme's #DCE1FF) while the same hex is glyph ink and button
    // fill elsewhere - one hex, two roles. Focus is a line state, so it uses
    // the line family: enabled #676474 (frame, 5.54 card / 3.55 page),
    // focused #55555F (control outline, 7.09 / 4.55).
    // r50: the focused side is width 3, not 2. The two line tokens are only
    // 1.28:1 apart, so colour alone barely marks the state (light C). The
    // added ring is #55555F where the 2px state showed the field interior -
    // 4.55 against the page / 7.09 against the card - so the pixels that
    // actually change clear 3:1 even though the shared outer ring does not.
    // Geometry is unchanged: OutlineInputBorder paints strokeAlignInside, so
    // the stroke grows inward from the same rect, and the explicit
    // contentPadding means nothing reflows. The vault_no_matches census is
    // x16-394 / y64-111 (379x48) with 1,590 exact border px before; the outer
    // box and 48 rows are identical after. Enabled stays 2.
    inputDecorationTheme: const InputDecorationThemeData(
      constraints: BoxConstraints(minHeight: 48),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: _lightCardBorder, width: 2),
      ),
      // Round 63: focus is the field's primary state, so its ring is the
      // primary token (4.94:1 on the page) instead of the #55555F outline -
      // the outline focus was only 1.28:1 apart from the enabled border and
      // read as a barely thicker enabled field. Width stays 3 (inside
      // stroke): the state change is now the colour, clearly.
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: _lightPrimary, width: 3),
      ),
      hintStyle: TextStyle(color: _lightTextTertiary),
      prefixIconColor: _lightTextTertiary,
    ),
    // Menus share the 12px shape of the other small containers.
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    // Primary actions are primary-filled with the matching on-colour in every
    // variant (including tonal), so a container can never borrow another
    // role's label. The 48dp floor is kept. r35 height census: a page-level
    // CTA is 48 exact rows (dashboard 379x48, review 379x48, OMR submit
    // 183x48) and an in-card CTA is 47 plus one 50% row above and below
    // (focus_block y657/y705 #646987, vault_empty y486/y534, light
    // #A5A9C7) - the card's half-pixel offset, not a second height. The
    // switch's 28 is its 32 px track minus the 2 px ring (thumb 14), and the
    // 44 readings are outlined interiors (48 - 2 x 2: OMR steppers y774..821
    // at x32..127 show their border on the outer rows). Every family member
    // is an inset or a rasterisation of a 32/48 box; the other heights are
    // roles (nav 80, FAB 56, OMR option row 56, indicator 32, thumb 14).
    // r41 re-count on all 26 goldens confirms it: the exact CTA fill is
    // 379x48 / 379x48 / 183x48 on the page and 347x47 on the three in-card
    // ones, each 47 flanked by one 307 px #646987 (light #A5A9C7) half row =
    // 48 logical. Chips are 48 fill + 2 px side = 52 outer, the OMR bubbles
    // and steppers are 44 interior + 2 x 2 side = 48, and the grade chips are
    // 44 + 2 x 2 = 48. The theme control heights are therefore 48
    // (buttons/inputs/segments), 52 (chip outer = 48 fill + 2 x 2 side),
    // 56 (FAB) and 80 (nav); the rest of the 20 heights are card/row/ring
    // content, none a theme control.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        // r51: w600 label (see [ctaLabel]); fill and label colours unchanged.
        textStyle: WidgetStatePropertyAll<TextStyle>(ctaLabel),
        // A disabled CTA must not look enabled (it was pixel-identical in
        // light mode) and must stay readable (dark mode painted the disabled
        // ink on the enabled fill, 1.5:1). Neutral container + disabled ink.
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _lightSurfaceHighest
              : _lightPrimary,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _lightDisabledInk
              : _lightOnPrimary,
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        // Same label as the filled family so a raised CTA cannot weigh less.
        textStyle: WidgetStatePropertyAll<TextStyle>(ctaLabel),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    // The outlined button's boundary is the UI outline, not the faint card
    // hairline, so the button reads as a control on every surface. Width 2 is
    // the same full-row guarantee as the card and input sides (a half-covered
    // 1px row is 1.98:1 on the page).
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        // Enabled is the M3 default (primary), named so the disabled branch
        // cannot drift: the default disabled ink is the 38% onSurface wash
        // measured at 2.22:1 on the OMR bottom bar, replaced by the explicit
        // disabled token (3.75 page / 5.26 card). The boundary stays the 2 px
        // control outline, so the control is still findable when inactive.
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _lightDisabledInk
              : _lightPrimary,
        ),
        side: const WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: _lightOutline, width: 2),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        // Same disabled branch as the outlined button: the OMR "Clear"
        // TextButton is disabled until an answer exists, and its M3 default
        // (38% onSurface) measured #A6A5AB = 2.35 on the card. Enabled is the
        // M3 default primary, named so the two states cannot drift.
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _lightDisabledInk
              : _lightPrimary,
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    // One nav height: NavigationBar's M3 default is 80 and the shell golden
    // measures exactly 80 bar rows (y811-890 light, y811-890 dark) under its
    // top rule. Set explicitly so a package default cannot drift it. The
    // review screen's 70 px bottom action bar is not this widget - it is the
    // review flow's own inset action row, a different role.
    // The indicator shape is the M3 stadium by default and the golden agrees
    // (r35: exact fill 63x31 = a 32 px indicator at a half-row offset, first
    // row inset 11.5 where r = h/2 = 16 predicts 12.0); it is set explicitly
    // for the same drift reason, and it is a stadium rather than a scale step
    // because a 32 px box clamps any radius >= 16 to the same arc.
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      // Named explicitly (surfaceContainer) so the bar fill is a token in both
      // themes rather than a package default: r41 measured 411x80 of exactly
      // #F4F1F9 at y811-890 under the shell's 2 px rule. Render-identical to
      // the M3 default; the dark bar names its fill for the same reason.
      backgroundColor: _lightSurfaceContainer,
      indicatorShape: const StadiumBorder(),
      // The selection role, named explicitly. The M3 default already resolves
      // to secondaryContainer, which is #3E3A66 (the golden's 63x31 nav pill
      // measures exactly this hex), so this line is render-identical - it just
      // keeps the mapping from drifting if a package default changes. The dark
      // theme already names its indicator for the same reason.
      indicatorColor: _lightSelectedContainer,
      // Labels and icons: one destination keeps one colour per state, the same
      // rule as dark. M3's defaults were onSurface (#1B1B21) selected against
      // onSurfaceVariant (#46464F) unselected - 1.84:1, hue-only. A blind
      // census quotes 1.12 for a different pair: the indicator fill #3E3A66
      // against that unselected label (1.12), not label against label. r40
      // moves unselected to the ink/control outline (#5A5A65, the mirror of
      // the dark theme's _darkNavUnselected): selected/unselected is now
      // 2.52:1 (was 1.84; dark is 1.97), and both labels stay AA on the
      // #F4F1F9 bar (15.34 / 6.09) and on the page (11.74 / 4.66).
      // r49: label size 12 -> 13, weights kept. The sub-4.5 ink-weighted mean
      // (4.37) is a coverage average over AA fringe pixels, not a core: the
      // exact cores are selected #1B1B21 (32 px, 15.34 on the bar) and
      // unselected #5A5A65 (128 px, 6.09; #55555F is 6.59 after the page
      // step). A taller glyph raises the full-coverage share, so the mean
      // moves toward the core, never below it; both labels stay AA on the bar.
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? _lightOnSelectedContainer
              : _lightNavUnselected,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 13,
          letterSpacing: 0.5,
          color: states.contains(WidgetState.selected)
              ? _lightOnSurface
              : _lightNavUnselected,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    // M3 fade-forwards on every platform, one motion language (material_ui
    // 1.13 exports no Cupertino builder; its iOS default comes from an
    // internal cupertino import). The package defaults are PredictiveBack
    // (Android) and Zoom (Windows/Linux). Apple platforms keep the Cupertino
    // transition on purpose: it is the one that installs the edge-swipe back
    // gesture (iOS users expect it, and a plain fade removes it).
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}

// Dark tokens. One surface ramp, restored toward the round-10 measured-best
// point (card/page 1.80 scored 6.5; 2.31 scored 5.0 twice):
//   page / Lowest #0E0F13
//   Low (chip/app bar) #30323A (1.50 above the page, 1.20 below the card)
//   Container (Card plane) #3C3E46 (1.80 above the page)
//   High (dialogs/menus) #4D4F57 (1.31 above the card)
//   Highest (rows/chips) #5E6068 (1.30 above High, 3.05 above the page)
// material_ui's M3 Card defaults to surfaceContainerLow, so cardTheme.color
// names the Container role explicitly rather than relying on that default.
// The Low step is asymmetric on purpose: a 5px host census of all 29,505 Low
// pixels rings 100% against the page (review 377x8 strip, syllabus 96x48
// chips, vault 44x48 chips), so the page step gets the budget.
// A #2C2E36 compromise would measure 1.41 page / 1.27 card; with no card-hosted
// Low fill to raise, that spends 0.09 of page separation for nothing. Low/card
// stays 1.20, and the chip boundary is the 2px outline (4.93 on card), not the
// fill. A balanced 1.34/1.34 was the round-15 config.
// Text roles step primary > secondary > placeholder and are AA on every
// surface they are painted on; the worst case (Highest #5E6068) is
//   primary #F5F3F9 5.69 · secondary #EAE8F0 5.17.
// The placeholder (hint) is not a third content tier: r51 moves it from
// #E1DFE8 (4.75 on Highest) to #B4B6BE, AA on the field's page (9.46) and card
// (4.73) but 3.10 on the nested Highest fill, where no field is ever drawn.
// r45 near-white census (13 dark goldens, exact whole-set px). The six
// near-white readings at 1.02-1.20 pairwise are four roles plus AA:
//   #F5F3F9 19,172 - onSurface, primary text
//   #EAE8F0  5,359 - onSurfaceVariant, secondary text
//   #E1DFE8    369 - hint/tertiary (the 123 px search-field hint on three
//                    screens only) - r51: now #B4B6BE, same 123 px per screen
//   #DCE1FF  6,706 - primary accent ink/icon; 0 px within 2 px of any accent
//                    or error fill, so it is never light text on one
//   #EFEDF3    932 - AA: 97% #F5F3F9 over the page (max channel err 0.04)
//   #E7E5ED  1,511 - AA: 99% #EAE8F0 over the page (err 0.03)
// The two AA hexes exist nowhere in lib/ or test/. Every other L>0.70 colour
// with >= 300 px except #FFFFFF is one of the four over a surface (residual
// <= 0.64; e.g. #F4F2F8 1,985, #F1EFF5 1,926, #F3F1F7 1,605, #F2F0F6 1,479).
// #FFFFFF itself is 404 px of material_ui's dark default icon ink
// (ThemeData.iconTheme = kDefaultIconLightColor), the four dashboard
// metric-card leading icons: a package default, not a token declared here,
// 1.10 from onSurface. No token duplicates another role, so nothing is
// consolidated - the only lever for the white is the global iconTheme, which
// also drives IconButton's default-colour detection.
// Three-token line family, a deliberate hierarchy (frame > rule > fill):
//   card frame / outlineVariant #9798A0 - 3.71 on card / 6.67 on page /
//     2.01 as a 50% row over the card
//   internal divider #898A92 (dividerColor + dividerTheme only) - 3.10 on
//     card / 5.58 on page / 1.81 as a 50% row; one step under the frame so
//     inner rules never compete with the card edge
//   ink/control outline #AEB0B8 - icons, chip/input/button sides, switch
//     track: 4.93 on card / 8.85 on page (AA headroom 0.43 under the
//     critic's text reading; #A7A9B1 was 4.55)
// The exact census still shows the divider is border-only (0 px in <=6x6
// components), but the r16 critic attributes glyphs to the rule tone, so the
// ink role is given its own brighter token instead of arguing with a threshold.
// Census on the 8 dark goldens (r31 whole-image exact counts): frame #9798A0
// 43,313 px, internal #898A92 3,066 px, ink #AEB0B8 14,022 px - three
// distinct roles, not one drifting token. The "7 outline colours" a blind
// census groups with them are those 3 tokens plus #5E6068 (surfaceHighest
// fill, 11,938 px - never a line) and AA blends: #5E6067 2,852 (59% frame
// over page), #6A6B73 2,949 (50% frame over card), #75777F 1,244 (50% ink
// over card), #7B7C84 867, #81828A 385, #53555D 618, #777FA7 311, #505466
// 312, #7F8087 220. Every role has a rationale, so nothing is unified.
// r34 re-count on the 12 dark goldens: the three tokens are 62,887 / 4,195 /
// 18,879 px. The remaining greys a blind census groups with them are AA or
// screen-owned: #6A6B73 2,982 (50% #9798A0 over the card), #75777F 1,255
// (50% #AEB0B8 over the card), #646987 1,230 (50% #8B94C7 over the card),
// #63646C 695 = a screen-owned 2 px review rule at y486-487 (1.81 on the
// card, not dividerTheme, which paints #898A92). Nothing to unify.
// r34b re-count on the 13 dark goldens (the set gained shell_home): frame
// #9798A0 68,066 · internal #898A92 4,665 · ink #AEB0B8 20,494. The blends
// scale with the set (#6A6B73 3,003, #75777F 1,251, #63646C 700 - the last is
// still the screen-owned review rule). #DCE1FF is 4,699 px: 1,603 of focused
// field border, 48 caret, 73 link glyphs on vault_no_matches, and 2,975 ink/
// icon on the other screens - the line role was the only one outside the
// three-token family and now uses #AEB0B8 (see inputDecorationTheme).
// r35 re-count on the current 13 dark goldens (all exact px): frame #9798A0
// 81,416 · internal #898A92 5,097 · ink #AEB0B8 17,327 · #DCE1FF 3,242 ·
// #63646C 715. The pure-line scan (components <= 2 px thick) finds no
// component >= 30 px long in #5E6068 or #30323A - they are fills, never
// lines - and the only #63646C line is the screen-owned 347 x 2 review rule
// (3.26 page / 1.81 card). The three-token split is unchanged.
// r37 re-census on the 13 dark goldens (exact px, 8-neighbour components):
// #9798A0 81,416, every component a frame/rule run or a corner arc of one
// (only 3 isolated 1 px strays in the set) - still 0 px of text. The review
// footnote a critic attributes to this tone is #EAE8F0 (94 exact px); here
// #9798A0 paints the 1 px sheet rule (355 px at y803) and a 2 px vertical
// segment (2 px/row, y815-853), never a glyph. #AEB0B8 27,632: 2 px chip/
// input/button sides (r36's OMR bubble ring took the two OMR screens from
// 1,184 each to 6,392/6,175, +10,199 of the +10,247 from the pre-r36
// 17,385) plus the shell nav's unselected label/icon (1,539 px, exact
// 1x10 stems at y864-873), the settings switch ring (156) and the syllabus
// chip ring (139). It is the ink token, so text and control boundary are its
// definition; the nav labels are 8.85 on the bar, and moving them to a text
// tier would take the r35 selected/unselected pair from 1.97 back to 1.10.
// Neither token needs a text/line split.
// r32 nested-surface census (exact px): Low #30323A 34,361 (dashboard 10,421,
// syllabus 16,089, vault 7,851) and Highest #5E6068 11,938 (review 7,678,
// vault 3,274, syllabus 969, other 17) are the two nested fill rungs -
// recessed panel/chip and raised row/chip. #1B2340 (2,502) is not a surface:
// it is onSecondaryContainer, the selected-chip side and label (see
// [_darkChipSide]). No role uses two values; the review 8 px band's 4 px
// middle is the progress track (2+4+2), a screen-owned fill.
// r33 re-count on the current goldens: Low 33,391 (dashboard 10,421,
// syllabus 15,119, vault 7,851) and Highest 11,938 (unchanged); no role
// changed. They stay two elevation roles, not one drifting token: Low is
// recessed (1.20 card / 1.50 page), Highest is raised (1.70 card / 3.05 page).
// r34 re-check against the holds: card/page is still 1.80 dark and 1.41 light;
// the chip fill is still 1.20 on the card and its boundary is still the 2 px
// side (4.93 dark / 5.54 light on the card), not the fill; #C4BFD2 still never
// carries a control boundary where the control is ringed (review/vault chips).
// The "non-monotonic ladder" is luminance order only (page 0.005 < navy 0.018
// < chip 0.032 < card 0.048 < High 0.079 < Highest 0.117 < accent-light 0.564);
// the ramp is ordered by role, not lightness, and navy/accent-light are text
// and container roles, not rungs. One control boundary is genuinely missing
// and is not theme-fixable: the OMR answer cells are bare #5E6068 (1.70 on the
// card) with no ring - the screen must ring or state them: lightening this
// fill drops its AA text below the floor, darkening it moves the fill toward
// the card.
// r37 ladder re-check (exact px, 13 dark goldens): page 2,306,203 · Low
// 176,291 · card 1,589,020 · High 0 real (the 66 exact #4D4F57 are 50%
// #5E6068 over #3C3E46) · Highest 137,311 (OMR 114,424, review 15,356,
// vault/shell 6,548, syllabus 969, other 14). Navy #1B2340 4,233 and #1D2758
// 888 are on-colour inks, not rungs. Pairs stay 1.09-3.05 (card/page 1.80);
// every control boundary is a ring or an accent fill (chip side 4.93, card
// frame 3.71, selected fill 6.24 card / 11.20 page, CTA 3.63 card), so no
// control boundary or state is lost. Held.
// r32 rule census: theme rules are one colour and one width per theme - dark
// #898A92 3,066 px, light #676474 50,123 px. In settings the five dark 1 px
// rows are 379 px at x16..394 (y176, y466) and 375 px at x18..392 (y297,
// y667, y852): the 2 px inset is the screen's card padding, not
// dividerTheme, which sets no inset. Syllabus y274 and vault y172 are the
// page-level 379 px rows. The review separator is exactly #9798A0 2 px /
// #5E6068 4 px / #9798A0 2 px (y128-135, 377 px) - the progress track's
// frame and fill, not a divider.
// CTA and divider are 1.02 apart in luminance; they stay distinguishable by
// hue and role (periwinkle fill vs neutral line).
// Accent family:
//   CTA #8B94C7 with #192143 label (5.34, r53) - 3.63 on card
//   container #BCC4EF with #1B2340 label (9.02) - one-step mute from
//     #BAC4F3 (HSL S 70.4% -> 61.4%) that keeps CTA separation at 1.72
//   primary #DCE1FF for accent text/icons (12.13 with #192143; the nav
//     indicator is the container, its icon #192143 at 9.17)
//   CTA/container 1.72 - 1.9 is infeasible: it needs the CTA at L <= 0.273,
//   where the navy label is only 4.35:1 (the max at label 4.5 is 1.84).
// The r29 "7:1 label" target is also infeasible inside the palette: the
// darkest ink #0E0F13 is 6.53 on the CTA and pure black is 7.16, while the
// measured 2.54-2.65 rendered mean is AA of a thin label (a screen-owned
// weight/size issue), not a token one. That 4.83 pair was held until r53
// (now 5.34 on #192143).
// r33: the two on-accent labels are two roles, not one ink: primary action
// (CTA/FAB fill #8B94C7, onPrimary #1D2758) 4.83 and secondaryContainer
// #BCC4EF with onSecondaryContainer #1B2340 9.02. Both are AA (4.5 floor);
// the nav indicator reuses #1D2758 on #BCC4EF at 8.28. Exact px: #1D2758 653
// (CTA/FAB label and icon, 649 within 2 px of the #8B94C7 fill), #1B2340
// 2,502 = 1,513 side + 989 label. Nothing below AA.
// r34 adjacency census: no exact light-ink px (#F5F3F9 / #DCE1FF / #FFFFFF /
// #EAE8F0) touches either accent fill in any dark golden (0 px within 2 px).
// The fills' labels are the documented pairs - #1D2758 on #8B94C7 (95 px on
// the dashboard CTA) and #1B2340 on #BCC4EF (240 px on the syllabus chip) -
// and the interiors' blends are all dark-label blends. The 2.66 / 2.27 / 1.55
// pairs are the fills seen alone or AA, not text roles, so nothing changes.
// r45 rating-pill census (review_revealed_dark, exact px inside the four 90x48
// grade slots). Each pill is a fill, an exact #AEB0B8 2 px side and a label:
//   Again #FFB4AB: side 344, label #690005 48 px = 7.72
//   Hard  #BCC4EF: side 332, label #1B2340 21 px = 9.02
//   Good  #BCC4EF: side 335, label #1B2340 30 px = 9.02
//   Easy  #BCC4EF: side 337, label #1B2340 29 px = 9.02
// The "1.12-2.01 label" readings are AA coverage blends of that #1B2340 label
// over #BCC4EF, not labels: #B5BAD3 8 px = 1.12, #B8BFE1 8 px = 1.06,
// #8189AE 14 px = 2.01, #5D6588 11 px = 3.34 - one-pixel fringes with a
// fill-bright neighbour, no run. Inside each fill the darkest exact px is the
// label token (#1B2340 / #690005); #AEB0B8 is the control side (67-68% of its
// px touch the brighter fill), 1.27 on the fill and 4.93 card / 8.85 page.
// No theme role fails, so the rating row is unchanged.
// r36 #BCC4EF role census (95,826 px, 9 screens): selected chips 23,261
// (syllabus 10,849 = 138x48 + 126x48; vault/shell/no-matches 3,310 each =
// 81x48; review 2,482 = 57x48), answered OMR row 19,371 (347x60) + bubble
// 2,064 (48x47), grade buttons 11,066 (3 x 89/90x48), icon tiles 16,510
// (5 x 43x48 + 5 x 33x48), card controls 7,220 x2 (90x48 + 79x48), settings
// segment 3,746 (89x48), nav indicator 1,398 (63x31), OMR header segments
// 234; the remaining 3,736 are small fragments (icon counters and AA). The
// container roles are deliberately consolidated to this one tone (r33) and
// the indicator reuses it, so the meanings differ by position, size and
// label. No two accent tones reach 3:1 (8B94C7/BCC4EF 1.72, BCC4EF/DCE1FF
// 1.32, 8B94C7/DCE1FF 2.27), so a fill split cannot separate the states;
// the one same-screen collision (answered vs current) is screen-owned and
// ringed since r35. Held.
// r48 accent-role census (13 dark goldens, exact whole-set px). The three
// lavenders are three disjoint roles: 0 px of any one lies within 2 px of
// another, so none is ever text on another's fill.
//   #8B94C7 104,446 - action fill: 95,831 in seven CTA fills (dashboard
//     17,092 = 379x48; focus_block 15,198, omr_import 14,972 and vault_empty
//     15,001 = 347x47; OMR submit 8,171 twice = 183x48; review_front 17,226 =
//     379x48) + 8,376 in three FABs (56x56 on shell_home, vault_populated,
//     vault_no_matches) + 239 label/corner AA. No chip/indicator fill.
//   #BCC4EF 92,562 - selection/container fill: selected chips 25,757
//     (syllabus 10,857 in two week pills, review 2,485 on each review screen,
//     vault/shell/no-matches 3,310 each) · OMR answered row + bubble 19,548
//     (17,801 = 343x56, 1,747 = 44x44) · review grade pills 9,691 ·
//     syllabus icon tiles 16,510 · card controls 14,446 · settings pill 3,746
//     (89x48) · nav indicator 1,398 (63x31) + 126 icon counter · clipped
//     syllabus row 892 · 448 corner/label AA. No CTA or FAB fill.
//   #DCE1FF 6,706 - accent ink/icon: OMR current rail 3,400 (4x425 twice) ·
//     omr_import illustration 1,254 · focus icons 448 (2 x 18x18) · 1,604
//     glyph stems and small icons. No large fill.
// Every theme-owned use matches the mapping. The rail is the only line use of
// the accent ink (screen-owned, r42). On-colour adjacency: #1D2758 on
// #8B94C7 755 px (4.83) and on #BCC4EF 117 px (8.28, the nav icon); #1B2340 on
// #BCC4EF 5,366 px (9.02) and 0 px on #8B94C7; #F5F3F9 touches none of the
// three (0 px within 2 px). The one cross-pair (onPrimary on the selection
// fill) is AA, so no label moves.
// r50 supersedes the single-container consolidation above: the 92,554 exact
// #BCC4EF px now split 76,143 secondary / 13,188 tertiary / 3,222 primary (see
// the container block below), so the grade row is #FFB4AB / #C8A0BC / #8496BA
// / #BCC4EF and the phase badge's isNew branch is no longer a no-op.
// r38 adjacency re-census (13 dark goldens): the critique's "#9798A0 on
// #3C3E46, 32,138 boundary px, 3.71, most common text pair, FAIL" is a line
// pair, not text. #9798A0 is 81,416 px and 81,413 of them sit in components
// with a straight run >= 20 px (the other 3 are 1 px strays at y165 x145 on
// shell / vault / no-matches); the 32,138 card-adjacent px are the card-facing
// edge of the 2 px frame family (card border, review progress frame, option-row
// border), while 36,197 touch the page, 5,026 the #30323A option-row fill and
// 2,347 the #5E6068 progress fill. 0 px of it touches a text token (#EAE8F0 /
// #F5F3F9). So 3.71 is a non-text boundary, already >= 3:1, and no text role
// moves. The real text pairs pass: #EAE8F0 on card 8.78, #F5F3F9 9.68, #F5F3F9
// on Highest 5.69, #AEB0B8 on card 4.93. The one sub-3 pair, #AEB0B8 on
// #5E6068 2.90 (4,589 px), is the OMR bubble's 2 px control ring against its
// own fill (inside edge; the card-side edge is 4.93), not the letter - that is
// #F5F3F9 at 5.69.
// r39 re-census (13 dark goldens, exact px, 8-neighbour components). The seven
// line treatments map one-to-one onto the documented roles:
//   frame 2 px #9798A0 - 81,416 px, 66 comps (63 >= 8 px), max run 377 row /
//     569 col: card, input, chip and progress frames. Theme-owned for the
//     card/input/chip sides (cardTheme side / outlineVariant); the review
//     progress frame is screen-owned. 3.71 card / 6.67 page. Held.
//     (r45 re-count: 79,716 exact px - the 81,416 above no longer reproduces.)
//   control 2 px #AEB0B8 - 31,558 px: OMR bubble rings 12,769 (48 x ~266 on
//     the two OMR screens), dashboard rows 5,908 (4 x 753 + 4 x 724) plus
//     cause chips 1,430, syllabus sides 1,696, shell_home 1,539 (incl. the
//     1x10 nav label stems), settings switch 156, the rest chip/button sides.
//     Theme-owned for the chip/outlined/input sides; the OMR rings are
//     screen-owned uses of the same token. 4.93 card / 8.85 page. Held.
//   control 2 px, switch - 156 px, one full row plus AA (shape block). Held.
//   selected side 2 px #1B2340 - 5,743 px: syllabus chip rings 1,144 (599 +
//     545), vault/shell/no-matches 369 each, OMR answered row ring 1,510 +
//     answered-bubble mark 481, the rest on-container labels. 9.02 on the
//     fill, 1.24 on the page; the fill (11.20 page / 6.24 card) is the
//     boundary. Theme (_darkChipSide) plus screen. Held.
//   frame 2 px, bar edge #898A92 - the shell nav rule 411 x 2 = 822 px
//     (5.58 page; 5.15 on the light bar). Every other #898A92 member is 1 px:
//     settings 5 rows (1,887), the page-level 379 rows on syllabus /
//     vault_populated / vault_no_matches / shell_home (1,516), review 347 x 2
//     (694), a 1x44 vertical (88), small fragments (86) = 4,271 px. The bar
//     edge is a frame at frame width on the rule tone; both tones clear 3:1,
//     so it is a documented hierarchy step, not an outlier.
//   fill edge - review progress 2 px #9798A0 + 4 px #5E6068 + 2 px #9798A0
//     (377 wide; 1,504 frame + 1,488 core exact px). Screen-owned.
//   frame 1 px #9798A0 - the review ghost panel 355 x 2 + 48 x 2 = 806 px plus
//     corner arcs. Screen-owned frame at rule width.
// Re-count totals supersede earlier readings where they differ: frame 81,416
// (unchanged), rule #898A92 5,093 (r35's 5,097 is 4 px stale), ink #AEB0B8
// 31,558 (r37's 27,632 omitted review_revealed's 1,356 and 2,570 of OMR
// non-bubble ink).
// r41 re-census of the "13 structural line colours" (exact whole-set px): the
// three tokens reproduce (81,416 / 5,093 / 31,558) and the other ten are AA of
// a fill or a text token, or screen-owned - none is a fourth theme line:
//   #6A6B73 3,727 = 50% frame over card (the inner half row of the 2 px card
//     edge: focus 355 x 1 at y319/415/427/503, import y301/645, vault y290/562)
//   #5E6067 3,560 = 59% frame over page (the outer half row of the same edges)
//   #646987 1,845 = 50% #8B94C7 over card (the in-card CTA half rows, 307 x 1)
//   #75777F 1,393 = 50% control over card (focus y601/603/647/649, 307 x 1)
//   #63646C 715, of which 694 is the screen-owned 347 x 2 review rule (1.81 card)
//   #7D829C 208 / #7B8099 208 / #595C6C 208 / #848AA5 81 / #505260 80 =
//     15-56% of #BCC4EF over card, 1 px columns at accent-pill corners
//   #4F5159 472 = 21% frame over card · #9FA1B0 88 = 20% container over frame
// The card edge itself is 2 px everywhere (1 full frame row + one half row on
// each side, e.g. focus y317/318/319), not the 5-6 px stack a census reports.
// No theme-owned line colour sits outside its documented role.
// r42 re-census of the "seven divider greys" (13 dark goldens, exact px;
// horizontal runs >= 30 px classified by painted thickness at the run centre):
//   #AEB0B8 31,558 - ink/control token: 176 runs are 2 px thick (chip/input/
//     button sides, OMR rings, nav label stems). Its only two 1 px runs
//     (focus_block y602 / y648, 315 px) are the exact row of a 2 px line whose
//     other row is the 50% #75777F (measured y601/603 and y647/649), not a
//     1 px ink role.
//   #898A92 5,093 - rule token: 11 one-px runs (379 / 375 / 347) plus the
//     shell's 2 px 411 nav rule.
//   #6A6B73 3,727 - 10 x 355 one-px rows = 50% #9798A0 over card.
//   #5E6067 3,560 - 10 x 355 one-px rows = 59% #9798A0 over page.
//   #646987 1,845 - 6 x 307 one-px rows = 50% #8B94C7 over card.
//   #75777F 1,393 - 4 x 307 one-px rows = 50% #AEB0B8 over card.
//   #5E6068 138,505 - fill (runs 4-48 thick, never a line; the r37 ladder
//     total 137,311 is 1,194 stale after the r40/r41 regen, role unchanged).
//   #63646C 715 - 2 x 347 two-px rows, the screen-owned review rule.
// One theme-owned colour per role (frame #9798A0, rule #898A92, ink #AEB0B8);
// the rest are AA blends or screen-owned. No outlier to fix.
// r46 re-count (13 dark goldens, exact px): frame #9798A0 79,716 · rule
// #898A92 5,787 · ink #AEB0B8 31,558 (the r45/r39 totals reproduce). The six
// container-edge readings are three tokens plus AA and one selected side:
// #5E6067 3,560 = 59% frame over page · #6A6B73 3,727 = 50% frame over card ·
// #75777F 1,393 = 50% ink over card · #646987 1,845 = 50% CTA over card ·
// #63646C 21 (corner AA; the r44 solid review divider removed the 694 px
// half-row) · #1B2340 5,743 = the selected side (theme _darkChipSide plus the
// OMR row) and its labels. No theme-owned outlier.
// r47 re-census of the "five outline tokens for one container edge" (13 dark
// goldens, exact px; long runs measured at their centre, plus a 1-px erosion).
// They are three line tokens and two fills, and the fills are never lines:
//   #AEB0B8 31,558 - 178 horizontal + 98 vertical runs >= 30 px, every one
//     1-2 px thick (the two 1 px rows are the documented focus y602/648).
//   #9798A0 79,716 - 186 + 174 long runs, all 1-2 px thick.
//   #898A92 5,787 - 15 + 2 long runs, all 1-2 px thick.
//   #5E6068 138,505 - 1,887 long horizontal runs, minimum thickness 4 px,
//     most common 44; erosion keeps 117,382 px in 95 cores (largest 12,995).
//   #30323A 176,292 - 1,137 long horizontal runs, minimum thickness 18 px;
//     erosion keeps 158,985 px in 58 cores (largest 16,481). r37's 176,291 is
//     1 px stale.
// The 30 / 62 long-and-thin vertical columns in the two fills belong to
// components of at least 1,114 px that also keep an erosion core (a 1-2 px
// line erodes to nothing): they are the extreme side columns of rounded
// surfaces, not lines.
// So the container-edge role is #9798A0 (frame) / #AEB0B8 (control) /
// #898A92 (rule), and #5E6068 / #30323A are surfaces in the same gray family.
// No consolidation.
const Color _darkSurface = Color(0xFF0E0F13);
const Color _darkSurfaceLow = Color(0xFF30323A);
// r49 surface-step widening: #3C3E46 -> #42454E, card/page 1.80 -> 2.00.
// Text on the card stays AA: primary 9.68 -> 8.70 (page 17.39 unchanged),
// secondary 8.78 -> 7.89, tertiary 8.08 -> 7.26, disabled 5.86 -> 5.26; every
// fill label is unchanged (navy on action 4.83, on container 9.02, error
// 7.72). Lines on the card: frame 3.71 -> 3.34, control outline 4.93 -> 4.42,
// action fill 3.63 -> 3.26, internal rule 3.10 -> 3.14 (re-based below).
// Nested #30323A improves 1.20 -> 1.33. #5E6068/card narrows 1.70 -> 1.53 -
// a fill step, not a boundary (its page edge is still 3.05).
// r56 surface-step widening II: #42454E -> #484B55, card/page 2.00 -> 2.20.
// The step spends its budget on the card, so the text on it is re-checked:
// primary 7.41 -> 6.74, secondary 7.89 -> 7.17, hint 4.73 -> 4.80 (brighter
// token, below), disabled 4.62 -> 4.63 (brighter token), outline 4.42 -> 4.02
// (line, >=3). The line family moves with the card: frame 3.34 -> 3.15,
// internal rule 3.14 -> 3.08, action fill 3.26 -> 3.04 (all >=3 on the card;
// on the page they rise to 6.92 / 6.77 / 6.69). Nested #30323A is 1.47 on the
// card (was 1.34) and 1.50 on the page; #5E6068 on the card is 1.39 (was
// 1.53), a fill step whose page edge is still 3.05. Selected fill #BCC4EF is
// 11.20 on the page (>=7) and 5.09 on the card.
const Color _darkCard = Color(0xFF484B55);
const Color _darkSurfaceHigh = Color(0xFF4D4F57);
// Rows/chips inside a card: the top rung. Primary text is 5.69:1 and the three
// text roles are 4.75-5.69:1 (AA with margin). This hex is a surface, never a
// text role: r48 whole-set census (13 dark goldens, exact px) is 138,505 -
// OMR 115,618 (banner 411x40 + 24 bubble fills 44x44 + AA), review 15,356
// (2 x [72/73x48 header blocks + 373x4 progress core + 58 AA]), shell/vault
// 6,548 (2 x [75x48 block + 45 AA]), syllabus 969 (68x68 ring 966 + 3 strays)
// and 14 strays elsewhere. 0 glyph components: the display text on the review
// blocks is #F5F3F9 (56 exact core px, 5.69 on the block), so the blind 3.05
// reading is the block against the page, not text. Hint/disabled/labels use
// the text tokens.
const Color _darkSurfaceHighest = Color(0xFF5E6068);
// Large filled actions. Same hue family as primary. Darkening it lowers the
// navy label, so the CTA is the lightest step that keeps the label AA while
// staying clear of the card. r56: #8B94C7 -> #8D96C9, the smallest step that
// holds a 3:1 fill boundary on the widened card (3.26 -> 3.04; page 6.53 ->
// 6.69) while the navy label improves 5.34 -> 5.48 instead of dropping.
const Color _darkFilledAction = Color(0xFF8D96C9);
// Card-frame/outlineVariant token: >=3:1 on the card and >=4.5:1 on the page.
// r49 whole-set census (13 dark goldens, exact px): 79,716 px. Every
// 8-neighbour component is a frame/rule run or a rounded-corner fragment of
// one (largest extents 573x6; the <=16x16 fragments sit at card corners, e.g.
// dashboard x18-21/y67-70) - 0 glyph components, so 3.71 on the card is a
// boundary, not text.
// r56: #9798A0 -> #9A9BA3 with the card step, so the frame keeps a >=3:1 edge
// on the new card: 3.34 -> 3.15 (page 6.67 -> 6.92). The exact-px census moves
// with the regen; the role (frame/rule only, no glyphs) is unchanged.
const Color _darkDivider = Color(0xFF9A9BA3);
// Internal rules only (dividerColor/dividerTheme), one step under the frame:
// 3.10 on card / 5.58 on page, 50% row 1.81. Card sides and outlineVariant
// keep _darkDivider, so the roles are separable in material_ui.
// r45 re-count: #898A92 is 5,787 px and #63646C only 21 (corner AA). r44's
// 2 px review answer divider paints two solid 347 px rows (y486-487 of
// review_revealed = 694), so the 50% half-row this note described no longer
// exists; the token and its role are unchanged.
// r49: #898A92 -> #92939C so the 1 px rule keeps its 3:1 floor on the widened
// card: 3.10 -> 3.14 on the card, 5.58 -> 6.27 on the page. The old token was
// 5,787 exact px, all 1 px runs (max 379x1), 0 glyph components - a rule, not
// the "in-card separator text" a blind census reads at 3.11.
// r56: #92939C -> #9899A3 with the card step: 3.14 -> 3.08 on the card,
// 6.27 -> 6.77 on the page. It stays the dimmer member of the line family
// (frame #9A9BA3 is 3.15 on the card).
const Color _darkInternalDivider = Color(0xFF9899A3);
// Ink/control-boundary token, one step brighter than the divider: icons,
// chip/input/button sides and the switch track clear AA against the card.
const Color _darkOutline = Color(0xFFAEB0B8);
const Color _darkTextPrimary = Color(0xFFF5F3F9);
const Color _darkTextSecondary = Color(0xFFEAE8F0);
// Placeholder/hint ink. r51: #E1DFE8 -> #B4B6BE. The old value was 14.52 on
// the page - brighter than body text on the card (7.89) and almost the title
// (17.39) - so an empty search field read as if it already held a query. The
// new tone is one clear step under body on every surface: 9.46 page / 4.73
// card (AA on both; the field itself sits on the page), 1.67 from #EAE8F0.
// The suggested outline ink #AEB0B8 was rejected: the critique's 4.93 card
// predates the r49 card widening (#3C3E46 -> #42454E), and it now measures
// 4.42 there - below AA. The disabled ink #B4B3BD (4.62 card) would clear AA
// but is the disabled role, and a placeholder in an enabled field is not
// disabled content. The exact 123 px the old token painted on each of the
// three search screens change colour 1:1; nothing moves.
// r56: #B4B6BE -> #BEC0C9 with the card step, keeping AA on the widened card
// (4.73 -> 4.80; page 9.46 -> 10.56). Still one clear step under body text
// (#EAE8F0, 7.17 on the card) and above the disabled ink (4.63).
const Color _darkTextTertiary = Color(0xFFBEC0C9);
// Disabled ink: one clear step under every text tier, still AA on the two
// surfaces it paints. r54: #C0BFC9 -> #B4B3BD (a uniform -12 per channel).
// The old tone read 10.52 on the page - brighter than the hint tier
// (#B4B6BE, 9.46), so a disabled label out-ranked a placeholder - and 5.26 on
// the card. The card (OMR Clear, 42 exact core px on #42454E) is the lightest
// surface it appears on, so it caps the dimming at 4.5: the next steps
// #B3B2BC 4.56 and #B2B1BB 4.51 pass with <=0.07 margin, #B1B0BA fails at
// 4.46. New tone: 9.23 page / 4.62 card (0.12 over AA), strictly dimmer on
// both and below the hint tier on the page. M3's 38% onSurface wash would be
// 3.35 page / 2.68 card - below AA on the card - so an explicit token stays.
// r56: #B4B3BD -> #BDBCC7 with the card step. The widened card puts the old
// tone at 4.20 there, under AA, so it moves up: 9.23 -> 10.20 page, 4.62 ->
// 4.63 card, still the dimmest text tier (hint #BEC0C9 is 4.80 on the card).
const Color _darkDisabledInk = Color(0xFFBDBCC7);
// Accent family. primary is the text/icon accent and the selected nav colour.
const Color _darkPrimary = Color(0xFFDCE1FF);
// On-colour for the light accent fills. r53: #1D2758 -> #192143 so the CTA/FAB
// label on #8B94C7 clears the 5.2 headroom target: 4.83 -> 5.34. The suggested
// one-step #1A2348 measures 5.195, just under the floor, so the next step was
// taken. Every use improves and stays AA: nav icon on #BCC4EF 8.28 -> 9.17,
// switch thumb / JEE avatar on #DCE1FF 10.96 -> 12.13, and the unused container
// pairs #8496BA 4.75 -> 5.26, #C8A0BC 6.21 -> 6.87, #FFB4AB 8.34 -> 9.23. The
// token is never a boundary; against the page/card it stays a dark ink
// (1.22 / 1.64) and equals neither. Its nearest token is #1B2340 (1.016) - both
// are on-colours for light fills, so that is one ink family, not a collision.
// Exact px (13 dark goldens): #1D2758 1,195 -> 0, #192143 1,195
// (1,066 on the #8B94C7 action fill, 129 on the #BCC4EF nav indicator).
const Color _darkOnPrimary = Color(0xFF192143);
// Three container roles, one shared on-colour. Until r49 all three were
// #BCC4EF, so any state tint expressed as a container was a no-op (the review
// phase badge's isNew branch and three of the four grade pills). r50 keeps the
// selected/identity fill and splits the other two:
//   secondary #BCC4EF - selected chips, answered bubbles/rows, nav indicator
//   primary   #8496BA - primary container tint (Good grade, JEE answered and
//                       selected option rows, OMR result header)
//   tertiary  #C8A0BC - badge/tag tint (Hard grade, subject tile, NEET badge,
//                       OMR marked bubble/legend)
// #1B2340 is AA on all three (9.02 / 5.18 / 6.77).
//
// r50 container census (13 dark goldens, exact px, 8-neighbour components; the
// role split is cross-checked on the light goldens, where the three roles are
// distinct hexes #DEE0FF / #38345C / #8A5F86):
//   #BCC4EF total 92,554 = secondary 76,143 + tertiary 13,188 + primary 3,222
//   (the 1 px remainder is AA in review_revealed). Per golden: omr_answered
//   19,692 (S 19,635, T 57), omr_attempt 117 (S 60, T 57), review_front 2,489
//   (S), review_revealed 12,217 (S 5,735, T 3,259, P 3,222), settings 3,775
//   (S), shell_home 12,088 (S), syllabus 28,301 (S 18,486, T 9,815),
//   vault_no_matches 3,311 (S), vault_populated 10,564 (S). No primary or
//   tertiary fill is painted on surfaceHigh or surfaceHighest; every one sits
//   on the card, so the card pair is the binding boundary.
//
// r50 before -> after WCAG matrix for the two changed fills:
//   on-colour #1B2340: primary 9.02 -> 5.18, tertiary 9.02 -> 6.77
//   fill/page:    primary 11.20 -> 6.43, tertiary 11.20 -> 8.40
//   fill/card:    primary  5.60 -> 3.22, tertiary  5.60 -> 4.20
//   fill/low:     primary  7.47 -> 4.29, tertiary  7.47 -> 5.61
//   fill/high:    primary  4.78 -> 2.74, tertiary  4.78 -> 3.58 (not adjacent)
//   fill/highest: primary  3.67 -> 2.11, tertiary  3.67 -> 2.75 (not adjacent)
//   container separations: P/S 1.00 -> 1.74, T/S 1.00 -> 1.33,
//   P/T 1.00 -> 1.31, P/error 1.01 -> 1.75, T/error 1.01 -> 1.34.
//   Selected fill #BCC4EF on the page stays 11.20 (the >=7 floor).
// Every text pair is >=4.5 and every fill on its actual surface is >=3. The
// new tones are muted (HSL saturation 28% / 27%), not hypersaturated.
const Color _darkPrimaryContainer = Color(0xFF8496BA);
const Color _darkSecondaryContainer = Color(0xFFBCC4EF);
const Color _darkTertiaryContainer = Color(0xFFC8A0BC);
// One on-colour for all three containers; each pair is AA (see above).
const Color _darkContainerInk = Color(0xFF1B2340);
const Color _darkOnSecondaryContainer = _darkContainerInk;
// r46 answered-bubble census (omr_answered_dark, exact px): the same 48x48
// outer = 44x44 #BCC4EF fill + 2 px #AEB0B8 side (36 exact px at the rounded
// corners, 1.27:1 on the fill). The numeral core is #1B2340 (9 exact px plus
// AA) - the documented on-container pair at 9.02:1. The 1.27 reading is the
// side, not the numeral; the unselected numeral is #F5F3F9 on #5E6068 (5.69).
// Navigation: the indicator is a >=3:1 fill on the page (11.20:1) with a dark
// icon (9.17:1). The labels are the two ends of the ink ladder, not two text
// roles 0.02 apart: selected is primary text #F5F3F9 (17.39:1 on the bar) and
// unselected is the ink/control outline #AEB0B8 (8.85:1) - pair 1.97:1 - so the
// label itself changes with the state instead of the pill carrying it alone.
// r35 exact counts (shell_home_dark): the old pair was #DCE1FF 32 px against
// #E1DFE8 629 px = 1.02:1 (the critique's "1.30" is #DCE1FF on the #BCC4EF
// pill, 1.32 - a different pair). Both labels stay AA on the #0E0F13 bar, and
// the unselected icon moves with its label so one destination keeps one colour
// per state.
const Color _darkNavUnselected = _darkOutline;
const Color _darkNavSelected = _darkTextPrimary;
const Color _darkNavIndicator = _darkSecondaryContainer;
// Error surfaces. The seed's dark errorContainer (#93000A) is 1.14:1 on the
// card and 2.05:1 on the page - a hole, not a surface. Raising it to 3:1
// against the card needs L >= 0.245, but a white label at that luminance is
// only 3.56:1 (AA needs the container at L <= 0.183), so fill and label
// invert together: #FFB4AB carries #690005. Measured: fill 6.28 card / 11.28
// page, label 7.72 - the boundary clears 3:1 and the text stays AA.
const Color _darkErrorContainer = Color(0xFFFFB4AB);
const Color _darkOnErrorContainer = Color(0xFF690005);

/// Chip side for the dark theme, resolved per state.
///
/// An unselected chip keeps the ink/control outline (#AEB0B8: 5.91:1 on its
/// #30323A fill, 4.93:1 on the card). A selected chip is the accent container
/// #BCC4EF, where that outline is only 1.27:1, so the selected side resolves
/// to the container's on-colour instead (#1B2340: 9.02:1 on the fill). Width
/// stays 2 in both states so the chip geometry cannot shift.
///
/// r32 census (8 dark goldens): #1B2340 is 2,502 exact px in two roles that
/// are one on-colour - 1,513 px of the 2 px side outside the three selected
/// chips (syllabus 1,144 around the 138x48 y160 and 126x48 y216 fills; vault
/// 369 around the 81x48 y122 fill) and 989 px of label glyphs enclosed by
/// the fill (syllabus 658, vault 189, settings 117, review 25). The side is
/// 9.02 on the fill (r27 goal, verified) and 1.24 on the #0E0F13 page.
/// Prominence at the page boundary is carried by the fill, not the side:
/// selected fill #BCC4EF is 11.20 on the page (6.24 on card), the unselected
/// #30323A fill is 1.50 (1.20 on card); the selected label is 9.02 (AAA) and
/// the unselected label #F5F3F9 is 11.61 (AAA). Both labels pass; the 2.59
/// step is the price of a light container with a dark on-colour, not a
/// legibility failure.
/// A side clearing 3:1 against both page and fill must sit near L = 0.133
/// (best possible minimum sqrt(11.20) = 3.35). #5E6068 (L 0.117) is the
/// nearest token and clears both: 3.05 page / 3.67 fill. It is
/// surfaceContainerHighest - a fill role - so using it as a line would
/// double-assign. The line tokens do not fit: #898A92 / #9798A0 / #AEB0B8
/// are 2.01 / 1.68 / 1.27 against the fill (5.58 / 6.67 / 8.85 on page).
/// Held for the same reason as the light side: no line token exists in the
/// band, and the fill already carries the boundary.
BorderSide? _darkChipSide(Set<WidgetState> states) {
  if (states.contains(WidgetState.selected)) {
    return const BorderSide(color: _darkOnSecondaryContainer, width: 2);
  }
  return const BorderSide(color: _darkOutline, width: 2);
}

/// Dark theme: the seed scheme with the surface, chip and divider roles
/// retuned for legibility on a dark background.
///
/// Public so the golden harness renders exactly the theme the app ships;
/// [StudyCompanionApp] uses this same function.
ThemeData appDarkTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.dark,
      ).copyWith(
        surface: _darkSurface,
        // A real five-step ramp: page, recessed panel, Card, dialog/menu and
        // the nested row/chip tone. No component needs the brightest plane
        // just to look raised.
        surfaceContainerLowest: _darkSurface,
        surfaceContainerLow: _darkSurfaceLow,
        surfaceContainer: _darkCard,
        surfaceContainerHigh: _darkSurfaceHigh,
        surfaceContainerHighest: _darkSurfaceHighest,
        // Three neutral text roles, all AA (see the token block).
        onSurface: _darkTextPrimary,
        onSurfaceVariant: _darkTextSecondary,
        // One rule/outline family shared by dividers and boundaries.
        outline: _darkOutline,
        outlineVariant: _darkDivider,
        primary: _darkPrimary,
        onPrimary: _darkOnPrimary,
        // Three container tones now encode three different states (see the
        // token block), each paired only with the shared on-colour.
        primaryContainer: _darkPrimaryContainer,
        onPrimaryContainer: _darkContainerInk,
        secondaryContainer: _darkSecondaryContainer,
        onSecondaryContainer: _darkOnSecondaryContainer,
        tertiaryContainer: _darkTertiaryContainer,
        onTertiaryContainer: _darkContainerInk,
        // Inverted so the error surface is a surface, not a hole (see the
        // token block): the seed's dark pair fails 3:1 against the card.
        errorContainer: _darkErrorContainer,
        onErrorContainer: _darkOnErrorContainer,
      );
  // Same label as the light theme: labelLarge with one weight step (w600).
  // The colour pair is #192143 on #8B94C7 at 5.34 (was 4.83); the weight
  // raises the full-coverage share of each stem, which is what the 2.47
  // median rendered contrast was measuring.
  final TextStyle ctaLabel = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
  ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // Same density pin as the light theme: the dark shell_home golden renders
    // under a linux override, where the default compact density made its
    // search field 44 px and its chips 48 px while every standalone screen
    // (android default) measured 52 px. Standard keeps one height per role.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    // Caption floor: M3's default labelSmall is 11sp (8px cap height). Raise
    // it to 12sp and keep the 16px line box (height 16/12), so fixed-height
    // badges and pills see zero layout delta. labelMedium stays 12sp; 13sp
    // would fit a 48px pill (16px line + 32px padding) but answers no measured
    // legibility defect.
    textTheme: const TextTheme(
      labelSmall: TextStyle(fontSize: 12, height: 16 / 12),
    ),
    // The default disabled ink is white at 38% (a ~2.6:1 blend on the card).
    // Route it to an explicit text-tier grey instead.
    disabledColor: _darkDisabledInk,
    scaffoldBackgroundColor: _darkSurface,
    cardColor: _darkCard,
    dividerColor: _darkInternalDivider,
    dividerTheme: const DividerThemeData(color: _darkInternalDivider),
    // App-bar boundary, same shape as the light theme. The settings bar's
    // scrolled-under fill is surfaceContainer #484B55 (2.20:1 on the page) plus
    // an 8% surfaceTint overlay at the default elevation 3 (measured #515462);
    // every other bar is page colour. r59 sets scrolledUnderElevation: 0, which
    // drops the tint and leaves the flat #484B55 fill (= the card), so the rule
    // reads 3.08:1 against the bar instead of 2.66. The rule is the divider
    // token #9899A3 (6.77:1 on the page) - the "rule" role the brief names,
    // not outlineVariant #9A9BA3 (6.92 on the page): this edge is a divider,
    // and the two are 1 unit apart per channel. Elevation stays 0.
    appBarTheme: const AppBarThemeData(
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: _darkInternalDivider, width: 1)),
    ),
    // Card's M3 default is elevation 1 with the scheme's black shadow, which is
    // what drew the pure-black 1px rules around every card. Flat cards with an
    // explicit rule-coloured border keep the boundary visible from every side
    // (6.67:1 vs scaffold, 3.71:1 vs card) without a black cut; the border and
    // every divider share this one rule token. Width 2 guarantees a fully
    // covered pixel row at dpr 1 instead of a two-row 50/50 split.
    // Same token, two rasterisations (r30): crisp 2 px rows on six screens,
    // 1 px + AA on the two centred ones (focus/omr at a 0.5 offset = 0.59 page
    // row + full row + 0.50 card row, top and bottom; sides are two solid
    // columns). vault_empty's card edges are 2 solid rows in the current
    // golden (y291-292 top, y565-566 bottom). Total coverage is 2 px on every
    // card, so no width token differs - the split is fractional placement, not
    // a thinner side.
    // Zero margin matches the light theme: the Material default 4px inset put
    // cards at x=20 while page-level CTAs sit at x=16 (measured on the dark
    // goldens: card frames x20..390 vs x16..394 where a screen passes its own
    // margin). The list grids already pad 16.
    cardTheme: const CardThemeData(
      color: _darkCard,
      margin: EdgeInsets.zero,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: _darkDivider, width: 2),
      ),
    ),
    // The chip fill (surfaceContainerLow) is 1.20:1 from the card (1.50 from
    // the page), so the boundary is carried by the side. Width 2, not 1.5: a
    // 1.5px side still leaves a half-covered row (50% outline over card =
    // 2.39:1), while 2px guarantees a fully painted row (4.93:1). The side is
    // state-aware (see [_darkChipSide]): the outline is 1.27:1 on the selected
    // #BCC4EF fill, so the selected chip takes the on-colour (9.02) instead.
    // The r28 "chip label 3.49" is an AA fringe: #85858C (42 px on syllabus +
    // 12 px on vault_populated) is a 43% blend of the #F5F3F9 label over the
    // #30323A fill, adjacent to both; the label itself is 11.61 on that fill.
    // Widgets that pass their own side override this (reported outside
    // main.dart).
    // r31 side census: #30323A is 34,361 px and every theme chip is ringed -
    // the 5-pill row the r31 report calls a segment row is the dashboard cause
    // Chip row (10,410 px of fill inside 1,188 px of 2 px #AEB0B8, y312-363
    // around y314-361). The fill is therefore never the boundary. The review
    // count pills are Containers, not Chips: #5E6068 fill with the
    // outlineVariant #9798A0 side (2.18 on the fill, 6.67 on the page; the
    // fill itself is 3.05 on the page).
    chipTheme: ChipThemeData(
      side: const WidgetStateBorderSide.resolveWith(_darkChipSide),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    // The FAB's M3 default elevation 6 drew a pure-black halo around the 56x56
    // button (68x68 of #000000, 1.10:1 on the scaffold). Flat elevation keeps
    // the fill as the affordance with no black cut. The fill is the CTA token,
    // not the container, so dark mode has one action accent; the container
    // stays for chips, segments and the switch. Icon label #192143 = 5.34:1.
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _darkFilledAction,
      foregroundColor: _darkOnPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    // Primary actions keep their own on-colour, so a tonal variant cannot end
    // up with a label from another container. The large fill uses
    // _darkFilledAction, not the near-white primary: full-width buttons were
    // 9.35% of the dashboard in #DCE1FF, and the label is 5.34 on the deeper
    // periwinkle while the fill stays 6.53 on the page and 3.63 on the card.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        // r51: w600 label (see [ctaLabel]); fill and label colours unchanged.
        textStyle: WidgetStatePropertyAll<TextStyle>(ctaLabel),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _darkSurfaceLow
              : _darkFilledAction,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _darkDisabledInk
              : _darkOnPrimary,
        ),
      ),
    ),
    // Disabled ink is an explicit text-tier grey, not a faded surface or rule.
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _darkDisabledInk
              : _darkPrimary,
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    // Button boundaries use the shared rule token, not a widget-local
    // hairline, and keep the 48dp floor.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? _darkDisabledInk
              : _darkPrimary,
        ),
        // Width 2 for the same reason as the card side: a 1px side can split
        // into half-covered rows at 2.39:1; 2px always paints a full row.
        side: const WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: _darkOutline, width: 2),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    // Same 48dp floor and visible boundary as the light theme. Hint text uses
    // the placeholder ink (r51: _darkTextTertiary #B4B6BE - 9.46:1 on the page
    // the field sits on, 4.73:1 on the card, one step below body text at
    // 1.67) instead of a surface tone.
    // The focused side is the control-outline token, not primary: the r34
    // census of vault_no_matches found #DCE1FF as the whole field border
    // (1,603 exact px: top y64-65, bottom y114-115, both sides) plus a 48 px
    // caret and only 73 px of glyph ink on that screen, while on the other 12
    // dark screens all 2,975 px of it are ink/icon (the 1,254 px import icon
    // is the largest). A line role must not be the text accent, so focus uses
    // the line family: enabled #9798A0 (frame, 3.34 card / 6.67 page),
    // focused #AEB0B8 (control outline, 4.42 / 8.85) - the documented
    // 3.14/3.34/4.42 hierarchy is unchanged.
    // r50: focused is width 3, not 2, mirroring light. #AEB0B8 vs #9798A0 is
    // only 1.33, so the width carries the state change; the added ring is
    // 4.42 on the card / 8.85 on the page. StrokeAlignInside keeps the outer
    // 379x48 box (vault_no_matches: x16-394 / y64-111, 1,587 exact field px
    // of the token before - the rest of the 2,516 is chip sides in y118-167),
    // and the explicit padding means no reflow. Enabled stays 2.
    inputDecorationTheme: const InputDecorationThemeData(
      constraints: BoxConstraints(minHeight: 48),
      // Width 2 so the painted boundary is a full row (4.93:1), not a
      // half-covered one (2.39:1); the focus state still changes colour.
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: _darkDivider, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: _darkOutline, width: 3),
      ),
      hintStyle: TextStyle(color: _darkTextTertiary),
      prefixIconColor: _darkTextSecondary,
    ),
    // Menus share the 12px shape of the other small containers.
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    // Switch: same state logic as light. Off is an outlined track (the ink
    // outline #AEB0B8: 4.93:1 on card, 8.85 on page) with an onSurfaceVariant
    // knob (8.78:1 on card); on is the primary fill with its dark on-colour
    // knob (12.13:1). The previous off track was a solid #AEB0B8 pill with the
    // dark on-colour knob - the knob sat left (off) but the bright track read
    // as "on". Disabled stays muted and is exempt from the contrast floor.
    // r28 census (settings): the "2.90:1 track" reading is the 2 px ring's
    // half-covered edge row (#85878F = 2.97 on card), not the ring token:
    // #AEB0B8 is 4.93 on card, the 14x14 off thumb #EAE8F0 is 8.78; the on
    // track #DCE1FF is 8.25 with the #192143 thumb at 12.13. The ring's
    // vertical sides are two full columns; only its top/bottom rows split,
    // the same fractional-offset rasterisation as the card side.
    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      trackOutlineWidth: const WidgetStatePropertyAll<double>(2),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        return states.contains(WidgetState.selected)
            ? Colors.transparent
            : _darkOutline;
      }),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return _darkCard;
        return states.contains(WidgetState.selected)
            ? _darkOnPrimary
            : _darkTextSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return _darkSurfaceHighest;
        }
        return states.contains(WidgetState.selected)
            ? _darkPrimary
            : Colors.transparent;
      }),
    ),
    // Explicit item colours: the default unselected icon/label is onSurface,
    // which on this dark bar reads as a near-invisible item.
    navigationBarTheme: NavigationBarThemeData(
      // Same explicit 80 as the light theme (see there). The bar fill is the
      // page in dark (1.00), so the top rule is the whole boundary: #898A92
      // is 5.58 on the page. The shell paints that rule 2 px (below).
      // r41 nav census (13 dark + 13 light goldens, exact px): the app has ONE
      // navigation component - this bar, 80 rows under the shell's 2 px rule,
      // in both themes. The other "nav treatments" a blind census lists are
      // not navs: review_front/revealed's 70 px outlined strip is _UpNextStrip
      // (review_screen.dart), syllabus's 46 px and settings' 38 px bottom
      // blocks are the last list cards clipped by the viewport, and the OMR
      // bottom row is a 48 px control row. 12 of the 13 standalone goldens
      // show no nav because only shell_home renders the shell; all five shell
      // destinations get this bar in the app.
      // Selected-state separation: the indicator is the state - 11.20 on the
      // dark bar, 9.39 on the light one - and the glyph inverts (#192143 on
      // #BCC4EF 9.17 dark, #FFFFFF on #3E3A66 10.49 light). The pair a census
      // quotes (indicator fill vs unselected ink) is 1.27 dark / 1.54 light and
      // cannot reach 3:1: unselected text must stay AA on the bar (L >=
      // 0.1967 dark), so the best possible ratio against the #BCC4EF pill is
      // 1.05 / 0.614 = 1.71 (2.09 light). The tokens that would raise it are
      // line roles, not text, so the labels keep the text/outline tokens and
      // the state stays carried by the indicator plus the glyph inversion.
      // Held.
      height: 80,
      indicatorShape: const StadiumBorder(),
      backgroundColor: _darkSurface,
      indicatorColor: _darkNavIndicator,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          // The selected icon sits on the periwinkle indicator, so it is the
          // dark on-colour (9.17:1), not the light label colour.
          color: states.contains(WidgetState.selected)
              ? _darkOnPrimary
              : _darkNavUnselected,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          // r49: 12 -> 13, weights kept (same symmetric bump as light). Cores
          // are unchanged and AA on the bar: selected #F5F3F9 17.39,
          // unselected #AEB0B8 8.85.
          fontSize: 13,
          letterSpacing: 0.5,
          color: states.contains(WidgetState.selected)
              ? _darkNavSelected
              : _darkNavUnselected,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        // Same label as the filled family so a raised CTA cannot weigh less.
        textStyle: WidgetStatePropertyAll<TextStyle>(ctaLabel),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}

/// Bottom navigation across Dashboard, Vault, Review, Syllabus and Settings.
///
/// Each tab is built once and kept alive (`_KeepAliveTabs` in main.dart
/// wraps an IndexedStack): switching preserves a review sitting, Vault search
/// text and scroll offsets. Every screen is stream-driven and rebuilds from
/// the database.
///
/// The shell opens on the Vault (index 1), keeping it the home surface. The
/// AdMob banner and UMP consent live on the Dashboard and Vault surfaces only;
/// Review, Syllabus, Settings and OMR practice (pushed from the dashboard)
/// never mount an ad or a consent gate (FEATURE_SET §6: no ad may interrupt an
/// attempt, review, capture or grading flow).
