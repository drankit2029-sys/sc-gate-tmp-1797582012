// The generated diagram set stays complete: every manifest entry must exist.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';

void main() {
  test('every spec diagram in the manifest exists on disk', () {
    final raw = File('assets/question_bank/diagrams/manifest.json')
        .readAsStringSync();
    final manifest = jsonDecode(raw) as Map<String, Object?>;
    expect(manifest, isNotEmpty);
    for (final entry in manifest.entries) {
      final path = 'assets/question_bank/diagrams/${entry.key}';
      expect(
        File(path).existsSync(),
        isTrue,
        reason: '$path is missing (run tool/make_diagrams.py)',
      );
      final meta = entry.value as Map<String, Object?>;
      expect(meta['caption'], isA<String>());
      expect(meta['family'], isA<String>());
    }
  });

  test('every image a bundled pack references exists and is indexed', () {
    // A question pointing at a deleted figure degrades to a caption, but the
    // pack should never ship a broken reference in the first place.
    final manifest = jsonDecode(
      File('assets/question_bank/diagrams/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    const packs = [
      'assets/question_bank/seed_questions.json',
      'assets/question_bank/generated_v1.json',
      'assets/question_bank/authored_v1.json',
    ];
    final missing = <String>[];
    var referenced = 0;
    for (final path in packs) {
      final parsed = parseQuestionPack(File(path).readAsStringSync());
      for (final question in parsed.questions) {
        final image = question.imageAsset;
        if (image == null) continue;
        referenced++;
        if (!File(image).existsSync()) missing.add('${question.id} -> $image');
        // The manifest is the figure index: an unindexed file has no caption
        // metadata and is invisible to any audit of the diagram set.
        final name = image.split('/').last;
        if (!manifest.containsKey(name)) {
          missing.add('${question.id} -> $image (no manifest entry)');
        }
      }
    }
    expect(referenced, greaterThan(0));
    expect(missing, isEmpty);
  });
}
