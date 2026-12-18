// Tests for the native capture store: persistence, discard, clear and the
// unreferenced-capture sweep. Real files in a temp dir; path_provider is faked.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:study_companion/data/db/capture_store.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root, {this.cache});

  final String root;
  final String? cache;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;

  @override
  Future<String?> getApplicationSupportPath() async => root;

  @override
  Future<String?> getTemporaryPath() async => cache ?? root;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('captures_test_');
    PathProviderPlatform.instance = _FakePathProvider(temp.path);
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test(
    'persist copies the image into captures/ keeping its extension',
    () async {
      final source = File('${temp.path}/shot.png')
        ..writeAsBytesSync(<int>[1, 2, 3]);

      final saved = await persistCapturedImage(source.path);

      expect(
        saved,
        startsWith('${temp.path}${Platform.pathSeparator}captures'),
      );
      expect(saved, endsWith('.png'));
      expect(File(saved).readAsBytesSync(), <int>[1, 2, 3]);
    },
  );

  test('an unknown extension defaults to .jpg', () async {
    final source = File('${temp.path}/clip.bin')..writeAsBytesSync(<int>[9]);

    expect(await persistCapturedImage(source.path), endsWith('.jpg'));
  });

  test('discard deletes the file and tolerates a missing one', () async {
    final file = File('${temp.path}/gone.jpg')..writeAsBytesSync(<int>[1]);

    await discardCapturedImage(file.path);
    expect(file.existsSync(), isFalse);
    // Second call must not throw.
    await discardCapturedImage(file.path);
  });

  test('clear removes the captures folder and is safe when absent', () async {
    final captures = Directory('${temp.path}/captures')..createSync();
    File('${captures.path}/a.jpg').writeAsBytesSync(<int>[1]);

    await clearCapturedImages();
    expect(captures.existsSync(), isFalse);

    await clearCapturedImages();
  });

  test(
    'clear also sweeps the cache, where camera and crop copies live',
    () async {
      final cache = Directory('${temp.path}/cache')..createSync();
      File('${cache.path}/original.jpg').writeAsBytesSync(<int>[1]);
      final staging = Directory('${cache.path}/sc-backup-1')..createSync();
      File('${staging.path}/backup.zip').writeAsBytesSync(<int>[2]);
      PathProviderPlatform.instance = _FakePathProvider(
        temp.path,
        cache: cache.path,
      );

      // Desktop host: the OS temp dir is shared, so only app-staged entries
      // are removed - never another program's files.
      await clearCapturedImages(cacheIsAppPrivate: false);

      final left = Directory(cache.path).listSync();
      expect(left, hasLength(1));
      expect(left.single.path, endsWith('original.jpg'));

      // Mobile: the cache is the app's sandbox and is emptied completely.
      await clearCapturedImages(cacheIsAppPrivate: true);
      expect(Directory(cache.path).listSync(), isEmpty);
    },
  );

  test('sweep removes only unreferenced files past the age floor', () async {
    final captures = Directory('${temp.path}/captures')..createSync();
    final kept = File('${captures.path}/kept.jpg')..writeAsBytesSync(<int>[1]);
    File('${captures.path}/stale.jpg').writeAsBytesSync(<int>[1]);

    // Fresh files (default 10-minute floor) are never swept: an editor may
    // not have referenced its capture yet.
    expect(
      await sweepUnreferencedCaptures({kept.path}, directory: captures.path),
      0,
    );

    // With no age floor the unreferenced file goes; the referenced one stays.
    expect(
      await sweepUnreferencedCaptures(
        {kept.path},
        directory: captures.path,
        minAge: Duration.zero,
      ),
      1,
    );
    expect(kept.existsSync(), isTrue);
  });

  test('sweep tolerates a missing folder', () async {
    expect(
      await sweepUnreferencedCaptures(
        const <String>{},
        directory: '${temp.path}/missing',
      ),
      0,
    );
  });
}
