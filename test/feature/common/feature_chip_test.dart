/// Guard rails for the one screen-owned filter-chip spec (round 41).
///
/// The vault cause filters and the syllabus subject/exam filters used to be
/// two copies of the same [ChoiceChip]. This test pins the shared
/// [featureFilterChip] so neither screen can drift from it again.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/common/feature_chip.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/core/theme/app_theme.dart';

/// Hosts the chip with a real [BuildContext] and its own selected state, so a
/// tap exercises the same rebuild path a screen does.
class _ChipHost extends StatefulWidget {
  const _ChipHost({required this.onSelected});

  final ValueChanged<bool> onSelected;

  @override
  State<_ChipHost> createState() => _ChipHostState();
}

class _ChipHostState extends State<_ChipHost> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: featureFilterChip(
          context,
          key: const ValueKey('filter-chip'),
          label: 'Physics',
          selected: _selected,
          onSelected: (value) {
            widget.onSelected(value);
            setState(() => _selected = value);
          },
        ),
      ),
    );
  }
}

void main() {
  testWidgets('filter chip keeps one spec in both themes', (tester) async {
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      bool? reported;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: _ChipHost(onSelected: (value) => reported = value),
        ),
      );

      final chipFinder = find.byKey(const ValueKey('filter-chip'));
      final scheme = theme.colorScheme;
      final chip = tester.widget<ChoiceChip>(chipFinder);
      expect(
        chip.labelPadding,
        const EdgeInsets.symmetric(
          horizontal: FeatureMetrics.filterChipLabelPaddingH,
          vertical: FeatureMetrics.filterChipLabelPaddingV,
        ),
      );
      expect(chip.materialTapTargetSize, MaterialTapTargetSize.padded);
      // The theme owns the side, radius and checkmark geometry: the screen
      // must not restate them.
      expect(chip.side, isNull);
      expect(chip.selected, isFalse);
      expect(chip.selectedColor, scheme.secondaryContainer);
      expect(chip.backgroundColor, scheme.surfaceContainerLow);
      expect(chip.checkmarkColor, scheme.onSecondaryContainer);
      expect(chip.labelStyle?.fontWeight, FontWeight.normal);
      expect(chip.labelStyle?.color, scheme.onSurface);
      expect(
        tester.getSize(chipFinder).height,
        greaterThanOrEqualTo(FeatureMetrics.filterChipHeight),
      );

      // Selection swaps the identity pair and the label weight; the height
      // floor is unchanged (the checkmark is allowed to grow the pill).
      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(reported, isTrue);
      final selected = tester.widget<ChoiceChip>(chipFinder);
      expect(selected.selected, isTrue);
      expect(selected.selectedColor, scheme.secondaryContainer);
      expect(selected.labelStyle?.fontWeight, FontWeight.w600);
      expect(selected.labelStyle?.color, scheme.onSecondaryContainer);
      expect(
        tester.getSize(chipFinder).height,
        greaterThanOrEqualTo(FeatureMetrics.filterChipHeight),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }
  });
}
