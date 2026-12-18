// The picker's cache copy is deleted after import; user files are not.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:study_companion/data/backup/backup_actions_native.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);

  final String root;

  @override
  Future<String?> getTemporaryPath() async => root;
}

void main() {
  late Directory cache;

  setUp(() async {
    cache = await Directory.systemTemp.createTemp('sc-cache-');
  });

  tearDown(() => cache.delete(recursive: true));

  test('a picker copy inside the cache is deleted', () async {
    final file = File('${cache.path}/file_picker/backup.zip')
      ..createSync(recursive: true);
    expect(await deleteIfInCache(file, cache), isTrue);
    expect(file.existsSync(), isFalse);
  });

  test('a file outside the cache is left alone', () async {
    final userDir = await Directory.systemTemp.createTemp('sc-user-');
    addTearDown(() => userDir.delete(recursive: true));
    final file = File('${userDir.path}/backup.zip')..createSync();
    expect(await deleteIfInCache(file, cache), isFalse);
    expect(file.existsSync(), isTrue);
  });

  test('a stale backup directory is swept, a user one is not', () async {
    PathProviderPlatform.instance = _FakePathProvider(cache.path);
    final stale = Directory('${cache.path}/sc-backup-123')..createSync();
    File('${stale.path}/data.json').writeAsStringSync('x');
    final keep = Directory('${cache.path}/file_picker')..createSync();

    await sweepStaleBackupDirs();

    // A crashed export holds a full unencrypted copy; anything else stays.
    expect(stale.existsSync(), isFalse);
    expect(keep.existsSync(), isTrue);
  });

  test('a missing file is not an error', () async {
    final file = File('${cache.path}/gone.zip');
    expect(await deleteIfInCache(file, cache), isFalse);
  });

  test('a sibling directory with the cache prefix is not inside it', () async {
    final sibling = File('${cache.path}-other/backup.zip')
      ..createSync(recursive: true);
    addTearDown(() => sibling.parent.delete(recursive: true));
    expect(await deleteIfInCache(sibling, cache), isFalse);
    expect(sibling.existsSync(), isTrue);
  });
}
