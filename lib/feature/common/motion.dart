/// Motion tokens shared by the feature screens.
///
/// One place for the durations and curves in the UX motion map
/// (`docs/UX_DESIGN.md` §2), so state changes across screens feel like one
/// system. Every duration collapses to [MotionTokens.reduced] when the
/// platform asks for reduced motion (accessibility setting) - widgets must
/// resolve durations through [MotionTokens.durationOf] rather than using the
/// raw tokens.
library;

import 'package:material_ui/material_ui.dart';

/// Durations and curves for state changes.
abstract final class MotionTokens {
  /// Chip, checkbox, switch and option fill changes.
  static const Duration selection = Duration(milliseconds: 150);

  /// Incoming half of a content cross-fade.
  static const Duration swapIn = Duration(milliseconds: 200);

  /// Bars, rings and counters that animate to a value.
  static const Duration progress = Duration(milliseconds: 300);

  /// End-of-list hint fade.
  static const Duration scrollEnd = Duration(milliseconds: 200);

  /// Reduce-motion override: everything collapses to this.
  static const Duration reduced = Duration(milliseconds: 1);

  /// Curve for [selection] and other short state changes.
  static const Curve standard = Curves.easeOut;

  /// Curve for content entering ([swapIn]).
  static const Curve swapInCurve = Curves.easeOutCubic;

  /// Curve for content leaving (the outgoing half of a cross-fade).
  static const Curve swapOutCurve = Curves.easeIn;

  /// Curve for value animations ([progress]).
  static const Curve progressCurve = Curves.easeOutCubic;

  /// Curve for the end-of-list hint.
  static const Curve scrollEndCurve = Curves.easeOut;

  /// Resolves [duration] for the current context: [reduced] when the platform
  /// disables animations (accessibility reduce-motion, or tests that set it),
  /// otherwise the token itself.
  static Duration durationOf(BuildContext context, Duration duration) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduceMotion ? reduced : duration;
  }
}
