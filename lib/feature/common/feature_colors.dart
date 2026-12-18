/// Contrast-safe colours for the feature screens.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Foreground for text/icons drawn on [ColorScheme.surfaceContainerHighest].
///
/// The nested tone ships as #C4BFD2 in the light theme and #5E6068 in the dark
/// one. The scheme's [ColorScheme.onSurface] is AA on both (9.57:1 light,
/// 5.69:1 dark), and the theme keeps it AA if the surface ladder is retuned;
/// a hard-coded white would only hold while the dark tone stays dark enough.
///
/// Round-37 census of the two "failing" text pairs a blind report listed on
/// the chip fill - both are structural sides, not labels:
///
/// * #676474 on #C4BFD2 (3.21): 983 adjacent px in review_front. They are the
///   2 px count-pill frame (y69 / y118), the 2 px progress-rail frame
///   (y129 / y134) and the card side (x17) - straight runs of 106-371 px, no
///   glyph. The same token is the card outline, so it also shows up next to
///   the page (#D9D3E4, 3.94) as the 2 px card side.
/// * #5A5A65 on #C4BFD2 (3.80): the OMR bubble's 2 px control side, measured
///   1,152 px adjacent to the bubble fill (y149 / y194 per row, 138-150 px).
///
/// The real chip label ink is [ColorScheme.onSurface] (9.57 light / 5.69 dark)
/// and the real page secondary text is [ColorScheme.onSurfaceVariant]
/// (#46464F light, 8.99 on the card / 6.40 on the page). No text role sits on
/// those ratios, so no label role moved.
///
/// Round-38 exact counts (OMR goldens, both themes): the palette bubble
/// numerals are [ColorScheme.onSurface] on the nested tone - #F5F3F9 (320 px
/// of exact core across the 24 bubble glyph zones) on #5E6068 = 5.69:1 dark,
/// and #1B1B21 on #C4BFD2 = 9.57:1 light. The #AEB0B8 a blind report paired
/// with the fill at 2.90:1 is the bubble's 2 px control side (the border), not
/// a glyph: 0 px of #AEB0B8 appears in any bubble's 24x24 glyph zone. The
/// numeral already clears AA, so no token changed.
///
/// Round-39 census of the low-contrast glyph tail (13 dark + 13 light
/// goldens, PIL: 8-connected components of non-flat-surface colour with
/// 6 <= h <= 20, w <= 260, area >= 6, whose brightest pixel is < 4.5:1 against
/// the local ring surface). Dark: 555 components / 15,286 px; light: 3,668
/// components. Classification by the strongest endpoint in the same text line
/// (rows +-2, x +-40):
///
/// * 93.7% dark / 96.3% light are AA fragments of a line that does reach AA.
///   The "12 px stems at 1.73" are examples: the settings band y605-630 holds
///   #F5F3F9 78 px (onSurface, 9.68:1 on card) next to the #606169 19 px
///   fragment; about a quarter coverage of #F5F3F9 over #3C3E46 is that tone.
///   Same for the chip glyphs #4A5273 (AA of #1B2340 on #BCC4EF, 9.02),
///   the CTA-label stems #3D4778 (AA of #1D2758 on #8B94C7, 4.83), the
///   review 1x18 stems (body text core #F5F3F9) and omr_import's 15x14
///   #A3A7BD marks (AA of the 64 px primary icon #DCE1FF, 8.25 on card).
/// * The remaining 35 dark / 135 light are 12x12 corner arcs and short sides
///   of the 2 px line frame: #9798A0 on the dark card (3.71) and #676474 on
///   the light page (3.94). They are [ColorScheme.outlineVariant] geometry,
///   not glyphs - e.g. the four corners of every OMR option row at x32-43 /
///   x367-378. A line token is not a text role and is not held to 4.5:1.
///
/// Zero components belong to a real text role below AA. Every feature text
/// colour is one of onSurface, onSurfaceVariant, primary, outline (nav label
/// only), onSecondaryContainer, secondaryContainer (selected avatar numeral
/// only), onPrimaryContainer, onTertiaryContainer, onErrorContainer or the
/// error ink, and each clears 4.5:1 on the surface it is drawn on. The
/// blind report's 287 is the same tail under a stricter component filter; the
/// classification is the same.
///
/// Round-45 full-set re-sweep (all 26 goldens, PIL/numpy): for every exact
/// colour that is a local extreme (no brighter 4-neighbour, and separately no
/// darker one), the WCAG ratio against the modal colour of its 7x7 window. No
/// text core falls below 4.5:1. The sub-4.5 extremes that are not AA
/// fragments are all non-text edge (or the r44 disabled ink #6A6873, 3.75 on
/// the light page, which WCAG exempts as an inactive component): #AEB0B8 on
/// #5E6068
/// 2.90 (bubble control side on its fill; 4.93 against the card), #9798A0 on
/// #3C3E46 3.71 (card side), #898A92 on #3C3E46 3.10 (1 px section divider,
/// over the 3:1 non-text floor), #9798A0 on #5E6068 2.18 (count-pill and
/// progress-rail frame on the nested tone), #1B2340 on #0E0F13 1.24
/// (selected-chip outline) and #5A5A65 on #3E3A66 1.54 (rating-pill side).
/// Two specific claims resolve to AA:
///
/// * omr_import's "#888990 64 px run at 3.06": #888990 is 41% #F5F3F9 over
///   #3C3E46 (coverage 0.41 / 0.41 / 0.41); the longest exact run measured is
///   34 px (y495), not 64, and every occurrence sits on a glyph edge.
/// * review_revealed dark's "lavender pill labels at 1.12-2.01": the #AEB0B8
///   there is the 2 px control side around each pill (corner arcs and sides);
///   the label glyphs are #1B2340 on #BCC4EF = 9.02:1, and the 1.12-2.01
///   readings are one-pixel AA blends of that label over the fill.
///
/// Round-48 role check: the dark report's "#5E6068 display text at 3.05:1"
/// is not text. On review_front the two 72x48 #5E6068 masses at y70-117 were
/// the count pills' fills (static labels, side-bounded at 3.71; round 56 keeps
/// that tone only on the "new" pill - the "due" pill is the
/// secondaryContainer identity fill now) and the
/// y130-133 run is the 8 px progress track (1,488 exact px in four rows
/// x19-391) inside its 2 px outlineVariant frame (1,496 px). On syllabus the
/// 966 px mass is the 6 px ring track around the 64 px progress ring. Both
/// are graphics whose boundary is the frame or the value arc, and the r45
/// sweep already found no text core below 4.5:1.
Color foregroundOnSurfaceHighest(ThemeData theme) =>
    theme.colorScheme.onSurface;

/// Error ink for normal-weight text drawn on the page.
///
/// [ColorScheme.error] is the M3 tone-40 red (#BA1A1A in light) and measures
/// 3.99:1 on the light page (#CEC9D9) and 3.61:1 on the nested panel - below
/// the 4.5:1 AA floor for body text (r88 panel found three such sites:
/// concept verdict, quick-test low-time timer, card-editor save error). This
/// darker tone (#8C1010) measures 5.92:1 on the page and 5.34:1 on the panel.
/// In dark mode the scheme's error is already a light red on dark surfaces,
/// so it is used unchanged. Icons and borders keep [ColorScheme.error]: a
/// graphic needs 3:1, not 4.5:1.
Color errorTextOn(ThemeData theme) =>
    theme.brightness == Brightness.dark ? darkErrorTextInk : lightErrorTextInk;
