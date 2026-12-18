/// JEE (Main) CBT attempt shell (M5b).
///
/// 75 questions (60 MCQ Section A + 15 integer Section B) over the same
/// pure-Dart grading engine, timer and result view as the NEET OMR (M5a):
///
/// - +4 correct / -1 wrong / 0 unattempted in **both** sections, including
///   numericals (research/02 §2.2 `[J25][J27]`).
/// - Section B answers are typed on an on-screen numeric keypad, not bubbled
///   (research/02 §2.2 and §5 `[J25]`); no device keyboard is used.
/// - Dropped questions award +4 to every candidate whatever they entered
///   (FEATURE_SET §3-A6, 02§1.2; JEE Section-B dropped rule J27 §2.4.2).
///
/// Subject awareness is derived from the syllabus seed id prefix
/// (`phy-` / `chem-` / `math-`) because that is the only reliable subject
/// encoding in an imported paper. A paper without those prefixes shows
/// "General" instead of guessing; question/section is always derived from the
/// payload (options present = Section A MCQ, no options = Section B integer).
library;

import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../../data/repositories/question_repository.dart';
import 'mock_mastery.dart';
import '../../core/lifecycle/draft_lifecycle_flush.dart';
import '../../data/repositories/study_repository.dart';
import 'attempt_history_screen.dart';
import 'attempt_submit.dart';
import '../common/feature_colors.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import 'numeric_entry.dart';
import 'attempt_draft.dart';
import 'attempt_draft_autosave.dart';
import 'attempt_mutations.dart';
import 'jee_palette_card.dart';
import '../syllabus/syllabus_seed_loader.dart';
import 'omr_engine.dart';
import 'attempt_timer_header.dart';
import 'omr_mode.dart';
import 'omr_result_view.dart';
import 'omr_timer.dart';

/// The JEE CBT sitting for one imported `jee-main` paper.
///
/// [tickInterval] drives the one-second clock repaint; `Duration.zero`
/// disables the timer so widget tests can use `pumpAndSettle`.
class JeeCbtScreen extends StatefulWidget {
  const JeeCbtScreen({
    super.key,
    required this.paper,
    required this.attempts,
    required this.settings,
    this.questions,
    this.cards,
    this.seedLoader,
    this.tickInterval = const Duration(seconds: 1),
  });

  final PaperImport paper;
  final AttemptRepository attempts;
  final SettingsRepository settings;

  /// Wrong answers can be sent to the Vault (same action as the NEET
  /// result); null hides it.
  final CardRepository? cards;

  /// Bank repository: when present, the graded attempt folds into chapter
  /// mastery (same rule as the OMR attempt).
  final QuestionRepository? questions;

  /// Syllabus loader for chapter titles in the result breakdown; null keeps
  /// the raw ids.
  final SyllabusSeedLoader? seedLoader;
  final Duration tickInterval;

  @override
  State<JeeCbtScreen> createState() => _JeeCbtScreenState();
}

