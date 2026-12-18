/// Matrix-match answer input shared by practice and the quick test (R3-12).
///
/// One row of toggle chips per row key. Columns are the union of the
/// question's option keys and the keys the answer mapping points at, so a
/// pack that only names columns in its mapping still renders. Grading stays
/// in the engine ([gradeQuestion]): this widget only records the selection.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/question/question.dart';

class MatrixInput extends StatelessWidget {
  const MatrixInput({
    super.key,
    required this.question,
    required this.selected,
    required this.checked,
    required this.onToggle,
  });

  final Question question;

  /// `row key -> selected column keys`.
  final Map<String, Set<String>> selected;

  /// True after grading: chips become read-only.
  final bool checked;

  /// Null disables every chip (graded).
  final void Function(String row, String col)? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answer = question.answer;
    final mapping = answer is MatrixAnswer
        ? answer.mapping
        : const <String, List<String>>{};
    final optionText = <String, String>{
      for (final o in question.options) o.key: o.text,
    };
    // Row keys are options too, but a row must never be offered as a match
    // for itself: columns are the remaining option keys plus any key only
    // the mapping names.
    final cols = <String>{
      for (final key in optionText.keys)
        if (!mapping.containsKey(key)) key,
      for (final vals in mapping.values) ...vals,
    }.toList()..sort();
    final rows = mapping.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  optionText[row] == null
                      ? 'Item $row'
                      : '$row. ${optionText[row]}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final col in cols)
                      FilterChip(
                        key: ValueKey('matrix-$row-$col'),
                        label: Text(
                          optionText[col] == null
                              ? col
                              : '$col. ${optionText[col]}',
                        ),
                        selected: selected[row]?.contains(col) ?? false,
                        onSelected: onToggle == null
                            ? null
                            : (_) => onToggle!(row, col),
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
