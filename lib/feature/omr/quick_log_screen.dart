/// Manual quick-log entry: per-chapter tallies for a mock sat elsewhere.
///
/// The domain model, parser and validator live in
/// `core/import/quick_log.dart`; this screen is the missing entry surface that
/// turns them into an [AttemptRow] with `kind == 'quick-log'` and the log in
/// `summaryJson`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart' show ExamConfigs;
import '../../core/lifecycle/draft_lifecycle_flush.dart';
import '../../core/import/quick_log.dart';
import '../../core/syllabus/syllabus_seed.dart';
import '../../data/repositories/study_repository.dart';
import '../../data/repositories/question_repository.dart';
import '../common/feature_metrics.dart';
import '../syllabus/syllabus_seed_loader.dart';

class QuickLogScreen extends StatefulWidget {
  const QuickLogScreen({
    super.key,
    required this.attempts,
    required this.settings,
    this.questions,
    this.seedLoader = loadSyllabusSeed,
  });

  final AttemptRepository attempts;

  /// Question bank used to fold the log into topic mastery (weak-topic
  /// practice). Null hides the folding (tests, older call sites).
  final QuestionRepository? questions;

  /// Stores the in-progress draft (see [_QuickLogScreenState.flushDraft]).
  final SettingsRepository settings;

  /// Chapter list for the row pickers; tests inject a file-based loader.
  final SyllabusSeedLoader seedLoader;

  /// Settings key of the in-progress log draft.
  static const String draftKey = 'quicklog.draft';

  @override
  State<QuickLogScreen> createState() => _QuickLogScreenState();
}

class _RowDraft {
  String? chapterId;
  int attempted = 0;
  int correct = 0;
  int wrong = 0;
  Map<String, int> causes = <String, int>{};
}