class _JeeCbtScreenState extends State<JeeCbtScreen>
    with DraftLifecycleFlush<JeeCbtScreen>, AttemptDraftAutosave<JeeCbtScreen> {
  late final List<PaperQuestion> _questions;
  late OmrTimer _timer;
  late DateTime _startedAt;

  final Map<int, Answer> _answers = <int, Answer>{};
  final Map<int, NumericEntry> _numeric = <int, NumericEntry>{};
  final Set<int> _visited = <int>{};
  int _index = 0;
  bool _submitted = false;
  OmrResult? _result;
  String? _saveError;
  bool _draftSaved = true;
  int? _savedAttemptId;

  Timer? _ticker;

  /// One-time warning after a failed draft write.
  bool _draftFailureShown = false;

  late final SettingsRepository _settings;

  /// Draft key is per paper: a different paper never resumes this one.
  String get _draftKey => 'jee.draft.${widget.paper.paperId}';

  @override
  void initState() {
    super.initState();
    _questions = widget.paper.questions;
    _startedAt = DateTime.now().toUtc();
    _timer = _buildTimer();
    // The exam window opens with the attempt (R2-5): no separate pre-exam
    // formality step exists in this flow.
    _timer.startWindow();
    _timer.start();
    if (_questions.isNotEmpty) {
      _timer.enterQuestion(0);
      _visited.add(0);
    }
    _startTicker();
    _settings = widget.settings;
    final seedLoader = widget.seedLoader;
    if (seedLoader != null) unawaited(_loadChapterTitles(seedLoader));
    unawaited(_offerResume());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    cancelDraftSave();
    // Best effort: keep the last change made inside the debounce window.
    unawaited(flushDraft());
    super.dispose();
  }

  OmrTimer _buildTimer() {
    final windowMin = widget.paper.windowMin;
    return OmrTimer(
      answeringDuration: Duration(minutes: widget.paper.durationMin),
      windowDuration: windowMin == null ? null : Duration(minutes: windowMin),
    );
  }

  /// Syllabus id -> title for the result breakdown; empty keeps the ids.
  Map<String, String> _chapterTitles = const <String, String>{};

  Future<void> _loadChapterTitles(SyllabusSeedLoader loader) async {
    try {
      final seed = await loader();
      if (!mounted) return;
      setState(() {
        _chapterTitles = <String, String>{
          for (final item in seed.items) item.id: item.title,
        };
      });
    } catch (_) {
      // The breakdown falls back to the ids.
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    if (widget.tickInterval <= Duration.zero) return;
    _ticker = Timer.periodic(widget.tickInterval, (_) {
      if (!mounted || _result != null) return;
      if (_timer.isExpired) {
        unawaited(_finishAttempt());
        return;
      }
      setState(() {});
    });
  }

  bool _isNumeric(int index) => _questions[index].type == QuestionType.numeric;

  @override
  bool get draftWritable => !_submitted && _result == null;

  @override
  Future<bool> writeDraft() async {
    final draft = AttemptDraft(
      paperId: widget.paper.paperId,
      index: _index,
      startedAt: _startedAt,
      savedAt: DateTime.now().toUtc(),
      remainingMs: _timer.remaining.inMilliseconds,
      windowMs: _timer.windowDuration == null
          ? null
          : _timer.windowRemaining.inMilliseconds,
      answers: AttemptDraft.encodeAnswers(_answers),
      visited: _visited.toList()..sort(),
      numeric: <int, String>{
        for (final entry in _numeric.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.text,
      },
      timeSpentMs: _timeSpentMs(),
      paperFingerprint: paperContentFingerprint(widget.paper),
    );
    try {
      await _settings.setJson(_draftKey, jsonEncode(draft.toJson()));
      return true;
    } catch (_) {
      // A failed draft write must never interrupt the attempt, but the
      // student should hear once that a crash would lose the answers
      // (round 31 panel: a full disk was silent).
      if (!_draftFailureShown && mounted) {
        _draftFailureShown = true;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              'Autosave failed: your answers may not survive a crash or '
              'closing the app.',
            ),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _clearDraft() async {
    cancelDraftSave();
    try {
      await _settings.removeJson(_draftKey);
    } catch (_) {
      // Best effort.
    }
  }

  Future<void> _offerResume() => offerStoredDraft(
    read: () => AttemptDraft.read(_settings, _draftKey),
    // Content, not just the id: an edited paper under the same id must not
    // restore its old answers by index onto different questions.
    matches: (draft) => draft.belongsTo(widget.paper),
    dialogPrefix: 'jee',
    apply: _applyDraft,
    clear: _clearDraft,
  );

  void _applyDraft(AttemptDraft draft) {
    final restored = draft.decodeAnswers(_questions.length);
    final numeric = <int, NumericEntry>{};
    for (final entry in draft.numeric.entries) {
      var rebuilt = NumericEntry.empty;
      for (final char in entry.value.split('')) {
        final digit = int.tryParse(char);
        if (digit == null) break;
        rebuilt = rebuilt.appendDigit(digit);
      }
      if (rebuilt.isNotEmpty) numeric[entry.key] = rebuilt;
    }
    final index = draft.index.clamp(
      0,
      _questions.isEmpty ? 0 : _questions.length - 1,
    );
    setState(() {
      _answers
        ..clear()
        ..addAll(restored);
      _numeric
        ..clear()
        ..addAll(numeric);
      _visited
        ..clear()
        ..addAll(draft.visited)
        ..add(index);
      _index = index;
      _startedAt = draft.startedAt;
    });
    final remainingMs = draft.remainingMs;
    if (remainingMs == null) return;
    // Dead time is debited from both clocks: a kill is not a free pause.
    final deadMs = draft.deadMs;
    final resumeMs = remainingMs - deadMs;
    final windowMs = draft.windowMs;
    final resumeWindow = windowMs == null ? null : windowMs - deadMs;
    _timer = OmrTimer(
      answeringDuration: Duration(milliseconds: resumeMs < 0 ? 0 : resumeMs),
      windowDuration: resumeWindow == null
          ? null
          : Duration(milliseconds: resumeWindow < 0 ? 0 : resumeWindow),
    );
    _timer.start();
    _timer.restoreQuestionTime(<int, Duration>{
      for (final entry in draft.timeSpentMs.entries)
        entry.key: Duration(milliseconds: entry.value),
    });
    _timer.enterQuestion(_index);
    _startTicker();
  }

  /// Per-question time in milliseconds, persisted with the draft and result.
  Map<int, int> _timeSpentMs() => <int, int>{
    for (final entry in _timer.snapshotTimeSpent().entries)
      entry.key: entry.value.inMilliseconds,
  };

  void _goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    _timer.enterQuestion(index);
    setState(() {
      _index = index;
      _visited.add(index);
    });
    scheduleDraftSave();
  }

  void _selectOption(int option) {
    AttemptMutations.selectOption(
      _answers,
      _index,
      option,
      multi: _questions[_index].isMultiKey,
    );
    scheduleDraftSave();
    setState(() {});
  }

  void _enterDigit(int digit) {
    final entry = (_numeric[_index] ?? NumericEntry.empty).appendDigit(digit);
    _numeric[_index] = entry;
    _applyNumeric(entry);
  }

  void _backspace() {
    final entry = (_numeric[_index] ?? NumericEntry.empty).backspace();
    _numeric[_index] = entry;
    _applyNumeric(entry);
  }

  void _clearNumeric() {
    _numeric[_index] = NumericEntry.empty;
    _applyNumeric(NumericEntry.empty);
  }

  /// Mirrors the keypad text into the answer sheet. An empty entry keeps a
  /// review flag (NTA clears the value, not the mark) and otherwise removes
  /// the answer.
  void _applyNumeric(NumericEntry entry) {
    final value = entry.value;
    final current = _answers[_index];
    final marked = current?.isMarkedForReview ?? false;
    if (value == null) {
      if (marked) {
        _answers[_index] = const Answer.markedForReview();
      } else {
        _answers.remove(_index);
      }
    } else {
      _answers[_index] = marked
          ? Answer.markedForReview(option: value)
          : Answer.numeric(value);
    }
    scheduleDraftSave();
    setState(() {});
  }

  void _clearAnswer() {
    if (_answers[_index] == null) return;
    if (_isNumeric(_index)) {
      _numeric[_index] = NumericEntry.empty;
    }
    AttemptMutations.clearAnswer(_answers, _index);
    scheduleDraftSave();
    setState(() {});
  }

  void _toggleMark() {
    final unmarking = _answers[_index]?.isMarkedForReview ?? false;
    AttemptMutations.toggleMark(_answers, _index);
    final option = _answers[_index]?.option;
    // Unmarking a numeric answer must restore its numeric type, which the
    // shared algebra cannot know about.
    if (unmarking && option != null && _isNumeric(_index)) {
      _answers[_index] = Answer.numeric(option);
    }
    scheduleDraftSave();
    setState(() {});
  }

  Future<void> _confirmSubmit() async {
    if (_submitted) return;
    final answered = AnswerSheet(_answers).answeredCount;
    final total = _questions.length;
    final confirmed = await confirmAttemptSubmit(
      context,
      title: 'Submit JEE CBT attempt?',
      message:
          'You answered $answered of $total questions. Section A and '
          'Section B both score +4 correct / −1 wrong; unanswered score 0.',
      confirmKey: const ValueKey('jee-submit-confirm'),
    );
    if (confirmed) await _finishAttempt();
  }

  Future<void> _finishAttempt() async {
    if (_submitted) return;
    _submitted = true;
    _ticker?.cancel();
    _ticker = null;
    _timer.finish();

    final result = grade(
      widget.paper,
      AnswerSheet(_answers),
      timeSpentMs: _timeSpentMs(),
    );
    final now = DateTime.now().toUtc();
    int? savedAttemptId;
    final save = await commitDraftAndSave(() async {
      savedAttemptId = await widget.attempts.insertAttempt(
        examConfig: widget.paper.examConfig,
        sourceLabel: widget.paper.sourceLabel,
        sittingLabel: widget.paper.sittingLabel,
        kind: 'in-app',
        durationMin: widget.paper.durationMin,
        windowMin: widget.paper.windowMin,
        startedAt: _startedAt,
        finishedAt: now,
        rawScore: result.rawScore.toDouble(),
        maxScore: result.maxScore.toDouble(),
        resultsJson: jsonEncode(result.toJson()),
        createdAt: now,
        // The draft is deleted in the same transaction as the insert: a kill
        // can no longer leave a resumable duplicate (round 25/33 panel).
        clearDraftKey: _draftKey,
      );
    });

    if (save.error == null && widget.questions != null) {
      try {
        // One transaction for every chapter: a mock spans dozens of them.
        await widget.questions!.recordTopicOutcomes([
          for (final outcome in chapterOutcomes(result.perQuestion))
            (
              topicKey: outcome.chapterId,
              score: outcome.total == 0 ? 0 : outcome.correct / outcome.total,
              // No per-question difficulty is stored on an attempt row.
              difficulty: 3,
              correct: outcome.correct * 2 >= outcome.total,
            ),
        ], now: now);
      } catch (_) {
        // Best effort: the attempt is saved and mastery can be rebuilt.
      }
    }

    if (!mounted) return;
    setState(() {
      _result = result;
      _saveError = save.error;
      _draftSaved = save.draftSaved;
      _savedAttemptId = savedAttemptId;
    });
  }

  void _reattempt() {
    setState(() {
      _answers.clear();
      _numeric.clear();
      _visited.clear();
      _index = 0;
      _result = null;
      _saveError = null;
      _draftSaved = true;
      _savedAttemptId = null;
      _submitted = false;
      _startedAt = DateTime.now().toUtc();
      _timer = _buildTimer();
      _timer.start();
      if (_questions.isNotEmpty) {
        _timer.enterQuestion(0);
        _visited.add(0);
      }
    });
    discardPendingDraft();
    _startTicker();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: const Text('JEE (Main) CBT'),
        actions: [
          if (result == null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                key: const ValueKey('jee-submit'),
                onPressed: _confirmSubmit,
                child: const Text('Submit'),
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        key: const ValueKey('jee-attempt-result-switcher'),
        duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
        switchInCurve: MotionTokens.swapInCurve,
        switchOutCurve: MotionTokens.swapOutCurve,
        child: result == null
            ? KeyedSubtree(
                key: const ValueKey('jee-attempt'),
                child: _attemptBody(context),
              )
            : KeyedSubtree(
                key: const ValueKey('jee-result'),
                child: OmrResultView(
                  result: result,
                  paper: widget.paper,
                  mode: OmrMode.full,
                  chapterTitles: _chapterTitles,
                  showPerQuestionReview: true,
                  timeSpent: _timer.snapshotTimeSpent(),
                  saveError: _saveError,
                  draftSaved: _draftSaved,
                  onReattempt: _reattempt,
                  onDone: () => Navigator.of(context).maybePop(),
                  onAddWrongAnswersToVault:
                      _savedAttemptId == null || widget.cards == null
                      ? null
                      : (wrong) => addWrongAnswersToVault(
                          context,
                          widget.cards!,
                          _savedAttemptId!,
                          wrong,
                        ),
                ),
              ),
      ),
    );
  }

  Widget _attemptBody(BuildContext context) {
    if (_questions.isEmpty) {
      return const Center(child: Text('This paper has no questions.'));
    }
    return Column(
      children: [
        _timerHeader(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              FeatureMetrics.pageHorizontal,
              FeatureMetrics.controlGap,
              FeatureMetrics.pageHorizontal,
              FeatureMetrics.pageHorizontal,
            ),
            children: [
              // Question first: on a phone the 75-button palette alone is
              // taller than the viewport, and the question must never be
              // below the fold.
              AnimatedSwitcher(
                key: const ValueKey('jee-question-switcher'),
                duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
                switchInCurve: MotionTokens.swapInCurve,
                switchOutCurve: MotionTokens.swapOutCurve,
                child: KeyedSubtree(
                  key: ValueKey('jee-question-$_index'),
                  child: _questionCard(context, _index),
                ),
              ),
              const SizedBox(height: FeatureMetrics.omrSectionGap),
              JeePaletteCard(
                questions: _questions,
                answers: _answers,
                currentIndex: _index,
                visited: _visited,
                onGoTo: _goTo,
              ),
            ],
          ),
        ),
        _bottomBar(),
      ],
    );
  }

  Widget _questionCard(BuildContext context, int index) {
    final theme = Theme.of(context);
    final question = _questions[index];
    final answer = _answers[index];
    final options = question.options ?? const <String>[];
    final numeric = question.type == QuestionType.numeric;
    final marked = answer?.isMarkedForReview ?? false;
    final subject = jeeSubjectFor(question.syllabusItemId);
    final stem = question.stemText?.trim() ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Question ${index + 1} of ${_questions.length}',
                  style: theme.textTheme.labelLarge,
                ),
                const Spacer(),
                if (marked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(
                        FeatureMetrics.omrRadius,
                      ),
                    ),
                    child: Text(
                      'Marked for review',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            Wrap(
              spacing: FeatureMetrics.omrOptionGap,
              runSpacing: 4,
              children: [
                Chip(
                  key: const ValueKey('jee-subject-chip'),
                  label: Text(subject.label),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  key: const ValueKey('jee-section-chip'),
                  label: Text(
                    numeric ? 'Section B · Integer' : 'Section A · MCQ',
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: FeatureMetrics.omrSectionGap),
            Text(
              stem.isEmpty
                  ? 'Question ${index + 1} (no stem text in this imported paper)'
                  : stem,
              key: const ValueKey('jee-stem'),
              // Same hierarchy rule as the NEET OMR card: 16 sp stem one
              // weight step above the 16 sp bodyLarge option labels, so the
              // question out-ranks its answers without a size change or a
              // reflow of the option rows.
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (question.imageAsset != null) ...[
              const SizedBox(height: FeatureMetrics.controlGap),
              Semantics(
                label: question.imageAlt ?? question.imageCaption ?? 'Diagram',
                image: true,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
                  child: Image.asset(
                    question.imageAsset!,
                    key: const ValueKey('jee-diagram'),
                    fit: BoxFit.contain,
                    semanticLabel: question.imageAlt,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              if (question.imageCaption != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    question.imageCaption!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: FeatureMetrics.pageGap),
            if (numeric)
              _numericPanel(context, index)
            else
              ..._optionTiles(context, index, options, answer),
            const SizedBox(height: FeatureMetrics.controlGap),
            Wrap(
              spacing: FeatureMetrics.omrOptionGap,
              runSpacing: FeatureMetrics.omrOptionGap,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('jee-clear'),
                  onPressed: answer == null ? null : _clearAnswer,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, FeatureMetrics.controlHeight),
                  ),
                  icon: const Icon(Icons.backspace_outlined),
                  label: const Text('Clear'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('jee-mark'),
                  onPressed: _toggleMark,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, FeatureMetrics.controlHeight),
                  ),
                  icon: Icon(marked ? Icons.flag : Icons.flag_outlined),
                  label: Text(marked ? 'Unmark' : 'Mark for review'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _timerHeader(BuildContext context) {
    // One shared header with the NEET OMR shell (r89 code-structure): only
    // the widget keys differ, and the shared layout is the scale-safe one.
    return AttemptTimerHeader(
      timer: _timer,
      mode: OmrMode.full,
      headerKey: const ValueKey('jee-timer-header'),
      clockKey: const ValueKey('jee-timer'),
    );
  }

  List<Widget> _optionTiles(
    BuildContext context,
    int index,
    List<String> options,
    Answer? answer,
  ) {
    final tiles = <Widget>[];
    for (var option = 0; option < options.length; option++) {
      tiles.add(
        _optionTile(
          context,
          index,
          option,
          options[option],
          selected: answer?.selectedOptions.contains(option) ?? false,
        ),
      );
      // Gap BETWEEN rows only, matching the NEET screen: a trailing gap
      // stacked with the footer gap below.
      if (option < options.length - 1) {
        tiles.add(const SizedBox(height: FeatureMetrics.omrOptionGap));
      }
    }
    return tiles;
  }

  Widget _optionTile(
    BuildContext context,
    int index,
    int option,
    String text, {
    required bool selected,
  }) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: MotionTokens.durationOf(context, MotionTokens.selection),
      curve: MotionTokens.standard,
      decoration: BoxDecoration(
        color: selected
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          // The chosen option is marked by its fill; expose the same state to
          // assistive tech instead of leaving it colour-only.
          selected: selected,
          child: InkWell(
            key: ValueKey('jee-option-$index-$option'),
            onTap: () => _selectOption(option),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FeatureMetrics.omrOptionRowHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FeatureMetrics.omrOptionPaddingH,
                  vertical: FeatureMetrics.omrOptionPaddingV,
                ),
                child: Row(
                  children: [
                    Container(
                      // Round-55: same 2 px scheme.outline ring as the NEET
                      // option avatar, so the letter disc is bounded by the
                      // control outline instead of relying on its fill step.
                      key: ValueKey('jee-option-avatar-ring-$index-$option'),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.outline,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surface,
                        child: Text(
                          String.fromCharCode(65 + option),
                          style: TextStyle(
                            color: selected
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: FeatureMetrics.omrSectionGap),
                    Expanded(
                      child: Text(
                        text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          // Unselected tiles are the nested tone (dark
                          // onSurface is 9.43:1 there); selected tiles are
                          // primaryContainer, whose on-colour is
                          // onPrimaryContainer.
                          color: selected
                              ? theme.colorScheme.onPrimaryContainer
                              : foregroundOnSurfaceHighest(theme),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numericPanel(BuildContext context, int index) {
    final theme = Theme.of(context);
    final entry = _numeric[index] ?? NumericEntry.empty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: FeatureMetrics.pageHorizontal,
            vertical: FeatureMetrics.omrSectionGap,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outline),
            borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
          ),
          child: Text(
            entry.isEmpty ? 'Enter an integer with the keypad' : entry.text,
            key: const ValueKey('jee-numeric-value'),
            style: entry.isEmpty
                ? theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                : theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: FeatureMetrics.omrSectionGap),
        _keypad(),
      ],
    );
  }

  Widget _keypad() {
    const rows = <List<int>>[
      <int>[1, 2, 3],
      <int>[4, 5, 6],
      <int>[7, 8, 9],
    ];
    return Column(
      children: [
        for (final row in rows)
          Row(
            children: [
              for (final digit in row)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: _keypadButton(
                      key: ValueKey('jee-key-$digit'),
                      label: '$digit',
                      onTap: () => _enterDigit(digit),
                    ),
                  ),
                ),
            ],
          ),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _keypadButton(
                  key: const ValueKey('jee-key-0'),
                  label: '0',
                  onTap: () => _enterDigit(0),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _keypadButton(
                  key: const ValueKey('jee-key-backspace'),
                  label: '⌫',
                  onTap: _backspace,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _keypadButton(
                  key: const ValueKey('jee-key-clear'),
                  label: 'Clear',
                  onTap: _clearNumeric,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _keypadButton({
    required Key key,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton(
      key: key,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
      ),
      child: Text(label),
    );
  }

  Widget _bottomBar() {
    final isFirst = _index == 0;
    final isLast = _index == _questions.length - 1;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.controlGap,
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.omrBottomBarBottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('jee-prev'),
                onPressed: isFirst ? null : () => _goTo(_index - 1),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, FeatureMetrics.controlHeight),
                ),
                child: const Text('Previous'),
              ),
            ),
            const SizedBox(width: FeatureMetrics.omrBottomBarGap),
            Expanded(
              child: FilledButton(
                key: const ValueKey('jee-next'),
                onPressed: isLast ? null : () => _goTo(_index + 1),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, FeatureMetrics.controlHeight),
                ),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
