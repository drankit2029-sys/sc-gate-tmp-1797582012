/// Post-attempt result surface for the digital OMR (M5a).
///
/// Shows the raw score with the honest "not a percentile" framing
/// (FEATURE_SET §8-M5: raw-score + disclaimer, never rank prediction), the
/// correct/wrong/unattempted counts, the per-chapter breakdown and, for the
/// burst drill, a per-question set review (FEATURE_SET §3-A3).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../common/feature_metrics.dart';
import '../common/scroll_end_hint.dart';
import 'omr_engine.dart';
import 'omr_mode.dart';
import 'omr_timer.dart';

/// Read-only result screen; the parent owns re-attempt/done navigation.
class OmrResultView extends StatelessWidget {
  const OmrResultView({
    super.key,
    required this.result,
    required this.paper,
    required this.mode,
    this.timeSpent = const <int, Duration>{},
    required this.onReattempt,
    required this.onDone,
    this.saveError,
    this.draftSaved = true,
    this.showPerQuestionReview,
    this.onAddWrongAnswersToVault,
    this.chapterTitles = const <String, String>{},
  });

  final OmrResult result;
  final PaperImport paper;
  final OmrMode mode;

  /// Live per-question times from the run; empty reads the times stored in
  /// [result] (a resumed or historical attempt).
  final Map<int, Duration> timeSpent;
  final VoidCallback onReattempt;
  final VoidCallback onDone;

  /// Set when persisting the attempt to the Attempts table failed.
  final String? saveError;

  /// Whether the fallback draft write succeeded after [saveError]; the
  /// reassurance below must not promise a draft that is not on disk.
  final bool draftSaved;

  /// Forces the per-question review on or off; null keeps the M5a rule
  /// (review only for the burst drill). The JEE CBT passes true.
  final bool? showPerQuestionReview;

  /// Syllabus id -> chapter title; an unknown id is shown as-is.
  final Map<String, String> chapterTitles;

  /// Bulk "add every wrong answer to the Vault" action; null hides it (the
  /// attempt was not saved, or the surface has no Vault access).
  final Future<void> Function(List<QuestionResult> wrong)?
  onAddWrongAnswersToVault;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isJee =
        paper.examConfig == ExamConfigs.jeeMain ||
        paper.examConfig == ExamConfigs.jeeAdvanced;
    // The section is collapsed by default, so it costs nothing to offer it
    // everywhere: a full mock used to hide the per-question review while the
    // JEE screen always passed true.
    final review = showPerQuestionReview ?? true;
    final chapters = result.chapterBreakdown.values.toList()
      ..sort((a, b) => b.marks.compareTo(a.marks));

