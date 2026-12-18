/// One answer option row: letter badge + option text, optional check marks.
///
/// Practice and quick test carried near-identical private copies (r89
/// code-structure panel), so any visual or accessibility fix had to be made
/// twice. The row keeps the caller's widget key and the badge shape rule:
/// multi-select questions use a rounded square, single answers a circle.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/question/question.dart';
import 'feature_metrics.dart';
import 'motion.dart';

class OptionRow extends StatelessWidget {
  const OptionRow({
    required this.rowKey,
    required this.option,
    required this.label,
    required this.selected,
    required this.onTap,
    this.checked = false,
    this.isCorrect = false,
    this.multi = false,
    super.key,
  });

  /// Key for the tappable row (`practice-option-A`, ...). Kept per caller
  /// because widget tests and the golden flows find the rows by it.
  final Key rowKey;
  final QuestionOption option;

  /// Position letter (A, B, ...) shown to the student; [option].key is the
  /// authored identity used for selection and grading.
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Whether the answer has been checked, so feedback may show.
  final bool checked;

  /// Whether this option is one of the correct keys (only with [checked]).
  final bool isCorrect;

  /// Multi-select shape: a rounded square badge instead of a circle.
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = checked && isCorrect;
    final wrong = checked && selected && !isCorrect;

    final Color border;
    final Color background;
    if (correct) {
      border = scheme.primary;
      background = scheme.primaryContainer.withValues(alpha: 0.5);
    } else if (wrong) {
      border = scheme.error;
      background = scheme.errorContainer.withValues(alpha: 0.5);
    } else if (selected) {
      border = scheme.primary;
      background = scheme.surfaceContainerHighest;
    } else {
      border = scheme.outline;
      background = scheme.surface;
    }

    return Semantics(
      selected: selected,
      button: true,
      label:
          'Option $label: ${option.text}'
          '${correct ? ', correct answer' : ''}'
          '${wrong ? ', your answer, incorrect' : ''}',
      // The label above already carries the option text: without this the
      // row is announced twice, and the explicit action keeps it tappable.
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: rowKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: MotionTokens.durationOf(context, MotionTokens.selection),
          constraints: const BoxConstraints(
            minHeight: FeatureMetrics.omrOptionRowHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: multi ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: multi ? BorderRadius.circular(6) : null,
                  // No fill until selected: null renders transparent
                  // without a raw colour literal (design-system guard).
                  color: selected || correct ? border : null,
                  border: Border.all(color: border, width: 2),
                ),
                // A fixed 28 dp disc: at large text scales the letter must
                // shrink, not spill out of it (WCAG 1.4.4).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected || correct
                          ? scheme.onPrimary
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(option.text, style: theme.textTheme.bodyMedium),
              ),
              if (correct)
                Icon(Icons.check_circle, color: scheme.primary, size: 20),
              if (wrong) Icon(Icons.cancel, color: scheme.error, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
