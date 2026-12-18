/// One chapter's lesson: authored teaching text, section by section.
///
/// Read-only and offline: the lesson pack is a bundled asset, so the screen
/// needs no repository and works on every platform.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/lesson/lesson.dart';
import '../common/feature_metrics.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lesson, this.onPractice});

  final Lesson lesson;

  /// Opens practice for this chapter; null hides the action (a lesson on a
  /// host without a question bank is still readable).
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson')),
      body: SafeArea(
        child: ListView(
          key: const ValueKey('lesson-body'),
          padding: const EdgeInsets.fromLTRB(
            FeatureMetrics.pageHorizontal,
            8,
            FeatureMetrics.pageHorizontal,
            FeatureMetrics.listBottom,
          ),
          children: [
            Text(lesson.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${lesson.sections.length} section${lesson.sections.length == 1 ? '' : 's'} · read at your own pace',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (onPractice != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('lesson-practice'),
                onPressed: onPractice,
                icon: const Icon(Icons.fitness_center),
                label: const Text('Practice this chapter'),
              ),
            ],
            const SizedBox(height: 12),
            for (final section in lesson.sections)
              _SectionCard(section: section),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final LessonSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: FeatureMetrics.pageGap),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(section.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(section.body, style: theme.textTheme.bodyMedium),
            if (section.formulas.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final formula in section.formulas)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          formula,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (section.example != null) ...[
              const SizedBox(height: 12),
              Text(
                'Worked example',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(section.example!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
