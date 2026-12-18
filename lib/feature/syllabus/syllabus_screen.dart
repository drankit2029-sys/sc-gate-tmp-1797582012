/// The syllabus checklist: the locked 106-item seed grouped by subject, with
/// exam badges, unit labels and the six app-internal stage checkboxes.
///
/// Progress is read from and written to [ProgressRepository]; the stage names
/// are app-internal vocabulary (FEATURE_SET §1 row 5), never presented as an
/// exam fact. Tag-only exam units and quarantined legacy chapters live in the
/// seed's `tags`/`quarantined` lists and are deliberately never rendered here:
/// they are not seeded items and have no progress surface.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/syllabus/syllabus_seed.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_chip.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../common/scroll_end_hint.dart';
import '../../core/lesson/lesson.dart';
import 'lesson_loader.dart';
import 'lesson_screen.dart';
import 'syllabus_seed_loader.dart';
import 'syllabus_stages.dart';

/// Subjects in display order (matches the seed's canonical order).
const List<String> syllabusSubjects = <String>[
  'Physics',
  'Chemistry',
  'Biology',
  'Mathematics',
];

/// Exam filters offered by the screen.
const List<String> syllabusExams = <String>['NEET', 'JEE'];

/// The NEET/JEE syllabus checklist over the locked seed.
class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({
    super.key,
    required this.progress,
    this.loadSeed,
    this.loadLessons,
    this.onPracticeChapter,
  });

  final ProgressRepository progress;

  /// Asset loader; tests inject one that reads the real asset directly.
  final SyllabusSeedLoader? loadSeed;

  /// Lesson loader; null reads the bundled pack. A lesson is optional: a
  /// chapter without one simply has no Learn affordance.
  final LessonPackLoader? loadLessons;

  /// Opens practice for a chapter from its lesson; null hides the action.
  final void Function(String chapterId, String title)? onPracticeChapter;

  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends State<SyllabusScreen> {
  SyllabusSeed? _seed;
  LessonPack? _lessons;
  Object? _seedError;
  Object? _progressError;

  /// Stored stage count per syllabus item id (missing = not started).
  Map<String, int> _stages = const <String, int>{};
  StreamSubscription<List<ProgressRow>>? _progressSub;

  /// Selected subject filter; null means every subject.
  String? _subjectFilter;

  /// Selected exam filter (`NEET`/`JEE`); null means both.
  String? _examFilter;

  /// Item ids whose stage checkboxes are expanded.
  final Set<String> _expanded = <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_loadSeed());
    unawaited(_loadLessons());
    _progressSub = widget.progress.watchProgress().listen(
      _onProgress,
      onError: _onProgressError,
    );
  }

  @override
  void dispose() {
    unawaited(_progressSub?.cancel());
    super.dispose();
  }

  Future<void> _loadSeed() async {
    try {
      final seed = await (widget.loadSeed ?? loadSyllabusSeed)();
      if (!mounted) return;
      setState(() => _seed = seed);
    } catch (error) {
      if (!mounted) return;
      setState(() => _seedError = error);
    }
  }

  /// Lessons are optional: a missing or broken pack hides the Learn
  /// affordances instead of failing the checklist.
  Future<void> _loadLessons() async {
    try {
      final lessons = await (widget.loadLessons ?? loadLessonPack)();
      if (!mounted) return;
      setState(() => _lessons = lessons);
    } catch (_) {
      // The syllabus checklist still works without teaching text.
    }
  }

  void _openLesson(SyllabusItem item) {
    final lesson = _lessons?.forChapter(item.id);
    if (lesson == null) return;
    final onPractice = widget.onPracticeChapter;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => LessonScreen(
          lesson: lesson,
          onPractice: onPractice == null
              ? null
              : () => onPractice(item.id, item.title),
        ),
      ),
    );
  }

  Future<void> _retry() async {
    setState(() {
      _seedError = null;
      _progressError = null;
    });
    unawaited(_progressSub?.cancel());
    _progressSub = widget.progress.watchProgress().listen(
      _onProgress,
      onError: _onProgressError,
    );
    await _loadSeed();
  }

  void _onProgressError(Object error, StackTrace _) {
    if (mounted) setState(() => _progressError = error);
  }

  void _onProgress(List<ProgressRow> rows) {
    if (!mounted) return;
    setState(() {
      _stages = <String, int>{
        for (final row in rows) row.syllabusItemId: row.stageIndex,
      };
    });
  }

  int _stageFor(String itemId) => clampSyllabusStage(_stages[itemId] ?? 0);

  /// Persists [stageIndex], updating the row optimistically so the checkbox
  /// responds before the database stream round-trips.
  Future<void> _setStage(String itemId, int stageIndex) async {
    final clamped = clampSyllabusStage(stageIndex);
    final previous = _stages;
    setState(() {
      _stages = <String, int>{..._stages, itemId: clamped};
    });
    try {
      await widget.progress.setStage(itemId, clamped);
    } catch (error) {
      if (!mounted) return;
      setState(() => _stages = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save syllabus progress: $error')),
      );
    }
  }

  /// Row tap: advance one stage, wrapping back to "not started" after the
  /// last one. Offers an Undo - a row tap used to rewrite persisted progress
  /// with no way back.
  Future<void> _advance(String itemId) async {
    final current = _stageFor(itemId);
    final next = current >= syllabusStageCount ? 0 : current + 1;
    await _setStage(itemId, next);
    if (!mounted || _stageFor(itemId) != next) return; // the save failed
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next == 0
                ? 'Marked not started'
                : 'Stage $next of $syllabusStageCount marked',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => unawaited(_setStage(itemId, current)),
          ),
        ),
      );
  }

  void _onStageChip(String itemId, int stageIndex, bool selected) {
    // Checking stage i means stages 0..i are done; unchecking it clears it
    // and every later stage.
    unawaited(_setStage(itemId, selected ? stageIndex + 1 : stageIndex));
  }

  Future<void> _showStageMenu(SyllabusItem item) async {
    final current = _stageFor(item.id);
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (var stage = 0; stage <= syllabusStageCount; stage++)
              ListTile(
                key: ValueKey('syllabus-stage-option-$stage'),
                leading: Icon(
                  stage == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(
                  stage == 0 ? 'Not started' : syllabusStageLabels[stage - 1],
                ),
                onTap: () => Navigator.pop(context, stage),
              ),
          ],
        ),
      ),
    );
    if (selected != null) await _setStage(item.id, selected);
  }

  void _toggleExpanded(String itemId) {
    setState(() {
      if (!_expanded.remove(itemId)) _expanded.add(itemId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syllabus')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final error = _seedError ?? _progressError;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text('Could not load the syllabus: $error'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => unawaited(_retry()),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    final seed = _seed;
    if (seed == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      // Stretch keeps the horizontally scrollable filter rows full-width:
      // a shrink-wrapped SingleChildScrollView would be centred by the
      // default centre alignment, shifting the exam row ~21dp right of the
      // subject row's 16dp grid line whenever its chips fit the viewport.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SyllabusHeader(seed: seed, stages: _stages),
        _subjectFilters(),
        _examFilters(),
        // Page rule on the 16 dp content grid; it used to bleed to x=0 while
        // every chip and card below starts at x=16.
        const Divider(
          height: 1,
          indent: FeatureMetrics.pageHorizontal,
          endIndent: FeatureMetrics.pageHorizontal,
        ),
        Expanded(child: _itemList(seed)),
      ],
    );
  }

  /// One filter chip: a full 48 dp tap target, label padding that grows the
  /// painted pill past 44 dp, and an explicit selected state (accent-container
  /// fill, on-container checkmark/label, heavier label) that differs
  /// measurably from the card-plane unselected chip. The chip side is
  /// theme-owned, not overridden here.
  ///
  /// Role mapping: `primary` is the action fill (CTAs); `secondaryContainer`
  /// is the selected/identity container, always paired with
  /// `onSecondaryContainer`. The vault's cause chips use the same pair, so
  /// selection has one fill in both themes (measured #3E3A66 light,
  /// #BCC4EF dark on both screens).
  ///
  /// The chip rows are horizontal scrollers. A chip that runs past the right
  /// edge (x410 in the golden) is a scroll position with no scrollbar in a
  /// static frame, not a broken 16 px margin; [ScrollEdgeFade] adds the
  /// missing affordance by fading the row's trailing edge while there is
  /// still content to the right.
  Widget _filterChip({
    required Key key,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    // Same widget as the vault cause filters (lib/feature/common/
    // feature_chip.dart): one height floor, one label padding, one state pair.
    return featureFilterChip(
      context,
      key: key,
      label: label,
      selected: selected,
      onSelected: onSelected,
    );
  }

  Widget _subjectFilters() {
    // Chip widths are label-driven: the selected "All subjects" fill is 138 px
    // and "All exams" is 126 px because the labels differ; the next chips are
    // 84 ("Physics") and 99 ("NEET only"). Same component, different content -
    // not a metrics drift to equalise.
    return ScrollEdgeFade(
      key: const ValueKey('syllabus-subject-filter-fade'),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Round-61: the header's bottom pad is 0, so the first chip row
        // starts on the header edge; this used to add 4 more.
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          0,
          FeatureMetrics.pageHorizontal,
          0,
        ),
        child: Row(
          children: [
            _filterChip(
              key: const ValueKey('syllabus-subject-all'),
              label: 'All subjects',
              selected: _subjectFilter == null,
              onSelected: (_) => setState(() => _subjectFilter = null),
            ),
            for (final subject in syllabusSubjects)
              Padding(
                padding: const EdgeInsets.only(
                  left: FeatureMetrics.filterChipGap,
                ),
                child: _filterChip(
                  key: ValueKey('syllabus-subject-filter-$subject'),
                  label: subject,
                  selected: _subjectFilter == subject,
                  onSelected: (selected) => setState(
                    () => _subjectFilter = selected ? subject : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _examFilters() {
    return ScrollEdgeFade(
      key: const ValueKey('syllabus-exam-filter-fade'),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Round-56 census (both themes): row 1 was painted y158-209 and row
        // 2 y214-265, a 4 px outline-to-outline gap - half the 8 px the
        // chips keep horizontally ([FeatureMetrics.filterChipGap]) and the
        // list rhythm ([FeatureMetrics.controlGap]). Two rows of 48 px
        // targets are the tightest interactive spacing on the screen, so
        // the shared 8 px token now separates them (subject row bottom 0 +
        // this 8, as the scroll padding's top inset).
        // Round-61: bottom pad 8 -> 4 above the page divider (the row
        // already keeps the 8 px control gap as its top inset).
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.controlGap,
          FeatureMetrics.pageHorizontal,
          4,
        ),
        child: Row(
          children: [
            _filterChip(
              key: const ValueKey('syllabus-exam-all'),
              label: 'All exams',
              selected: _examFilter == null,
              onSelected: (_) => setState(() => _examFilter = null),
            ),
            for (final exam in syllabusExams)
              Padding(
                padding: const EdgeInsets.only(
                  left: FeatureMetrics.filterChipGap,
                ),
                child: _filterChip(
                  key: ValueKey('syllabus-exam-$exam'),
                  label: '$exam only',
                  selected: _examFilter == exam,
                  onSelected: (selected) =>
                      setState(() => _examFilter = selected ? exam : null),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _itemList(SyllabusSeed seed) {
    final visible = seed.items
        .where((item) {
          if (_subjectFilter != null && item.subject != _subjectFilter) {
            return false;
          }
          if (_examFilter != null && !item.hasExam(_examFilter!)) return false;
          return true;
        })
        .toList(growable: false);

    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.filter_alt_off_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              const Text('No syllabus items match these filters.'),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() {
                  _subjectFilter = null;
                  _examFilter = null;
                }),
                child: const Text('Clear filters'),
              ),
            ],
          ),
        ),
      );
    }

    final grouped = <String, List<SyllabusItem>>{};
    for (final item in visible) {
      grouped.putIfAbsent(item.subject, () => <SyllabusItem>[]).add(item);
    }

    final children = <Widget>[];
    for (final subject in syllabusSubjects) {
      final items = grouped[subject];
      if (items == null || items.isEmpty) continue;
      final done = items
          .where((item) => _stageFor(item.id) >= syllabusStageCount)
          .length;
      children.add(
        Padding(
          key: ValueKey('syllabus-subject-$subject'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Text(subject, style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(
                '$done/${items.length}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
      for (final item in items) {
        children.add(
          _SyllabusItemTile(
            item: item,
            stage: _stageFor(item.id),
            expanded: _expanded.contains(item.id),
            onAdvance: () => _advance(item.id),
            onLongPress: () => unawaited(_showStageMenu(item)),
            onToggleExpanded: () => _toggleExpanded(item.id),
            hasLesson: _lessons?.forChapter(item.id) != null,
            onOpenLesson: () => _openLesson(item),
            onStageChip: (index, selected) =>
                _onStageChip(item.id, index, selected),
          ),
        );
      }
    }

    return ScrollEndHint(
      // Round-42 re-check of the "bottom bar clipped at y890" report (PIL
      // exact counts, syllabus_light/dark): the last golden row is a slice of
      // the next item card, not a bar laid out past the viewport - y890 is
      // card fill #FBFAFF 274 px (#3C3E46 dark), the two-tone stage block
      // #8A5F86 43 px + #3E3A66 33 px (one #BCC4EF 76 px dark), the 2 px card
      // side 4 px, text AA, and the 32 px page margin. The list starts at
      // offset 0 with 106 chapters + group headers, far taller than the 891 px
      // viewport (maxScrollExtent > 0), so the viewport ends mid-list and the
      // 24 px bottom padding is reached by scrolling. No layout change.
      child: ListView(
        // Rows keep the same 16 dp page edge as the header and filter rows;
        // the theme's cards have zero margin, so the card edge is that same
        // 16 dp grid line.
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          0,
          FeatureMetrics.pageHorizontal,
          24,
        ),
        children: children,
      ),
    );
  }
}

/// Track tone behind the header progress ring.
///
/// Round-50 census (411x891 light golden): the old track was the theme's
/// surfaceContainerHighest (#C4BFD2) on the page (#CEC9D9) = 1.11:1, under the
/// 3:1 graphic floor and effectively invisible. A darker track cannot satisfy
/// both sides at once: #676474 clears the page (3.55:1) but is only 1.27:1
/// against the primary arc (#495386). The track therefore gets its own muted
/// tone between them: #A8A3B9 measures 1.51:1 on the page (the unfilled
/// remainder stays visible) and 3.00:1 against the arc (the progress still
/// dominates). Dark keeps surfaceContainerHighest (#5E6068), which is 3.05:1
/// on the dark page.
///
/// Round-51 re-check: the two constraints already pin the tone. With the arc
/// at L 0.0932, arc/track >= 3 requires the track to be at least L 0.3797;
/// against the page (L 0.599) the darkest allowed track is at most 1.51:1.
/// The shipped #A8A3B9 is L 0.3803 - 0.0006 above that floor, i.e. within
/// 0.002 of the theoretical best page contrast - so no tone can raise the
/// page separation without dropping the arc below 3:1. The track stays; the
/// % label carries the value.
Color _ringTrackColor(ThemeData theme) => theme.brightness == Brightness.light
    ? const Color(0xFFA8A3B9)
    : theme.colorScheme.surfaceContainerHighest;

/// Overall completion ring plus per-subject progress.
class _SyllabusHeader extends StatelessWidget {
  const _SyllabusHeader({required this.seed, required this.stages});

  final SyllabusSeed seed;
  final Map<String, int> stages;

  int _done(Iterable<SyllabusItem> items) => items
      .where((item) => (stages[item.id] ?? 0) >= syllabusStageCount)
      .length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = seed.items.length;
    final completed = _done(seed.items);
    final fraction = total == 0 ? 0.0 : completed / total;

    return Padding(
      // Round-61 (syllabus_light/dark, 411x891): the header stack from the
      // AppBar rule (y55) to the page divider was 222 rows. The ring is not
      // the height driver - the text column is - so the 64 -> 56 ring saves
      // visual weight, and the 20 px height saving comes from the gaps:
      // header top 12 -> 8, bottom 4 -> 0, title/helper 2 -> 0, helper/wrap
      // 6 -> 4, subject-row top 4 -> 0, exam-row bottom 8 -> 4. The divider
      // moves y278 -> y258 and the first card y327 -> y307.
      key: const ValueKey('syllabus-header'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        key: const ValueKey('syllabus-header-row'),
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: TweenAnimationBuilder<double>(
                    key: const ValueKey('syllabus-ring-animation'),
                    tween: Tween<double>(begin: 0, end: fraction),
                    duration: MotionTokens.durationOf(
                      context,
                      MotionTokens.progress,
                    ),
                    curve: MotionTokens.progressCurve,
                    builder: (context, animated, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          // r33 light golden: the 6 px track is 973 px at a
                          // 68x68 bbox (x14-81 y75-142; the 64 px box is at
                          // x16-79, so the stroke overhangs 3 px per side).
                          // r50 re-count: 990 exact px at x13-81/y74-143, its
                          // colour was surfaceContainerHighest (#C4BFD2) on
                          // the page (#CEC9D9) = 1.11:1, under 3:1.
                          // It now uses the dedicated muted track tone -
                          // #A8A3B9 = 1.51:1 on the page and 3.00:1 against
                          // the primary arc #495386 (see _ringTrackColor).
                          // The % label inside the ring stays onSurface on
                          // the page (10.59:1 light), AA.
                          //
                          // Round-61: the box is 56 (not 64), so the same
                          // 6 px stroke leaves a 44 px hole for the
                          // labelLarge % text; only the ring's outer box
                          // shrinks, the stroke and colours are unchanged.
                          child: CircularProgressIndicator(
                            value: animated,
                            strokeWidth: 6,
                            backgroundColor: _ringTrackColor(theme),
                          ),
                        ),
                        Text(
                          '${(animated * 100).round()}%',
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completed/$total chapters',
                  key: const ValueKey('syllabus-overall-progress'),
                  style: theme.textTheme.titleMedium,
                ),
                // Round-61: the 2 px title/helper gap and the 6 px
                // helper/wrap gap were the remaining slack in the text
                // column; the line boxes carry their own leading, so the
                // helper now follows directly and the subject run sits 4
                // below it.
                Text(
                  'A chapter counts as complete after all six stages.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  children: [
                    for (final subject in syllabusSubjects)
                      Text(
                        '$subject ${_done(seed.itemsForSubject(subject))}/'
                        '${seed.countForSubject(subject)}',
                        key: ValueKey('syllabus-subject-progress-$subject'),
                        style: theme.textTheme.labelSmall,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One syllabus item: tap advances the stage, long-press picks a stage, the
/// chevron expands the six stage checkboxes.
class _SyllabusItemTile extends StatelessWidget {
  const _SyllabusItemTile({
    required this.item,
    required this.stage,
    required this.expanded,
    required this.onAdvance,
    required this.onLongPress,
    required this.onToggleExpanded,
    required this.hasLesson,
    required this.onOpenLesson,
    required this.onStageChip,
  });

  final SyllabusItem item;
  final int stage;
  final bool expanded;
  final bool hasLesson;
  final VoidCallback onOpenLesson;
  final VoidCallback onAdvance;
  final VoidCallback onLongPress;
  final VoidCallback onToggleExpanded;
  final void Function(int stageIndex, bool selected) onStageChip;

  String get _unitLabel {
    final neet = item.unitRef['NEET'];
    final jee = item.unitRef['JEE'];
    if (neet != null && neet == jee) return neet;
    final parts = <String>[
      if (neet != null && neet.isNotEmpty) 'NEET $neet',
      if (jee != null && jee.isNotEmpty) 'JEE $jee',
    ];
    if (parts.isNotEmpty) return parts.join(' · ');
    final classLevel = item.classLevel;
    return classLevel == null ? '' : 'Class $classLevel';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unitLabel = _unitLabel;
    return Card(
      // Horizontal margin stays zero (the list's 16px padding is the card
      // edge); 4px vertically keeps adjacent 2px card sides from merging into
      // one 4px band. Two stacked cards are therefore 8 px apart
      // ([FeatureMetrics.controlGap], the list-row rhythm): round-46 exact
      // page bands y419-426, y523-530, y627-634, y731-738, y835-842 in both
      // themes. The pitch is row height + 8 (72 since round 58 shrank the tag
      // row; it was 104).
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: ValueKey('syllabus-item-${item.id}'),
                  onTap: onAdvance,
                  onLongPress: onLongPress,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item.title, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final exam in item.exams)
                                _ExamBadge(
                                  key: ValueKey(
                                    'syllabus-exam-badge-${item.id}-$exam',
                                  ),
                                  exam: exam,
                                ),
                              if (unitLabel.isNotEmpty)
                                Text(
                                  unitLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                '$stage/$syllabusStageCount',
                key: ValueKey('syllabus-item-stage-${item.id}'),
                style: theme.textTheme.labelMedium,
              ),
              // The Row spans the card box (Material's shape border paints
              // over its edge; it does not inset content). A bare 48
              // IconButton therefore ended flush at the box edge (x394),
              // 16 px past the content rail the vault menu and settings
              // chevrons share (x378). The padding below puts the target box
              // on that rail; measured 16 inset in both the 411 golden and
              // the 800-wide widget test.
              Padding(
                // The Row spans the card box (the shape border paints over
                // its edge, it does not inset content), so the full 16 rail
                // comes from here: target box ends 16 inside the card box.
                padding: const EdgeInsets.only(
                  right: FeatureMetrics.pageHorizontal,
                ),
                child: IconButton(
                  key: ValueKey('syllabus-expand-${item.id}'),
                  tooltip: expanded ? 'Hide stages' : 'Show stages',
                  onPressed: onToggleExpanded,
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                ),
              ),
            ],
          ),
          // Stage detail grows in instead of popping; the keys stay on the
          // stage checks and are only built when expanded.
          AnimatedSize(
            duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (hasLesson)
                              TextButton.icon(
                                key: ValueKey('syllabus-lesson-${item.id}'),
                                onPressed: onOpenLesson,
                                icon: const Icon(Icons.menu_book, size: 18),
                                label: const Text('Learn this chapter'),
                              ),
                            for (
                              var index = 0;
                              index < syllabusStageCount;
                              index++
                            )
                              _StageCheck(
                                key: ValueKey(
                                  'syllabus-stage-${item.id}-$index',
                                ),
                                label: syllabusStageLabels[index],
                                checked: stage >= index + 1,
                                onChanged: (selected) =>
                                    onStageChip(index, selected),
                              ),
                          ],
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// One app-internal stage checkbox with its label.
class _StageCheck extends StatelessWidget {
  const _StageCheck({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!checked),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          // The checkbox's compact visual density shaves its own target below
          // 48dp; the row reserves the full Material minimum so the tappable
          // area stays 48dp high.
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: checked,
                  onChanged: (value) => onChanged(value ?? false),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
                Text(label, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small NEET/JEE membership badge.
///
/// A tag, not a control: it has no tap handler, so the WCAG 2.5.8 target
/// minimum does not apply and it must not claim a 48 dp target.
///
/// Round-58 census (syllabus golden, 411x891, exact-colour masks): the pill
/// was 48 tall (16 px label line + 2 * 16 vertical padding) inside a 56 px
/// reservation, and it was the tallest thing in the item row. The 96 px card
/// box was 8 top pad + 20 title line + 4 gap + 56 badge row + 8 bottom pad
/// (92 px visible fill inside the 2 px side), so the non-interactive badge
/// owned 58% of the box: the golden showed five full cards and a clipped
/// sixth. The pill is now 24 tall (16 + 2 * 4) with no reservation: the card
/// box is 64 (60 fill) at a 72 pitch (8 + 20 + 4 + 24 + 8), seven full cards
/// per viewport. The row's InkWell keeps its own 56 dp minimum and the
/// trailing expand IconButton its 48 dp target, so no control shrinks.
///
/// Round-45 note on the "clipped caption ink at 2.74" report: the #7B8099 it
/// measured at the bottom edge is not caption text. It is the 1 px AA column
/// at the badge's right edge (x=75, running most of each 48 px badge block -
/// 40 px, the 4 px rounded corners excluded - and repeating on every item
/// card) - 49% #BCC4EF over the #3C3E46 card (per-channel RGB error 0.81).
/// The badge core is #BCC4EF, 6.23:1 on the card, and the real bottom
/// caption's ink cores are #F5F3F9 (9.68:1) and #EAE8F0 (8.78:1), both AA.
/// No text role is involved.
class _ExamBadge extends StatelessWidget {
  const _ExamBadge({super.key, required this.exam});

  final String exam;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = exam == 'NEET'
        ? scheme.tertiaryContainer
        : scheme.secondaryContainer;
    final foreground = exam == 'NEET'
        ? scheme.onTertiaryContainer
        : scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        // The fill is the badge's identity and clears 3:1 on the card
        // (tertiary #745D92 5.43:1, secondary #3E3A66 10.1:1 light); the
        // label uses the matching on-colour. No decorative white side.
      ),
      child: Text(
        exam,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}
