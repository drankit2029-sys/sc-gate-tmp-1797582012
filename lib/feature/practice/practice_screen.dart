/// Topic-mixed practice over the local question bank.
///
/// The first question-bank surface (v3): plays a short run of bank questions,
/// grades each answer with the pure-Dart core, records one
/// [QuestionAttempts] row per checked question (feeding targeted practice and
/// the coach later), and ends with an honest tally.
///
/// Design notes (skills applied: hallmark floor, Material 3 guidelines):
/// every colour comes from the theme's colour roles - no literals; the
/// correct/wrong states pair colour with an icon and a word, never colour
/// alone; every control is at least [FeatureMetrics.controlHeight] tall; the
/// screen has one primary action (check, then next) and no invented metrics -
/// the progress counter and the tally are real counts of this run.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/mock/mock_paper_builder.dart'
    show jeeMainPattern, neetPattern;
import '../../core/question/mastery.dart';
import '../../core/question/option_order.dart';
import '../../core/question/question.dart';
import 'concept_clearing_screen.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/study_repository.dart';
import '../syllabus/syllabus_seed_loader.dart';
import '../common/feature_chip.dart';
import '../common/feature_metrics.dart';
import '../common/option_row.dart';
import '../common/motion.dart';
import 'matrix_input.dart';
import 'practice_session.dart';
import 'question_pack_loader.dart';
import 'quick_test_screen.dart';

