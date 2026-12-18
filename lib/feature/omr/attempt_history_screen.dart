/// Saved attempt history: every stored OMR/JEE result, expandable to its
/// wrong answers, each offering a one-tap "Add to Vault" with a cause prompt.
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/import/quick_log.dart';
import '../../core/syllabus/syllabus_seed.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';
import '../syllabus/syllabus_seed_loader.dart';
import '../vault/ui/vault_card_query.dart';
import 'attempt_insights.dart';
import 'omr_engine.dart';

/// Asks why a question went wrong (one dialog for a whole batch).
///
/// Returns the cause code, `''` for "skip", or null when the dialog was
/// dismissed. Shared by the history screen and the result view's bulk action.
Future<String?> askVaultCause(BuildContext context) {
  return showDialog<String?>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Why did this go wrong?'),
      children: [
        for (final code in vaultCauseCodes)
          SimpleDialogOption(
            key: ValueKey('attempt-cause-$code'),
            onPressed: () => Navigator.pop(context, code),
            child: Text('$code - ${vaultCauseLabels[code]}'),
          ),
        SimpleDialogOption(
          key: const ValueKey('attempt-cause-skip'),
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Skip for now'),
        ),
      ],
    ),
  );
}

/// Adds every wrong question of [attemptId] to the Vault behind ONE cause
/// dialog. Returns how many cards were created.
Future<int> addWrongAnswersToVault(
  BuildContext context,
  CardRepository cards,
  int attemptId,
  List<QuestionResult> wrong,
) async {
  if (wrong.isEmpty) return 0;
  final cause = await askVaultCause(context);
  if (cause == null || !context.mounted) return 0;
  var created = 0;
  for (final question in wrong) {
    if (await _insertWrongCard(context, cards, attemptId, question, cause)) {
      created++;
    }
  }
  if (!context.mounted) return created;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        created == 1
            ? 'Added 1 card to the Vault'
            : 'Added $created cards to the Vault',
      ),
    ),
  );
  return created;
}

/// Asks why a question went wrong and turns it into a Vault card.
///
/// The card keeps the attempt link ([AttemptRow.id]) and the question's
/// syllabus item so later surfaces can trace it back. Returns true when a
/// card was created.
Future<bool> addWrongAnswerToVault(
  BuildContext context,
  CardRepository cards,
  AttemptRow attempt,
  QuestionResult question,
) async {
  final cause = await askVaultCause(context);
  if (cause == null || !context.mounted) return false;

  final added = await _insertWrongCard(
    context,
    cards,
    attempt.id,
    question,
    cause,
  );
  if (added && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Added to the Vault')));
  }
  return added;
}

/// Creates the recallable Vault card for one wrong question, or reports why
/// it could not.
Future<bool> _insertWrongCard(
  BuildContext context,
  CardRepository cards,
  int attemptId,
  QuestionResult question,
  String cause,
) async {
  final givenKeys = question.givenKeys;
  try {
    await cards.insertCard(
      // The card must be recallable: given and key used to sit on the
      // front together with an empty back, so grading it taught nothing
      // (round 30 panel). The front asks, the back answers.
      front: givenKeys.isEmpty
          ? 'OMR Q${question.index + 1}: I skipped it'
          : 'OMR Q${question.index + 1}: I answered '
                '${question.answerLabels(givenKeys)}',
      back: 'Correct answer: ${question.answerLabels(question.expectedKeys)}',
      cause: cause.isEmpty ? null : cause,
      syllabusItemId: question.syllabusItemId.isEmpty
          ? null
          : question.syllabusItemId,
      sourceAttemptId: attemptId,
    );
  } catch (error) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not add to the Vault: $error')),
    );
    return false;
  }
  return true;
}

/// One wrong-answer row: every given option (or "nothing") and every key.
String _wrongAnswerLine(QuestionResult question) {
  final given = question.givenKeys.isEmpty
      ? 'nothing'
      : question.answerLabels(question.givenKeys);
  return 'Q${question.index + 1}: answered $given'
      ' · key ${question.answerLabels(question.expectedKeys)}';
}

