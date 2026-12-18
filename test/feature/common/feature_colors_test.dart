/// Unit tests for the nested-tone foreground helper and the shipped text
/// roles.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/common/feature_colors.dart';
import 'package:study_companion/core/theme/app_theme.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('nested-tone foreground follows the scheme on-surface role', () {
    final light = ThemeData(useMaterial3: true);
    final dark = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    // The shipped tones are #C4BFD2 light and #64666E dark; onSurface is AA on
    // both (9.57 / 5.18) and stays AA if the ladder is retuned.
    expect(foregroundOnSurfaceHighest(light), light.colorScheme.onSurface);
    expect(foregroundOnSurfaceHighest(dark), dark.colorScheme.onSurface);
  });

  test('every shipped text role clears AA on the surfaces features use', () {
    // Round-39 glyph census: no real text role is below 4.5:1 - the low
    // contrast components in the goldens are AA fragments of these tokens or
    // corner arcs of the line tokens. This pins the tokens themselves so a
    // retune cannot quietly drop one below AA.
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      final scheme = theme.colorScheme;
      final roles = <String, (Color, Color)>{
        'onSurface / card': (scheme.onSurface, scheme.surfaceContainer),
        'onSurface / low': (scheme.onSurface, scheme.surfaceContainerLow),
        'onSurface / highest': (
          scheme.onSurface,
          scheme.surfaceContainerHighest,
        ),
        'onSurfaceVariant / card': (
          scheme.onSurfaceVariant,
          scheme.surfaceContainer,
        ),
        'onSurfaceVariant / low': (
          scheme.onSurfaceVariant,
          scheme.surfaceContainerLow,
        ),
        'onSecondaryContainer / secondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'onPrimary / primary': (scheme.onPrimary, scheme.primary),
        'primary / card': (scheme.primary, scheme.surfaceContainer),
        'primary / page': (scheme.primary, scheme.surface),
        'onTertiaryContainer / tertiaryContainer': (
          scheme.onTertiaryContainer,
          scheme.tertiaryContainer,
        ),
        'onErrorContainer / errorContainer': (
          scheme.onErrorContainer,
          scheme.errorContainer,
        ),
        'outline / page (nav label only)': (scheme.outline, scheme.surface),
      };
      roles.forEach((name, pair) {
        expect(
          _contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness.name} $name',
        );
      });
    }
  });

  test('unselected chip sides carry the boundary on the page', () {
    // The unselected chip fill is the card plane (#FBFAFF light / #30323A
    // dark), only 1.41:1 against the light page - that fill is by design.
    // The 2 px theme side is the control boundary, and every rendered chip
    // row (vault, shell_home, syllabus) paints it: no screen overrides
    // ChoiceChip.side. The selected chip swaps the side to its on-colour,
    // which cannot clear 3:1 against the page; its boundary is the selected
    // fill itself.
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      final scheme = theme.colorScheme;
      final side = theme.chipTheme.side! as WidgetStateBorderSide;
      final unselected = side.resolve(<WidgetState>{})!;
      expect(unselected.width, 2, reason: theme.brightness.name);
      for (final surface in <Color>[
        scheme.surface,
        scheme.surfaceContainerLow,
      ]) {
        expect(
          _contrast(unselected.color, surface),
          greaterThanOrEqualTo(3.0),
          reason: '${theme.brightness.name} unselected chip side',
        );
      }
      final selected = side.resolve(<WidgetState>{WidgetState.selected})!;
      expect(selected.width, 2, reason: theme.brightness.name);
      expect(
        _contrast(scheme.secondaryContainer, scheme.surface),
        greaterThanOrEqualTo(3.0),
        reason: '${theme.brightness.name} selected chip fill / page',
      );
    }
  });

  test('error text ink clears AA on the page and the nested panel', () {
    for (final theme in <ThemeData>[appLightTheme(), appDarkTheme()]) {
      final ink = errorTextOn(theme);
      expect(
        _contrast(ink, theme.colorScheme.surface),
        greaterThanOrEqualTo(4.5),
        reason: '${theme.brightness.name} error ink / page',
      );
      expect(
        _contrast(ink, theme.colorScheme.surfaceContainerHighest),
        greaterThanOrEqualTo(4.5),
        reason: '${theme.brightness.name} error ink / nested panel',
      );
    }
  });
}
