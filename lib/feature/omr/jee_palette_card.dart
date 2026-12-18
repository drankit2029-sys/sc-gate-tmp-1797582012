/// The JEE question palette.
///
/// Split out of `jee_cbt_screen.dart` (round 26 panel: the attempt State is a
/// god file). Pure view: navigation goes back to the screen through callbacks,
/// and the subject summary is derived from the questions alone.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../common/feature_colors.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import 'omr_engine.dart';

enum JeeSubject { physics, chemistry, mathematics, general }

extension JeeSubjectLabel on JeeSubject {
  String get label => switch (this) {
    JeeSubject.physics => 'Physics',
    JeeSubject.chemistry => 'Chemistry',
    JeeSubject.mathematics => 'Mathematics',
    JeeSubject.general => 'General',
  };
}

/// Tolerant subject derivation from the 106-seed syllabus id prefixes.
///
/// Unknown/absent ids fall back to [JeeSubject.general]; the UI never invents
/// a subject for them.
JeeSubject jeeSubjectFor(String syllabusItemId) {
  final id = syllabusItemId.trim().toLowerCase();
  if (id.startsWith('phy')) return JeeSubject.physics;
  if (id.startsWith('chem')) return JeeSubject.chemistry;
  if (id.startsWith('math')) return JeeSubject.mathematics;
  return JeeSubject.general;
}

enum _PaletteState {
  notVisited,
  notAnswered,
  answered,
  marked,
  answeredAndMarked,
}

class JeePaletteCard extends StatelessWidget {
  const JeePaletteCard({
    super.key,
    required this.questions,
    required this.answers,
    required this.currentIndex,
    required this.visited,
    required this.onGoTo,
  });