    return ScrollEndHint(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            mode == OmrMode.burstDrill
                ? 'Burst drill complete'
                : 'Attempt complete',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${paper.sourceLabel} · ${paper.sittingLabel}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              // One card inner inset app-wide (docs/UX_DESIGN.md §3.1: card
              // content -> 16). The old 20 put this card's content 4 px right
              // of every other card's x34 rail; the review card had the same
              // 20 and was consolidated to [FeatureMetrics.cardPadding].
              padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
              child: Column(
                children: [
                  Text(
                    'Raw score',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    result.scoreLabel,
                    key: const ValueKey('omr-result-score'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isJee
                        ? 'Raw score only. JEE (Main) merit uses percentile NTA '
                              'scores normalised across shifts; this offline app '
                              'cannot compute your percentile.'
                        : 'Raw score only. This is not a percentile or rank '
                              'prediction: NEET merit is computed by NTA and this '
                              'offline app cannot compute your percentile.',
                    key: const ValueKey('omr-raw-score-disclaimer'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(
                label: 'Correct',
                value: result.correct,
                color: theme.colorScheme.primary,
              ),
              _StatChip(
                label: 'Wrong',
                value: result.wrong,
                color: theme.colorScheme.error,
              ),
              _StatChip(
                label: 'Unattempted',
                value: result.unattempted,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              if (result.droppedAwarded > 0)
                _StatChip(
                  label: 'Dropped · +4 each',
                  value: result.droppedAwarded,
                  color: theme.colorScheme.tertiary,
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (review) ...[
            Card(
              key: ValueKey(
                mode == OmrMode.burstDrill
                    ? 'omr-burst-review'
                    : 'omr-question-review',
              ),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(
                  mode == OmrMode.burstDrill ? 'Set review' : 'Question review',
                ),
                subtitle: const Text('Answers, marks and time per question'),
                children: [
                  for (final question in result.perQuestion)
                    _reviewTile(theme, question),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text('Chapter breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            key: const ValueKey('omr-chapter-breakdown'),
            child: Column(
              children: [
                if (chapters.isEmpty)
                  const ListTile(title: Text('No questions in this paper')),
                for (var i = 0; i < chapters.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    dense: true,
                    title: Text(
                      chapterTitles[chapters[i].syllabusItemId] ??
                          chapters[i].syllabusItemId,
                      style: theme.textTheme.bodySmall,
                    ),
                    subtitle: Text(
                      '${chapters[i].correct} correct · '
                      '${chapters[i].wrong} wrong · '
                      '${chapters[i].unattempted} unattempted'
                      '${chapters[i].dropped > 0 ? ' · ${chapters[i].dropped} dropped' : ''}',
                    ),
                    trailing: Text(
                      '${chapters[i].marks}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: chapters[i].marks > 0
                            ? theme.colorScheme.primary
                            : chapters[i].marks < 0
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('omr-reattempt'),
            onPressed: onReattempt,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('Re-attempt'),
          ),
          if (onAddWrongAnswersToVault != null &&
              result.perQuestion.any((q) => q.correct == false)) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('omr-add-wrongs'),
              onPressed: () => onAddWrongAnswersToVault!(
                result.perQuestion.where((q) => q.correct == false).toList(),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  FeatureMetrics.controlHeight,
                ),
              ),
              icon: const Icon(Icons.playlist_add),
              label: const Text('Add wrong answers to Vault'),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('omr-done'),
            onPressed: onDone,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            child: const Text('Done'),
          ),
          const SizedBox(height: 12),
          if (saveError != null)
            Text(
              draftSaved
                  ? 'Attempt not saved (your answers are kept as a draft to '
                        'resume): $saveError'
                  : 'Attempt not saved, and the draft could not be written '
                        'either - your answers may be lost: $saveError',
              key: const ValueKey('omr-save-error'),
              style: TextStyle(color: theme.colorScheme.error),
            )
          else
            Text(
              'Attempt saved to history.',
              key: const ValueKey('omr-saved'),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  Widget _reviewTile(ThemeData theme, QuestionResult question) {
    final spent =
        timeSpent[question.index] ??
        Duration(milliseconds: question.timeSpentMs);
    // Heuristic guessed-correct flag (A3): a correct answer in under 20 s is
    // surfaced for the student to judge, never asserted as a fact.
    final fastCorrect =
        question.correct == true &&
        !question.dropped &&
        spent < const Duration(seconds: 20);
    final givenKeys = question.givenKeys;
    final expectedKeys = question.expectedKeys;
    // Numeric (JEE Section B) answers are raw integers, not 1-based options.
    final isNumeric =
        question.index < paper.questions.length &&
        paper.questions[question.index].type == QuestionType.numeric;
    // The single-key text stays exactly as before; a multi key joins with
    // commas (one label per selected/correct option).
    String label(List<int> keys) =>
        isNumeric ? keys.join(', ') : keys.map((key) => key + 1).join(', ');
    final scheme = theme.colorScheme;
    // The seed's tertiary is not a theme-controlled token, so its contrast is
    // unpredictable; onSurface is AA on both card planes by construction
    // (16.50:1 light, 12.32:1 dark) and still reads as the neutral "dropped"
    // state, distinct from primary/error/onSurfaceVariant.
    final color = question.dropped
        ? scheme.onSurface
        : question.correct == true
        ? scheme.primary
        : givenKeys.isEmpty
        ? scheme.onSurfaceVariant
        : scheme.error;
    final title = question.dropped
        ? 'Dropped · +${question.marks} awarded'
        : givenKeys.isEmpty
        ? 'Unattempted · 0'
        : 'Your answer: ${label(givenKeys)} · Key: ${label(expectedKeys)}';
    // Bank mocks carry the bank's explanation and worked steps; a text paper
    // usually has none.
    final paperQuestion = question.index < paper.questions.length
        ? paper.questions[question.index]
        : null;
    final explanation = paperQuestion?.explanation;
    final solutionSteps = paperQuestion?.solutionSteps ?? const <String>[];

    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: color.withValues(alpha: 0.15),
        child: Text(
          '${question.index + 1}',
          style: TextStyle(color: scheme.onSurface, fontSize: 12),
        ),
      ),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatMmSs(spent)} spent'
            '${fastCorrect ? ' · fast answer, possible guess' : ''}',
          ),
          if (explanation != null && explanation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(explanation),
            ),
          for (var i = 0; i < solutionSteps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${i + 1}. ${solutionSteps[i]}'),
            ),
        ],
      ),
      trailing: Text(
        '${question.marks > 0 ? '+' : ''}${question.marks}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        // §3.3 saturation budget: a read-only count is a neutral chip with the
        // semantic hue as a small dot, never a filled tint. The old 12% tint
        // repeated the word beside it and made four counts read like four
        // selected filters. The card tone (not the Highest tone) keeps every
        // dot >= 3:1 in both themes - the light tertiary dot is 2.89:1 on
        // surfaceContainerHighest but 4.98:1 here - and the 2 px outlineVariant
        // side is the app's documented boundary on the page (3.94 light /
        // 6.67 dark).
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The semantic hue stays as a small dot: coloured *text* on the
          // tint failed AA (green/red/orange are 2-3.8:1 on the dark card).
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '$value',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
