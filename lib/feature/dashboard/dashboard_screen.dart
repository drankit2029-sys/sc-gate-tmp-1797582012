/// The home dashboard: read-only aggregates over the local database plus
/// quick actions into the review queue, the Vault, OMR practice and the
/// syllabus checklist.
///
/// Everything here is derived from existing tables (cards, reviews,
/// progress) and the syllabus seed; no new table or stored aggregate exists.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/syllabus/syllabus_seed.dart';
import '../../data/db/app_database.dart';
import '../../core/question/question.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/study_repository.dart';
import '../blocker/blocker_service.dart';
import '../blocker/focus_screen.dart';
import '../common/due_label.dart';
import '../../core/revision/today_snapshot.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../omr/omr_screen.dart';
import '../practice/practice_screen.dart';
import '../report/progress_report_screen.dart';
import '../syllabus/syllabus_seed_loader.dart';
import '../syllabus/syllabus_stages.dart';
import '../vault/ui/vault_card_query.dart';

/// Consecutive-day study streak.
///
/// Definition: take the distinct local calendar days that have at least one
/// recorded study activity (a graded review, a practice question or a
/// finished mock). The streak is the run of consecutive days ending **today**
/// when today has activity, otherwise ending **yesterday** (so the streak is
/// not shown as lost before the day is over). No activity today or yesterday
/// means a streak of 0. Dates are compared as local calendar days, not
/// instants, so 23:59 and 00:01 count on their own days.
///
/// Counting reviews only made practice, quick tests and mocks earn nothing
/// (r87 panel).
int studyStreakDays(Iterable<DateTime> activityAt, {required DateTime now}) {
  final days = <DateTime>{
    for (final stamp in activityAt) _dayOnly(stamp.toLocal()),
  };
  final today = _dayOnly(now.toLocal());
  var cursor = days.contains(today) ? today : _previousDay(today);
  if (!days.contains(cursor)) return 0;
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = _previousDay(cursor);
  }
  return streak;
}

DateTime _dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _previousDay(DateTime day) =>
    DateTime(day.year, day.month, day.day - 1);