  final List<PaperQuestion> questions;
  final Map<int, Answer> answers;
  final int currentIndex;
  final Set<int> visited;
  final void Function(int index) onGoTo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjects = <JeeSubject, int>{};
    for (final question in questions) {
      final subject = jeeSubjectFor(question.syllabusItemId);
      subjects[subject] = (subjects[subject] ?? 0) + 1;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.omrPalettePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Question palette', style: theme.textTheme.titleSmall),
                _legend(theme, 'Answered', _PaletteState.answered),
                _legend(theme, 'Not answered', _PaletteState.notAnswered),
                _legend(theme, 'Not visited', _PaletteState.notVisited),
                _legend(theme, 'Marked', _PaletteState.marked),
                _legend(
                  theme,
                  'Answered & marked',
                  _PaletteState.answeredAndMarked,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              [
                for (final entry in subjects.entries)
                  '${entry.key.label} ${entry.value}',
              ].join(' · '),
              key: const ValueKey('jee-subject-summary'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            SizedBox(
              // Full card width: Wrap shrink-wraps to its runs, so without
              // this the centred alignment has no slack to distribute.
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Whole-pixel centring, same as the NEET palette: a row is
                  // 6 * 48 + 5 * 6 = 318 px (even), so an even content width
                  // gives an integer half-slack and the 2 px current ring is
                  // fully painted instead of straddling a pixel boundary.
                  final odd = constraints.maxWidth % 2;
                  return Padding(
                    padding: EdgeInsets.only(right: odd),
                    child: Wrap(
                      key: const ValueKey('jee-palette-wrap'),
                      // Centred for the same reason as the NEET palette: six
                      // 48 px columns plus five 6 px gaps are 318 px of the
                      // content box, and start alignment pools all the slack
                      // on the right.
                      alignment: WrapAlignment.center,
                      spacing: FeatureMetrics.omrPaletteBubbleGap,
                      runSpacing: FeatureMetrics.omrPaletteBubbleGap,
                      children: [
                        for (var index = 0; index < questions.length; index++)
                          _paletteBubble(context, index),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  _PaletteState _paletteState(int index) {
    final answer = answers[index];
    final marked = answer?.isMarkedForReview ?? false;
    final answered = answer?.isAnswered ?? false;
    if (marked) {
      return answered ? _PaletteState.answeredAndMarked : _PaletteState.marked;
    }
    if (answered) return _PaletteState.answered;
    if (visited.contains(index) || index == currentIndex) {
      return _PaletteState.notAnswered;
    }
    return _PaletteState.notVisited;
  }

  (Color, Color) _paletteColors(ThemeData theme, _PaletteState state) {
    final scheme = theme.colorScheme;
    return switch (state) {
      // Not visited is the only state drawn on the nested tone; onSurface is
      // 9.43:1 there in dark mode, so the brightness-aware foreground keeps
      // the maximum headroom.
      _PaletteState.notVisited => (
        scheme.surfaceContainerHighest,
        foregroundOnSurfaceHighest(theme),
      ),
      // Every other state pairs a container with its own on-colour: the old
      // green/purple/red fills put white 12px labels below AA.
      _PaletteState.notAnswered => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _PaletteState.answered => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      _PaletteState.marked => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      _PaletteState.answeredAndMarked => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };
  }

  Widget _legend(ThemeData theme, String label, _PaletteState state) {
    final (background, _) = _paletteColors(theme, state);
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
            color: background,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outline, width: 2),
          ),
        ),
        for (final marker in _paletteMarkers(state))
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Icon(marker, size: 12, color: scheme.onSurface),
          ),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }

  static List<IconData> _paletteMarkers(_PaletteState state) {
    return switch (state) {
      _PaletteState.answered => const <IconData>[Icons.check],
      _PaletteState.marked => const <IconData>[Icons.flag],
      _PaletteState.answeredAndMarked => const <IconData>[
        Icons.check,
        Icons.flag,
      ],
      _PaletteState.notAnswered => const <IconData>[Icons.remove],
      _PaletteState.notVisited => const <IconData>[],
    };
  }

  Widget _paletteBubble(BuildContext context, int index) {
    final theme = Theme.of(context);
    final state = _paletteState(index);
    final (background, foreground) = _paletteColors(theme, state);
    final current = index == currentIndex;
    final stateLabel = switch (state) {
      _PaletteState.notVisited => 'not visited',
      _PaletteState.notAnswered => 'not answered',
      _PaletteState.answered => 'answered',
      _PaletteState.marked => 'marked for review',
      _PaletteState.answeredAndMarked => 'answered, marked for review',
    };
    final spokenState = current ? '$stateLabel, current' : stateLabel;
    final ringRoom =
        FeatureMetrics.omrPaletteRing + FeatureMetrics.omrPaletteRingGap;
    return SizedBox(
      width: FeatureMetrics.omrPaletteBubble,
      height: FeatureMetrics.omrPaletteBubble,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Current-question ring painted outside the 48 px fill, separated
          // from it by a card-coloured gap: adjacent, the ring is 1.32:1 from
          // the dark answered fill / 1.58:1 from the light one. The fill keeps
          // its box in every state (the old 2.5 px inner border cut it to
          // 42-43 px) and the ring sits on the card tone, where primary is the
          // only token that stays visible in both themes.
          if (current)
            Positioned(
              left: -ringRoom,
              top: -ringRoom,
              right: -ringRoom,
              bottom: -ringRoom,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('jee-palette-ring-$index'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      FeatureMetrics.omrRadius + ringRoom,
                    ),
                    border: Border.all(
                      color: theme.colorScheme.primary,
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
                // Theme 12 step, shared with the OMR palette bubble and the
                // numeric panel.
                borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
                // One side in every state, like the NEET palette: the not-
                // visited fill is the nested tone (1.70:1 dark / 1.72:1 light
                // against the card) and needs the control outline (4.93 dark /
                // 6.55 light on the card), but dropping it from the container
                // fills let those run to the full 48 box while this one
                // stopped at 44. Keeping it always means the fill geometry is
                // the same in every state; only its colour changes.
                border: Border.all(color: theme.colorScheme.outline, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: Semantics(
                  // Same fact as the ring, exposed as state instead of colour.
                  selected: current,
                  child: InkWell(
                    key: ValueKey('jee-palette-$index'),
                    onTap: () => onGoTo(index),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '${index + 1}',
                          semanticsLabel: 'Question ${index + 1}, $spokenState',
                          style: TextStyle(
                            color: foreground,
                            // Round-49: same numeral as the NEET palette -
                            // 14 sp w700, up from 12 sp w600. The bubble box
                            // (48) and 2 px side are unchanged, so the fill
                            // stays 44 x 44 and the ring stays outside it.
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (state == _PaletteState.answeredAndMarked ||
                            state == _PaletteState.answered)
                          // Round-61: same 11 -> 13 census as the NEET
                          // palette (the 11 px check had no full-coverage
                          // core). The icon stays inside the 44 px fill.
                          Positioned(
                            right: FeatureMetrics.omrMarkerInset,
                            bottom: FeatureMetrics.omrMarkerInset,
                            child: Icon(
                              Icons.check,
                              size: 13,
                              color: foreground,
                            ),
                          ),
                        if (state == _PaletteState.answeredAndMarked ||
                            state == _PaletteState.marked)
                          Positioned(
                            right: FeatureMetrics.omrMarkerInset,
                            top: FeatureMetrics.omrMarkerInset,
                            child: Icon(
                              Icons.flag,
                              size: 11,
                              color: foreground,
                            ),
                          ),
                        if (state == _PaletteState.notAnswered)
                          Positioned(
                            right: 3,
                            bottom: 2,
                            child: Icon(
                              Icons.remove,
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