/// Practice run over the question bank.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.questions,
    this.loader,
    this.settings,
    this.onAddToVault,
    this.sessionSize = 20,
    this.sessionSeed = 0,
    this.initialChapter,
    this.initialChapterTitle,
    this.initialTopic,
    this.seedLoader = loadSyllabusSeed,
  });

  final QuestionRepository questions;

  /// Called with a question the student answered wrong, so the caller can
  /// file it in the Vault (closing the practice -> spaced review loop);
  /// null hides the action.
  final Future<void> Function(Question question)? onAddToVault;

  /// Pack loader; tests inject one over a fake bundle. Defaults to the
  /// bundled seed pack on [rootBundle].
  final QuestionPackLoader? loader;

  /// Optional stamp store so an unchanged pack is not re-upserted on every
  /// mount; null loads every time (tests).
  final SettingsRepository? settings;

  final int sessionSize;
  final int sessionSeed;

  /// A chapter to start filtered to (opened from its lesson); null draws
  /// from every chapter. The chip stays dismissible.
  final String? initialChapter;
  final String? initialChapterTitle;

  /// A topic inside [initialChapter] to start filtered to; null keeps every
  /// topic. Ignored without a chapter, since a topic belongs to one chapter.
  final String? initialTopic;

  /// Resolves chapter ids to their syllabus titles for the meta row (a raw
  /// id like "bio-23-principles-of-inheritance-and-variation" is not UI).
  final SyllabusSeedLoader seedLoader;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final QuestionPackLoader _loader;
  late final TextEditingController _numeric;
  late final TextEditingController _text;
  final Set<String> _selected = <String>{};
  final Map<String, Set<String>> _matrix = <String, Set<String>>{};

  /// Statement option key -> true/false mark for the current question.
  final Map<String, bool> _statementMarks = <String, bool>{};
  Map<String, String> _chapterTitles = const <String, String>{};
  final Stopwatch _stopwatch = Stopwatch();

  List<Question> _session = const <Question>[];
  List<QuestionRow> _allRows = const <QuestionRow>[];
  List<String> _subjects = const <String>[];
  Map<String, MasteryState> _mastery = const <String, MasteryState>{};
  bool _weakOnly = false;
  List<_AnsweredEntry> _answered = const <_AnsweredEntry>[];
  String? _subjectFilter;

  /// Chapter filter from a lesson; null means every chapter.
  String? _chapterFilter;
  String? _chapterTitle;

  /// Topic filter inside [_chapterFilter]; null means every topic of the
  /// chapter.
  String? _topicFilter;

  /// Single-exam filter (NEET / JEE_MAIN / JEE_ADV); null draws from every
  /// exam. NEET, JEE Main and JEE Advanced are prepared differently, so the
  /// student picks the exam they sit instead of getting a mixed run.
  String? _examFilter;

  /// Multi-select type and difficulty constraints; empty means no limit.
  Set<QuestionType> _typeFilter = <QuestionType>{};
  Set<int> _difficultyFilter = <int>{};

  /// Parent passage text by parent question id, fetched once per session:
  /// a paragraph child question stores only its parentId.
  final Map<String, Future<String?>> _passages = <String, Future<String?>>{};

  Future<String?> _passageFor(String parentId) =>
      _passages.putIfAbsent(parentId, () async {
        final row = await widget.questions.getQuestion(parentId);
        return row == null ? null : questionFromRow(row)?.stem;
      });

  /// The D5 shortcut chip is on when the difficulty filter is exactly {5}.
  bool get _hardestOnly =>
      _difficultyFilter.length == 1 && _difficultyFilter.contains(5);

  /// Run counter folded into the selection seed: -1 so the first run uses the
  /// widget's seed unchanged, and every later run (again, filter change)
  /// reshuffles instead of replaying the identical set (round 37 panel).
  int _run = -1;
  PracticeTally _tally = const PracticeTally(
    attempted: 0,
    correct: 0,
    partiallyCorrect: 0,
  );
  int _index = 0;
  bool _loading = true;
  bool _finished = false;
  bool _checked = false;
  String? _error;
  QuestionGrade? _grade;

  @override
  void initState() {
    super.initState();
    _chapterFilter = widget.initialChapter;
    _chapterTitle = widget.initialChapterTitle;
    // A topic only means something inside its chapter.
    _topicFilter = widget.initialChapter == null ? null : widget.initialTopic;
    _loader =
        widget.loader ??
        QuestionPackLoader(
          repository: widget.questions,
          settings: widget.settings,
        );
    _numeric = TextEditingController();
    _text = TextEditingController();
    _load();
    _loadChapterTitles();
  }

  Future<void> _loadChapterTitles() async {
    try {
      final seed = await widget.seedLoader();
      if (!mounted) return;
      setState(() {
        _chapterTitles = <String, String>{
          for (final item in seed.items) item.id: item.title,
        };
      });
    } catch (_) {
      // Titles are best-effort; the meta row falls back to the raw id.
    }
  }

  @override
  void dispose() {
    _numeric.dispose();
    _text.dispose();
    super.dispose();
  }

  void _openQuickTest() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => QuickTestScreen(
          questions: widget.questions,
          loader: widget.loader,
          settings: widget.settings,
          examFilter: _examFilter,
        ),
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      // A new session may point at different passages.
      _passages.clear();
    });
    try {
      final result = await _loader.load();
      // A bounded random sample, filtered in SQL: the bank is designed to
      // reach a million questions, and loading (then decoding) all of them
      // to keep 20 was the memory and jank hot spot. The subject chips come
      // from a DISTINCT query, so no subject becomes unreachable.
      final subjects = await widget.questions.bankSubjects();
      final mastery = await widget.questions.masteryByTopic();
      final rows = await _sampleRows(mastery);
      // Only an unreadable-everything bank is an error; one missing pack
      // with a readable one is an honest empty state.
      if (rows.isEmpty &&
          _subjectFilter == null &&
          _examFilter == null &&
          _typeFilter.isEmpty &&
          _difficultyFilter.isEmpty &&
          !_weakOnly &&
          result.packErrors.length >= _loader.assetPaths.length) {
        throw StateError('question packs unavailable');
      }
      if (!mounted) return;
      setState(() {
        _allRows = rows;
        _pruneTopicFilter();
        _subjects = subjects;
        _mastery = mastery;
        _loading = false;
        _restartSession();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load the question bank.';
      });
    }
  }

  /// Questions kept per sample. The session picks 20; the rest give the
  /// weak/subject filters something to choose from without loading the bank.
  static const int _sampleSize = 400;

  /// The SQL sample for the current filters: subject and weak chapters are
  /// applied in the query, so only [_sampleSize] rows are ever read.
  Future<List<QuestionRow>> _sampleRows(Map<String, MasteryState> mastery) {
    Set<String>? weakChapters;
    if (_weakOnly) {
      weakChapters = {
        for (final entry in mastery.entries)
          if (entry.value.isWeak) entry.key,
      };
      if (weakChapters.isEmpty) return Future.value(const <QuestionRow>[]);
    }
    return widget.questions.sampleQuestions(
      limit: _sampleSize,
      subject: _subjectFilter,
      // Both filters can be active: intersecting keeps "weak" meaningful
      // inside a chapter instead of being silently ignored (r89 panel).
      chapterIds: _chapterFilter != null && weakChapters != null
          ? weakChapters.intersection(<String>{_chapterFilter!})
          : _chapterFilter != null
          ? <String>{_chapterFilter!}
          : weakChapters,
      exams: _examFilter == null ? null : {_examFilter!},
      types: _typeFilter.isEmpty
          ? null
          : {for (final type in _typeFilter) type.code},
      difficulties: _difficultyFilter.isEmpty ? null : _difficultyFilter,
    );
  }

  /// Re-samples after a filter change and rebuilds the run.
  Future<void> _reloadSample() async {
    final rows = await _sampleRows(_mastery);
    if (!mounted) return;
    setState(() {
      _allRows = rows;
      _pruneTopicFilter();
      _restartSession();
    });
  }

  /// The distinct topics the selected chapter serves in the current sample,
  /// sorted so the chip row is stable. Empty without a chapter.
  List<String> get _chapterTopics {
    final chapter = _chapterFilter;
    if (chapter == null) return const <String>[];
    final topics = <String>{
      for (final row in _allRows)
        if (row.chapterId == chapter && row.topicId != null) row.topicId!,
    };
    return topics.toList()..sort();
  }

  /// The sampled rows after the topic filter. Chapter, weak, exam, type and
  /// difficulty are applied in SQL; the topic narrows that same set here, so
  /// every filter composes with AND instead of one replacing another.
  List<QuestionRow> get _sessionRows {
    final topic = _topicFilter;
    if (topic == null) return _allRows;
    return <QuestionRow>[
      for (final row in _allRows)
        if (row.topicId == topic) row,
    ];
  }

  /// Drops a topic filter no sampled row matches any more (another filter
  /// reloaded the sample), so a hidden chip cannot keep emptying the run.
  void _pruneTopicFilter() {
    final topic = _topicFilter;
    if (topic == null) return;
    if (!_allRows.any((row) => row.topicId == topic)) _topicFilter = null;
  }

  /// Rebuilds the run from the loaded sample.
  void _restartSession() {
    final rows = _sessionRows;
    _run++;
    _session = selectPracticeQuestions(
      rows,
      count: widget.sessionSize,
      seed: widget.sessionSeed + _run,
    );
    _index = 0;
    _finished = false;
    _checked = false;
    _grade = null;
    _selected.clear();
    _matrix.clear();
    _numeric.clear();
    _text.clear();
    _statementMarks.clear();
    _answered = const <_AnsweredEntry>[];
    _tally = const PracticeTally(attempted: 0, correct: 0, partiallyCorrect: 0);
    if (_session.isNotEmpty) {
      _stopwatch
        ..reset()
        ..start();
    } else {
      _stopwatch
        ..reset()
        ..stop();
    }
  }

  void _setChapterFilter(String? chapter) {
    if (_chapterFilter == chapter) return;
    setState(() {
      _chapterFilter = chapter;
      // A topic belongs to one chapter: keeping it across a chapter change
      // would filter invisibly.
      _topicFilter = null;
    });
    unawaited(_reloadSample());
  }

  void _setTopicFilter(String? topic) {
    if (_topicFilter == topic) return;
    // The topic narrows the already-sampled rows, so no re-query is needed.
    setState(() {
      _topicFilter = topic;
      _restartSession();
    });
  }

  void _setWeakOnly(bool weakOnly) {
    if (_weakOnly == weakOnly) return;
    setState(() => _weakOnly = weakOnly);
    unawaited(_reloadSample());
  }

  void _setHardestOnly(bool hardestOnly) {
    if (_hardestOnly == hardestOnly) return;
    setState(() => _difficultyFilter = hardestOnly ? {5} : <int>{});
    unawaited(_reloadSample());
  }

  void _setExamFilter(String? exam) {
    if (_examFilter == exam) return;
    setState(() => _examFilter = exam);
    unawaited(_reloadSample());
  }

  Future<void> _openMoreFilters() async {
    final result = await showModalBottomSheet<_MoreFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MoreFiltersSheet(
        types: _typeFilter,
        difficulties: _difficultyFilter,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _typeFilter = result.types;
      _difficultyFilter = result.difficulties;
    });
    unawaited(_reloadSample());
  }

  void _setSubjectFilter(String? subject) {
    if (_subjectFilter == subject) return;
    setState(() => _subjectFilter = subject);
    unawaited(_reloadSample());
  }

  bool get _hasFilters =>
      _chapterFilter != null ||
      _topicFilter != null ||
      _examFilter != null ||
      _subjectFilter != null ||
      _weakOnly ||
      _hardestOnly ||
      _typeFilter.isNotEmpty ||
      _difficultyFilter.isNotEmpty;

  /// Clears every filter and reloads: the empty state must not be a dead end
  /// where the only way out is leaving the screen.
  void _clearFilters() {
    setState(() {
      _chapterFilter = null;
      _topicFilter = null;
      _examFilter = null;
      _subjectFilter = null;
      _weakOnly = false;
      _typeFilter.clear();
      _difficultyFilter.clear();
    });
    unawaited(_reloadSample());
  }

  /// Why the run is empty, in the order that explains it: a stretch filter
  /// with no D5 items, any other filter, weak-only, or an empty bank.
  String get _emptyMessage {
    if (_topicFilter != null) return 'No questions from this topic match.';
    if (_chapterFilter != null) return 'No questions from this chapter match.';
    if (_hardestOnly) return 'No D5 questions match this filter.';
    if (_examFilter != null ||
        _typeFilter.isNotEmpty ||
        _difficultyFilter.isNotEmpty) {
      return 'No questions match these filters.';
    }
    if (_weakOnly) {
      return 'Nothing is flagged weak yet - answer a few questions first.';
    }
    return 'The question bank is empty on this device.';
  }

  static String _examLabel(String exam) => switch (exam) {
    'NEET' => 'NEET',
    'JEE_MAIN' => 'JEE Main',
    'JEE_ADV' => 'JEE Advanced',
    _ => exam,
  };

  /// Paper-average seconds per question for the selected exam, derived from
  /// the official mock patterns (duration / questions). JEE Advanced's
  /// pattern changes every year, so it gets no pace claim.
  static Duration? _paceForExam(String? exam) {
    final pattern = switch (exam) {
      'NEET' => neetPattern,
      'JEE_MAIN' => jeeMainPattern,
      _ => null,
    };
    if (pattern == null) return null;
    final questions = pattern.sections.fold<int>(
      0,
      (sum, section) => sum + section.count,
    );
    if (questions == 0) return null;
    return Duration(seconds: (pattern.duration.inSeconds / questions).round());
  }

  Question get _current => _session[_index];

  bool get _numericInvalid {
    final text = _numeric.text.trim();
    if (text.isEmpty) return false;
    final value = num.tryParse(text);
    return value == null || !value.isFinite;
  }

  bool get _canCheck {
    if (_checked) return false;
    final answer = _current.answer;
    if (answer is NumericAnswer) {
      final value = num.tryParse(_numeric.text.trim());
      return value != null && value.isFinite;
    }
    if (answer is OptionAnswer) return _selected.isNotEmpty;
    if (answer is OrderedAnswer) {
      // Every item must be placed: a partial arrangement is not an answer.
      return _selected.length == _current.options.length;
    }
    if (answer is MatrixAnswer) {
      return _matrix.values.any((cols) => cols.isNotEmpty);
    }
    if (answer is StatementGridAnswer) {
      // Every statement needs a mark: a partial grid is not an answer.
      final options = _current.options;
      return options.isNotEmpty &&
          options.every((o) => _statementMarks.containsKey(o.key));
    }
    if (answer is TextAnswer) return _text.text.trim().isNotEmpty;
    return false;
  }

  Future<void> _check() async {
    final question = _current;
    final SubmittedAnswer submitted;
    final answer = question.answer;
    if (answer is NumericAnswer) {
      final value = num.tryParse(_numeric.text.trim());
      // 'NaN'/'Infinity' parse as num but cannot be graded or stored.
      if (value == null || !value.isFinite) return;
      submitted = SubmittedAnswer.numeric(value);
    } else if (answer is OptionAnswer) {
      submitted = SubmittedAnswer.option(_selected.toList()..sort());
    } else if (answer is OrderedAnswer) {
      // Insertion order IS the answer; never sort it.
      submitted = SubmittedAnswer.ordered(_selected.toList());
    } else if (answer is MatrixAnswer) {
      submitted = SubmittedAnswer.matrix(<String, List<String>>{
        for (final entry in _matrix.entries)
          if (entry.value.isNotEmpty) entry.key: (entry.value.toList()..sort()),
      });
    } else if (answer is StatementGridAnswer) {
      submitted = SubmittedAnswer.statementMarks(Map.of(_statementMarks));
    } else if (answer is TextAnswer) {
      // Stored as typed: the grader owns normalisation (normaliseText).
      submitted = SubmittedAnswer.text(_text.text);
    } else {
      return;
    }
    final grade = gradeQuestion(question, submitted);
    _stopwatch.stop();
    setState(() {
      _grade = grade;
      _checked = true;
      _tally = _tally.plus(grade);
      _answered = [
        ..._answered,
        _AnsweredEntry(question, grade, _stopwatch.elapsedMilliseconds),
      ];
    });
    // One canonical mastery key everywhere: the syllabus chapter. Free-text
    // topic slugs fragmented mastery into hundreds of buckets nothing reads.
    final topicKey = question.chapterId;
    try {
      final next = await widget.questions.recordSubmittedAttempt(
        question: question,
        submitted: submitted,
        grade: grade,
        mode: 'practice',
        timeSpentMs: _stopwatch.elapsedMilliseconds,
      );
      if (mounted) setState(() => _mastery = {..._mastery, topicKey: next});
    } catch (_) {
      // The verdict on screen is valid, but it did not reach the history:
      // say so instead of pretending it was saved (round 37 panel).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This answer could not be saved to your practice history.',
          ),
        ),
      );
    }
  }

  bool _addingToVault = false;

  /// Files the current (wrong) question in the Vault through the caller.
  Future<void> _addToVault() async {
    final question = _current;
    setState(() => _addingToVault = true);
    try {
      await widget.onAddToVault!(question);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Added to the Vault')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add to the Vault: $error')),
      );
    } finally {
      if (mounted) setState(() => _addingToVault = false);
    }
  }

  /// Opens the concept-clearing flow for the current chapter.
  void _openConcept() {
    final chapter = _current.chapterId;
    final questions = [
      for (final row in _allRows)
        if (row.chapterId == chapter) ?questionFromRow(row),
    ];
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ConceptClearingScreen(
          questions: questions,
          questionsRepo: widget.questions,
        ),
      ),
    );
  }

  void _next() {
    if (_index + 1 >= _session.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _checked = false;
      _grade = null;
      _selected.clear();
      _matrix.clear();
      _numeric.clear();
      _text.clear();
      _statementMarks.clear();
      _stopwatch
        ..reset()
        ..start();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
        actions: [
          TextButton(
            key: const ValueKey('practice-quick-test'),
            onPressed: _openQuickTest,
            child: const Text('Quick test'),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
          switchInCurve: MotionTokens.swapInCurve,
          child: _body(context),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) {
      return const Center(
        key: ValueKey('practice-loading'),
        child: CircularProgressIndicator(),
      );
    }
    if (_error != null) {
      return _ErrorState(key: const ValueKey('practice-error'), onRetry: _load);
    }
    if (_session.isEmpty) {
      return _EmptyState(
        key: const ValueKey('practice-empty'),
        message: _emptyMessage,
        onClearFilters: _hasFilters ? _clearFilters : null,
      );
    }
    if (_finished) {
      return _Summary(
        key: const ValueKey('practice-summary'),
        tally: _tally,
        answered: _answered,
        onAgain: _load,
        pace: _paceForExam(_examFilter),
      );
    }
    return _questionView(context);
  }

  Widget _questionView(BuildContext context) {
    final theme = Theme.of(context);
    final question = _current;
    final progress = (_index + 1) / _session.length;
    final topics = _chapterTopics;
    return Column(
      key: ValueKey('practice-question-${question.id}'),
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
              if (_allRows.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (_chapterFilter != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: featureFilterChip(
                            context,
                            key: const ValueKey('practice-filter-chapter'),
                            label: _chapterTitle ?? 'This chapter',
                            selected: true,
                            onSelected: (_) => _setChapterFilter(null),
                          ),
                        ),
                      for (final exam in const <String>[
                        'NEET',
                        'JEE_MAIN',
                        'JEE_ADV',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: featureFilterChip(
                            context,
                            key: ValueKey('practice-filter-exam-$exam'),
                            label: _examLabel(exam),
                            selected: _examFilter == exam,
                            onSelected: (selected) =>
                                _setExamFilter(selected ? exam : null),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: featureFilterChip(
                          context,
                          key: const ValueKey('practice-filter-weak'),
                          label: 'Weak topics',
                          selected: _weakOnly,
                          onSelected: _setWeakOnly,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: featureFilterChip(
                          context,
                          key: const ValueKey('practice-filter-hardest'),
                          label: 'Hardest (D5)',
                          selected: _hardestOnly,
                          onSelected: _setHardestOnly,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: featureFilterChip(
                          context,
                          key: const ValueKey('practice-filter-more'),
                          label:
                              _typeFilter.isEmpty && _difficultyFilter.isEmpty
                              ? 'More filters'
                              : 'Filters (${_typeFilter.length + _difficultyFilter.length})',
                          selected:
                              _typeFilter.isNotEmpty ||
                              _difficultyFilter.isNotEmpty,
                          onSelected: (_) => _openMoreFilters(),
                        ),
                      ),
                      for (final subject in <String?>[null, ..._subjects])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: featureFilterChip(
                            context,
                            key: ValueKey(
                              'practice-filter-${subject ?? 'all'}',
                            ),
                            label: subject == null
                                ? 'All'
                                : _subjectLabel(subject),
                            selected: _subjectFilter == subject,
                            onSelected: (_) => _setSubjectFilter(subject),
                          ),
                        ),
                    ],
                  ),
                ),
                // Only a chapter with something to narrow to gets a topic
                // row: one topic (or none) would be a chip that changes
                // nothing.
                if (topics.length >= 2) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: featureFilterChip(
                            context,
                            key: const ValueKey('practice-topic-all'),
                            label: 'All topics',
                            selected: _topicFilter == null,
                            onSelected: (_) => _setTopicFilter(null),
                          ),
                        ),
                        for (final topic in topics)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: featureFilterChip(
                              context,
                              key: ValueKey('practice-topic-$topic'),
                              label: _topicLabel(topic),
                              selected: _topicFilter == topic,
                              onSelected: (_) => _setTopicFilter(topic),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${_index + 1} of ${_session.length}',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    _tally.attempted == 0
                        ? 'No answers yet'
                        : '${_tally.correct} correct so far',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: MotionTokens.durationOf(
                    context,
                    MotionTokens.progress,
                  ),
                  curve: MotionTokens.progressCurve,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    semanticsLabel: 'Practice progress',
                    // Progress semantics parse this as a number: a bare
                    // percent, never the word "percent" (scheduler assert).
                    semanticsValue: '${(value * 100).round()}',
                  ),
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
                _MetaRow(
                  question: question,
                  chapterTitle: _chapterTitles[question.chapterId],
                ),
                const SizedBox(height: 12),
                if (question.parentId != null)
                  FutureBuilder<String?>(
                    future: _passageFor(question.parentId!),
                    builder: (context, snapshot) {
                      final passage = snapshot.data;
                      if (passage == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          key: const ValueKey('practice-passage'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            passage,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      );
                    },
                  ),
                Text(
                  question.stem,
                  key: const ValueKey('practice-stem'),
                  style: theme.textTheme.titleMedium,
                ),
                if (question.imageAsset != null) ...[
                  const SizedBox(height: 12),
                  _Diagram(
                    asset: question.imageAsset!,
                    caption: question.imageCaption,
                    alt: question.imageAlt,
                  ),
                ],
                const SizedBox(height: 16),
                if (question.answer is OptionAnswer)
                  for (final display in displayOptions(question))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OptionTile(
                        option: display.option,
                        label: display.label,
                        selected: _selected.contains(display.option.key),
                        checked: _checked,
                        isCorrect:
                            _grade != null &&
                            (question.answer as OptionAnswer).keys.contains(
                              display.option.key,
                            ),
                        multi: question.type == QuestionType.mcqMulti,
                        onTap: _checked
                            ? null
                            : () => setState(() {
                                if (question.type == QuestionType.mcqMulti) {
                                  if (!_selected.remove(display.option.key)) {
                                    _selected.add(display.option.key);
                                  }
                                } else {
                                  _selected
                                    ..clear()
                                    ..add(display.option.key);
                                }
                              }),
                      ),
                    )
                else if (question.answer is OrderedAnswer)
                  for (final option in question.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OptionTile(
                        option: option,
                        // A placed item shows its rank, so "tap in order"
                        // is verifiable at a glance.
                        label: _selected.contains(option.key)
                            ? '${_selected.toList().indexOf(option.key) + 1}'
                            : option.key,
                        selected: _selected.contains(option.key),
                        checked: _checked,
                        isCorrect: false,
                        multi: true,
                        onTap: _checked
                            ? null
                            : () => setState(() {
                                if (!_selected.remove(option.key)) {
                                  _selected.add(option.key);
                                }
                              }),
                      ),
                    )
                else if (question.answer is NumericAnswer)
                  TextField(
                    key: const ValueKey('practice-numeric'),
                    controller: _numeric,
                    enabled: !_checked,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Your answer',
                      hintText: 'Enter a number',
                      border: const OutlineInputBorder(),
                      // Check stays disabled on unparseable input; say why
                      // instead of a button that silently does nothing.
                      helperText: _numericInvalid
                          ? 'Enter a valid number'
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (_canCheck) _check();
                    },
                  )
                else if (question.answer is MatrixAnswer)
                  MatrixInput(
                    key: const ValueKey('practice-matrix'),
                    question: question,
                    selected: _matrix,
                    checked: _checked,
                    onToggle: _checked
                        ? null
                        : (row, col) => setState(() {
                            final cols = _matrix.putIfAbsent(
                              row,
                              () => <String>{},
                            );
                            if (!cols.remove(col)) cols.add(col);
                          }),
                  )
                else if (question.answer is StatementGridAnswer)
                  _StatementGridInput(
                    question: question,
                    marks: _statementMarks,
                    checked: _checked,
                    onMark: _checked
                        ? null
                        : (key, mark) =>
                              setState(() => _statementMarks[key] = mark),
                  )
                else if (question.answer is TextAnswer)
                  TextField(
                    key: const ValueKey('practice-text'),
                    controller: _text,
                    enabled: !_checked,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Your answer',
                      hintText: 'Type your answer',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (_canCheck) _check();
                    },
                  )
                else
                  _UnanswerableKey(question: question),
                if (_checked && _grade != null) ...[
                  const SizedBox(height: 8),
                  _Verdict(grade: _grade!, question: question),
                  const SizedBox(height: 8),
                  if (!_grade!.correct && widget.onAddToVault != null)
                    TextButton.icon(
                      key: const ValueKey('practice-add-to-vault'),
                      onPressed: _addingToVault ? null : _addToVault,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Add to Vault'),
                    ),
                  // The teaching surface: after a graded question, study the
                  // chapter's worked example and try a sibling.
                  TextButton.icon(
                    key: const ValueKey('practice-learn'),
                    onPressed: _openConcept,
                    icon: const Icon(Icons.school_outlined),
                    label: const Text('Learn this concept'),
                  ),
                ],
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
          child: _checked
              ? FilledButton(
                  key: const ValueKey('practice-next'),
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                  child: Text(
                    _index + 1 >= _session.length
                        ? 'See results'
                        : 'Next question',
                  ),
                )
              : question.answer is OptionAnswer ||
                    question.answer is NumericAnswer ||
                    question.answer is MatrixAnswer ||
                    question.answer is OrderedAnswer ||
                    question.answer is StatementGridAnswer ||
                    question.answer is TextAnswer
              ? FilledButton(
                  key: const ValueKey('practice-check'),
                  onPressed: _canCheck ? _check : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                  child: const Text('Check answer'),
                )
              // Types with no input UI (matrix match, paragraph) used to be
              // a dead end: Check disabled forever and no way forward.
              : OutlinedButton(
                  key: const ValueKey('practice-skip'),
                  onPressed: _next,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      FeatureMetrics.controlHeight,
                    ),
                  ),
                  child: const Text('Skip question'),
                ),
        ),
      ],
    );
  }
}

