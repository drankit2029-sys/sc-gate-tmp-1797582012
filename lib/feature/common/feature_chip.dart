/// The one filter-chip spec shared by the screen-owned filter rows.
///
/// The vault cause filters and the syllabus subject/exam filters were two
/// copies of the same `ChoiceChip` (identical height floor, label padding,
/// state pair, checkmark and tap-target policy), so a change could land on one
/// screen and miss the other. They now call [featureFilterChip].
///
/// Round-41 chip-role census (411x891 goldens, exact-colour masks). The four
/// chip-like specs a blind report counted are four different components with
/// different jobs, not one spec drifting:
///
/// * filter chip (this file - vault + syllabus): `ChoiceChip`, 48 px fill
///   (52 outer with the theme's 2 px side), label padding 8/6, selected
///   `secondaryContainer`/`onSecondaryContainer`, unselected
///   `surfaceContainerLow`/`onSurface`. The theme owns the side and radius;
///   this spec owns the padded tap target. Exact fills: vault selected 81x48
///   at x18-98, unselected 40/40/43/39/39 x48; syllabus selected 138x48 and
///   126x48, unselected 80/95/85/29 x48. Width is label content; 48 is the one
///   height.
/// * dashboard cause tile: a display-only `Chip` inside a card - exact fill
///   60x48 (64x52 box) at x34/102/170/238/306 y314-361, 68 pitch
///   (4 px box gap, 8 between fills); a fixed 28 px label box. It is a
///   count badge with no selected state (the 62x50 a report measured is its
///   AA edge). Until r50 the Wrap spacing was 8: five 64 px boxes plus four
///   gaps needed 352 px against the card's 347 px content, so the fifth
///   wrapped. Equal cells (r34) are kept and the spacing drops to 4 (on the
///   4 dp scale): 5*64 + 4*4 = 336 fits, and the fill-to-fill gap is 8.
/// * review grade chip: a `FilledButton` action, exact fill 86x44 inside a
///   90x48 box at x18/115/211/307 y745-788, 6 px box gaps, four semantic
///   container pairs and a 2 px outline side. Not a filter.
/// * OMR result stat chip: a read-only `Container` (radius 20, padding 12/8,
///   12 % tint, dot + value + label) in `omr_result_view.dart`; it never
///   appears in the golden set, so it has no pixel census here.
///
/// Owner split: the screen owns the height floor, label padding, tap-target
/// policy and the two state pairs below; the theme (lib/main.dart, outside
/// this layer) owns the side colour, radius and checkmark size.
library;

import 'package:material_ui/material_ui.dart';

import 'feature_metrics.dart';

/// Builds the shared filter chip used by the vault and syllabus filter rows.
///
/// [key] stays on the [ChoiceChip] itself: widget tests find the chip (and
/// read its `selected`/`labelStyle`/`side`) by that key.
Widget featureFilterChip(
  BuildContext context, {
  required Key key,
  required String label,
  required bool selected,
  required ValueChanged<bool> onSelected,
}) {
  final scheme = Theme.of(context).colorScheme;
  return ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: FeatureMetrics.filterChipHeight,
    ),
    child: ChoiceChip(
      key: key,
      label: Text(label),
      // The painted pill grows with this padding instead of leaving a thin
      // pill inside an invisible target; [FeatureMetrics.filterChipHeight] is
      // the target floor.
      labelPadding: const EdgeInsets.symmetric(
        horizontal: FeatureMetrics.filterChipLabelPaddingH,
        vertical: FeatureMetrics.filterChipLabelPaddingV,
      ),
      selected: selected,
      onSelected: onSelected,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // One identity pair for every selected chip in the app, and the card
      // plane for the unselected ones (their boundary is the theme's 2 px
      // side, not the fill: surfaceContainerLow is 1.20:1 dark / 1.00:1 light
      // against the card).
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerLow,
      checkmarkColor: scheme.onSecondaryContainer,
      labelStyle: TextStyle(
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
      ),
    ),
  );
}
