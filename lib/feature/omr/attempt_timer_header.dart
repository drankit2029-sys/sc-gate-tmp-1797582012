/// The timer strip above an attempt.
///
/// Split out of `omr_screen.dart` (round 26 panel: the attempt State is a god
/// file). It depends only on the clock, so it is a plain widget.
library;

import 'package:material_ui/material_ui.dart';

import '../common/feature_colors.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import 'omr_mode.dart';
import 'omr_timer.dart';

class AttemptTimerHeader extends StatelessWidget {
  const AttemptTimerHeader({
    super.key,
    required this.timer,
    required this.mode,
    this.headerKey = const ValueKey('omr-timer-header'),
    this.clockKey = const ValueKey('omr-timer'),
  });

  final OmrTimer timer;
  final OmrMode mode;

  /// Widget keys differ per attempt shell (the JEE CBT reuses this header
  /// instead of keeping a copy - r89 code-structure finding).
  final Key headerKey;
  final Key clockKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final low = timer.remaining <= const Duration(minutes: 5);
    final windowFormatted = timer.windowRemainingFormatted;
    // The bar is a nested tone and the label uses the scheme's onSurface,
    // which is AA on both tones (9.57:1 light, 5.69:1 dark) and follows a
    // ladder retune. The low-time state swaps to the error container pair, whose
    // on-colour is AA in both themes (plain error on the tone is 4.10:1 light
    // / 2.66:1 dark).
    //
    // Round-34 exact counts (omr_attempt golden): the band is y56-95,
    // full-bleed, #C4BFD2 15,114 px light / #5E6068 15,114 px dark. Its glyph
    // cores are #1B1B21 (177 px, 9.57:1) in light and #F5F3F9 (187 px, 5.69:1)
    // in dark. The 3.80/3.71 a report measured on it are AA fringes: exact
    // #5A5A65 and #4F598F inside the band are 0 px. This is the timer header
    // under the 56 px AppBar (which stays page-coloured on every screen), not
    // a second app bar.
    final background = low
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.surfaceContainerHighest;
    final foreground = low
        ? theme.colorScheme.onErrorContainer
        : foregroundOnSurfaceHighest(theme);
    // Round-52: the band is a fill-only boundary where it meets the page -
    // #C4BFD2 on #CEC9D9 is 1.11:1 light (dark is 3.05 on its own). A 2 px
    // outlineVariant bottom rule closes the edge: it is 3.55:1 against the
    // light page (#676474) and 6.67:1 against the dark one (#9798A0), both
    // over the 3:1 non-text floor, and it is the same line token the cards and
    // dividers use. The border is inside the container, so the 8 px vertical
    // padding and the label position are unchanged; the band grows by the 2 px
    // rule (40 -> 42).
    //
    // Round-55 put the same 2 px outlineVariant on the top too. Round-59
    // removes it again: since r57 the AppBar itself carries a 1 px bottom rule,
    // directly above this band, so the pair stacked into a 3 px seam
    // (y55 AppBar #676474/#9899A3, then y56-57 band rule). The AppBar rule is
    // the shared top edge; only the bottom seam - which has no other owner -
    // keeps its 2 px rule (3.55 light / 6.67 dark against the page).
    final scheme = theme.colorScheme;
    return AnimatedContainer(
      key: headerKey,
      duration: MotionTokens.durationOf(context, MotionTokens.selection),
      curve: MotionTokens.standard,
      decoration: BoxDecoration(
        color: background,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 2),
        ),
      ),
      child: Material(
        // Transparent so the animated container is the only fill; Material
        // still provides the inherited text style for every label in the bar.
        type: MaterialType.transparency,
        textStyle: theme.textTheme.bodyMedium?.copyWith(color: foreground),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FeatureMetrics.pageHorizontal,
            vertical: FeatureMetrics.controlGap,
          ),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, size: 20, color: foreground),
              const SizedBox(width: FeatureMetrics.controlGap),
              Text(
                timer.remainingFormatted,
                key: clockKey,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
              // Trailing labels are the flexible part: at large text scales
              // they ellipsize instead of overflowing the header. Expanded +
              // right alignment reproduces the Spacer's exact layout when the
              // text fits.
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Q ${formatMmSs(timer.questionElapsed)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (mode == OmrMode.full && windowFormatted != null) ...[
                        const SizedBox(width: FeatureMetrics.omrSectionGap),
                        Flexible(
                          child: Text(
                            'window $windowFormatted',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