/// Home summary and quick actions.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.cards,
    required this.progress,
    required this.reviews,
    required this.attempts,
    required this.settings,
    this.blocker,
    this.onStartReview,
    this.onAddMistake,
    this.onOpenSyllabus,
    this.questions,
    this.loadSeed,
  });

  final CardRepository cards;
  final ProgressRepository progress;
  final ReviewRepository reviews;
  final AttemptRepository attempts;
  final SettingsRepository settings;

  /// Blocker channel for the Focus block action; null hides it (tests).
  final BlockerApi? blocker;

  /// Shell navigation hooks; null hides the matching quick action (tests).
  final VoidCallback? onStartReview;
  final VoidCallback? onAddMistake;
  final VoidCallback? onOpenSyllabus;

  /// Question bank for the practice action; null hides it (tests).
  final QuestionRepository? questions;

  /// Asset loader; tests inject one that reads the real asset directly.
  final SyllabusSeedLoader? loadSeed;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final Future<SyllabusSeed> _seedFuture;

  /// One activity-dates stream shared by the streak and today cards: both
  /// used to open their own identical query over the Reviews table.
  late final Stream<List<ActivityDay>> _activityDates = widget.progress
      .watchActivityDates();

  /// The focus blocker is Android-only (platform channels in the Android app);
  /// elsewhere the action would push a screen that dead-ends on a missing
  /// plugin, so it is hidden. Same check as the monetization/ad code.
  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _seedFuture = (widget.loadSeed ?? loadSyllabusSeed)();
  }

  void _openPractice() {
    final questions = widget.questions;
    if (questions == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => PracticeScreen(
          questions: questions,
          settings: widget.settings,
          onAddToVault: _filePracticeMistake,
        ),
      ),
    );
  }

  /// A wrong practice answer becomes a Vault card, so the mistake enters the
  /// FSRS queue instead of dying with the practice session.
  Future<void> _filePracticeMistake(Question question) async {
    final back = [
      if (question.explanation != null && question.explanation!.isNotEmpty)
        question.explanation!,
      ...question.solutionSteps,
    ].join('\n\n');
    await widget.cards.insertCard(
      front: question.stem,
      back: back.isEmpty ? 'Practised as ${question.id}' : back,
      syllabusItemId: question.chapterId,
      tags: const ['practice'],
    );
  }

  void _openOmr() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => OmrScreen(
          attempts: widget.attempts,
          settings: widget.settings,
          cards: widget.cards,
          questions: widget.questions,
        ),
      ),
    );
  }

  void _openProgressReport() {
    final questions = widget.questions;
    if (questions == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ProgressReportScreen(
          questions: questions,
          attempts: widget.attempts,
        ),
      ),
    );
  }

  void _openFocus() {
    final blocker = widget.blocker;
    if (blocker == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => FocusScreen(
          client: blocker,
          // Focus picks its own apps (the in-screen picker), so the initial
          // selection is empty by design.
          blockedPackages: const <String>[],
          dueCards: () => widget.cards.dueCount(DateTime.now()),
          onOpenReview: () {
            Navigator.of(context).pop();
            widget.onStartReview?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.controlGap,
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.listBottom,
        ),
        children: [
          _DueTodayCard(cards: widget.cards),
          const SizedBox(height: FeatureMetrics.pageGap),
          _TodayGoalCard(
            cards: widget.cards,
            activityDates: _activityDates,
            onStartReview: widget.onStartReview,
          ),
          // Card rhythm is [FeatureMetrics.pageGap] (round-46 exact page bands
          // y138-153 / y244-259 / y440-455 between the 2 px card sides), the
          // same section gap every screen uses - not a dashboard-only 16.
          const SizedBox(height: FeatureMetrics.pageGap),
          _StreakCard(activityDates: _activityDates),
          const SizedBox(height: FeatureMetrics.pageGap),
          _CauseBreakdown(cards: widget.cards),
          const SizedBox(height: FeatureMetrics.pageGap),
          _SyllabusCompletionCard(
            progress: widget.progress,
            seedFuture: _seedFuture,
          ),
          const SizedBox(height: FeatureMetrics.sectionGap),
          Semantics(
            header: true,
            child: Text('Quick actions', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          // Round-34 exact counts on the outlined rows: the theme's 2 px
          // control outline is #AEB0B8 (4.93:1 on the card, 8.85 on the page)
          // in dark and #5A5A65 (6.55 / 4.66) in light. Its top and bottom
          // exact rows are 341+351 vs 353+341 px - a 2 px corner-AA difference
          // on a symmetric 379x48 box (widest exact spans x30-380 vs x29-381),
          // not a 7 px inset. A rounded-20 corner cannot produce a straight
          // 379 px row; the box itself is exact.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // One primary action per screen: Start review keeps the filled
              // accent pair used by every other screen's CTA. Adding a mistake
              // is the secondary task (it is also the vault's FAB), so it uses
              // the outlined treatment with the onSurface label and outline
              // boundary - both AA - rather than a second equal primary.
              if (widget.onStartReview != null)
                FilledButton.icon(
                  key: const ValueKey('dashboard-action-review'),
                  onPressed: widget.onStartReview,
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Start review'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
              if (widget.onAddMistake != null) ...[
                if (widget.onStartReview != null)
                  const SizedBox(height: FeatureMetrics.controlGap),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-action-mistake'),
                  onPressed: widget.onAddMistake,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add mistake'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
              ],
              if (widget.onStartReview != null || widget.onAddMistake != null)
                const SizedBox(height: FeatureMetrics.controlGap),
              OutlinedButton.icon(
                key: const ValueKey('dashboard-action-omr'),
                onPressed: _openOmr,
                icon: const Icon(Icons.checklist_outlined),
                label: const Text('Practice OMR'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    FeatureMetrics.controlHeight,
                  ),
                ),
              ),
              if (widget.questions != null) ...[
                const SizedBox(height: FeatureMetrics.controlGap),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-action-practice'),
                  onPressed: _openPractice,
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Practice questions'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
                const SizedBox(height: FeatureMetrics.controlGap),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-action-report'),
                  onPressed: _openProgressReport,
                  icon: const Icon(Icons.insights_outlined),
                  label: const Text('Progress report'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
              ],
              if (widget.blocker != null && _isAndroid) ...[
                const SizedBox(height: FeatureMetrics.controlGap),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-action-focus'),
                  onPressed: _openFocus,
                  icon: const Icon(Icons.timer_outlined),
                  label: const Text('Focus block'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
              ],
              if (widget.onOpenSyllabus != null) ...[
                const SizedBox(height: FeatureMetrics.controlGap),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-action-syllabus'),
                  onPressed: widget.onOpenSyllabus,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Syllabus'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Cards due now, from the same ticking queue the Review screen uses.
class _DueTodayCard extends StatefulWidget {
  const _DueTodayCard({required this.cards});

  final CardRepository cards;

  @override
  State<_DueTodayCard> createState() => _DueTodayCardState();
}

class _DueTodayCardState extends State<_DueTodayCard> {
  // Streams are live database subscriptions, not values: creating them in
  // build() resubscribes on every rebuild (round 30 panel). They are
  // aggregates: counting in SQL keeps a large vault out of Dart memory
  // (round 33 panel). The due window is fixed per widget lifetime.
  late final Stream<int> _dueCount = widget.cards.watchDueCount(DateTime.now());
  late final Stream<int> _newCount = widget.cards.watchNewCount();
  late final Stream<DateTime?> _nextDue = widget.cards.watchNextDue(
    DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return StreamBuilder<int>(
      stream: _dueCount,
      builder: (context, snapshot) {
        final count = snapshot.data;
        return StreamBuilder<int>(
          stream: _newCount,
          builder: (context, newSnapshot) {
            final newCount = newSnapshot.data ?? 0;
            return StreamBuilder<DateTime?>(
              stream: _nextDue,
              builder: (context, nextSnapshot) {
                final next = nextSnapshot.data;
                // Review shows never-reviewed cards in batches of
                // [CardRepository.newCardLimit], so name the batch instead of
                // promising every new card at once (round 27 panel: 25 "waiting"
                // on the dashboard, 20 in Review).
                final batch = newCount > CardRepository.newCardLimit
                    ? CardRepository.newCardLimit
                    : newCount;
                final queued = newCount - batch;
                final newNote = newCount == 0
                    ? ''
                    : queued > 0
                    ? ' $batch new cards in the next batch, $queued more queued.'
                    : newCount == 1
                    ? ' 1 new card waiting.'
                    : ' $newCount new cards waiting.';
                return _MetricCard(
                  icon: Icons.schedule,
                  label: 'Due today',
                  value: count == null ? '…' : '$count',
                  valueKey: const ValueKey('dashboard-due-count'),
                  footnote: snapshot.hasError
                      ? 'Could not read the review queue.'
                      : next == null
                      ? 'Cards whose due time has passed.$newNote'
                      : 'Cards whose due time has passed. '
                            'Next review ${dueInLabel(next, now)}.$newNote',
                  footnoteKey: next == null
                      ? null
                      : const ValueKey('dashboard-next-due'),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Consecutive study days, derived from every recorded activity date.
class _StreakCard extends StatefulWidget {
  const _StreakCard({required this.activityDates});

  /// Shared with the today card; one query instead of two.
  final Stream<List<ActivityDay>> activityDates;

  @override
  State<_StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<_StreakCard> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ActivityDay>>(
      stream: widget.activityDates,
      builder: (context, snapshot) {
        final dates = snapshot.data;
        final streak = dates == null
            ? null
            : studyStreakDays(
                dates.map((entry) => entry.day),
                now: DateTime.now(),
              );
        return _MetricCard(
          icon: Icons.local_fire_department_outlined,
          label: 'Study streak',
          value: streak == null ? '…' : '$streak',
          valueKey: const ValueKey('dashboard-streak'),
          footnote:
              'Consecutive days with study activity (review, practice or '
              'mock), ending today or yesterday.',
        );
      },
    );
  }
}

/// Today's honest goal ring: it fills only with completed reviews, and the
/// goal is completed + still due, so finishing early never shrinks it.
class _TodayGoalCard extends StatefulWidget {
  const _TodayGoalCard({
    required this.cards,
    required this.activityDates,
    this.onStartReview,
  });

  final CardRepository cards;

  /// Shared with the streak card; one query instead of two.
  final Stream<List<ActivityDay>> activityDates;
  final VoidCallback? onStartReview;

  @override
  State<_TodayGoalCard> createState() => _TodayGoalCardState();
}

class _TodayGoalCardState extends State<_TodayGoalCard> {
  late final Stream<int> _due = widget.cards.watchDueCount(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return StreamBuilder<int>(
      stream: _due,
      builder: (context, dueSnapshot) {
        return StreamBuilder<List<ActivityDay>>(
          stream: widget.activityDates,
          builder: (context, datesSnapshot) {
            final due = dueSnapshot.data ?? 0;
            final now = DateTime.now();
            final todayStart = DateTime(now.year, now.month, now.day);
            // The day rows carry their own counts: today's completed work is
            // the sum of the counts on days from today on.
            final completed = (datesSnapshot.data ?? const <ActivityDay>[])
                .where((entry) => !entry.day.isBefore(todayStart))
                .fold<int>(0, (sum, entry) => sum + entry.count);
            final today = TodaySnapshot(
              goalTotal: completed + due,
              completed: completed,
            );
            return Card(
              key: const ValueKey('dashboard-today'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // No semanticsValue: a progress bar's value
                          // must be numeric, and the counts line below
                          // already reads the exact numbers out loud.
                          CircularProgressIndicator(
                            value: today.goalFraction,
                            semanticsLabel: 'Today goal',
                          ),
                          Text(
                            '${(today.goalFraction * 100).round()}%',
                            key: const ValueKey('dashboard-today-percent'),
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Today', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(today.headline),
                          Text(
                            '${today.progressLabel} reviews',
                            key: const ValueKey('dashboard-today-counts'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onStartReview != null)
                      IconButton.filledTonal(
                        key: const ValueKey('dashboard-today-start'),
                        tooltip: 'Start review',
                        onPressed: widget.onStartReview,
                        icon: const Icon(Icons.play_arrow),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// A/R/W/S/T cause chips with counts over every Vault card.
class _CauseBreakdown extends StatefulWidget {
  const _CauseBreakdown({required this.cards});

  final CardRepository cards;

  @override
  State<_CauseBreakdown> createState() => _CauseBreakdownState();
}

class _CauseBreakdownState extends State<_CauseBreakdown> {
  late final Stream<Map<String, int>> _causeCounts = widget.cards
      .watchCauseCounts();
  late final Stream<int> _cardCount = widget.cards.watchCardCount();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<Map<String, int>>(
      stream: _causeCounts,
      builder: (context, snapshot) {
        final stored = snapshot.data ?? const <String, int>{};
        final counts = <String, int>{
          for (final code in vaultCauseCodes) code: stored[code] ?? 0,
        };
        // The header and the chips must describe the same set: a card with a
        // null (or unknown) cause is counted by neither. Showing the raw row
        // total next to the chips read as a mismatch ("3 cards" beside chips
        // summing to 2 on first run), so the header states both numbers.
        final tagged = counts.values.fold(0, (sum, count) => sum + count);
        return StreamBuilder<int>(
          stream: _cardCount,
          builder: (context, totalSnapshot) {
            final total = totalSnapshot.data ?? tagged;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          color: theme.colorScheme.onSurface,
                        ),
                        const SizedBox(width: 8),
                        // Round-59 census (dashboard goldens, both themes): the
                        // old Flexible(title) + Expanded(Align(count)) split the
                        // 315 px after the icon 157.5/157.5. The loose title used
                        // only 110, so the tight Expanded began at x174 and ended
                        // at x331.5 - its count ink at x331, 47 px short of the
                        // card's x378 content rail (card box x394 - 16). Swapping
                        // the fits puts the count's slot on the rail.
                        //
                        // Both stay flex children (1:1) so each gets a bounded
                        // width and ellipsises rather than overflowing when text
                        // scales grow; the count is right-aligned inside its slot,
                        // so its box ends exactly on the rail at every width.
                        Expanded(
                          child: Text(
                            'Cards by cause',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '$tagged of $total with a cause',
                              key: const ValueKey('dashboard-card-total'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Round-50 census at 411x891 (both themes): each chip is a
                    // 64 px outer box (60 px fill + 2 px theme side each side),
                    // so with the old 8 px spacing five equal cells needed
                    // 5*64 + 4*8 = 352 against the card's 347 px content
                    // (379 - 2*16). The fifth wrapped; row 1 ended at x309,
                    // leaving 67 px. The "348 vs 343" a report quotes is the same
                    // 5 px over counted fill-to-fill (5*60 + 4*12). Cells stay
                    // equal (r34): the box spacing drops to 4 (on the 4 dp
                    // scale), so 5*64 + 4*4 = 336 fits on one row and the
                    // visible fill-to-fill gap is 4 + 2 + 2 = 8 = controlGap.
                    Wrap(
                      spacing: 4,
                      runSpacing: 8,
                      children: [
                        for (final code in vaultCauseCodes)
                          Tooltip(
                            message: vaultCauseLabels[code]!,
                            child: Chip(
                              key: ValueKey('dashboard-cause-$code'),
                              // Display-only count tile, not a filter: plain Chip
                              // (no onSelected) with one fill for all five codes
                              // (#30323A dark, card tone light), so there is no
                              // selected state to invent here.
                              //
                              // The five chips are one set, so their labels share
                              // a 28 px box: text-hugging widths made the row
                              // jitter (outer boxes 57/55/59/55/55, pitch
                              // 66/64/68/64 in both themes). FittedBox keeps a
                              // two-digit count inside the same box instead of
                              // clipping it.
                              label: SizedBox(
                                width: 28,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('$code ${counts[code]}'),
                                ),
                              ),
                              // The chip sits inside the cause card, so it must
                              // use the card plane: RawChip's Material otherwise
                              // falls back to canvasColor, which is the lavender
                              // page, and the five tiles read as holes punched
                              // through the white card (measured 51/51/55/51/51 px
                              // of #D9D3E4 inside the card in the light golden).
                              // surfaceContainerLow is the card tone in both
                              // themes, so the 2px theme side carries the
                              // boundary (5.54:1 on the light card, 4.93 on the
                              // dark card / 5.91 on the dark fill) and the label
                              // keeps onSurfaceVariant (8.99 light, 10.53 dark on
                              // the nested tone).
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerLow,
                              labelStyle: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              // Default M3 chip is ~42dp and compact density
                              // shaves it to ~34dp; pad to a 48dp+ tile so the
                              // count chips are not undersized targets.
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Syllabus completion percentage over the locked seed.
class _SyllabusCompletionCard extends StatefulWidget {
  const _SyllabusCompletionCard({
    required this.progress,
    required this.seedFuture,
  });

  final ProgressRepository progress;
  final Future<SyllabusSeed> seedFuture;

  @override
  State<_SyllabusCompletionCard> createState() =>
      _SyllabusCompletionCardState();
}

class _SyllabusCompletionCardState extends State<_SyllabusCompletionCard> {
  late final Stream<List<ProgressRow>> _progress = widget.progress
      .watchProgress();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProgressRow>>(
      stream: _progress,
      builder: (context, progressSnapshot) {
        final rows = progressSnapshot.data ?? const <ProgressRow>[];
        final stages = <String, int>{
          for (final row in rows) row.syllabusItemId: row.stageIndex,
        };
        return FutureBuilder<SyllabusSeed>(
          future: widget.seedFuture,
          builder: (context, seedSnapshot) {
            final seed = seedSnapshot.data;
            if (seed == null) {
              return const _MetricCard(
                icon: Icons.menu_book_outlined,
                label: 'Syllabus completion',
                value: '…',
              );
            }
            final total = seed.items.length;
            final done = seed.items
                .where((item) => (stages[item.id] ?? 0) >= syllabusStageCount)
                .length;
            final percent = total == 0 ? 0 : (done / total * 100).round();
            return _MetricCard(
              icon: Icons.menu_book_outlined,
              label: 'Syllabus completion',
              value: '$percent%',
              valueKey: const ValueKey('dashboard-syllabus-percent'),
              footnote: '$done/$total chapters at all six stages.',
            );
          },
        );
      },
    );
  }
}

/// Icon + label + big value card shared by the dashboard metrics.
class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueKey,
    this.footnote,
    this.footnoteKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;
  final String? footnote;
  final Key? footnoteKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final footnote = this.footnote;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Round-59: an explicit ink token. Bare Icon inherited
            // material_ui's package default (kDefaultIconLightColor:
            // #212122 light / #FFFFFF dark), which is neither onSurface
            // #1B1B21 nor onSurfaceVariant #46464F in light - a one-off grey
            // (399 exact px across the four metric icons: 52/54/80/213).
            // onSurface is the closest role and keeps the icon's measured
            // weight: light 15.49 -> 16.50 on the card, dark #FFFFFF
            // (404 exact px) -> #F5F3F9 at 7.90 on the card.
            Icon(icon, color: theme.colorScheme.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.titleMedium),
                  if (footnote != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      footnote,
                      key: footnoteKey,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            _AnimatedMetricValue(
              value: value,
              valueKey: valueKey,
              style: theme.textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Animates the numeric part of a metric value (counts and percentages) so
/// the dashboard numbers move to their new value instead of jumping.
class _AnimatedMetricValue extends StatelessWidget {
  const _AnimatedMetricValue({required this.value, this.valueKey, this.style});

  final String value;
  final Key? valueKey;
  final TextStyle? style;

  static final RegExp _number = RegExp(r'\d+(?:\.\d+)?');

  @override
  Widget build(BuildContext context) {
    final match = _number.firstMatch(value);
    if (match == null) return Text(value, key: valueKey, style: style);
    final text = match.group(0)!;
    final target = double.parse(text);
    final decimals = text.contains('.') ? text.split('.')[1].length : 0;
    final prefix = value.substring(0, match.start);
    final suffix = value.substring(match.end);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: MotionTokens.durationOf(context, MotionTokens.progress),
      curve: MotionTokens.progressCurve,
      builder: (context, animated, _) => Text(
        '$prefix${animated.toStringAsFixed(decimals)}$suffix',
        key: valueKey,
        style: style,
      ),
    );
  }
}