/// How many full attempts the cross-attempt insight decodes.
///
/// The insight reads every `resultsJson`; a bounded window keeps it from
/// touching the whole history on each list emission.
const int _insightAttemptLimit = 50;

/// History of saved attempts over the real database.
class AttemptHistoryScreen extends StatefulWidget {
  const AttemptHistoryScreen({
    super.key,
    required this.attempts,
    required this.cards,
    this.seedLoader = loadSyllabusSeed,
    this.pageSize = 50,
  });

  final AttemptRepository attempts;
  final CardRepository cards;

  /// Chapter titles for the cross-attempt insight; tests inject a loader.
  final SyllabusSeedLoader seedLoader;

  /// Rows per page; the list grows by this on "Load more".
  final int pageSize;

  @override
  State<AttemptHistoryScreen> createState() => _AttemptHistoryScreenState();
}

class _AttemptHistoryScreenState extends State<AttemptHistoryScreen> {
  late int _limit;
  late Stream<List<AttemptSummary>> _summaries;
  Map<String, String> _titles = const <String, String>{};

  @override
  void initState() {
    super.initState();
    _limit = widget.pageSize;
    _summaries = widget.attempts.watchAttemptSummaries(limit: _limit);
    _loadTitles();
  }

  Future<void> _loadTitles() async {
    try {
      final seed = await widget.seedLoader();
      if (!mounted) return;
      setState(() {
        _titles = <String, String>{
          for (final item in seed.items) item.id: item.title,
        };
      });
    } catch (_) {
      // Titles are best-effort; raw ids remain readable.
    }
  }

  @override
  void didUpdateWidget(covariant AttemptHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attempts != widget.attempts) {
      _limit = widget.pageSize;
      _summaries = widget.attempts.watchAttemptSummaries(limit: _limit);
    }
  }

  void _loadMore() {
    setState(() {
      _limit += widget.pageSize;
      _summaries = widget.attempts.watchAttemptSummaries(limit: _limit);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attempt history')),
      body: StreamBuilder<List<AttemptSummary>>(
        stream: _summaries,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load attempts: ${snapshot.error}'),
              ),
            );
          }
          final attempts = snapshot.data;
          if (attempts == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (attempts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No attempts saved yet.'),
                    const SizedBox(height: 8),
                    // Say what will appear here instead of leaving a bare
                    // label: this screen is reached from the OMR app bar and
                    // has no import action of its own.
                    Text(
                      'Finish an OMR or JEE attempt and its score, question '
                      'review and wrong answers are saved here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          // A full page means there may be more: the stream cannot say.
          final hasMore = attempts.length >= _limit;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              FeatureMetrics.pageHorizontal,
              8,
              FeatureMetrics.pageHorizontal,
              FeatureMetrics.listBottom,
            ),
            itemCount: attempts.length + 1 + (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ChapterCauseHeader(
                  attempts: attempts,
                  repository: widget.attempts,
                  cards: widget.cards,
                  loadSeed: widget.seedLoader,
                );
              }
              if (index == attempts.length + 1) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton(
                    key: const ValueKey('attempt-load-more'),
                    onPressed: _loadMore,
                    child: const Text('Load more'),
                  ),
                );
              }
              return _AttemptCard(
                summary: attempts[index - 1],
                attempts: widget.attempts,
                cards: widget.cards,
                titles: _titles,
              );
            },
          );
        },
      ),
    );
  }
}

/// Where marks go across every saved attempt, by chapter and cause.
///
/// Reads only recorded data (graded results and the causes on linked Vault
/// cards); hidden when there is nothing to aggregate.
class _ChapterCauseHeader extends StatefulWidget {
  const _ChapterCauseHeader({
    required this.attempts,
    required this.repository,
    required this.cards,
    required this.loadSeed,
  });

  /// The loaded page: only its ids matter here, as the trigger to reload the
  /// bounded full rows the insight aggregates.
  final List<AttemptSummary> attempts;
  final AttemptRepository repository;
  final CardRepository cards;
  final SyllabusSeedLoader loadSeed;

