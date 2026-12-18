/// Web storage honesty rules (FEATURE_SET §5.2) without a browser.
///
/// The real factory is selected at compile time by conditional exports
/// (`db_opener.dart` picks `db_opener_web.dart` only when
/// `dart.library.js_interop` is set), so a VM test cannot swap it at runtime.
/// The injectable seam is [WebStorageStatus.fromWebOpen]: the web opener feeds
/// it Drift's chosen backend plus the browser's persist() answer, and these
/// tests pin the trigger rule for every rung of the documented ladder.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/web_storage_status.dart';

void main() {
  const granted = StoragePersistenceResult.granted();
  const denied = StoragePersistenceResult.denied();
  const unsupported = StoragePersistenceResult.unsupported();

  WebStorageStatus web(
    String backend, [
    StoragePersistenceResult persistence = granted,
  ]) {
    return WebStorageStatus.fromWebOpen(
      backendName: backend,
      persistence: persistence,
    );
  }

  group('export-prompt trigger', () {
    test('native never prompts', () {
      const status = WebStorageStatus.native();
      expect(status.isWeb, isFalse);
      expect(status.needsExportPrompt, isFalse);
      expect(status.isDurable, isTrue);
    });

    test('inMemory always prompts and uses the fixed honest copy', () {
      final status = web('inMemory', granted);
      expect(status.usesUnsafeBackend, isTrue);
      expect(status.needsExportPrompt, isTrue);
      expect(status.isDurable, isFalse);
      expect(
        status.bannerTitle,
        'Web preview — data is not saved in this browser',
      );
    });

    test('unsafeIndexedDb prompts even when persisted() is true', () {
      final status = web('unsafeIndexedDb', granted);
      expect(status.needsExportPrompt, isTrue);
      expect(status.isDurable, isFalse);
    });

    test('safe backend prompts when persist() was denied', () {
      final status = web('sharedIndexedDb', denied);
      expect(status.needsExportPrompt, isTrue);
      expect(status.needsExportPrompt, isTrue);
      expect(status.isDurable, isFalse);
    });

    test('safe backend is quiet when persist() was granted', () {
      final status = web('opfsShared', granted);
      expect(status.needsExportPrompt, isFalse);
      expect(status.isDurable, isTrue);
      expect(status.persistenceLabel, 'granted');
    });

    test('no StorageManager is not durable, so it warns', () {
      final status = web('opfsShared', unsupported);
      expect(status.persistenceSupported, isFalse);
      expect(status.persisted, isNull);
      // Unprovable durability is treated as not durable (round 26 panel).
      expect(status.needsExportPrompt, isTrue);
      // Still not durable: nothing was granted.
      expect(status.isDurable, isFalse);
    });

    test('an unanswered persist() request prompts and is not durable', () {
      final status = web(
        'opfsShared',
        const StoragePersistenceResult.timedOut(),
      );
      expect(status.persistenceTimedOut, isTrue);
      expect(status.needsExportPrompt, isTrue);
      expect(status.isDurable, isFalse);
    });
  });

  group('banner copy', () {
    test('never tells a web user to export, because web export is absent', () {
      final statuses = <WebStorageStatus>[
        web('inMemory'),
        web('unsafeIndexedDb'),
        web('sharedIndexedDb', denied),
        web('opfsShared', const StoragePersistenceResult.timedOut()),
      ];
      for (final status in statuses) {
        expect(
          status.bannerBody.toLowerCase(),
          isNot(contains('export a backup')),
          reason: '${status.backendLabel} cannot export on web',
        );
        expect(status.bannerBody, contains('phone or desktop'));
      }
    });
  });

  group('documented backend ladder', () {
    // https://drift.simonbinder.eu/platforms/web
    const ladder = <String>[
      'opfsShared',
      'opfsLocks',
      'sharedIndexedDb',
      'unsafeIndexedDb',
      'inMemory',
    ];

    test('only the last two rungs are unsafe', () {
      expect(
        [for (final name in ladder) web(name).usesUnsafeBackend],
        <bool>[false, false, false, true, true],
      );
    });

    test('fromWebOpen keeps backend, persistence and missing features', () {
      final status = WebStorageStatus.fromWebOpen(
        backendName: 'sharedIndexedDb',
        persistence: denied,
        missingFeatures: <String>['sharedWorkers', 'crossOriginIsolated'],
      );
      expect(status.backendName, 'sharedIndexedDb');
      expect(status.backendLabel, 'sharedIndexedDb');
      expect(status.persisted, isFalse);
      expect(status.persistenceLabel, 'denied');
      expect(status.missingFeatures, <String>[
        'sharedWorkers',
        'crossOriginIsolated',
      ]);
    });

    test('missing features list is unmodifiable', () {
      final status = WebStorageStatus.fromWebOpen(
        backendName: 'inMemory',
        persistence: unsupported,
        missingFeatures: <String>['sharedWorkers'],
      );
      expect(() => status.missingFeatures.add('nope'), throwsUnsupportedError);
    });
  });
}
