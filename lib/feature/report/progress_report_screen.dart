/// Exam-aware progress report: one card per exam track with real recorded
/// stats.
///
/// Opened from the dashboard. Every number comes from stored attempts through
/// [ExamProgress] - nothing is estimated, and a track with no evidence is not
/// shown at all. Design notes: colours are theme roles only, spacing uses
/// [FeatureMetrics], and the only action is Retry when the load failed.
library;

import 'package:material_ui/material_ui.dart';

import './exam_progress.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';

/// Whole-history progress grouped by exam.
class ProgressReportScreen extends StatefulWidget {
  const ProgressReportScreen({
    super.key,
    required this.questions,
    required this.attempts,
  });

  /// Practice-attempt source (question-level rows).
  final QuestionRepository questions;

  /// Mock/paper attempt source.
  final AttemptRepository attempts;

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  late Future<ExamProgressReport> _report;

  @override
  void initState() {
    super.initState();
    _report = _load();
  }

  Future<ExamProgressReport> _load() async {
    // Both reads are independent; start them before awaiting either.
    final practiceFuture = widget.questions.allAttempts();
    final mockFuture = widget.attempts.allAttempts();
    final practice = await practiceFuture;
    final mocks = await mockFuture;
    return summarizeExamProgress(
      questionAttempts: practice,
      mockAttempts: mocks,
    );
  }

  void _retry() {
    setState(() {
      _report = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress report')),
      body: FutureBuilder<ExamProgressReport>(
        future: _report,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorState(onRetry: _retry);
          }
          final report = snapshot.data;
          if (report == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (report.isEmpty) {
            return const _EmptyState();
          }
          final recorded = report.recorded.toList(growable: false);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              FeatureMetrics.pageHorizontal,
              FeatureMetrics.controlGap,
              FeatureMetrics.pageHorizontal,
              FeatureMetrics.listBottom,
            ),
            children: [
              for (var index = 0; index < recorded.length; index++) ...[
                if (index > 0) const SizedBox(height: FeatureMetrics.pageGap),
                _ExamProgressCard(progress: recorded[index]),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// One exam track's recorded stats.
class _ExamProgressCard extends StatelessWidget {
  const _ExamProgressCard({required this.progress});

  final ExamProgress progress;

  String get _bucketId => progress.bucket.name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accuracy = progress.accuracy;
    final averageTime = progress.averageTimePerQuestion;
    final bestMock = progress.bestMock;
    return Card(
      key: ValueKey('progress-report-exam-$_bucketId'),
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    progress.bucket.label,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (accuracy != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _percent(accuracy),
                        key: ValueKey('progress-report-accuracy-$_bucketId'),
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        'accuracy',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (progress.bucket == ExamBucket.other) ...[
              const SizedBox(height: FeatureMetrics.controlGap),
              Text(
                'Attempts with a missing or unrecognised exam tag.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (progress.attempted > 0) ...[
              const SizedBox(height: FeatureMetrics.controlGap),
              Text(
                '${progress.attempted} attempted · '
                '${progress.correct} correct',
                key: ValueKey('progress-report-counts-$_bucketId'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: FeatureMetrics.controlGap),
              Text(
                averageTime == null
                    ? 'No answer time recorded.'
                    : 'Average ${_durationLabel(averageTime)} per timed '
                          'question.',
                key: ValueKey('progress-report-time-$_bucketId'),
              ),
              if (progress.wrongBySubject.isNotEmpty) ...[
                const SizedBox(height: FeatureMetrics.controlGap),
                const _BlockHeading('Wrong by subject'),
                Text(
                  [
                    for (final entry in progress.wrongBySubject.entries)
                      '${entry.key} ${entry.value}',
                  ].join(' · '),
                  key: ValueKey('progress-report-subjects-$_bucketId'),
                ),
              ],
              if (progress.weakestChapters.isNotEmpty) ...[
                const SizedBox(height: FeatureMetrics.pageGap),
                const _BlockHeading('Weakest chapters'),
                Column(
                  key: ValueKey('progress-report-weakest-$_bucketId'),
                  children: [
                    for (final entry in progress.weakestChapters.entries.take(
                      3,
                    ))
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: FeatureMetrics.controlGap),
                          Text(
                            '${entry.value} wrong',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (progress.weakestChapters.length > 3)
                  Text(
                    'Top 3 of ${progress.weakestChapters.length} chapters '
                    'with wrong answers.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ],
            if (progress.mockCount > 0) ...[
              const SizedBox(height: FeatureMetrics.pageGap),
              const _BlockHeading('Mocks'),
              Text(
                _mockCountLabel(progress.mockCount),
                key: ValueKey('progress-report-mocks-$_bucketId'),
              ),
              if (bestMock == null)
                Text(
                  'No scored mock yet.',
                  key: ValueKey('progress-report-mock-best-$_bucketId'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                Text(
                  'Best ${_marks(bestMock.score)} / '
                  '${_marks(bestMock.maxScore)} '
                  '(${_percent(bestMock.fraction)})',
                  key: ValueKey('progress-report-mock-best-$_bucketId'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small secondary heading above a block of stats.
class _BlockHeading extends StatelessWidget {
  const _BlockHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: FeatureMetrics.controlGap),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Nothing recorded anywhere: say what will appear instead of showing zeroes.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.sectionGap),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insights_outlined, color: scheme.onSurfaceVariant),
            const SizedBox(height: FeatureMetrics.controlGap),
            Text(
              'No progress recorded yet',
              key: const ValueKey('progress-report-empty'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            Text(
              'Stats appear here once you practise questions or finish a '
              'mock.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Load failed: one honest line and the one action that can fix it.
class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.sectionGap),
        child: Column(
          key: const ValueKey('progress-report-error'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load the progress report.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: FeatureMetrics.controlGap),
            FilledButton(
              key: const ValueKey('progress-report-retry'),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// `75%` for a 0..1 share; `not recorded` when there is none.
String _percent(double? value) =>
    value == null ? 'not recorded' : '${(value * 100).round()}%';

/// Compact duration for a per-question average, e.g. `48s`, `1m 5s`, `2h 3m`.
String _durationLabel(Duration value) {
  final totalSeconds = value.inSeconds;
  if (totalSeconds < 60) return '${totalSeconds}s';
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  if (minutes < 60) {
    return seconds == 0 ? '${minutes}m' : '${minutes}m ${seconds}s';
  }
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
}

/// Trims a whole double (`720.0` -> `720`) but keeps a real fraction.
String _marks(double value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toStringAsFixed(1);

String _mockCountLabel(int count) =>
    count == 1 ? '1 mock recorded' : '$count mocks recorded';
