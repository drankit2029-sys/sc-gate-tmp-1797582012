/// The revision planner: today's budgeted plan, a 7-day forecast, memory
/// decks and what the spacing is based on - all from recorded data.
///
/// The maths lives in `lib/core/revision/` and `lib/feature/revision/`
/// (pure Dart where it can be, unit-tested); this
/// screen only maps stored cards into candidates and presents the result.
library;

import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/fsrs/fsrs.dart' show CardPhase;
import '../../core/question/mastery.dart';
import '../revision/memory_decks.dart';
import '../revision/revision_model_store.dart';
import '../../core/revision/revision_planner.dart';
import '../../core/syllabus/syllabus_seed.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';
import '../syllabus/syllabus_seed_loader.dart';
import 'review_screen.dart';

/// Loads the bundled memory decks; injectable so widget tests can read the
/// real asset without depending on the test asset bundle.
typedef MemoryDeckLoader = Future<MemoryDeckLibrary> Function();

/// Chapter mastery snapshots for the planner; injectable in tests.
typedef MasteryLoader = Future<Map<String, MasteryState>> Function();

/// Default loader: reads `assets/memory_decks.json` through [rootBundle].
Future<MemoryDeckLibrary> loadMemoryDecks() async => MemoryDeckLibrary.parse(
  await rootBundle.loadString('assets/memory_decks.json'),
);

/// Fits the forget-risk model; injectable so tests stay synchronous.
typedef ForgetRiskTrainer = Future<ForgetRiskModel> Function(
  List<RevisionSample> data,
);

/// The production fit: 400 epochs over a year of review history would jank
/// the planner's first frame, so it runs on a worker isolate (records and
/// doubles are sendable, the model comes back by copy).
///
/// The web target has no Isolate.run, where the old version failed silently
/// inside a catch and the model never trained (r89 panel): train inline there.
Future<ForgetRiskModel> trainForgetRiskOffThread(List<RevisionSample> data) {
  if (kIsWeb) return Future.value(ForgetRiskModel.train(data));
  return Isolate.run(() => ForgetRiskModel.train(data));
}

class RevisionPlannerScreen extends StatefulWidget {
  const RevisionPlannerScreen({
    super.key,
    required this.cards,
    required this.reviews,
    this.settings,
    this.masteryLoader,
    this.seedLoader = loadSyllabusSeed,
    this.deckLoader = loadMemoryDecks,
    this.trainer,
    this.clock,
  });

  final CardRepository cards;
  final ReviewRepository reviews;

  /// Settings backing the on-device lapse model; null keeps the planner on
  /// the plain FSRS curve (tests and hosts without persistence wiring).
  final SettingsRepository? settings;

  /// Mastery per chapter for ranking; null means "unseen chapter" values.
  final MasteryLoader? masteryLoader;
  final SyllabusSeedLoader seedLoader;
  final MemoryDeckLoader deckLoader;

  /// Model fit override; null trains on a worker isolate.
  final ForgetRiskTrainer? trainer;

  /// Wall clock for the plan, forecast and daily allowance; null is the real
  /// clock. Goldens pin it so "today" is the seeded day.
  final DateTime Function()? clock;

  @override
  State<RevisionPlannerScreen> createState() => _RevisionPlannerScreenState();
}

class _RevisionPlannerScreenState extends State<RevisionPlannerScreen> {
  /// A drill is a burst, not the whole chapter backlog.
  static const int _drillLimit = 30;
  static const List<int> _budgets = <int>[15, 30, 60];

  int _budgetMinutes = 30;
  bool _loading = true;
  Object? _error;
  List<CardRow> _cards = const <CardRow>[];
  SyllabusSeed? _seed;
  MemoryDeckLibrary? _decks;
  Map<String, MasteryState> _mastery = const <String, MasteryState>{};

  /// Trained lapse model when enough of the student's own reviews exist;
  /// null falls back to the FSRS curve alone (never a half-trained guess).
  ForgetRiskModel? _model;

  /// Derived plan inputs, rebuilt only when [_cards] or [_mastery] change.
  /// They used to be recomputed inside every build (budget taps, ticks), each
  /// pass walking every card and rebuilding its cause map.
  List<RevisionCandidate>? _candidateCache;
  Map<String, Map<String, int>>? _causeCountCache;
  int? _newCardCountCache;

