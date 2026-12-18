/// The FSRS review queue, attempt-first: the card front is shown alone, the
/// answer stays hidden until "Show answer", and only then do the four FSRS
/// grades appear.
///
/// No ad or consent surface is ever mounted here. Monetization surfaces belong
/// to the home/vault shell (see `main.dart`), and a review sitting must never
/// be interrupted by an ad (FEATURE_SET §6 owner override).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/fsrs/fsrs.dart';
import '../../core/lifecycle/tab_visibility.dart';
import '../../data/db/app_database.dart';
import '../common/local_image.dart';
import '../../data/repositories/study_repository.dart';
import '../common/due_label.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import 'review_session.dart';
import 'revision_planner_screen.dart';

/// Reviews the cards returned by `CardRepository.watchReviewQueue`.
///
/// Grading writes through `ReviewRepository.recordReview` and then advances
/// the local [ReviewSession]; the queue stream is used to feed new work in and
/// to detect an empty queue, never to yank the current card away.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.cards,
    required this.reviews,
    this.settings,
    this.masteryLoader,
    this.plannedCardIds = const <int>[],
  });

  final CardRepository cards;
  final ReviewRepository reviews;

  /// Settings for the planner's on-device model; null keeps the planner on
  /// the plain FSRS curve (tests, hosts without persistence wiring).
  final SettingsRepository? settings;

  /// Chapter mastery for the planner; null treats every chapter as unseen.
  final MasteryLoader? masteryLoader;

  /// Cards the revision plan chose, in plan order. They are served first
  /// (that is what makes the planner's Start button execute the plan); the
  /// rest of the queue follows unchanged.
  final List<int> plannedCardIds;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen>
    with TabVisibilityAware<ReviewScreen> {
  void _openPlanner() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RevisionPlannerScreen(
          cards: widget.cards,
          reviews: widget.reviews,
          settings: widget.settings,
          masteryLoader: widget.masteryLoader,
        ),
      ),
    );
  }

  StreamSubscription<List<CardRow>>? _queueSub;
  StreamSubscription<DateTime?>? _nextDueSub;

  ReviewSession _session = ReviewSession();

  /// Rows of the plan's cards, fetched by id even when they are not due: the
  /// planner promised drills, and the due queue alone silently dropped them
  /// (r87 panel).
  List<CardRow> _plannedRows = const [];

  /// A planned-row refresh is in flight (queue emissions can overlap).
  bool _plannedLoading = false;

  /// Whether the plan's rows finished their first load. Until then the first
  /// queue emission is held: a due card that becomes current first would push
  /// the plan behind the cursor (ReviewSession.sync only appends).
  bool _plannedLoaded = false;

  /// The queue emission held while the plan loads.
  List<CardRow>? _heldQueue;

  /// Latest due/new queue emission, kept so a late planned fetch can merge.
  List<CardRow> _queueRows = const [];

  /// Next due time for the empty state, streamed as one aggregate instead of
  /// holding every card in memory just to compute it.
  DateTime? _nextDueHint;

  bool _loading = true;
  Object? _error;
  bool _saving = false;

  /// Card whose answer is revealed; keyed by id so a queue change hides it.
  int? _answerCardId;

  /// Next due of the card just graded; shown in the up-next area and replaced
  /// on the next grade.
  DateTime? _nextDue;

  /// What each grade would schedule for the revealed card, e.g. `10m`.
  Map<Rating, String> _intervalLabels = const {};

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void dispose() {
    unawaited(_queueSub?.cancel());
    unawaited(_nextDueSub?.cancel());
    super.dispose();
  }

  void _subscribe() {
    // A hidden tab pauses both subscriptions; showing it calls this again.
    if (!tabVisible) return;
    unawaited(_queueSub?.cancel());
    unawaited(_nextDueSub?.cancel());
    _queueSub = widget.cards
        .watchReviewQueue(DateTime.now())
        .listen(_onQueue, onError: _onQueueError);
    _nextDueSub = widget.cards.watchNextDue(DateTime.now()).listen(
      (due) {
        if (!mounted) return;
        setState(() => _nextDueHint = due);
      },
      // A broken database already surfaces through the queue stream; the
      // next-due hint simply stays hidden.
      onError: (Object _) {},
    );
    unawaited(_loadPlanned());
  }

  /// Cancels the queue subscriptions without losing the sitting: the tab stays
  /// mounted, so its index, answers and scroll survive, and [_subscribe]
  /// re-reads the queue when it is shown again.
  void _pauseSubscriptions() {
    unawaited(_queueSub?.cancel());
    unawaited(_nextDueSub?.cancel());
    _queueSub = null;
    _nextDueSub = null;
  }

  @override
  void onTabVisibilityChanged(bool visible) {
    if (visible) {
      _subscribe();
    } else {
      _pauseSubscriptions();
    }
  }

  /// Fetches the plan's cards by id, due or not, and merges them ahead of the
  /// queue. Without this a weak-topic drill scheduled for later never
  /// appeared, although the plan listed it.
  ///
  /// Runs again on every queue emission: a card deleted or edited in the
  /// database (or graded here) must not stay pinned as a stale planned row.
  Future<void> _loadPlanned() async {
    final planned = widget.plannedCardIds;
    if (planned.isEmpty) {
      _plannedLoaded = true;
      return;
    }
    if (_plannedLoading) return;
    _plannedLoading = true;
    try {
      final rows = await widget.cards.cardsByIds(planned);
      if (!mounted) return;
      // A graded card is no longer forced: if it is due again (graded
      // Again) the regular queue serves it.
      _plannedRows = [
        for (final row in rows)
          if (!_session.isGraded(row.id)) row,
      ];
    } catch (_) {
      // The due queue still runs; an unreadable planned card is not served.
      if (!mounted) return;
    } finally {
      _plannedLoading = false;
    }
    setState(() {
      _plannedLoaded = true;
      // Flush a queue emission held while the plan loaded, so a due card
      // cannot become current before the planned cards are in the snapshot.
      final held = _heldQueue;
      _heldQueue = null;
      if (held != null) {
        _loading = false;
        _error = null;
        _queueRows = held;
      }
      _rebuildSession();
    });
  }

  /// Merges planned rows ahead of the due queue (each card once) and syncs.
  void _rebuildSession() {
    final seen = <int>{};
    final merged = <CardRow>[
      for (final row in [..._plannedRows, ..._queueRows])
        if (seen.add(row.id)) row,
    ];
    _session.sync(_inPlanOrder(merged).map(_toItem));
  }

  void _onQueue(List<CardRow> rows) {
    if (!mounted) return;
    if (widget.plannedCardIds.isNotEmpty && !_plannedLoaded) {
      // Serve the plan first: hold this snapshot until its cards load.
      _heldQueue = rows;
      unawaited(_loadPlanned());
      return;
    }
    setState(() {
      _loading = false;
      // A later good emission means the stream recovered: do not keep
      // showing the old error.
      _error = null;
      _queueRows = rows;
      _rebuildSession();
    });
    // The plan's rows may have changed (graded, edited or deleted): refresh
    // them so a stale planned row cannot pin a card that no longer exists.
    unawaited(_loadPlanned());
  }

  /// Planned cards first (in plan order), then the queue as the scheduler
  /// ordered it. A stable partition, not a sort: unplanned cards keep their
  /// relative order exactly.
  List<CardRow> _inPlanOrder(List<CardRow> rows) {
    final planned = widget.plannedCardIds;
    if (planned.isEmpty) return rows;
    final index = <int, int>{
      for (var i = 0; i < planned.length; i++) planned[i]: i,
    };
    final chosen = <CardRow>[];
    final rest = <CardRow>[];
    for (final row in rows) {
      (index.containsKey(row.id) ? chosen : rest).add(row);
    }
    chosen.sort((a, b) => index[a.id]!.compareTo(index[b.id]!));
    return <CardRow>[...chosen, ...rest];
  }

  void _onQueueError(Object error, StackTrace _) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
      _session = ReviewSession();
      _plannedRows = const [];
      _plannedLoaded = false;
      _heldQueue = null;
      _queueRows = const [];
      _nextDueHint = null;
      _answerCardId = null;
      _intervalLabels = const {};
      _nextDue = null;
    });
    _subscribe();
  }

  /// Reveals the answer and previews each grade's interval for this card.
  Future<void> _reveal(ReviewItem item) async {
    setState(() => _answerCardId = item.cardId);
    await _previewIntervals(item);
  }

  /// Fetches the interval previews for [item]; the reveal guard makes a
  /// stale result inert if the card changed meanwhile.
  Future<void> _previewIntervals(ReviewItem item) async {
    final now = DateTime.now();
    final Map<Rating, DateTime> schedule;
    try {
      schedule = await widget.reviews.previewSchedule(item.cardId, now);
    } catch (_) {
      // A preview is an aid: its failure must never block grading.
      return;
    }
    if (!mounted || _answerCardId != item.cardId) return;
    setState(() {
      _intervalLabels = {
        for (final entry in schedule.entries)
          entry.key: shortIntervalLabel(entry.value, now),
      };
    });
  }

  Future<void> _grade(Rating rating) async {
    final item = _session.current;
    if (item == null || _saving) return;
    setState(() => _saving = true);
    try {
      final recorded = await widget.reviews.recordReviewUndoable(
        item.cardId,
        rating,
        DateTime.now(),
      );
      if (!mounted) return;
      setState(() {
        _session.grade(rating, item: item);
        _answerCardId = null;
        _intervalLabels = const {};
        _nextDue = recorded.after.due;
      });
      // One mis-tap used to rewrite months of scheduling with no recovery.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Graded ${rating.name}.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => unawaited(_undoGrade(recorded)),
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save this review: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Puts the card and its review history back after an Undo tap.
  Future<void> _undoGrade(RecordedReview recorded) async {
    try {
      await widget.reviews.undoRecordedReview(recorded);
      if (!mounted) return;
      final restored = _toItem(recorded.before);
      setState(() {
        // The session must roll back too, or the header keeps counting the
        // undone review and the card stays suppressed for the whole sitting.
        _session.unmark(restored);
        _nextDue = null;
        // Answering hid the grades. The queue emission that re-adds the card
        // may arrive a frame later, so the reveal is keyed by card id, not by
        // whatever is current right now.
        _answerCardId = restored.cardId;
      });
      unawaited(_previewIntervals(restored));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Review undone.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not undo this review: $error')),
      );
    }
  }

  static ReviewItem _toItem(CardRow row) => ReviewItem(
    cardId: row.id,
    front: row.front,
    back: row.back,
    phase: row.phase,
    dueAt: row.dueAt,
    imagePath: row.imagePath,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review'),
        actions: [
          IconButton(
            key: const ValueKey('review-open-planner'),
            tooltip: 'Revision plan',
            onPressed: _openPlanner,
            icon: const Icon(Icons.event_note),
          ),
        ],
      ),
      // R5 (motion map): the body cross-fades between loading, error, empty
      // and card states instead of swapping directly. The card-to-card and
      // front-to-answer fades stay in their own switchers inside the body.
      body: AnimatedSwitcher(
        key: const ValueKey('review-body-switcher'),
        duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
        switchInCurve: MotionTokens.swapInCurve,
        switchOutCurve: MotionTokens.swapOutCurve,
        child: KeyedSubtree(
          key: ValueKey(_bodyStateKey),
          child: _buildBody(context),
        ),
      ),
    );
  }

  /// Coarse body state; the card itself is owned by the inner switchers.
  String get _bodyStateKey {
    if (_error != null) return 'review-error';
    if (_loading) return 'review-loading';
    if (_session.current == null) return 'review-empty';
    return 'review-card';
  }

  Widget _buildBody(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text('Could not load the review queue: $_error'),
              const SizedBox(height: 12),
              FilledButton(onPressed: _retry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final session = _session;
    final item = session.current;
    if (item == null) {
      return _EmptyReview(nextDue: _nextDueHint);
    }

    final revealed = _answerCardId == item.cardId;
    // The next card comes from the queue snapshot already held by the session.
    final upNext = session.next;
    return Column(
      children: [
        _ProgressHeader(session: session),
        // Content-sized card at the top, actions pinned to the bottom: the
        // scroll region is the spacer, so it takes every pixel between the
        // header and the action bar. The card is exactly prompt+answer tall
        // and sits at the top of that region; revealing the answer grows it
        // downward into the spacer without moving the prompt or the action
        // row. The region scrolls only when a long answer outgrows the space
        // above the actions, so the grade row can never be pushed off-screen
        // and never strands mid-screen (it was y411-458 with 432 px of void
        // below). The queue tail scrolls with the card so the action row is
        // the last fixed element on the screen.
        Expanded(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Fade between cards and between front/answer; every
                          // key inside the panel is preserved.
                          AnimatedSwitcher(
                            duration: MotionTokens.durationOf(
                              context,
                              MotionTokens.swapIn,
                            ),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInOut,
                            // Top-aligned during the cross-fade: the taller
                            // revealed card grows downward, so the prompt
                            // keeps its y instead of being re-centred by the
                            // default centre-aligned Stack.
                            layoutBuilder: (currentChild, previousChildren) =>
                                Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                ),
                            child: _CardPanel(
                              key: ValueKey('${item.cardId}-$revealed'),
                              item: item,
                              revealed: revealed,
                            ),
                          ),
                          if (_nextDue != null) ...[
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: MotionTokens.durationOf(
                                context,
                                MotionTokens.swapIn,
                              ),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInOut,
                              child: KeyedSubtree(
                                key: ValueKey(_nextDue),
                                child: _NextDueLine(due: _nextDue!),
                              ),
                            ),
                          ],
                          if (upNext != null) ...[
                            const SizedBox(height: 12),
                            _UpNextStrip(
                              item: upNext,
                              remaining: session.remaining,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: MotionTokens.durationOf(
                      context,
                      MotionTokens.swapIn,
                    ),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInOut,
                    child: revealed
                        ? _GradeBar(
                            key: const ValueKey('review-grade-bar'),
                            enabled: !_saving,
                            onGrade: _grade,
                            intervalLabels: _intervalLabels,
                          )
                        : _ShowAnswerBar(
                            key: const ValueKey('review-show-answer-bar'),
                            onShow: () => _reveal(item),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Due/new counts plus how far through the snapshot the sitting is.
class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.session});

  final ReviewSession session;

  @override
  Widget build(BuildContext context) {
    final total = session.total;
    final progress = total == 0 ? 0.0 : session.completed / total;
    return Padding(
      // Top offset is the shared controlGap (8), the same page-top rhythm as
      // the dashboard and the shell (r64 dark-A LOW: this was 12, a
      // review-only value).
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _CountPill(
                key: const ValueKey('review-due-count'),
                role: _CountPillRole.due,
                icon: Icons.schedule,
                label: '${session.dueCount} due',
              ),
              const SizedBox(width: 8),
              _CountPill(
                key: const ValueKey('review-new-count'),
                role: _CountPillRole.newCard,
                icon: Icons.auto_awesome_outlined,
                label: '${session.newCount} new',
              ),
              const Spacer(),
              Text(
                '${session.completed}/$total',
                key: const ValueKey('review-progress'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // The rail is bounded by the outline tone, not carried by its fill
          // alone: surfaceContainerHighest is only 1.23:1 on the light page
          // (3.05 dark), while outlineVariant is 3.94:1 there (6.67 dark).
          // The frame is 2px, not 1.5: at dpr 1 a 1.5px side paints one solid
          // row plus a half-covered AA row (#9591A3 light), the same
          // half-pixel failure the card sides were raised from; 2px always
          // contains a fully covered row.
          // The value is the primary accent explicitly (not left to the
          // library default): 3.71:1 against the light track and 4.85 dark,
          // both above the 3:1 non-text floor. The value animates to its new
          // fraction instead of jumping after a grade.
          //
          // At the captured start state completed = 0, so the value is 0 and
          // the 4 px inner rail is all track (y130-133, x19-391: 1,488 exact
          // px) inside the 2 px frame (y128-129 / 134-135). The fill appears
          // after the first grade; no fill is drawn for progress that has not
          // happened.
          //
          // Round-45 re-count on review_front/review_revealed (both themes):
          // the interior rows are 371 / 373 / 373 / 371 px = 1,488 exact
          // track px (the 4 px corner radius clips each full 373 px row to 371
          // at its ends) and the frame is 1,496 px. Front and revealed are
          // pixel-identical because completed is still 0 in both captures -
          // that is correct, not a frozen track. After the first grade the
          // value is completed/total > 0 and the primary fill is drawn; the
          // "progress fill appears only after the first grade" widget test
          // pins that transition.
          TweenAnimationBuilder<double>(
            key: const ValueKey('review-progress-animation'),
            tween: Tween<double>(begin: 0, end: progress),
            duration: MotionTokens.durationOf(context, MotionTokens.progress),
            curve: MotionTokens.progressCurve,
            builder: (context, animated, _) {
              final scheme = Theme.of(context).colorScheme;
              return Container(
                height: 8,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: scheme.outlineVariant, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: animated,
                    minHeight: 8,
                    color: scheme.primary,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Role of a count pill. The two labels are not tabs and not interchangeable
/// chips: "due" is the sitting's identity (work waiting now), "new" is the
/// nested secondary count inside it.
enum _CountPillRole { due, newCard }

class _CountPill extends StatelessWidget {
  const _CountPill({
    super.key,
    required this.role,
    required this.icon,
    required this.label,
  });

  final _CountPillRole role;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Both pills are static labels, never actions, but they are different
    // roles, so they no longer share one fill:
    //
    // * due - the identity pair (secondaryContainer / onSecondaryContainer),
    //   the same pair the selected chips and answered palette bubbles use.
    //   The fill is >=3:1 against the page on its own, so it needs no side.
    // * new - the nested tone (surfaceContainerHighest) with the
    //   outlineVariant side and the onSurface label. That fill is only
    //   1.23:1 on the light page, so the side is its boundary.
    //
    // Before round 56 both were the nested tone, pixel-identical fills that
    // read as two tabs. Round-34 exact counts still describe the nested one:
    // its text core was #1B1B21 (29 px) light / #F5F3F9 (33 px) dark, and the
    // #676474 inside its tile is the 2 px side (32 px), not a second ink.
    final identity = role == _CountPillRole.due;
    final ink = identity ? scheme.onSecondaryContainer : scheme.onSurface;
    // The 16px vertical padding keeps the identity pill's box at the shared
    // control height. The nested pill's 2px outline is painted inside its box,
    // so it adds 4 px of layout height: its padding is 14 to land on the same
    // 48 px outer box (round-59 golden: due 72x48 y70-117, new 79x52 y68-119,
    // both centred on y93.5). Equal at every text scale - both grow by the
    // same line-height delta and the side is constant.
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: identity ? 16 : 14,
      ),
      decoration: BoxDecoration(
        color: identity
            ? scheme.secondaryContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: identity
            ? null
            : Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: ink),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: ink)),
        ],
      ),
    );
  }
}

/// Front-only card, with the answer appended once revealed.
class _CardPanel extends StatelessWidget {
  const _CardPanel({super.key, required this.item, required this.revealed});

  final ReviewItem item;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        // One card inner inset app-wide (docs/UX_DESIGN.md §3.1: card → 16).
        // The old 20 put the prompt at x38 while every other card's content
        // starts at x34 (fill x18 + 16).
        padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _PhaseBadge(label: item.phaseLabel, isNew: item.isNew),
                const Spacer(),
                // Front-only instruction: once the answer is revealed it is
                // stale (r64 dark-A LOW - it stayed pixel-identical in the
                // revealed state while everything else changed).
                if (!revealed)
                  Text(
                    'Attempt first',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // One hairline from the theme divider role between the meta zone
            // and the prompt; the page-level progress track sits outside the
            // card and cannot do this job.
            const Divider(height: 1),
            const SizedBox(height: 12),
            // Content-sized body: the prompt sits directly under the meta
            // rule with the shared 12 px token gap, and the answer appends
            // below it. The card is no longer a 583 px panel for ~159 px of
            // content, and revealing the answer grows it downward in place
            // instead of re-centring the prompt (the old centre moved the
            // prompt 39 px up on reveal: ink y452-501 -> y413-462).
            if (item.imagePath != null) ...[
              // Round 23: a 200 px contain render is too small to re-attempt
              // a dense photographed question - tapping opens a zoomable
              // full-screen view.
              // InkWell, not a bare GestureDetector: it carries button
              // semantics, focus and keyboard activation for the image.
              Semantics(
                label: 'Open question image',
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ImageViewer(path: item.imagePath!),
                    ),
                  ),
                  child: ClipRRect(
                    key: const ValueKey('review-image'),
                    borderRadius: BorderRadius.circular(8),
                    child: buildLocalImage(
                      path: item.imagePath!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      cacheHeight:
                          (200 * MediaQuery.devicePixelRatioOf(context))
                              .round(),
                      fallback: Container(
                        height: 120,
                        alignment: Alignment.center,
                        color: theme.colorScheme.primaryContainer,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              item.front,
              key: const ValueKey('review-front'),
              // Explicit AA role: the theme's onSurface, not a locally
              // derived muted tone.
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (revealed) ...[
              // r44: this line is centred in its 32 px box and lands on a
              // half-row offset in the 411 golden, so a 1 px line paints two
              // 50% rows with no solid row: exact #B1AFB9 light = 50% #676474
              // over the card (2.08:1) and #63646C dark = 50% #898A92
              // (1.81:1), 347 px each. Thickness 2 guarantees a fully covered
              // row at any offset and is scoped to this divider: the theme
              // thickness stays 1 for every height:1 rule (the meta rule
              // above already lands solid at #676474 / #898A92).
              const Divider(height: 32, thickness: 2),
              Text(
                'Answer',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.back.isEmpty ? 'No answer recorded.' : item.back,
                key: const ValueKey('review-answer'),
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact confirmation under the actions: when the graded card returns.
class _NextDueLine extends StatelessWidget {
  const _NextDueLine({required this.due});

  final DateTime due;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.event_repeat_outlined,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            nextReviewLabel(due, DateTime.now()),
            key: const ValueKey('review-next-due'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Queue tail under the actions: the front of the card after the current one.
class _UpNextStrip extends StatelessWidget {
  const _UpNextStrip({required this.item, required this.remaining});

  final ReviewItem item;

  /// Cards left in the sitting, including the current one.
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const ValueKey('review-up-next'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        // No local surface fill: on the card the Low tone is only ~1.2:1.
        // The outline boundary (>=3:1 on card) groups the strip, and the text
        // keeps the onSurfaceVariant role. Radius is the theme's card step
        // (12): this is a nested card-like group, not a chip.
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.queue_play_next_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Up next',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.front,
                  key: const ValueKey('review-up-next-front'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${remaining - 1} more',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.label, required this.isNew});

  final String label;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = isNew
        ? scheme.primaryContainer
        : scheme.secondaryContainer;
    final foreground = isNew
        ? scheme.onPrimaryContainer
        : scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      decoration: BoxDecoration(
        color: background,
        // One badge radius app-wide: the Vault and Syllabus status badges are
        // also 4, so the Review phase badge matches them instead of being the
        // lone 6.
        borderRadius: BorderRadius.circular(4),
        // Same boundary rule as the count pills: the outline token keeps the
        // badge edge measurable whatever the container tone is.
        border: Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: Text(
        label,
        key: const ValueKey('review-phase-badge'),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}

/// Bottom bar before the answer is revealed.
///
/// r44: the 1.72:1 a blind report measured on the dark CTA pair is this
/// filled action (#8B94C7) against a grade container (#BCC4EF) - two
/// different controls in two mutually exclusive screen states, not one
/// control's enabled/disabled or selected/unselected change. The transition
/// is structural, not a recolour: one 379 px CTA is replaced by four ~90 px
/// buttons with different labels, positions and semantic fills
/// (error/tertiary/primary/secondary). They never coexist, so no adjacency
/// has to be separated, and the goldens capture no disabled grade state.
/// No token change.
class _ShowAnswerBar extends StatelessWidget {
  const _ShowAnswerBar({super.key, required this.onShow});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const ValueKey('review-show-answer'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
      ),
      onPressed: onShow,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Text('Show answer'),
      ),
    );
  }
}

/// Bottom bar after the answer is revealed: Again/Hard/Good/Easy.
class _GradeBar extends StatelessWidget {
  const _GradeBar({
    super.key,
    required this.enabled,
    required this.onGrade,
    this.intervalLabels = const {},
  });

  final bool enabled;
  final Future<void> Function(Rating rating) onGrade;

  /// Optional per-grade interval preview (`10m`, `4d`) shown under the label.
  final Map<Rating, String> intervalLabels;

  @override
  Widget build(BuildContext context) {
    // The gaps sit between the Expanded slots, not inside them: a Padding
    // inside Expanded made the first button 6 px wider than its three
    // siblings (measured 94 / 88 / 88 / 88 at 411 px). With the gap outside,
    // all four fills are (379 - 3*gap) / 4 and the row still spans x16-394.
    // Round 57: the gap is 8, the minimum target separation - the old 6
    // packed the two most consequential neighbours (Hard/Good) 6.3 px apart.
    const gap = 8.0;
    return Row(
      children: [
        for (final rating in Rating.values) ...[
          if (rating != Rating.again) const SizedBox(width: gap),
          Expanded(
            child: _GradeButton(
              rating: rating,
              onPressed: enabled ? () => onGrade(rating) : null,
              intervalLabel: intervalLabels[rating],
            ),
          ),
        ],
      ],
    );
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.rating,
    required this.onPressed,
    this.intervalLabel,
  });

  final Rating rating;
  final VoidCallback? onPressed;

  /// What this grade would schedule, e.g. `10m`; null hides the line.
  final String? intervalLabel;

  // The four grades are four semantic categories, not a lightness ramp and
  // not four primary actions: each uses its own container pair
  // (error/tertiary/primary/secondary) with the matching on-colour. `primary`
  // stays the CTA role elsewhere; the Easy grade's secondaryContainer is a
  // grade tint, not a replacement for the CTA fill.
  //
  // The four fills are the documented meanings, in Rating.values order:
  // Again = lapse (error), Hard = struggled (tertiary), Good = recalled
  // (primary), Easy = effortless (secondary). The ordinal scale is carried by
  // the labels and their left-to-right order, NOT by fill lightness: measured
  // light luminances are 0.763 / 0.153 / 0.761 / 0.050 (again/hard/good/easy),
  // deliberately non-monotonic because Again and Good are different hues with
  // different meanings (lapse vs recalled) whose fills happen to sit 1.00:1
  // apart. Adjacent pairs are 4.00 / 3.99 / 8.10:1, so neighbours stay
  // separable; the non-adjacent Again/Good pair is told apart by hue and label.
  // Dark collapses three grades to one container (#BCC4EF, 0.564) beside the
  // error fill (#FFB4AB, 0.568), 1.01:1 apart - there the labels and the 2 px
  // sides carry the row. A monotonic ramp would need four new fills (and would
  // recolour every grade), so the categories are documented instead.
  //
  // Round-38 exact counts (review_revealed goldens): the fills are #FFDAD6 /
  // #8A5F86 / #DEE0FF / #3E3A66 in light and #FFB4AB / #BCC4EF x3 in dark.
  // Against the page (#D9D3E4) Again and Good are only 1.13:1 - the chip
  // shape is carried by its label - while Hard is 3.54 and Easy 7.19. Every
  // grade is a control, so each carries the 2 px control-outline side
  // (scheme.outline: #5A5A65, 4.66:1 on the light page / 6.55 on the card;
  // #AEB0B8, 8.85:1 dark on the page / 4.93 on the card - the golden side is
  // this token, not the #676474 frame). The labels stay on their container's
  // on-colour: 7.24 / 5.17 / 7.20 / 10.49 light and 7.72 / 9.02 x3 dark, all
  // AA.
  //
  // Round-49 loudness census (review_revealed_light, exact fills):
  //
  // * Again #FFDAD6 - HSL s100 l92, luminance 0.7626, Lab L*90.0 C*13.9,
  //   label #93000A at 7.24.
  // * Hard #8A5F86 - HSL s18 l46, luminance 0.1531, Lab L*46.1 C*28.3,
  //   label #FFFFFF at 5.17 (the thinnest of the four).
  // * Good #DEE0FF - HSL s100 l94, luminance 0.7606, Lab L*89.9 C*16.1,
  //   label #394379 at 7.20.
  // * Easy #3E3A66 - HSL s28 l31, luminance 0.0501, Lab L*26.8 C*28.8,
  //   label #FFFFFF at 10.49.
  //
  // The pale fills' HSL "100 %" is an artifact of lightness > 90 %: their
  // Lab chroma is 14-16, while the two mid/deep fills are 28. Hard is the
  // only mid-lightness fill and the only label near the floor.
  //
  // Can Hard be softened? White-on-fill contrast depends only on the fill's
  // luminance, so a lighter (softer) fill lowers 5.17; 4.5 is the ceiling at
  // luminance 0.1833, only 0.030 above today's 0.1531. Desaturating at
  // constant luminance (e.g. the neutral #6D6D6D) keeps exactly 5.17 and the
  // chip stays distinguishable by lightness (2.03 against Easy, 4.00 against
  // Again/Good; adjacent fills are 4.00 / 3.99 / 8.10). But the fill is
  // scheme.tertiaryContainer - theme-owned in lib/main.dart, outside this
  // layer - and 18 % HSL saturation at mid lightness is already calm, not
  // hypersaturated. No change; the numbers document that any softening
  // either trades label contrast (lighten) or hue (desaturate) for no
  // measurable gain.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (rating) {
      Rating.again => (scheme.errorContainer, scheme.onErrorContainer),
      Rating.hard => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      Rating.good => (scheme.primaryContainer, scheme.onPrimaryContainer),
      Rating.easy => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    return FilledButton(
      key: ValueKey('review-grade-${rating.name}'),
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(0, FeatureMetrics.controlHeight),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        side: BorderSide(color: scheme.outline, width: 2),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_label(rating)),
          if (intervalLabel != null)
            Text(
              intervalLabel!,
              key: ValueKey('review-interval-${rating.name}'),
              // Caption role (12sp) instead of a raw 10sp below the
              // documented floor.
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(height: 1.2),
            ),
        ],
      ),
    );
  }

  static String _label(Rating rating) => switch (rating) {
    Rating.again => 'Again',
    Rating.hard => 'Hard',
    Rating.good => 'Good',
    Rating.easy => 'Easy',
  };
}

/// Nothing left in the queue; names when the next card comes back.
class _EmptyReview extends StatelessWidget {
  const _EmptyReview({required this.nextDue});

  final DateTime? nextDue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = nextDue;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Two different states share this panel: "all caught up" (cards
            // exist, none due) and "nothing scheduled yet" (no cards at all).
            // A success check on an empty database congratulates a student
            // for something that did not happen, so the neutral state gets a
            // neutral icon and tone; only a real queue-cleared state is a
            // success.
            Icon(
              next == null ? Icons.inbox_outlined : Icons.check_circle_outline,
              size: 56,
              color: next == null
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'All caught up',
              key: const ValueKey('review-empty'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              next == null
                  ? 'No cards are scheduled yet. Add mistakes to the Vault '
                        'and they will appear here.'
                  : 'Next card due ${dueInLabel(next, DateTime.now())}.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen zoomable view of a card image.
class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: buildLocalImage(
              path: path,
              width: double.infinity,
              fit: BoxFit.contain,
              fallback: const Icon(
                Icons.broken_image_outlined,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
