/// The burst-drill slice: a short window that rotates across repeats.
///
/// Taking the first N questions every time made each repeat drill identical;
/// wrapping from a stored offset walks the paper instead.
library;

import 'dart:math' as math;

import '../../core/import/paper_import.dart';

/// Returns up to [count] questions starting at [offset] (wrapped).
List<PaperQuestion> burstSlice(
  List<PaperQuestion> questions,
  int offset,
  int count,
) {
  if (questions.isEmpty || count <= 0) return const <PaperQuestion>[];
  final take = math.min(count, questions.length);
  final start = offset % questions.length;
  return List<PaperQuestion>.unmodifiable(<PaperQuestion>[
    for (var index = 0; index < take; index++)
      questions[(start + index) % questions.length],
  ]);
}