/// A bundled diagram with its caption; a missing asset degrades to the
/// caption instead of a broken-image box.
class _Diagram extends StatelessWidget {
  const _Diagram({required this.asset, this.caption, this.alt});

  final String asset;
  final String? caption;
  final String? alt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: alt ?? caption ?? 'Diagram',
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: scheme.surfaceContainerHighest,
              child: Image.asset(
                asset,
                key: const ValueKey('practice-diagram'),
                fit: BoxFit.contain,
                semanticLabel: alt,
                errorBuilder: (context, error, stack) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.image_not_supported_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'The diagram could not be shown.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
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
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              caption!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// Subject, chapter and difficulty of the current question.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.question, this.chapterTitle});

  final Question question;
  final String? chapterTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _subjectLabel(question.subject),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            chapterTitle ?? question.chapterId,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: 'Difficulty ${question.difficulty} of 5',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Container(
                  width: 6,
                  height: 12,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: i <= question.difficulty
                        ? scheme.primary
                        : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String _subjectLabel(String subject) {
  if (subject.isEmpty) return subject;
  final lower = subject.substring(1).toLowerCase().replaceAll('_', ' ');
  return subject[0].toUpperCase() + lower;
}

/// Student-facing label for a topic slug ("newtons-second-law" -> "Newtons
/// second law"); the bank carries no separate topic title.
String _topicLabel(String topic) {
  final label = topic
      .split(RegExp(r'[-_]'))
      .where((word) => word.isNotEmpty)
      .join(' ');
  if (label.isEmpty) return topic;
  return label[0].toUpperCase() + label.substring(1);
}

/// One answer option: the shared [OptionRow] with the practice key.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.label,
    required this.selected,
    required this.checked,
    required this.isCorrect,
    required this.multi,
    required this.onTap,
  });

