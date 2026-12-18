/// Deterministic display order for a question's options.
///
/// The bank's authored keys are heavily A-biased (always guessing A scored
/// about 49% on the authored pack), and practice/quick-test rendered options
/// in stored order. Rotating per question id fixes the display bias without
/// touching stored data: grading is by key, so correctness is unchanged,
/// and the same question always shows the same order (no flicker, tests are
/// deterministic).
library;

import 'question.dart';
import 'stable_hash.dart';

/// One option as displayed: the authored option and its display position.
///
/// [option] keeps the authored key - selection and grading use it - while
/// [label] is what the student reads. Showing the authored letter at a
/// rotated position made the letters read out of order (r87 panel).
final class DisplayOption {
  const DisplayOption({required this.option, required this.position});

  final QuestionOption option;

  /// 0-based position in the displayed list.
  final int position;

  /// A, B, C ... for the position.
  String get label => String.fromCharCode(0x41 + position);
}

/// The options of [question] in a stable, id-dependent rotated order,
/// labelled by position.
List<DisplayOption> displayOptions(Question question) {
  final options = question.options;
  final rotation = options.length < 2
      ? 0
      : stableHash(question.id) % options.length;
  return <DisplayOption>[
    for (var i = 0; i < options.length; i++)
      DisplayOption(
        option: options[(i + rotation) % options.length],
        position: i,
      ),
  ];
}
