/// Timed quick test: a short exam-style run with no per-question feedback.
///
/// Ten questions from the local bank, a countdown, free navigation and an
/// auto-submit at zero. The run is persisted as a [TestSessions] row and one
/// [QuestionAttempts] row per question at submit (so the coach can use it),
/// and ends in a reviewed result: score, per-question outcome, the correct
/// answer and the explanation.
///
/// Marking follows the app's OMR engine convention: +4 correct, -1 wrong,
/// 0 skipped. Design follows the same rules as the practice screen (theme
/// roles only, 48 dp controls, colour always paired with an icon and a word).
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../common/feature_colors.dart';

import '../../core/question/option_order.dart';

import '../../core/question/question.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';
import '../common/option_row.dart';
import '../common/motion.dart';
import '../omr/omr_timer.dart';
import 'matrix_input.dart';
import 'practice_session.dart';
import 'question_pack_loader.dart';
import 'quick_test_draft.dart';

/// Marks per outcome, matching the NEET/JEE Main single-correct scheme.
const int kQuickTestCorrectMarks = 4;
const int kQuickTestWrongMarks = -1;

/// One graded question of a finished run.
final class QuickTestResult {
  const QuickTestResult({
    required this.question,
    required this.submitted,
    required this.grade,
    required this.marks,
  });

  final Question question;
  final SubmittedAnswer submitted;
  final QuestionGrade grade;
  final int marks;
}

/// Timed short test over the question bank.
class QuickTestScreen extends StatefulWidget {
  const QuickTestScreen({
    super.key,
    required this.questions,
    this.loader,
    this.settings,
    this.questionCount = 10,
    this.duration = const Duration(minutes: 15),
    this.clock = DateTime.now,
    this.sessionSeed = 0,
    this.examFilter,
  });

  final QuestionRepository questions;
  final QuestionPackLoader? loader;

  /// Optional stamp store so an unchanged pack is not re-upserted on every
  /// mount; null loads every time (tests).
  final SettingsRepository? settings;
  final int questionCount;
  final Duration duration;

  /// Wall clock for the countdown; injectable so tests can advance time.
  final DateTime Function() clock;
  final int sessionSeed;

  /// Exam filter carried from Practice (NEET / JEE_MAIN / JEE_ADVANCED):
  /// a NEET student must not be served JEE Advanced items in a timed test.
  /// Null keeps the mixed-bank behaviour.
  final String? examFilter;

  @override
  State<QuickTestScreen> createState() => _QuickTestScreenState();
}

class _QuickTestScreenState extends State<QuickTestScreen> {
  late final QuestionPackLoader _loader;
  final TextEditingController _numeric = TextEditingController();
  final TextEditingController _text = TextEditingController();

  /// Selected option keys per question index (a set: multi-correct
  /// questions can never be fully answered with one key).
  final Map<int, Set<String>> _mcq = <int, Set<String>>{};
  final Map<int, String> _numericAnswers = <int, String>{};
  final Map<int, Map<String, Set<String>>> _matrix = {};

  /// Statement marks and typed text per question index.
  final Map<int, Map<String, bool>> _statements = <int, Map<String, bool>>{};
  final Map<int, String> _textAnswers = <int, String>{};

  /// Time actually spent per question, in ms. The sitting has one countdown,
  /// but each attempt row stores its own elapsed time (analytics and the
  /// mastery fold read it), so the clock accumulates when the index moves.
  final Map<int, int> _questionElapsedMs = <int, int>{};

  /// When the question on screen was reached; null until the session loads.
  DateTime? _questionStartedAt;
  Timer? _ticker;