  final QuestionOption option;

  /// Position letter (A, B, ...) shown to the student; [option].key is the
  /// authored identity used for selection and grading.
  final String label;
  final bool selected;
  final bool checked;
  final bool isCorrect;
  final bool multi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OptionRow(
    rowKey: ValueKey('practice-option-${option.key}'),
    option: option,
    label: label,
    selected: selected,
    checked: checked,
    isCorrect: isCorrect,
    multi: multi,
    onTap: onTap,
  );
}

/// True/false marks for a statement-grid question, one row per statement.
///
/// After checking, each row says whether that statement's mark was right and,
/// when wrong, what the key says: the verdict banner alone would not point at
/// the statement.
class _StatementGridInput extends StatelessWidget {
  const _StatementGridInput({
    required this.question,
    required this.marks,
    required this.checked,
    required this.onMark,
  });

  final Question question;

  /// Statement option key -> the mark the student chose.
  final Map<String, bool> marks;

  /// True after grading: chips become read-only and outcomes show.
  final bool checked;

  /// Null disables every chip (graded).
  final void Function(String key, bool mark)? onMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answer = question.answer;
    final correctMarks = answer is StatementGridAnswer
        ? answer.marks
        : const <String, bool>{};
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      key: ValueKey('practice-statement-${option.key}-true'),
                      label: const Text('True'),
                      selected: marks[option.key] == true,
                      onSelected: onMark == null
                          ? null
                          : (_) => onMark!(option.key, true),
                    ),
                    ChoiceChip(
                      key: ValueKey('practice-statement-${option.key}-false'),
                      label: const Text('False'),
                      selected: marks[option.key] == false,
                      onSelected: onMark == null
                          ? null
                          : (_) => onMark!(option.key, false),
                    ),
                    if (checked && correctMarks.containsKey(option.key))
                      _StatementOutcome(
                        given: marks[option.key],
                        expected: correctMarks[option.key]!,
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

/// Icon + word for one statement after checking (never colour alone).
class _StatementOutcome extends StatelessWidget {
  const _StatementOutcome({required this.given, required this.expected});

  final bool? given;
  final bool expected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final right = given == expected;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          right ? Icons.check_circle : Icons.cancel,
          size: 18,
          color: right ? scheme.primary : scheme.error,
        ),
        const SizedBox(width: 4),
        Text(
          right ? 'Right' : 'Answer: ${expected ? 'True' : 'False'}',
          style: theme.textTheme.labelMedium?.copyWith(
            color: right ? scheme.primary : scheme.error,
          ),
        ),
      ],
    );
  }
}

