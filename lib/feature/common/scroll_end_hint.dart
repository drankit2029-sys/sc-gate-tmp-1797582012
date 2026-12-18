/// Scroll feedback shared by the feature screens:
///
/// * [ScrollEndHint] fades a small hint in once the wrapped scrollable has no
///   more content below, and back out when the user scrolls up.
/// * [ScrollEdgeFade] paints a subtle end fade while a horizontal row still
///   has content past its trailing edge, so a clipped chip reads as
///   "scrollable" instead of "broken".
library;

import 'package:material_ui/material_ui.dart';

import 'feature_colors.dart';
import 'motion.dart';

/// Watches the [ScrollNotification]s of its [child] and overlays [hint] at the
/// bottom edge while the scroll position is at the end.
///
/// Only the outermost scrollable counts (`notification.depth == 0`), so
/// nested horizontal rows (chips, tabs) cannot flip the hint.
class ScrollEndHint extends StatefulWidget {
  const ScrollEndHint({super.key, required this.child, this.hint});

  /// The scrollable to watch (or any subtree containing exactly one).
  final Widget child;

  /// Overlay faded in at the end of the list. Defaults to the
  /// "End of list" badge.
  final Widget? hint;

  @override
  State<ScrollEndHint> createState() => _ScrollEndHintState();
}

class _ScrollEndHintState extends State<ScrollEndHint> {
  bool _atEnd = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final atEnd = notification.metrics.extentAfter <= 0;
    if (atEnd != _atEnd) setState(() => _atEnd = atEnd);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                opacity: _atEnd ? 1 : 0,
                duration: MotionTokens.durationOf(
                  context,
                  MotionTokens.scrollEnd,
                ),
                curve: MotionTokens.scrollEndCurve,
                child: widget.hint ?? const _EndOfListBadge(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EndOfListBadge extends StatelessWidget {
  const _EndOfListBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'End of list',
        style: theme.textTheme.labelSmall?.copyWith(
          color: foregroundOnSurfaceHighest(theme),
        ),
      ),
    );
  }
}

/// A subtle fade over the trailing edge of a scroller.
///
/// The wrapped scrollable is unchanged (same padding, same children, same
/// scroll extent); the fade is an [IgnorePointer] overlay that appears only
/// while [ScrollMetrics.extentAfter] is positive, i.e. while there is more
/// content past the trailing edge. A chip clipped by the screen edge then
/// reads as a scroll affordance instead of a broken margin, and the fade
/// disappears once the row is scrolled to its end.
///
/// [axis] picks the trailing edge: [Axis.horizontal] (the default) fades the
/// right edge of a row, [Axis.vertical] fades the bottom edge of a column -
/// the OMR question palette is a vertical viewport that shows 4 of 30 bubble
/// rows, and a bottom fade is its only still-frame cue that more rows exist.
///
/// Why the static frame needs this: at rest the syllabus subject-filter row is
/// wider than the viewport - the 411 golden's chip fills run to x398 and the
/// last chip has no right side there (only its 2 px top/bottom border), so it
/// continues under this band to the x410 edge - and a horizontal scroller
/// shows no scrollbar. The 12 dp band x399-410 is this fade. The exam-filter
/// row below it fits (right side at x351, content extent ~368), so its fade
/// stays at opacity 0. The fade is the only visible cue in a still frame.
///
/// The gradient ends in [ColorScheme.surface] by default, the page tone the
/// scrollable sits on, so it never introduces a new colour; callers can pass
/// another surface (the OMR palette fades to its card fill). The band defaults
/// to 12 dp ([extent]): the old 24 dp band covered more than half of the
/// trailing chip in the syllabus row (24 of the 41 px visible), so the chip's
/// 2 px side was half-faded and read as a smear rather than a scroll cue.
/// 12 dp still marks the edge while leaving the clipped chip's shape legible.
class ScrollEdgeFade extends StatefulWidget {
  const ScrollEdgeFade({
    super.key,
    required this.child,
    this.extent = 12,
    this.axis = Axis.horizontal,
    this.color,
  });

  /// The scrollable (or any subtree containing exactly one).
  final Widget child;

  /// Thickness of the fade band in logical pixels.
  final double extent;

  /// Which trailing edge the fade marks: right for [Axis.horizontal], bottom
  /// for [Axis.vertical].
  final Axis axis;

  /// Colour faded to; defaults to the theme's page surface.
  final Color? color;

  @override
  State<ScrollEdgeFade> createState() => _ScrollEdgeFadeState();
}

class _ScrollEdgeFadeState extends State<ScrollEdgeFade> {
  /// Whether the row still has content past its trailing edge.
  bool _moreAfter = false;

  void _update(ScrollMetrics metrics) {
    final moreAfter = metrics.extentAfter > 0;
    if (moreAfter != _moreAfter) setState(() => _moreAfter = moreAfter);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) _update(notification.metrics);
    return false;
  }

  // Initial layout and content changes arrive as metrics notifications, not
  // scroll notifications; without this the fade would stay hidden until the
  // first drag.
  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _update(notification.metrics);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.surface;
    final vertical = widget.axis == Axis.vertical;
    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetrics,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
        Positioned(
          top: vertical ? null : 0,
          bottom: 0,
          left: vertical ? 0 : null,
          right: 0,
          width: vertical ? null : widget.extent,
          height: vertical ? widget.extent : null,
          child: IgnorePointer(
            child: AnimatedOpacity(
              key: const ValueKey('scroll-edge-fade'),
              opacity: _moreAfter ? 1 : 0,
              duration: MotionTokens.durationOf(
                context,
                MotionTokens.scrollEnd,
              ),
              curve: MotionTokens.scrollEndCurve,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: vertical
                        ? Alignment.topCenter
                        : Alignment.centerLeft,
                    end: vertical
                        ? Alignment.bottomCenter
                        : Alignment.centerRight,
                    colors: [color.withValues(alpha: 0), color],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