  List<Question> _session = const <Question>[];
  List<QuickTestResult>? _results;
  String _sessionId = '';
  late DateTime _startedAt;
  int _index = 0;
  Duration _remaining = Duration.zero;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loader =
        widget.loader ??
        QuestionPackLoader(
          repository: widget.questions,
          settings: widget.settings,
        );
    _sessionId = 'quick-${DateTime.now().microsecondsSinceEpoch}';
    _load();
  }

  @override
  void dispose() {
    // Leaving the screen mid-sitting leaves a resumable draft (R3-16).
    unawaited(_saveDraft());
    _ticker?.cancel();
    _numeric.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _loader.load();
      // R3-16: an unfinished sitting is offered before a fresh sample.
      final resumed = await _offerResume();
      if (resumed) return;
      // A bounded random sample, filtered in SQL (same reason as Practice):
      // decoding the whole bank at a million questions is minutes of jank,
      // and the timed test needs at most questionCount of them. 20 per
      // question with a 400 floor keeps every subject reachable.
      final wanted = widget.questionCount * 20;
      final rows = await widget.questions.sampleQuestions(
        limit: wanted < 400 ? 400 : wanted,
        exams: widget.examFilter == null ? null : <String>{widget.examFilter!},
      );
      // Only an unreadable-everything bank is an error; one missing pack
      // with a readable one is an honest empty state.
      if (rows.isEmpty &&
          result.packErrors.length >= _loader.assetPaths.length) {
        throw StateError('question packs unavailable');
      }
      final session = selectPracticeQuestions(
        rows,
        count: widget.questionCount,
        seed: widget.sessionSeed,
      );
      if (!mounted) return;
      setState(() {
        _session = session;
        _index = 0;
        _remaining = widget.duration;
        _loading = false;
        _questionStartedAt = widget.clock();
        _mcq.clear();
        _numericAnswers.clear();
        _matrix.clear();
        _statements.clear();
        _textAnswers.clear();
        _text.clear();
        // The clock starts when the questions are on screen: pack-load time
        // must not be deducted from the student.
        _startedAt = widget.clock().toUtc();
      });
      if (session.isEmpty) return;
      await widget.questions.insertSession(
        TestSessionsCompanion.insert(
          id: _sessionId,
          mode: 'quick_test',
          exam: widget.examFilter ?? 'MIXED',
          configJson: Value(
            '{"count":${session.length},'
            '"durationMin":${widget.duration.inMinutes}}',
          ),
          questionIdsJson: Value(jsonEncode([for (final q in session) q.id])),
          state: const Value('running'),
          createdAt: DateTime.now().toUtc(),
          startedAt: Value(_startedAt),
        ),
      );
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _results != null) return;
        // Derived from wall time, not one second per tick: a throttled or
        // backgrounded isolate would otherwise let the shown time drift
        // behind reality and auto-submit late.
        final next = widget.duration - widget.clock().difference(_startedAt);
        setState(() => _remaining = next.isNegative ? Duration.zero : next);
        if (_remaining == Duration.zero) _submit(auto: true);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not start the test.';
      });
    }
  }

  /// Offers the stored draft back once (R3-16).
  ///
  /// Restore rebuilds the exact session from the stored question ids and
  /// keeps the clock honest (dead time is debited). Discard deletes it. A
  /// dismissed dialog keeps the draft for the next open. Returns whether a
  /// session was restored.
  Future<bool> _offerResume() async {
    final settings = widget.settings;
    if (settings == null) return false;
    QuickTestDraft? draft;
    try {
      draft = QuickTestDraft.parse(
        await settings.getJson(QuickTestDraft.storageKey),
      );
    } catch (_) {
      return false;
    }
    if (draft == null) return false;
    if (draft.isExpired) {
      try {
        await settings.removeJson(QuickTestDraft.storageKey);
      } catch (_) {
        // Cleanup is best-effort; the expired draft is ignored anyway.
      }
      return false;
    }
    if (!mounted) return false;
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resume the unfinished test?'),
        content: Text(
          'You left a test with '
          '${(draft!.liveRemainingMs / 60000).ceil()} minute(s) left. '
          'Resuming continues where you stopped; discarding starts fresh.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('quick-resume-discard'),
            onPressed: () => Navigator.of(context).pop('discard'),
            child: const Text('Discard'),
          ),
          FilledButton(
            key: const ValueKey('quick-resume-restore'),
            onPressed: () => Navigator.of(context).pop('restore'),
            child: const Text('Resume'),
          ),
        ],
      ),
    );
    if (choice == 'discard') {
      await settings.removeJson(QuickTestDraft.storageKey);
      return false;
    }
    if (choice != 'restore') return false;
    final restored = <Question>[];
    // Old index -> new index: a retired id is dropped, so answer maps keyed
    // by the old positions must be remapped or they attach to the wrong
    // questions (r89 panel).
    final remap = <int, int>{};
    for (var oldIndex = 0; oldIndex < draft.questionIds.length; oldIndex++) {
      final row = await widget.questions.getQuestion(
        draft.questionIds[oldIndex],
      );
      final question = row == null ? null : questionFromRow(row);
      if (question == null) continue;
      remap[oldIndex] = restored.length;
      restored.add(question);
    }
    // A pack change can retire ids: a partial session is still the same
    // sitting, but an empty one cannot be resumed.
    if (restored.isEmpty) {
      await settings.removeJson(QuickTestDraft.storageKey);
      return false;
    }
    if (!mounted) return false;
    setState(() {
      _session = restored;
      _sessionId = draft!.sessionId.isEmpty ? _sessionId : draft.sessionId;
      _index = (remap[draft.index] ?? restored.length - 1).clamp(
        0,
        restored.length - 1,
      );
      _mcq
        ..clear()
        ..addAll({
          for (final entry in draft.mcq.entries)
            if (remap.containsKey(entry.key))
              remap[entry.key]!: entry.value.toSet(),
        });
      _numericAnswers
        ..clear()
        ..addAll({
          for (final entry in draft.numeric.entries)
            if (remap.containsKey(entry.key)) remap[entry.key]!: entry.value,
        });
      _matrix
        ..clear()
        ..addAll({
          for (final entry in draft.matrix.entries)
            if (remap.containsKey(entry.key))
              remap[entry.key]!: {
                for (final row in entry.value.entries)
                  row.key: row.value.toSet(),
              },
        });
      _statements
        ..clear()
        ..addAll({
          for (final entry in draft.statements.entries)
            if (remap.containsKey(entry.key)) remap[entry.key]!: entry.value,
        });
      _textAnswers
        ..clear()
        ..addAll({
          for (final entry in draft.texts.entries)
            if (remap.containsKey(entry.key)) remap[entry.key]!: entry.value,
        });
      // Keep the remaining clock, not the wall clock: startedAt is shifted
      // so the countdown continues from liveRemainingMs.
      _remaining = Duration(milliseconds: draft.liveRemainingMs);
      _startedAt = widget.clock().toUtc().subtract(
        widget.duration - _remaining,
      );
      _loading = false;
      _questionStartedAt = widget.clock();
    });
    _numeric.text = _numericAnswers[_index] ?? '';
    _text.text = _textAnswers[_index] ?? '';
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _results != null) return;
      final next = widget.duration - widget.clock().difference(_startedAt);
      setState(() => _remaining = next.isNegative ? Duration.zero : next);
      if (_remaining == Duration.zero) _submit(auto: true);
    });
    return true;
  }

  /// Writes the current sitting to the draft slot (R3-16).
  Future<void> _saveDraft() async {
    final settings = widget.settings;
    if (settings == null || _results != null || _session.isEmpty) return;
    final draft = QuickTestDraft(
      sessionId: _sessionId,
      questionIds: [for (final q in _session) q.id],
      index: _index,
      mcq: {
        for (final entry in _mcq.entries)
          if (entry.value.isNotEmpty)
            entry.key:
                _session[entry.key].answer is OrderedAnswer
                      ? entry.value.toList()
                      : entry.value.toList()
                  ..sort(),
      },
      numeric: {
        for (final entry in _numericAnswers.entries)
          if (entry.value.trim().isNotEmpty) entry.key: entry.value,
      },
      matrix: {
        for (final entry in _matrix.entries)
          if (entry.value.values.any((c) => c.isNotEmpty))
            entry.key: {
              for (final row in entry.value.entries)
                if (row.value.isNotEmpty) row.key: row.value.toList()..sort(),
            },
      },
      statements: {
        for (final entry in _statements.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value,
      },
      texts: {
        for (final entry in _textAnswers.entries)
          if (entry.value.trim().isNotEmpty) entry.key: entry.value,
      },
      startedAt: _startedAt,
      savedAt: widget.clock().toUtc(),
      remainingMs: _remaining.inMilliseconds,
    );
    try {
      await settings.setJson(QuickTestDraft.storageKey, draft.encode());
    } catch (_) {
      // Autosave is best-effort; the sitting continues in memory.
    }
  }

  Future<void> _clearDraft() async {
    try {
      await widget.settings?.removeJson(QuickTestDraft.storageKey);
    } catch (_) {
      // Best effort.
    }
  }

  Question get _current => _session[_index];

  bool get _isLast => _index + 1 >= _session.length;

  SubmittedAnswer _answerFor(int index) {
    final question = _session[index];
    if (question.answer is StatementGridAnswer) {
      return SubmittedAnswer.statementMarks(
        Map<String, bool>.of(_statements[index] ?? const {}),
      );
    }
    if (question.answer is TextAnswer) {
      // Stored as typed: the grader owns normalisation (normaliseText).
      return SubmittedAnswer.text(_textAnswers[index] ?? '');
    }
    if (question.answer is MatrixAnswer) {
      return SubmittedAnswer.matrix(<String, List<String>>{
        for (final entry in (_matrix[index] ?? const {}).entries)
          if (entry.value.isNotEmpty) entry.key: (entry.value.toList()..sort()),
      });
    }
    if (question.answer is NumericAnswer) {
      final value = num.tryParse((_numericAnswers[index] ?? '').trim());
      // 'NaN'/'Infinity' parse as num but cannot be graded or stored.
      return value == null || !value.isFinite
          ? const SubmittedAnswer.option([])
          : SubmittedAnswer.numeric(value);
    }
    final keys = _mcq[index] ?? const <String>{};
    if (question.answer is OrderedAnswer) {
      // Insertion order is the answer for ordering formats.
      return SubmittedAnswer.ordered(keys.toList());
    }
    return SubmittedAnswer.option(keys.toList()..sort());
  }

  bool _isAnswered(int index) {
    final question = _session[index];
    if (question.answer is StatementGridAnswer) {
      final marks = _statements[index];
      return marks != null &&
          question.options.isNotEmpty &&
          question.options.every((o) => marks.containsKey(o.key));
    }
    if (question.answer is TextAnswer) {
      return (_textAnswers[index] ?? '').trim().isNotEmpty;
    }
    if (question.answer is MatrixAnswer) {
      return (_matrix[index] ?? const {}).values.any((c) => c.isNotEmpty);
    }
    if (question.answer is NumericAnswer) {
      // Unparseable text is not an answer: it used to count as one and was
      // marked -1 on submit (r89 panel). Practice already rejects it.
      final value = num.tryParse((_numericAnswers[index] ?? '').trim());
      return value != null && value.isFinite;
    }
    if (question.answer is OrderedAnswer) {
      // A partial arrangement is not an answer.
      return (_mcq[index]?.length ?? 0) == question.options.length;
    }
    return _mcq[index] != null;
  }

  int get _answeredCount {
    var n = 0;
    for (var i = 0; i < _session.length; i++) {
      if (_isAnswered(i)) n++;
    }
    return n;
  }

  Future<void> _confirmSubmit() async {
    final unanswered = _session.length - _answeredCount;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit test?'),
        content: Text(
          unanswered == 0
              ? 'All questions are answered.'
              : '$unanswered question${unanswered == 1 ? '' : 's'} '
                    'still unanswered.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep working'),
          ),
          TextButton(
            key: const ValueKey('quick-test-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _submit();
  }

  Future<void> _submit({bool auto = false}) async {
    if (_results != null) return;
    _ticker?.cancel();
    _recordClock();
    final results = <QuickTestResult>[];
    var raw = 0;
    for (var i = 0; i < _session.length; i++) {
      final question = _session[i];
      final submitted = _answerFor(i);
      final grade = gradeQuestion(question, submitted);
      final answered = _isAnswered(i);
      final marks = !answered
          ? 0
          : grade.correct
          ? kQuickTestCorrectMarks
          : grade.partiallyCorrect
          // A correct subset of a multi-correct answer earns no marks here
          // but is not penalised: it is not the same as a wrong answer.
          ? 0
          : kQuickTestWrongMarks;
      raw += marks;
      results.add(
        QuickTestResult(
          question: question,
          submitted: submitted,
          grade: grade,
          marks: marks,
        ),
      );
    }
    final maxScore = _session.length * kQuickTestCorrectMarks;
    setState(() => _results = results);
    await _clearDraft();
    try {
      await widget.questions.markSessionSubmitted(
        _sessionId,
        scoreRaw: raw.toDouble(),
        scoreMax: maxScore.toDouble(),
        submittedAt: DateTime.now().toUtc(),
      );
    } catch (_) {
      // The results on screen are valid, but the session row stays
      // 'running': say so instead of silently losing the sitting.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The test results could not be saved to your history.',
            ),
          ),
        );
      }
    }
    var unsaved = 0;
    for (var i = 0; i < results.length; i++) {
      // A skipped question is not evidence of a wrong answer: storing it
      // would fold a false failure into topic mastery and streakWrong
      // (r87 panel). Only answered questions reach the coach.
      if (!_isAnswered(i)) continue;
      final result = results[i];
      try {
        // The same path as Practice: the attempt is stored AND folded into
        // topic mastery, so timed-test evidence reaches the weak-topic coach.
        await widget.questions.recordSubmittedAttempt(
          question: result.question,
          submitted: result.submitted,
          grade: result.grade,
          mode: 'quick_test',
          timeSpentMs: _questionElapsedMs[i] ?? 0,
          sessionId: _sessionId,
        );
      } catch (_) {
        unsaved++;
      }
    }
    if (unsaved > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$unsaved answer${unsaved == 1 ? '' : 's'} could not be saved to '
            'your history.',
          ),
        ),
      );
    }
    if (auto && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Time up - the test was submitted.')),
      );
    }
  }

  /// Banks the current question's elapsed time; the index keeps its total.
  void _recordClock() {
    final started = _questionStartedAt;
    if (started == null) return;
    final now = widget.clock();
    _questionElapsedMs[_index] =
        (_questionElapsedMs[_index] ?? 0) +
        now.difference(started).inMilliseconds;
    _questionStartedAt = now;
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= _session.length) return;
    _recordClock();
    setState(() => _index = next);
    unawaited(_saveDraft());
    // Restore the numeric and text entries for the question being shown;
    // doing this in build would reset the cursor on every keystroke.
    _numeric.text = _numericAnswers[_index] ?? '';
    _text.text = _textAnswers[_index] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick test'),
        actions: [
          if (_results == null && _session.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _TimerLabel(remaining: _remaining, total: widget.duration),
            ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
          switchInCurve: MotionTokens.swapInCurve,
          child: _body(),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
        key: ValueKey('quick-test-loading'),
        child: CircularProgressIndicator(),
      );
    }
    if (_error != null) {
      return Center(
        key: const ValueKey('quick-test-error'),
        child: Text(_error!, style: Theme.of(context).textTheme.titleMedium),
      );
    }
    if (_session.isEmpty) {
      return Center(
        key: const ValueKey('quick-test-empty'),
        child: Text(
          widget.examFilter == null
              ? 'No questions yet'
              : 'No questions for ${widget.examFilter} yet - clear the exam '
                    'filter or add questions.',
        ),
      );
    }
    final results = _results;
    if (results != null) return _Results(results: results);
    return _questionView();
  }

  Widget _questionView() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final question = _current;
    final selected = _mcq[_index] ?? const <String>{};
    return Column(
      key: ValueKey('quick-test-question-${question.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            FeatureMetrics.pageHorizontal,
            8,
            FeatureMetrics.pageHorizontal,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${_index + 1} of ${_session.length}',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    '$_answeredCount answered',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _session.length,
                  minHeight: 6,
                  semanticsLabel: 'Test progress',
                  semanticsValue: '${_index + 1}',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              FeatureMetrics.pageHorizontal,
              12,
              FeatureMetrics.pageHorizontal,
              12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question.stem,
                  key: const ValueKey('quick-test-stem'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (question.imageAsset != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      question.imageAsset!,
                      key: const ValueKey('quick-test-diagram'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (question.answer is OptionAnswer)
                  for (final display in displayOptions(question))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ChoiceTile(
                        option: display.option,
                        label: display.label,
                        selected: selected.contains(display.option.key),
                        onTap: () {
                          setState(() {
                            final current = _mcq.putIfAbsent(
                              _index,
                              () => <String>{},
                            );
                            if (question.type == QuestionType.mcqMulti) {
                              if (!current.remove(display.option.key)) {
                                current.add(display.option.key);
                              }
                            } else {
                              // Single-correct: a second tap replaces, never
                              // accumulates (it graded {A,B} as wrong).
                              current
                                ..clear()
                                ..add(display.option.key);
                            }
                            if (current.isEmpty) _mcq.remove(_index);
                          });
                          unawaited(_saveDraft());
                        },
                      ),
                    )
                else if (question.answer is OrderedAnswer)
                  for (final option in question.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ChoiceTile(
                        option: option,
                        // Placed items show their rank.
                        label: selected.contains(option.key)
                            ? '${selected.toList().indexOf(option.key) + 1}'
                            : option.key,
                        selected: selected.contains(option.key),
                        onTap: () {
                          setState(() {
                            final current = _mcq.putIfAbsent(
                              _index,
                              () => <String>{},
                            );
                            if (!current.remove(option.key)) {
                              current.add(option.key);
                            }
                            if (current.isEmpty) _mcq.remove(_index);
                          });
                          unawaited(_saveDraft());
                        },
                      ),
                    )
                else if (question.answer is NumericAnswer)
                  TextField(
                    key: const ValueKey('quick-test-numeric'),
                    controller: _numeric,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Your answer',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => _numericAnswers[_index] = value);
                      unawaited(_saveDraft());
                    },
                  )
                else if (question.answer is MatrixAnswer)
                  MatrixInput(
                    key: const ValueKey('quick-test-matrix'),
                    question: question,
                    selected: _matrix[_index] ?? const {},
                    checked: _results != null,
                    onToggle: (row, col) {
                      setState(() {
                        final rows = _matrix.putIfAbsent(_index, () => {});
                        final cols = rows.putIfAbsent(row, () => <String>{});
                        if (!cols.remove(col)) cols.add(col);
                      });
                      unawaited(_saveDraft());
                    },
                  )
                else if (question.answer is StatementGridAnswer)
                  _StatementGridInput(
                    question: question,
                    marks: _statements[_index] ?? const <String, bool>{},
                    onMark: (key, mark) {
                      setState(() {
                        final marks = _statements.putIfAbsent(
                          _index,
                          () => <String, bool>{},
                        );
                        marks[key] = mark;
                      });
                      unawaited(_saveDraft());
                    },
                  )
                else if (question.answer is TextAnswer)
                  TextField(
                    key: const ValueKey('quick-test-text'),
                    controller: _text,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Your answer',
                      hintText: 'Type your answer',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => _textAnswers[_index] = value);
                      unawaited(_saveDraft());
                    },
                  )
                else
                  Text(
                    'This type cannot be answered here; it is skipped and its '
                    'key appears in the results.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            FeatureMetrics.pageHorizontal,
            8,
            FeatureMetrics.pageHorizontal,
            16,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('quick-test-prev'),
                  onPressed: _index == 0 ? null : () => _go(-1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                  child: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _isLast
                    ? FilledButton(
                        key: const ValueKey('quick-test-submit'),
                        onPressed: _confirmSubmit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            FeatureMetrics.controlHeight,
                          ),
                        ),
                        child: const Text('Submit test'),
                      )
                    : FilledButton(
                        key: const ValueKey('quick-test-next'),
                        onPressed: () => _go(1),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            FeatureMetrics.controlHeight,
                          ),
                        ),
                        child: const Text('Next'),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Countdown label; turns to the error role under one minute.