  void _invalidateDerived() {
    _candidateCache = null;
    _causeCountCache = null;
    _newCardCountCache = null;
  }

  /// Deck id currently importing (one at a time keeps the counts honest).
  String? _importingDeck;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final cards = await widget.cards.allCards();
      final seed = await widget.seedLoader();
      final decks = await widget.deckLoader();
      final now = _now();
      final introduced = await widget.cards.introducedSince(
        DateTime(now.year, now.month, now.day),
      );
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _newLeftToday = (CardRepository.dailyNewCardLimit - introduced).clamp(
          0,
          CardRepository.dailyNewCardLimit,
        );
        _seed = seed;
        _decks = decks;
        _loading = false;
        _error = null;
        _invalidateDerived();
      });
      await _loadMasteryAndModel(cards);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  /// Best-effort personalisation: mastery snapshots and the lapse model.
  /// Any failure leaves the FSRS-only ranking in place - the planner never
  /// breaks because the optional model layer failed.
  Future<void> _loadMasteryAndModel(List<CardRow> cards) async {
    try {
      final loader = widget.masteryLoader;
      final mastery = loader == null
          ? const <String, MasteryState>{}
          : await loader();
      if (!mounted) return;
      setState(() {
        _mastery = mastery;
        _invalidateDerived();
      });

      final settings = widget.settings;
      if (settings == null || !await revisionModelEnabled(settings)) return;
      final stored = await loadRevisionModel(settings);
      final reviews = await widget.reviews.allReviews();
      final data = revisionTrainingData(
        reviews: reviews,
        cardsById: {for (final card in cards) card.id: card},
        chapters: _covariates(cards, mastery),
      );
      ForgetRiskModel? model = stored.isReady ? stored : null;
      if (data.length >= ForgetRiskModel.minSamples &&
          (!stored.isReady || stored.samples < data.length)) {
        model = await (widget.trainer ?? trainForgetRiskOffThread)(data);
        await saveRevisionModel(settings, model);
      }
      if (!mounted) return;
      setState(() => _model = model);
    } catch (_) {
      // Documented fallback: FSRS-only ranking (see revision_model_store).
    }
  }

  /// Cause counts per chapter from the stored cards themselves.
  ///
  /// Cached for the screen's own card list: the planner calls it from both the
  /// candidate list and the chapter covariates, and each pass allocates a map
  /// per chapter.
  Map<String, Map<String, int>> _causeCounts(List<CardRow> cards) {
    if (identical(cards, _cards)) {
      return _causeCountCache ??= _countCauses(cards);
    }
    return _countCauses(cards);
  }

  Map<String, Map<String, int>> _countCauses(List<CardRow> cards) {
    final counts = <String, Map<String, int>>{};
    for (final card in cards) {
      final chapter = card.syllabusItemId;
      final cause = card.cause;
      if (chapter == null || cause == null) continue;
      final map = counts.putIfAbsent(chapter, () => <String, int>{});
      map[cause] = (map[cause] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, ChapterCovariates> _covariates(
    List<CardRow> cards,
    Map<String, MasteryState> mastery,
  ) {
    final causes = _causeCounts(cards);
    return <String, ChapterCovariates>{
      for (final entry in mastery.entries)
        entry.key: (
          mastery: entry.value.mastery,
          wrongStreak: entry.value.streakWrong,
          causes: causes[entry.key] ?? const <String, int>{},
        ),
      for (final entry in causes.entries)
        if (!mastery.containsKey(entry.key))
          entry.key: (mastery: 0, wrongStreak: 0, causes: entry.value),
    };
  }

  /// Scheduled cards become plan candidates; brand-new cards (no due time)
  /// are counted separately - the plan is for work FSRS already scheduled.
  List<RevisionCandidate> _candidates() {
    final cached = _candidateCache;
    if (cached != null) return cached;
    final causes = _causeCounts(_cards);
    return _candidateCache = <RevisionCandidate>[
      for (final card in _cards)
        if (card.dueAt != null)
          RevisionCandidate(
            id: 'card-${card.id}',
            chapterId: card.syllabusItemId ?? '',
            stabilityDays: card.stability ?? 1,
            lastReviewedAt: card.lastReview ?? card.createdAt,
            dueAt: card.dueAt,
            difficulty: (card.difficulty ?? 5).round().clamp(1, 10),
            mastery: _mastery[card.syllabusItemId]?.mastery ?? 0,
            wrongStreak: _mastery[card.syllabusItemId]?.streakWrong ?? 0,
            causeCounts: causes[card.syllabusItemId] ?? const <String, int>{},
            estimatedSeconds: 45,
          ),
    ];
  }

  int get _newCardCount =>
      _newCardCountCache ??= _cards.where((card) => card.dueAt == null).length;

  /// New cards the daily cap still allows today (the queue enforces it).
  int _newLeftToday = CardRepository.dailyNewCardLimit;

  Future<void> _addDeck(MemoryDeck deck) async {
    if (_importingDeck != null) return;
    setState(() => _importingDeck = deck.id);
    try {
      final added = await importMemoryDeck(deck, widget.cards);
      await _load();
      if (!mounted) return;
      final total = deck.cards.length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'All $total cards were already in your queue'
                : added == total
                ? 'Added $added cards to your review queue'
                : 'Added $added of $total (the rest were already there)',
          ),
        ),
      );
    } catch (_) {
      // A failed import must say so, not just stop the spinner.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The deck could not be added.')),
        );
      }
    } finally {
      if (mounted) setState(() => _importingDeck = null);
    }
  }

  /// One-tap targeted drill: the chapter's DUE, already-scheduled cards.
  ///
  /// It used to push every card of the chapter, including never-reviewed
  /// ones, bypassing the daily new-card cap and turning a 500-card chapter
  /// into a 500-item sitting (r89 panel). New cards stay in the normal queue;
  /// the drill is a short burst, so the list is also capped.
  Future<void> _drill(ChapterRevisionRisk risk) async {
    final now = _now();
    final ids = <int>[
      for (final card in _cards)
        if (card.syllabusItemId == risk.chapterId &&
            card.phase != CardPhase.newCard.name &&
            (card.dueAt == null || !card.dueAt!.isAfter(now)))
          card.id,
    ].take(_drillLimit).toList();
    if (ids.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ReviewScreen(
          cards: widget.cards,
          reviews: widget.reviews,
          settings: widget.settings,
          masteryLoader: widget.masteryLoader,
          plannedCardIds: ids,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _startReview() async {
    // The plan's own order is what the student saw: serve exactly those cards
    // first. Recompute it here so a stale button cannot start an old plan.
    final plan = buildRevisionPlan(
      candidates: _candidates(),
      now: _now(),
      budgetMinutes: _budgetMinutes,
      model: _model,
    );
    final plannedCardIds = <int>[
      for (final entry in plan.entries)
        if (entry.candidate.id.startsWith('card-'))
          int.tryParse(entry.candidate.id.substring(5)) ?? -1,
    ].where((id) => id >= 0).toList();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ReviewScreen(
          cards: widget.cards,
          reviews: widget.reviews,
          settings: widget.settings,
          masteryLoader: widget.masteryLoader,
          plannedCardIds: plannedCardIds,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Revision plan')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'The plan could not be loaded.',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '$error',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('planner-retry'),
                onPressed: () {
                  setState(() => _loading = true);
                  _load();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final candidates = _candidates();
    final now = _now();
    final plan = buildRevisionPlan(
      candidates: candidates,
      now: now,
      budgetMinutes: _budgetMinutes,
      model: _model,
    );
    final risks = rankChapterRisks(
      candidates: candidates,
      now: now,
      model: _model,
    );
    final forecast = forecastRevision(candidates: candidates, now: _now());
    final chapters = {for (final item in _seed!.items) item.id: item.title};
    final fronts = {for (final card in _cards) 'card-${card.id}': card.front};

    return ListView(
      key: const ValueKey('planner-body'),
      padding: const EdgeInsets.fromLTRB(
        FeatureMetrics.pageHorizontal,
        8,
        FeatureMetrics.pageHorizontal,
        FeatureMetrics.listBottom,
      ),
      children: [
        _PlanCard(
          plan: plan,
          chapters: chapters,
          fronts: fronts,
          budgetMinutes: _budgetMinutes,
          budgets: _budgets,
          newCardCount: _newCardCount,
          newLeftToday: _newLeftToday,
          modelSamples: _model?.isReady == true ? _model!.samples : 0,
          onBudget: (minutes) => setState(() => _budgetMinutes = minutes),
          onStart: _startReview,
        ),
        const SizedBox(height: FeatureMetrics.pageGap),
        _ForecastCard(forecast: forecast),
        if (risks.isNotEmpty) ...[
          const SizedBox(height: FeatureMetrics.pageGap),
          _WeakSpotsCard(risks: risks, chapters: chapters, onDrill: _drill),
        ],
        const SizedBox(height: FeatureMetrics.pageGap),
        _DecksCard(
          library: _decks!,
          importingDeck: _importingDeck,
          onAdd: _addDeck,
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.chapters,
    required this.fronts,
    required this.budgetMinutes,
    required this.budgets,
    required this.newCardCount,
    required this.newLeftToday,
    required this.modelSamples,
    required this.onBudget,
    required this.onStart,
  });

  final RevisionPlan plan;
  final Map<String, String> chapters;
  final Map<String, String> fronts;
  final int budgetMinutes;
  final List<int> budgets;
  final int newCardCount;
  final int newLeftToday;

  /// Reviews the lapse model trained on (0 = FSRS-only ranking).
  final int modelSamples;
  final ValueChanged<int> onBudget;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const ValueKey('planner-plan'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Today's plan", style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              plan.isEmpty
                  ? 'Nothing is scheduled yet - start a review to build your history.'
                  : '${plan.entries.length} item${plan.entries.length == 1 ? '' : 's'} '
                        '- about ${plan.totalMinutes} min',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (plan.entries.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'If you stop after this plan, expected recall of what '
                  'is left is ${(plan.expectedRecallAfter * 100).round()}%.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                for (final minutes in budgets)
                  ChoiceChip(
                    key: ValueKey('planner-budget-$minutes'),
                    label: Text('$minutes min'),
                    selected: minutes == budgetMinutes,
                    onSelected: (_) => onBudget(minutes),
                  ),
              ],
            ),
            for (final entry in plan.entries.take(8))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      entry.kind == RevisionKind.review
                          ? Icons.replay
                          : Icons.fitness_center,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fronts[entry.candidate.id] ?? 'Card',
                            style: theme.textTheme.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            [
                              entry.kind == RevisionKind.review
                                  ? 'Due review'
                                  : 'Weak-topic practice',
                              if (chapters[entry.candidate.chapterId] != null)
                                chapters[entry.candidate.chapterId]!,
                            ].join(' · '),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.minutes}m',
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            if (plan.entries.length > 8)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'and ${plan.entries.length - 8} more in the plan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (newCardCount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '$newCardCount new card${newCardCount == 1 ? '' : 's'} waiting · '
                  '$newLeftToday left today',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (modelSamples > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Ranked by your own forgetting pattern '
                  '($modelSamples reviews, on this device).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            FilledButton.icon(
              key: const ValueKey('planner-start'),
              // An empty plan would open the whole queue, not what the
              // student saw above.
              onPressed: plan.isEmpty ? null : onStart,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  FeatureMetrics.controlHeight,
                ),
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.forecast});

  final List<ForecastDay> forecast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxDue = forecast.fold<int>(
      0,
      (max, day) => day.dueCount > max ? day.dueCount : max,
    );
    return Card(
      key: const ValueKey('planner-forecast'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Next 7 days', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Scheduled load and what you stand to forget if nothing is reviewed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < forecast.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        i == 0 ? 'Today' : '+$i d',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    if (_isSpike(forecast, i))
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Tooltip(
                          message: 'Heavy day - plan a longer session',
                          child: Icon(
                            Icons.warning_amber_rounded,
                            key: ValueKey('planner-forecast-spike-$i'),
                            size: 14,
                            color: scheme.error,
                          ),
                        ),
                      ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          key: ValueKey('planner-forecast-bar-$i'),
                          value: maxDue == 0
                              ? 0
                              : forecast[i].dueCount / maxDue,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${forecast[i].dueCount} due',
                            style: theme.textTheme.labelMedium,
                          ),
                          if (forecast[i].dueCount > 0)
                            Text(
                              '${forecast[i].expectedForgetting.round()} at risk',
                              key: ValueKey('planner-forecast-risk-$i'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// A day is a spike when its load is at least double the mean of the other
  /// loaded days (and worth warning about at all).
  static bool _isSpike(List<ForecastDay> forecast, int index) {
    final loaded = forecast.where((day) => day.dueCount > 0).toList();
    if (loaded.length < 3) return false;
    final day = forecast[index];
    if (day.dueCount < 5) return false;
    final others = loaded.where((other) => other != day).toList();
    if (others.isEmpty) return false;
    final mean =
        others.fold<int>(0, (sum, other) => sum + other.dueCount) /
        others.length;
    return day.dueCount >= 2 * mean;
  }
}

class _DecksCard extends StatelessWidget {
  const _DecksCard({
    required this.library,
    required this.importingDeck,
    required this.onAdd,
  });

  final MemoryDeckLibrary library;
  final String? importingDeck;
  final ValueChanged<MemoryDeck> onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const ValueKey('planner-decks'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Memory decks', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Front/back cards that must be memorised. They join the same '
              'spaced-repetition queue as your mistakes.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            for (final deck in library.decks)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(deck.title, style: theme.textTheme.bodyMedium),
                          Text(
                            '${deck.subject} · ${deck.cards.length} cards',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      key: ValueKey('planner-deck-${deck.id}'),
                      onPressed: importingDeck == null
                          ? () => onAdd(deck)
                          : null,
                      child: importingDeck == deck.id
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Add'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Plain-language read of a chapter's risk from recorded data only.
///
/// Names the dominant tagged cause when it clearly dominates, a wrong
/// streak worth a drill, or today's due count - never a fabricated pattern.
String revisionCoachLine(ChapterRevisionRisk risk) {
  const causeWords = <String, String>{
    'A': 'application mistakes',
    'R': 'recall gaps',
    'W': 'misreading the question',
    'S': 'silly mistakes',
    'T': 'time pressure',
  };
  final fragments = <String>[];
  String? topCode;
  var topCount = 0;
  var total = 0;
  for (final entry in risk.causes.entries) {
    total += entry.value;
    if (entry.value > topCount) {
      topCount = entry.value;
      topCode = entry.key;
    }
  }
  if (topCode != null && total >= 2 && topCount / total >= 0.5) {
    fragments.add('Mostly ${causeWords[topCode] ?? topCode} here.');
  }
  final driver = risk.topDriver;
  if (driver != null && fragments.length < 2) {
    fragments.add('Your own pattern points at $driver.');
  }
  if (risk.worstWrongStreak >= 3) {
    fragments.add('Several wrong in a row - a short drill helps now.');
  }
  if (risk.dueCount > 0 && fragments.length < 2) {
    fragments.add('${risk.dueCount} due today.');
  }
  if (fragments.isEmpty) return 'No clear pattern yet.';
  return fragments.take(2).join(' ');
}

/// Where forgetting is most likely next, strongest first.
class _WeakSpotsCard extends StatelessWidget {
  const _WeakSpotsCard({
    required this.risks,
    required this.chapters,
    this.onDrill,
  });

  final List<ChapterRevisionRisk> risks;
  final Map<String, String> chapters;

  /// One-tap drill for a chapter, when the caller can start a session.
  final void Function(ChapterRevisionRisk risk)? onDrill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const ValueKey('planner-weakspots'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weak spots', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Chapters where your answers are most likely to be forgotten next.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            for (final risk in risks.take(5))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chapters[risk.chapterId] ??
                                (risk.chapterId.isEmpty
                                    ? 'Other'
                                    : risk.chapterId),
                            style: theme.textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            revisionCoachLine(risk),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${(risk.riskScore * 100).round()}% forget-risk',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                        if (onDrill != null)
                          TextButton(
                            key: ValueKey('planner-drill-${risk.chapterId}'),
                            onPressed: () => onDrill!(risk),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: const Text('Drill'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