/// Key and worked solution for a question type this screen cannot answer.
///
/// Matrix match now has an input ([_MatrixInput]); this fallback remains for
/// any future type without one: the key is shown up front so the student can
/// self-check, then skip. The old "the answer is shown below" claim was
/// false (r87 panel).
class _UnanswerableKey extends StatelessWidget {
  const _UnanswerableKey({required this.question});

  final Question question;

  String get _keyText {
    final answer = question.answer;
    return switch (answer) {
      OptionAnswer() => answer.keys.join(', '),
      NumericAnswer() => '${answer.value}',
      MatrixAnswer() => [
        for (final entry in answer.mapping.entries)
          '${entry.key} -> ${entry.value.join(', ')}',
      ].join('; '),
      OrderedAnswer() => answer.items.join(' -> '),
      StatementGridAnswer() => [
        for (final entry in answer.marks.entries)
          '${entry.key}: ${entry.value ? 'true' : 'false'}',
      ].join('; '),
      TextAnswer() => answer.accepted.join(' / '),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This type has no answer input here. The key is shown so you can '
            'self-check, then skip.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Answer: $_keyText',
            key: const ValueKey('practice-unanswerable-key'),
            style: theme.textTheme.bodyMedium,
          ),
          if (question.solutionSteps.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (var i = 0; i < question.solutionSteps.length; i++)
              Text(
                '${i + 1}. ${question.solutionSteps[i]}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ],
      ),
    );
  }
}

