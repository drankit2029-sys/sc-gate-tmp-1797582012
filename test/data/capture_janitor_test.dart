import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/capture_janitor.dart';
import 'package:study_companion/data/db/capture_store.dart';

void main() {
  test('references come from cards and drafts, corrupt drafts ignored', () {
    final referenced = referencedCapturePaths(
      ['/c/from-card.jpg', null, ''],
      ['{"imagePath":"/c/from-draft.jpg"}', 'not json', '{"other":1}'],
    );

    expect(referenced, {'/c/from-card.jpg', '/c/from-draft.jpg'});
  });

  test('the sweep deletes only unreferenced captures', () async {
    final dir = await Directory.systemTemp.createTemp('captures_sweep_');
    addTearDown(() => dir.delete(recursive: true));
    final byCard = File('${dir.path}/card.jpg')..writeAsBytesSync([1]);
    final byDraft = File('${dir.path}/draft.jpg')..writeAsBytesSync([1]);
    final abandoned = File('${dir.path}/orphan.jpg')..writeAsBytesSync([1]);

    final removed = await sweepUnreferencedCaptures(
      {byCard.path, byDraft.path},
      directory: dir.path,
      minAge: Duration.zero,
    );

    expect(removed, 1);
    expect(byCard.existsSync(), isTrue);
    expect(byDraft.existsSync(), isTrue);
    expect(abandoned.existsSync(), isFalse);
  });

  test('fresh captures survive the age grace', () async {
    final dir = await Directory.systemTemp.createTemp('captures_grace_');
    addTearDown(() => dir.delete(recursive: true));
    final fresh = File('${dir.path}/just-shot.jpg')..writeAsBytesSync([1]);

    // A capture whose editor seeds its draft a moment later is not
    // abandoned: the default grace protects it.
    final removed = await sweepUnreferencedCaptures(
      const <String>{},
      directory: dir.path,
    );

    expect(removed, 0);
    expect(fresh.existsSync(), isTrue);
  });

  test('the sweep tolerates a missing folder', () async {
    final removed = await sweepUnreferencedCaptures(
      const <String>{},
      directory: '/tmp/definitely-not-a-captures-dir-42',
    );
    expect(removed, 0);
  });
}
