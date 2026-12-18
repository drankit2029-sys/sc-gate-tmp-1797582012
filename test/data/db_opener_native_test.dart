// Tests for the native database opener: real sqlite file under the app
// support directory (path_provider faked), schema usable afterwards.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/db/db_opener.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);

  final String root;

  @override
  Future<String?> getApplicationSupportPath() async => root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('db_opener_test_');
    PathProviderPlatform.instance = _FakePathProvider(temp.path);
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('quarantines an unopenable database without deleting it', () async {
    final file = File(
      '${temp.path}${Platform.pathSeparator}study_companion.sqlite',
    );
    await file.writeAsString('not a database');
    final wal = File('${file.path}-wal');
    await wal.writeAsString('stale wal');

    final moved = await quarantineLocalDatabase();

    expect(moved, isNotNull);
    expect(file.existsSync(), isFalse);
    expect(wal.existsSync(), isFalse);
    expect(File(moved!).readAsStringSync(), 'not a database');
    expect(File('$moved-wal').readAsStringSync(), 'stale wal');

    // Nothing left to quarantine after the first move.
    expect(await quarantineLocalDatabase(), isNull);
  });

  test('opens a real sqlite file in the support dir', () async {
    final result = await openAppDatabase();
    addTearDown(result.db.close);

    expect(result.storage.isWeb, isFalse);

    // The opened database is live: a settings row round-trips (the file is
    // created lazily on the first query, so check it afterwards).
    await result.db
        .into(result.db.settings)
        .insert(
          SettingsCompanion.insert(
            key: 'opener-probe',
            valueJson: '{"ok":true}',
            updatedAt: DateTime(2026, 1, 2),
          ),
        );
    final rows = await result.db.select(result.db.settings).get();
    expect(rows.single.key, 'opener-probe');
    final file = File(
      '${temp.path}${Platform.pathSeparator}study_companion.sqlite',
    );
    expect(file.existsSync(), isTrue);
  });

  test('opens with WAL and a busy timeout on a background isolate', () async {
    final result = await openAppDatabase();
    addTearDown(result.db.close);

    // The pragmas are applied on the same connection the app queries.
    final journal = await result.db
        .customSelect('PRAGMA journal_mode')
        .getSingle();
    expect(journal.data.values.first, 'wal');
    final busy = await result.db
        .customSelect('PRAGMA busy_timeout')
        .getSingle();
    expect(busy.data.values.first, 5000);
  });

  test('reopening the same file keeps the rows', () async {
    final first = await openAppDatabase();
    await first.db
        .into(first.db.settings)
        .insert(
          SettingsCompanion.insert(
            key: 'persisted',
            valueJson: '1',
            updatedAt: DateTime(2026, 1, 2),
          ),
        );
    await first.db.close();

    final second = await openAppDatabase();
    addTearDown(second.db.close);
    final rows = await second.db.select(second.db.settings).get();
    expect(rows.single.key, 'persisted');
  });
}