class _QuickLogScreenState extends State<QuickLogScreen>
    with DraftLifecycleFlush<QuickLogScreen> {
  final TextEditingController _source = TextEditingController();
  final TextEditingController _sitting = TextEditingController();
  String _examConfig = ExamConfigs.neet;
  final List<_RowDraft> _rows = <_RowDraft>[_RowDraft()];
  List<SyllabusItem> _chapters = const <SyllabusItem>[];
  bool _saving = false;

  /// True while the restore prompt is open (see [flushDraft]).
  bool _restorePromptPending = false;

  /// True when the restore prompt was dismissed without an answer. The
  /// stored draft is then the only copy of those tallies, so the empty form's
  /// dispose flush must not delete it.
  bool _draftRestoreDismissed = false;
  String? _error;
  Timer? _draftDebounce;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSeed());
  }

  @override
  void dispose() {
    _draftDebounce?.cancel();
    // Keep what was typed if the screen closes without saving.
    unawaited(flushDraft());
    _source.dispose();
    _sitting.dispose();
    super.dispose();
  }

  Map<String, Object?> _draftJson() => <String, Object?>{
    'source': _source.text,
    'sitting': _sitting.text,
    'exam_config': _examConfig,
    'rows': <Map<String, Object?>>[
      for (final row in _rows)
        <String, Object?>{
          'chapter': row.chapterId,
          'attempted': row.attempted,
          'correct': row.correct,
          'wrong': row.wrong,
          'causes': row.causes,
        },
    ],
  };

  bool get _hasDraftContent =>
      _source.text.trim().isNotEmpty ||
      _sitting.text.trim().isNotEmpty ||
      _rows.any(
        (row) =>
            row.chapterId != null ||
            row.attempted != 0 ||
            row.correct != 0 ||
            row.wrong != 0 ||
            row.causes.isNotEmpty,
      );

  /// Saves shortly after every edit, like the attempt screens: a low-memory
  /// kill or crash must not lose the latest tallies (round 34 panel).
  void _touch() {
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(flushDraft());
    });
  }

  /// Keeps the in-progress log across a background kill or a close without
  /// saving, so an incoming call cannot lose the tallies (round 31 panel).
  @override
  Future<void> flushDraft() async {
    // While the restore prompt is open the stored draft is the only copy:
    // this form is still empty, so the write below would delete it.
    if (_saving || _restorePromptPending) return;
    try {
      if (_draftRestoreDismissed && !_hasDraftContent) return;
      if (!_hasDraftContent) {
        await widget.settings.removeJson(QuickLogScreen.draftKey);
      } else {
        await widget.settings.setJson(
          QuickLogScreen.draftKey,
          jsonEncode(_draftJson()),
        );
      }
    } catch (_) {
      // Best effort: the form itself is unaffected.
    }
  }

  static int _count(Object? value) => value is int && value > 0 ? value : 0;

  /// Offers a stored draft back once the chapter list is known.
  Future<void> _restoreDraft() async {
    if (!mounted) return;
    Object? decoded;
    try {
      final raw = await widget.settings.getJson(QuickLogScreen.draftKey);
      if (raw == null) return;
      decoded = jsonDecode(raw);
    } catch (_) {
      return;
    }
    if (decoded is! Map<String, Object?> || !mounted) return;
    // A final local keeps its checked type into the closures below.
    final draft = decoded;
    _restorePromptPending = true;
    final restore = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore the unfinished quick log?'),
        content: const Text(
          'A quick log was left unsaved. Restoring brings back every tally '
          'exactly as it was.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('quicklog-draft-discard'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Discard'),
          ),
          FilledButton(
            key: const ValueKey('quicklog-draft-restore'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    _restorePromptPending = false;
    if (!mounted) return;
    if (restore == false) {
      // A dismissal is not a discard: only the explicit button deletes it.
      await widget.settings.removeJson(QuickLogScreen.draftKey);
      return;
    }
    if (restore == null) {
      _draftRestoreDismissed = true;
      return;
    }
    final known = _knownIds;
    final restoredRows = <_RowDraft>[];
    for (final entry in (draft['rows'] as List? ?? const <Object?>[])) {
      if (entry is! Map) continue;
      final chapter = entry['chapter'];
      var attempted = _count(entry['attempted']);
      var correct = _count(entry['correct']);
      var wrong = _count(entry['wrong']);
      if (correct + wrong > attempted) {
        // Keep the invariant the steppers enforce.
        attempted = correct + wrong;
      }
      final causes = <String, int>{};
      final storedCauses = entry['causes'];
      if (storedCauses is Map) {
        for (final cause in storedCauses.entries) {
          final code = cause.key;
          final value = _count(cause.value);
          if (code is String && CauseCodes.known.contains(code) && value > 0) {
            causes[code] = value;
          }
        }
        if (causes.values.fold<int>(0, (a, b) => a + b) > wrong) {
          causes.clear();
        }
      }
      restoredRows.add(
        _RowDraft()
          ..chapterId = known.contains(chapter) ? chapter as String : null
          ..attempted = attempted
          ..correct = correct
          ..wrong = wrong
          ..causes = causes,
      );
    }
    setState(() {
      _source.text = draft['source'] is String ? draft['source'] as String : '';
      _sitting.text = draft['sitting'] is String
          ? draft['sitting'] as String
          : '';
      final exam = draft['exam_config'];
      if (exam == ExamConfigs.neet || exam == ExamConfigs.jeeMain) {
        _examConfig = exam as String;
      }
      _rows
        ..clear()
        ..addAll(
          restoredRows.isEmpty ? <_RowDraft>[_RowDraft()] : restoredRows,
        );
    });
  }

  Future<void> _loadSeed() async {
    try {
      final seed = await widget.seedLoader();
      if (!mounted) return;
      setState(() {
        // Every syllabus item, not only the 'chapter' kind: Chemistry is
        // stored as unit-items and Maths as topics, and the old filter left
        // them un-talliable (round 36 panel).
        _chapters = seed.items.toList(growable: false)
          ..sort((a, b) {
            final bySubject = a.subject.compareTo(b.subject);
            return bySubject != 0 ? bySubject : a.title.compareTo(b.title);
          });
      });
      await _restoreDraft();
    } catch (_) {
      // Without a seed the chapter picker is empty and the save error says so.
    }
  }

  Set<String> get _knownIds => {for (final item in _chapters) item.id};

  Future<void> _save() async {
    if (_saving) return;
    final rows = <QuickLogRow>[];
    for (final draft in _rows) {
      if (draft.chapterId == null) {
        setState(() => _error = 'Pick a chapter for every row.');
        return;
      }
      rows.add(
        QuickLogRow(
          syllabusItemId: draft.chapterId!,
          attempted: draft.attempted,
          correct: draft.correct,
          wrong: draft.wrong,
          causeCounts: Map<String, int>.unmodifiable(draft.causes),
        ),
      );
    }
    final log = QuickLog(
      sourceLabel: _source.text.trim(),
      sittingLabel: _sitting.text.trim(),
      examConfig: _examConfig,
      rows: rows,
    );
    final validation = QuickLogValidator.validate(
      log,
      knownSyllabusIds: _knownIds,
    );
    if (!validation.isValid) {
      setState(() {
        _error = 'Fix these first: ${validation.errors.toSet().join(', ')}';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final now = DateTime.now();
    // Standard +4 / -1 marks so the history row shows a meaningful score;
    // the quick log itself stores tallies, not per-question results.
    final rawScore =
        4 * rows.fold<int>(0, (sum, r) => sum + r.correct) -
        rows.fold<int>(0, (sum, r) => sum + r.wrong);
    final maxScore = 4 * rows.fold<int>(0, (sum, r) => sum + r.attempted);
    try {
      await widget.attempts.insertAttempt(
        examConfig: _examConfig,
        sourceLabel: log.sourceLabel,
        sittingLabel: log.sittingLabel,
        kind: 'quick-log',
        durationMin: 0,
        maxScore: maxScore.toDouble(),
        startedAt: now,
        createdAt: now,
        finishedAt: now,
        rawScore: rawScore.toDouble(),
        summaryJson: jsonEncode(log.toJson()),
        // The draft dies with the committed attempt, atomically: a kill
        // between the insert and a separate delete offered the saved log
        // back for restore and produced a duplicate attempt.
        clearDraftKey: QuickLogScreen.draftKey,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save: $error';
      });
      return;
    }
    // The log is an aggregate, not per-question results: fold each chapter row
    // into topic mastery so the weak-topic coach and targeted practice can use
    // a mock sat elsewhere. Best effort - the attempt is already saved and the
    // mastery can be rebuilt from it.
    final questions = widget.questions;
    if (questions != null) {
      for (final row in log.rows) {
        if (row.attempted == 0) continue;
        try {
          await questions.recordTopicOutcome(
            topicKey: row.syllabusItemId,
            score: row.correct / row.attempted,
            // The log carries tallies only: a middle difficulty is the fair
            // assumption for weighing the evidence.
            difficulty: 3,
            correct: row.wrong == 0,
            now: now,
          );
        } catch (_) {
          // Best effort.
        }
      }
    }
    if (!mounted) return;
    if (questions != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Saved. Weak chapters are now flagged in Practice.'),
        ),
      );
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _tagCauses(int index) async {
    final draft = _rows[index];
    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (context) =>
          _CauseDialog(initial: draft.causes, wrong: draft.wrong),
    );
    if (result == null) return;
    setState(() => draft.causes = result);
    _touch();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final helper = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Quick log')),
      body: ListView(
        padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
        children: [
          Text(
            'Tallies per chapter for a mock sat elsewhere: no per-question '
            'transcription, just attempted / correct / wrong and why.',
            style: helper,
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          TextField(
            key: const ValueKey('quick-log-source'),
            controller: _source,
            onChanged: (_) => _touch(),
            decoration: const InputDecoration(labelText: 'Source (coaching)'),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          TextField(
            key: const ValueKey('quick-log-sitting'),
            controller: _sitting,
            onChanged: (_) => _touch(),
            decoration: const InputDecoration(labelText: 'Sitting label'),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          SegmentedButton<String>(
            key: const ValueKey('quick-log-exam'),
            segments: const [
              ButtonSegment(value: ExamConfigs.neet, label: Text('NEET')),
              ButtonSegment(value: ExamConfigs.jeeMain, label: Text('JEE')),
            ],
            selected: {_examConfig},
            onSelectionChanged: (selection) {
              setState(() => _examConfig = selection.single);
              _touch();
            },
          ),
          const SizedBox(height: FeatureMetrics.pageGap),
          for (var index = 0; index < _rows.length; index++)
            _RowEditor(
              key: ValueKey('quick-row-$index'),
              index: index,
              draft: _rows[index],
              chapters: _chapters,
              onChanged: () {
                setState(() {});
                _touch();
              },
              onTagCauses: () => _tagCauses(index),
              onRemove: _rows.length == 1
                  ? null
                  : () {
                      setState(() => _rows.removeAt(index));
                      _touch();
                    },
            ),
          const SizedBox(height: FeatureMetrics.controlGap),
          OutlinedButton.icon(
            key: const ValueKey('quick-log-add-row'),
            onPressed: () {
              setState(() => _rows.add(_RowDraft()));
              _touch();
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add chapter row'),
          ),
          if (_error != null) ...[
            const SizedBox(height: FeatureMetrics.controlGap),
            Text(
              _error!,
              key: const ValueKey('quick-log-error'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: FeatureMetrics.pageGap),
          FilledButton.icon(
            key: const ValueKey('quick-log-save'),
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving…' : 'Save quick log'),
          ),
          const SizedBox(height: FeatureMetrics.pageGap),
        ],
      ),
    );
  }
}

class _RowEditor extends StatelessWidget {
  const _RowEditor({
    super.key,
    required this.index,
    required this.draft,
    required this.chapters,
    required this.onChanged,
    required this.onTagCauses,
    required this.onRemove,
  });

  final int index;
  final _RowDraft draft;
  final List<SyllabusItem> chapters;
  final VoidCallback onChanged;
  final VoidCallback onTagCauses;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final causeSum = draft.causes.values.fold<int>(0, (a, b) => a + b);
    return Card(
      margin: const EdgeInsets.only(bottom: FeatureMetrics.controlGap),
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Row ${index + 1}', style: theme.textTheme.labelLarge),
                const Spacer(),
                if (onRemove != null)
                  IconButton(
                    key: ValueKey('quick-row-$index-remove'),
                    tooltip: 'Remove row',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            DropdownButtonFormField<String>(
              key: ValueKey('quick-row-$index-chapter'),
              initialValue: draft.chapterId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Chapter'),
              items: [
                for (final chapter in chapters)
                  DropdownMenuItem(
                    value: chapter.id,
                    child: Text(
                      '${chapter.subject} · ${chapter.title}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) {
                draft.chapterId = value;
                onChanged();
              },
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            Row(
              children: [
                Expanded(
                  child: _CountField(
                    label: 'Attempted',
                    value: draft.attempted,
                    keyPrefix: 'quick-row-$index-attempted',
                    onChanged: (value) {
                      draft.attempted = value;
                      // Attempted is the field just edited, so it wins:
                      // clamp the tallies into it. Clamping only Wrong let
                      // Correct exceed Attempted, and Save then failed with
                      // a raw validator code.
                      if (draft.correct > value) draft.correct = value;
                      if (draft.correct + draft.wrong > value) {
                        draft.wrong = (value - draft.correct).clamp(0, value);
                      }
                      onChanged();
                    },
                  ),
                ),
                Expanded(
                  child: _CountField(
                    label: 'Correct',
                    value: draft.correct,
                    keyPrefix: 'quick-row-$index-correct',
                    onChanged: (value) {
                      draft.correct = value;
                      if (draft.correct + draft.wrong > draft.attempted) {
                        draft.attempted = draft.correct + draft.wrong;
                      }
                      onChanged();
                    },
                  ),
                ),
                Expanded(
                  child: _CountField(
                    label: 'Wrong',
                    value: draft.wrong,
                    keyPrefix: 'quick-row-$index-wrong',
                    onChanged: (value) {
                      draft.wrong = value;
                      if (draft.correct + draft.wrong > draft.attempted) {
                        draft.attempted = draft.correct + draft.wrong;
                      }
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
            if (draft.wrong > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: ValueKey('quick-row-$index-causes'),
                  onPressed: onTagCauses,
                  icon: const Icon(Icons.psychology_outlined),
                  label: Text('Causes · $causeSum/${draft.wrong} tagged'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountField extends StatelessWidget {
  const _CountField({
    required this.label,
    required this.value,
    required this.keyPrefix,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String keyPrefix;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              key: ValueKey('$keyPrefix-minus'),
              tooltip: 'Decrease $label',
              visualDensity: VisualDensity.compact,
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$value', key: ValueKey('$keyPrefix-value')),
            IconButton(
              key: ValueKey('$keyPrefix-plus'),
              tooltip: 'Increase $label',
              visualDensity: VisualDensity.compact,
              onPressed: () => onChanged(value + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}

/// Tags the A/R/W/S/T causes for one row's wrong answers.
class _CauseDialog extends StatefulWidget {
  const _CauseDialog({required this.initial, required this.wrong});

  final Map<String, int> initial;
  final int wrong;

  @override
  State<_CauseDialog> createState() => _CauseDialogState();
}

class _CauseDialogState extends State<_CauseDialog> {
  late final Map<String, int> _counts = <String, int>{
    for (final code in CauseCodes.known.toList()..sort()) code: 0,
    ...widget.initial,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sum = _counts.values.fold<int>(0, (a, b) => a + b);
    return AlertDialog(
      title: const Text('Why did they go wrong?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$sum of ${widget.wrong} wrong answers tagged',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final entry in _counts.entries)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${entry.key} · ${CauseCodes.labels[entry.key] ?? ''}',
                    ),
                  ),
                  IconButton(
                    key: ValueKey('cause-${entry.key}-minus'),
                    tooltip: 'Decrease cause ${entry.key}',
                    onPressed: entry.value > 0
                        ? () => setState(
                            () => _counts[entry.key] = entry.value - 1,
                          )
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${entry.value}'),
                  IconButton(
                    key: ValueKey('cause-${entry.key}-plus'),
                    tooltip: 'Increase cause ${entry.key}',
                    onPressed: sum >= widget.wrong
                        ? null
                        : () => setState(
                            () => _counts[entry.key] = entry.value + 1,
                          ),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('cause-save'),
          onPressed: () => Navigator.of(context).pop(
            Map<String, int>.of(_counts)..removeWhere((_, value) => value == 0),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
