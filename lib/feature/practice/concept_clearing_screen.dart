/// Clears one concept: a worked example revealed step by step, then a
/// sibling question from the same chapter answered for real.
///
/// Technique (brief: concept-clearing-brief.md): worked example first, then
/// retrieval practice. Watching steps is never evidence - only the graded
/// follow-up is recorded, through the same recordAttempt path as Practice.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/question/concept_session.dart';
import '../../core/question/option_order.dart';
import '../../core/question/question.dart';
import '../common/feature_colors.dart';
import '../../data/repositories/question_repository.dart';
import '../common/feature_metrics.dart';

class ConceptClearingScreen extends StatefulWidget {
  const ConceptClearingScreen({
    super.key,
    required this.questions,
    required this.questionsRepo,
    this.chapterTitle,
    this.seed,
  });

  /// The chapter's questions (the session picks the example and follow-up).
  final List<Question> questions;
  final QuestionRepository questionsRepo;
  final String? chapterTitle;

  /// Selection seed; null uses the clock (tests pass a fixed one).
  final int? seed;

  @override
  State<ConceptClearingScreen> createState() => _ConceptClearingScreenState();
}

class _ConceptClearingScreenState extends State<ConceptClearingScreen> {
  late final ConceptSession? _session = ConceptSession.start(
    widget.questions,
    seed: widget.seed ?? (DateTime.now().millisecondsSinceEpoch & 0x7fffffff),
  );

  final Set<String> _selected = <String>{};
  QuestionGrade? _grade;
  bool _saving = false;

  /// From the screen opening (the worked example) to the graded follow-up.
  final Stopwatch _clock = Stopwatch()..start();

  Future<void> _checkFollowUp(Question question) async {
    final selected = _selected.toList()..sort();
    if (selected.isEmpty || _grade != null || _saving) return;
    final submitted = SubmittedAnswer.option(selected);
    final grade = gradeQuestion(question, submitted);
    setState(() {
      _grade = grade;
      _saving = true;
    });
    try {
      await widget.questionsRepo.recordSubmittedAttempt(
        question: question,
        submitted: submitted,
        grade: grade,
        mode: 'concept',
        timeSpentMs: _clock.elapsedMilliseconds,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This answer could not be saved to your history.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session = _session;
    return Scaffold(
      appBar: AppBar(title: Text(widget.chapterTitle ?? 'Clear a concept')),
      body: session == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
                child: Text(
                  'No worked example exists for this chapter yet. '
                  'Practice the questions instead.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              key: const ValueKey('concept-body'),
              padding: const EdgeInsets.fromLTRB(
                FeatureMetrics.pageHorizontal,
                8,
                FeatureMetrics.pageHorizontal,
                FeatureMetrics.listBottom,
              ),
              children: [
                Text('Worked example', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(session.example.stem, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 8),
                for (final display in displayOptions(session.example))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${display.label}. ${display.option.text}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                const SizedBox(height: 12),
                Card(
                  key: const ValueKey('concept-steps'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${session.step} of ${session.stepCount}',
                          key: const ValueKey('concept-step-counter'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < session.visibleSteps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '${i + 1}. ${session.visibleSteps[i]}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        const SizedBox(height: 4),
                        if (!session.stepsDone)
                          FilledButton.tonal(
                            key: const ValueKey('concept-next-step'),
                            onPressed: () => setState(session.nextStep),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(
                                FeatureMetrics.controlHeight,
                              ),
                            ),
                            child: const Text('Next step'),
                          ),
                      ],
                    ),
                  ),
                ),
                if (session.stepsDone) ...[
                  const SizedBox(height: FeatureMetrics.pageGap),
                  Text('Your turn', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (session.followUp == null)
                    Text(
                      'No second question in this chapter yet.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    _FollowUp(
                      question: session.followUp!,
                      multi: session.followUp!.type == QuestionType.mcqMulti,
                      selected: _selected,
                      grade: _grade,
                      saving: _saving,
                      onSelect: (key) => setState(() {
                        if (_grade != null) return;
                        if (session.followUp!.type == QuestionType.mcqMulti) {
                          if (!_selected.remove(key)) _selected.add(key);
                        } else {
                          _selected
                            ..clear()
                            ..add(key);
                        }
                      }),
                      onCheck: () => _checkFollowUp(session.followUp!),
                    ),
                ],
              ],
            ),
    );
  }
}

class _FollowUp extends StatelessWidget {
  const _FollowUp({
    required this.question,
    required this.multi,
    required this.selected,
    required this.grade,
    required this.saving,
    required this.onSelect,
    required this.onCheck,
  });

  final Question question;

  /// Multi-correct: tapping toggles instead of replacing the choice.
  final bool multi;
  final Set<String> selected;
  final QuestionGrade? grade;
  final bool saving;
  final ValueChanged<String> onSelect;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grade = this.grade;
    // After grading, say what the answer was and why: a verdict alone
    // teaches nothing.
    final answer = question.answer;
    final correctKeys = answer is OptionAnswer ? answer.keys : const <String>[];
    final labels = {
      for (final display in displayOptions(question))
        display.option.key: display.label,
    };
    final explanation = question.explanation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question.stem, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        for (final display in displayOptions(question))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              key: ValueKey('concept-option-${display.option.key}'),
              onPressed: grade != null
                  ? null
                  : () => onSelect(display.option.key),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  FeatureMetrics.controlHeight,
                ),
                backgroundColor: selected.contains(display.option.key)
                    ? scheme.secondaryContainer
                    : null,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${display.label}. ${display.option.text}'),
              ),
            ),
          ),
        if (grade == null)
          FilledButton(
            key: const ValueKey('concept-check'),
            onPressed: selected.isEmpty || saving ? null : onCheck,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            child: Text(multi ? 'Check answers' : 'Check answer'),
          )
        else ...[
          Text(
            grade.correct
                ? 'Correct - that is the concept cleared for today.'
                : 'Not yet. Re-read the steps above and try the question '
                      'again later.',
            key: const ValueKey('concept-verdict'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: grade.correct ? scheme.primary : errorTextOn(theme),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Correct answer: '
            '${correctKeys.map((key) => labels[key] ?? key).join(', ')}',
            key: const ValueKey('concept-answer-key'),
            style: theme.textTheme.bodyMedium,
          ),
          if (explanation != null && explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              explanation,
              key: const ValueKey('concept-explanation'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
