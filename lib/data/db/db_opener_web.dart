import 'dart:async';

import 'package:drift/wasm.dart';

import 'app_database.dart';
import 'db_opener_types.dart';
import 'storage_persistence.dart';
import 'web_storage_status.dart';

/// Web path per https://drift.simonbinder.eu/platforms/web:
/// `WasmDatabase.open` probes the browser and picks the best available
/// backend from the ladder `opfsShared` → `opfsLocks` → `sharedIndexedDb` →
/// `unsafeIndexedDb` → `inMemory`, then reports the choice in
/// [WasmDatabaseResult.chosenImplementation]. The wasm module and worker are
/// served from `web/sqlite3.wasm` and `web/drift_worker.dart.js` (see
/// docs/web-tier2.md).
/// Web storage lives in the browser's IndexedDB/OPFS and cannot be moved
/// aside; startup hides the reset action there.
Future<String?> quarantineLocalDatabase() async => null;

/// No local database files on the web (see [quarantineLocalDatabase]).
Future<void> clearQuarantinedDatabases() async {}

Future<AppDatabaseOpenResult> openAppDatabase() async {
  // A missing or unreachable wasm module/worker would otherwise hang the
  // launch forever with no message (round 32 panel).
  final result =
      await WasmDatabase.open(
        databaseName: 'study_companion',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.dart.js'),
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw TimeoutException(
          'The browser database did not start. Reload the page, or use a '
          'phone or desktop build.',
        ),
      );

  // FEATURE_SET §5.2(a): ask for durable storage and record the final answer.
  final persistence = await requestStoragePersistence();

  return AppDatabaseOpenResult(
    db: AppDatabase(result.resolvedExecutor),
    storage: WebStorageStatus.fromWebOpen(
      backendName: result.chosenImplementation.name,
      persistence: persistence,
      missingFeatures: <String>[
        for (final feature in result.missingFeatures) feature.name,
      ],
    ),
  );
}
