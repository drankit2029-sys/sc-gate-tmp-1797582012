/// Persistence for answer-key edits made after an import.
///
/// The stored raw paper JSON is what a resumed attempt re-imports, so without
/// this an edited key (or a keyless paper fixed in the editor) would come
/// back as the original and a corrected question would grade wrong on resume.
library;

import 'dart:convert';

import '../../core/import/paper_import.dart';

/// Settings key holding the edited key list for [paperId].
String paperKeysSetting(String paperId) => 'omr.keys.$paperId';

/// Encodes the current key of every question.
String encodePaperKeys(PaperImport paper) =>
    jsonEncode([for (final question in paper.questions) question.correctKey]);

/// Applies stored key edits to [paper]; unreadable or mismatched data is
/// ignored (the paper stays as imported).
PaperImport applyPaperKeys(PaperImport paper, String? stored) {
  if (stored == null) return paper;
  List<int> keys;
  try {
    // Eager: a lazy cast would throw outside this guard on first index.
    keys = List<int>.from(jsonDecode(stored) as List);
  } catch (_) {
    return paper;
  }
  if (keys.length != paper.questions.length) return paper;
  return paper.withQuestions([
    for (var index = 0; index < keys.length; index++)
      paper.questions[index].withCorrectKey(keys[index]),
  ]);
}
