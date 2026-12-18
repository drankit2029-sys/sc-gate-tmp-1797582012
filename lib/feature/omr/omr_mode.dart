/// Shared OMR mode definitions (M5a).
library;

/// How an OMR sitting is presented.
enum OmrMode {
  /// Full imported paper: 180 minutes answering inside the paper's optional
  /// window, palette, submit confirmation and chapter breakdown.
  full,

  /// Burst drill (FEATURE_SET §3-A3): a preset short set, 30 minutes, no
  /// mid-checks, a stall bail-out prompt and a per-question post-set review.
  burstDrill,
}

/// Burst-drill limits from FEATURE_SET §3-A3.
abstract final class BurstDrill {
  /// Preset 10-12 unseen imported questions; 10 keeps the set inside the
  /// stated range for every imported paper length.
  static const int questionCount = 10;

  static const Duration duration = Duration(minutes: 30);

  /// The 2-3 minute stall bail-out prompt threshold.
  static const Duration stallThreshold = Duration(minutes: 2, seconds: 30);
}
