/// Which saved capture files something still references.
///
/// A capture is referenced by a card's image path or by an editor draft
/// (drafts survive a quit so resume keeps working). Anything else is
/// abandoned - the editor was quit, or the process died mid-flow - and is
/// swept at startup by `sweepUnreferencedCaptures` (capture store).
library;

import 'dart:convert';

/// The set of file paths a card or draft still points at.
Set<String> referencedCapturePaths(
  Iterable<String?> cardImagePaths,
  Iterable<String> draftJsons,
) {
  final referenced = <String>{
    for (final path in cardImagePaths)
      if (path != null && path.isNotEmpty) path,
  };
  for (final raw in draftJsons) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded['imagePath'] is String) {
        final path = decoded['imagePath'] as String;
        if (path.isNotEmpty) referenced.add(path);
      }
    } on FormatException {
      // A corrupt draft references nothing.
    }
  }
  return referenced;
}