  @override
  State<_ChapterCauseHeader> createState() => _ChapterCauseHeaderState();
}

class _ChapterCauseHeaderState extends State<_ChapterCauseHeader> {
  late Future<(SyllabusSeed, List<CardRow>, List<AttemptRow>)> _data;

  /// Last computed insight, reused until the attempts or cards change: it
  /// json-decodes every attempt's results and used to re-run on every build
  /// of the card (each history stream emission).
  List<ChapterCauseStat>? _stats;
  List<AttemptRow>? _statsAttempts;
  List<CardRow>? _statsCards;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  @override
  void didUpdateWidget(covariant _ChapterCauseHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.attempts.map((attempt) => attempt.id).join(',');
    final newIds = widget.attempts.map((attempt) => attempt.id).join(',');
    if (oldIds != newIds) {
      // A new attempt was added or deleted: the stored insight is stale and
      // the bounded full rows must be read again.
      _stats = null;
      _data = _load();
    }
  }

  Future<(SyllabusSeed, List<CardRow>, List<AttemptRow>)> _load() async {
    final seed = await widget.loadSeed();
    final cards = await widget.cards.allCards();
    final rows = await widget.repository.recentAttempts(
      limit: _insightAttemptLimit,
    );
    return (seed, cards, rows);
  }