/// Result banner plus explanation and worked steps after checking.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.grade, required this.question});

  final QuestionGrade grade;
  final Question question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = grade.correct;
    final partial = !correct && grade.partiallyCorrect;
    final container = correct
        ? scheme.primaryContainer
        : partial
        ? scheme.tertiaryContainer
        : scheme.errorContainer;
    final onContainer = correct
        ? scheme.onPrimaryContainer
        : partial
        ? scheme.onTertiaryContainer
        : scheme.onErrorContainer;
    final label = correct
        ? 'Correct'
        : partial
        ? 'Partly correct'
        : 'Incorrect';
    final icon = correct
        ? Icons.check_circle
        : partial
        ? Icons.remove_circle
        : Icons.cancel;
    // A numeric or matrix key is not visible anywhere else after checking.
    final answer = question.answer;
    final keyText = switch (answer) {
      NumericAnswer() => '${answer.value}',
      MatrixAnswer() => [
        for (final entry in answer.mapping.entries)
          '${entry.key} -> ${entry.value.join(', ')}',
      ].join('; '),
      OptionAnswer() => answer.keys.join(', '),
      OrderedAnswer() => answer.items.join(' -> '),
      StatementGridAnswer() => [
        for (final entry in answer.marks.entries)
          '${entry.key}: ${entry.value ? 'true' : 'false'}',
      ].join('; '),
      TextAnswer() => answer.accepted.join(' / '),
    };

    return Semantics(
      // Announced when it appears: the verdict is the answer's outcome.
      liveRegion: true,
      child: Container(
        key: const ValueKey('practice-verdict'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: onContainer, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: onContainer,
                  ),
                ),
              ],
            ),
            if (!correct && answer is! OptionAnswer) ...[
              const SizedBox(height: 8),
              Text(
                'Correct answer: $keyText',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: onContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (question.explanation != null &&
                question.explanation!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                question.explanation!,
                style: theme.textTheme.bodyMedium?.copyWith(color: onContainer),
              ),
            ],
            if (question.solutionSteps.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (var i = 0; i < question.solutionSteps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${i + 1}. ${question.solutionSteps[i]}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: onContainer,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    super.key,
    required this.tally,
    required this.answered,
    required this.onAgain,
    this.pace,
  });

  final PracticeTally tally;
  final List<_AnsweredEntry> answered;
  final VoidCallback onAgain;

  /// Paper-average time per question for the selected exam, when known.
  final Duration? pace;

  /// Real measured pace of this run against the paper's, so a student can
  /// see whether they are fast enough, not just whether they were right.
  String get _timeLine {
    if (answered.isEmpty) return '';
    final totalMs = answered.fold<int>(0, (sum, e) => sum + e.timeSpentMs);
    final averageSeconds = (totalMs / answered.length / 1000).round();
    final target = pace;
    if (target == null) return 'Average $averageSeconds s/question';
    return 'Average $averageSeconds s/question · '
        'paper pace ${target.inSeconds} s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.flag_outlined, size: 40, color: scheme.primary),
        const SizedBox(height: 12),
        Text(
          'Session complete',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          '${tally.correct} of ${tally.attempted} correct '
          '(${tally.accuracyPercent}%)',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (tally.partiallyCorrect > 0) ...[
          const SizedBox(height: 4),
          Text(
            '${tally.partiallyCorrect} partly correct',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (answered.isNotEmpty) ...[
          Text(
            _timeLine,
            key: const ValueKey('practice-time-summary'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        FilledButton(
          key: const ValueKey('practice-again'),
          onPressed: onAgain,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
          ),
          child: const Text('Practice again'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Done'),
        ),
        if (answered.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('This run', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final entry in answered)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    entry.grade.correct
                        ? Icons.check_circle
                        : entry.grade.partiallyCorrect
                        ? Icons.remove_circle
                        : Icons.cancel,
                    size: 18,
                    color: entry.grade.correct
                        ? scheme.primary
                        : entry.grade.partiallyCorrect
                        ? scheme.tertiary
                        : scheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.question.stem,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// One checked question of the run, kept for the end-of-run review list.
final class _AnsweredEntry {
  const _AnsweredEntry(this.question, this.grade, this.timeSpentMs);

  final Question question;
  final QuestionGrade grade;
  final int timeSpentMs;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.message, this.onClearFilters});

  final String message;

  /// Shown when a filter (not an empty bank) is the reason nothing matches.
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text('No questions yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onClearFilters != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                key: const ValueKey('practice-clear-filters'),
                onPressed: onClearFilters,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Could not load the question bank.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('practice-retry'),
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  FeatureMetrics.controlHeight,
                ),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Type/difficulty selection returned by the more-filters sheet.
final class _MoreFilters {
  const _MoreFilters(this.types, this.difficulties);

  final Set<QuestionType> types;
  final Set<int> difficulties;
}

/// Multi-select question type and difficulty filters.
///
/// Both exams draw on many types and difficulty bands, but each exam's paper
/// mixes them differently (NEET: single-correct MCQs; JEE Main: MCQ + numeric;
/// JEE Advanced: multi-correct, matrix, paragraph, the hardest bands), so the
/// student narrows the run to the pattern they are preparing for.
class _MoreFiltersSheet extends StatefulWidget {
  const _MoreFiltersSheet({required this.types, required this.difficulties});

  final Set<QuestionType> types;
  final Set<int> difficulties;

  @override
  State<_MoreFiltersSheet> createState() => _MoreFiltersSheetState();
}

class _MoreFiltersSheetState extends State<_MoreFiltersSheet> {
  late Set<QuestionType> _types = {...widget.types};
  late Set<int> _difficulties = {...widget.difficulties};

  /// Short student-facing labels; the enum codes are internal.
  static const Map<QuestionType, String> _typeLabels = {
    QuestionType.mcqSingle: 'MCQ',
    QuestionType.mcqMulti: 'MCQ multi',
    QuestionType.numInt: 'Numeric',
    QuestionType.numDecimal: 'Decimal',
    QuestionType.matrixMatch: 'Matrix',
    QuestionType.assertionReason: 'A/R',
    QuestionType.paragraph: 'Paragraph',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          12,
          FeatureMetrics.pageHorizontal,
          12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question type', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in QuestionType.values)
                  FilterChip(
                    key: ValueKey('practice-type-${type.code}'),
                    label: Text(_typeLabels[type] ?? type.code),
                    selected: _types.contains(type),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _types.add(type);
                      } else {
                        _types.remove(type);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Difficulty', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var d = kMinDifficulty; d <= kMaxDifficulty; d++)
                  FilterChip(
                    key: ValueKey('practice-difficulty-$d'),
                    label: Text('D$d'),
                    selected: _difficulties.contains(d),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _difficulties.add(d);
                      } else {
                        _difficulties.remove(d);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  key: const ValueKey('practice-filters-clear'),
                  onPressed: () => setState(() {
                    _types = <QuestionType>{};
                    _difficulties = <int>{};
                  }),
                  child: const Text('Clear all'),
                ),
                const Spacer(),
                FilledButton(
                  key: const ValueKey('practice-filters-apply'),
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(_MoreFilters(_types, _difficulties)),
                  child: const Text('Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