class _TimerLabel extends StatelessWidget {
  const _TimerLabel({required this.remaining, required this.total});

  final Duration remaining;
  final Duration total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final low = remaining.inSeconds < 60;
    // One mm:ss formatter with the OMR timer, not a second copy.
    final clock = formatMmSs(remaining);
    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;
    return Semantics(
      label: 'Time remaining',
      value: '$minutes minutes $seconds seconds',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 18,
            color: low ? scheme.error : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            clock,
            key: const ValueKey('quick-test-timer'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: low ? errorTextOn(theme) : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Unchecked option row (no feedback during the test).
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.option,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final QuestionOption option;

  /// Position letter shown to the student; [option].key stays the identity.
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OptionRow(
    rowKey: ValueKey('quick-test-option-${option.key}'),
    option: option,
    label: label,
    selected: selected,
    onTap: onTap,
  );
}

/// True/false marks for a statement-grid question, one row per statement.
class _StatementGridInput extends StatelessWidget {
  const _StatementGridInput({
    required this.question,
    required this.marks,
    required this.onMark,
  });

  final Question question;

  /// Statement option key -> the mark the student chose.
  final Map<String, bool> marks;

  /// Null disables every chip.
  final void Function(String key, bool mark)? onMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.text, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ChoiceChip(
                      key: ValueKey('quick-test-statement-${option.key}-true'),
                      label: const Text('True'),
                      selected: marks[option.key] == true,
                      onSelected: onMark == null
                          ? null
                          : (_) => onMark!(option.key, true),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      key: ValueKey('quick-test-statement-${option.key}-false'),
                      label: const Text('False'),
                      selected: marks[option.key] == false,
                      onSelected: onMark == null
                          ? null
                          : (_) => onMark!(option.key, false),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Reviewed result of the run.
class _Results extends StatelessWidget {
  const _Results({required this.results});

  final List<QuickTestResult> results;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final raw = results.fold<int>(0, (sum, r) => sum + r.marks);
    final correct = results.where((r) => r.grade.correct).length;
    final partial = results
        .where((r) => !r.grade.correct && r.grade.partiallyCorrect)
        .length;
    final wrong = results
        .where(
          (r) => !r.grade.correct && !r.grade.partiallyCorrect && r.marks != 0,
        )
        .length;
    final skipped = results.length - correct - partial - wrong;

    return ListView(
      key: const ValueKey('quick-test-results'),
      padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
      children: [
        Text('Result', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Text(
                '$raw',
                key: const ValueKey('quick-test-score'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: raw >= 0 ? scheme.onSurface : scheme.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$correct correct · $partial partial · $wrong wrong · '
                  '$skipped skipped\n'
                  'Marking: +$kQuickTestCorrectMarks correct, '
                  '$kQuickTestWrongMarks wrong',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < results.length; i++) ...[
          _ResultRow(index: i, result: results[i]),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.index, required this.result});

  final int index;
  final QuickTestResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = result.grade.correct;
    final partial = result.grade.partiallyCorrect;
    final skipped = result.marks == 0 && !correct && !partial;
    final icon = correct
        ? Icons.check_circle
        : partial
        ? Icons.adjust
        : skipped
        ? Icons.remove_circle_outline
        : Icons.cancel;
    final color = correct
        ? scheme.primary
        : skipped || partial
        ? scheme.onSurfaceVariant
        : scheme.error;
    final label = correct
        ? 'correct'
        : partial
        ? 'partial'
        : skipped
        ? 'skipped'
        : 'wrong';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${index + 1}. ${result.question.stem}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${result.marks >= 0 ? '+' : ''}${result.marks} · $label',
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Correct answer: ${_answerLabel(result.question, result.question.answer)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (result.question.explanation != null &&
              result.question.explanation!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              result.question.explanation!,
              style: theme.textTheme.bodySmall,
            ),
          ],
          // The key for an unsupported answer shape lives in the steps: the
          // row used to promise "see the worked solution" and show nothing.
          if (result.question.solutionSteps.isNotEmpty) ...[
            const SizedBox(height: 4),
            for (final step in result.question.solutionSteps)
              Text(
                step,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String _answerLabel(Question question, QuestionAnswer answer) {
  if (answer is NumericAnswer) return '${answer.value}';
  if (answer is OptionAnswer) {
    final keys = answer.keys.join(', ');
    if (question.options.isEmpty) return keys;
    final texts = [
      for (final o in question.options)
        if (answer.keys.contains(o.key)) '${o.key}: ${o.text}',
    ];
    return texts.isEmpty ? keys : texts.join('; ');
  }
  if (answer is MatrixAnswer) {
    return [
      for (final entry in answer.mapping.entries)
        '${entry.key} -> ${entry.value.join(', ')}',
    ].join('; ');
  }
  if (answer is StatementGridAnswer) {
    return [
      for (final entry in answer.marks.entries)
        '${entry.key}: ${entry.value ? 'true' : 'false'}',
    ].join('; ');
  }
  if (answer is TextAnswer) return answer.accepted.join(' / ');
  return 'see the worked solution';
}