  List<ChapterCauseStat> _insightFor(
    List<CardRow> cards,
    List<AttemptRow> rows,
  ) {
    final cached = _stats;
    if (cached != null &&
        identical(_statsAttempts, rows) &&
        identical(_statsCards, cards)) {
      return cached;
    }
    final stats = summarizeChapterCauses(rows, cards);
    _stats = stats;
    _statsAttempts = rows;
    _statsCards = cards;
    return stats;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FutureBuilder<(SyllabusSeed, List<CardRow>, List<AttemptRow>)>(
      future: _data,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox.shrink();
        final stats = _insightFor(data.$2, data.$3);
        if (stats.isEmpty) return const SizedBox.shrink();
        final titles = <String, String>{
          for (final item in data.$1.items) item.id: item.title,
        };
        return Card(
          key: const ValueKey('attempt-insights'),
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Where marks go', style: theme.textTheme.titleMedium),
                Text(
                  data.$3.length < _insightAttemptLimit
                      ? 'Across every saved attempt on this device.'
                      : 'Across your latest $_insightAttemptLimit saved '
                            'attempts.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final stat in stats.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titles[stat.syllabusItemId] ??
                                    stat.syllabusItemId,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (stat.causes.isNotEmpty)
                                Text(
                                  [
                                    for (final entry
                                        in (stat.causes.entries.toList()..sort(
                                          (a, b) => b.value.compareTo(a.value),
                                        )))
                                      '${entry.key} ${entry.value}',
                                  ].join(' · '),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '-${stat.lostMarks} marks',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AttemptCard extends StatefulWidget {
  const _AttemptCard({
    required this.summary,
    required this.attempts,
    required this.cards,
    this.titles = const <String, String>{},
  });

  final AttemptSummary summary;
  final AttemptRepository attempts;
  final CardRepository cards;
  final Map<String, String> titles;

  @override
  State<_AttemptCard> createState() => _AttemptCardState();
}

class _AttemptCardState extends State<_AttemptCard> {
  /// The full row, loaded once when the card is first opened: the list
  /// stream carries no result payloads.
  Future<AttemptRow?>? _full;

  int get _id => widget.summary.id;

  void _onExpansionChanged(bool open) {
    if (!open) return;
    setState(() {
      _full ??= widget.attempts.attemptById(_id);
    });
  }

  OmrResult? _resultOf(AttemptRow attempt) {
    final raw = attempt.resultsJson;
    if (raw == null) return null;
    try {
      return OmrResult.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return null;
    }
  }

  String get _score {
    final raw = widget.summary.rawScore;
    return raw == null ? '-' : raw.round().toString();
  }

  /// The tallies of a `quick-log` attempt (null for OMR/JEE rows).
  QuickLog? _quickLogOf(AttemptRow attempt) {
    if (attempt.kind != 'quick-log') return null;
    final raw = attempt.summaryJson;
    if (raw == null) return null;
    final parsed = QuickLogParser.parse(
      raw,
      knownSyllabusIds: const <String>{},
    );
    return parsed.log;
  }

  static String _formatDate(DateTime when) {
    String two(int value) => value.toString().padLeft(2, '0');
    final local = when.toLocal();
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = widget.summary;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey('attempt-${summary.id}'),
        onExpansionChanged: _onExpansionChanged,
        leading: Icon(
          summary.kind == 'quick-log' ? Icons.edit_note : Icons.history,
        ),
        title: Text(
          summary.kind == 'quick-log'
              ? 'Quick log'
              : '$_score / ${summary.maxScore.round()}',
        ),
        subtitle: Text(
          '${summary.sourceLabel} · ${summary.sittingLabel}\n'
          '${_formatDate(summary.finishedAt ?? summary.createdAt)}',
        ),
        children: [
          FutureBuilder<AttemptRow?>(
            future: _full,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const ListTile(
                  key: ValueKey('attempt-loading'),
                  title: Text('Loading attempt…'),
                );
              }
              final attempt = snapshot.data;
              if (attempt == null) {
                return const ListTile(
                  key: ValueKey('attempt-load-failed'),
                  title: Text('This attempt could not be loaded.'),
                );
              }
              return Column(children: _details(context, theme, attempt));
            },
          ),
          const Divider(height: 1),
          ListTile(
            key: ValueKey('attempt-${summary.id}-delete'),
            leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            title: Text(
              'Delete this attempt',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }

  /// The expanded content of one attempt, built from its lazily loaded row.
  List<Widget> _details(
    BuildContext context,
    ThemeData theme,
    AttemptRow attempt,
  ) {
    final result = _resultOf(attempt);
    final quickLog = _quickLogOf(attempt);
    final wrong =
        result?.perQuestion.where((q) => q.correct == false).toList() ??
        const <QuestionResult>[];
    if (quickLog != null) {
      return <Widget>[
        for (final row in quickLog.rows)
          ListTile(
            key: ValueKey('attempt-${attempt.id}-quick-${row.syllabusItemId}'),
            dense: true,
            leading: const Icon(Icons.school_outlined),
            title: Text(
              widget.titles[row.syllabusItemId] ?? row.syllabusItemId,
            ),
            subtitle: Text(
              'Attempted ${row.attempted} · Correct ${row.correct} · '
              'Wrong ${row.wrong}',
            ),
            trailing: row.causeCounts.isEmpty
                ? null
                : Text(
                    (row.causeCounts.entries.toList()
                          ..sort((a, b) => a.key.compareTo(b.key)))
                        .map((e) => '${e.key}${e.value}')
                        .join(' '),
                  ),
          ),
      ];
    }
    if (result == null) {
      return const <Widget>[
        ListTile(title: Text('No per-question data saved for this attempt.')),
      ];
    }
    if (wrong.isEmpty) {
      return const <Widget>[
        ListTile(title: Text('No wrong answers in this attempt.')),
      ];
    }
    return <Widget>[
      for (final question in wrong)
        ListTile(
          key: ValueKey('attempt-${attempt.id}-wrong-${question.index}'),
          dense: true,
          leading: Icon(Icons.close, color: theme.colorScheme.error),
          title: Text(_wrongAnswerLine(question)),
          subtitle: question.syllabusItemId.isEmpty
              ? null
              : Text(
                  widget.titles[question.syllabusItemId] ??
                      question.syllabusItemId,
                ),
          trailing: IconButton(
            key: ValueKey('attempt-${attempt.id}-add-${question.index}'),
            tooltip: 'Add to Vault',
            icon: const Icon(Icons.playlist_add),
            onPressed: () =>
                addWrongAnswerToVault(context, widget.cards, attempt, question),
          ),
        ),
    ];
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this attempt?'),
        content: const Text(
          'The score and per-question data are removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: ValueKey('attempt-$_id-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await widget.attempts.deleteAttempt(_id);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete the attempt: $error')),
      );
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Attempt deleted')));
  }
}
