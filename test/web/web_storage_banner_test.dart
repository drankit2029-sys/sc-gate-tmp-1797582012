/// Launch banner for unsafe/non-durable web storage (FEATURE_SET §5.2).
///
/// Runs on the VM with an in-memory native database; the storage state is
/// injected exactly as the web opener would build it, so the banner behaviour
/// is testable without a browser.
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/db/web_storage_status.dart';
import 'package:study_companion/main.dart';

void main() {
  testWidgets('unsafe web storage shows the honest launch banner', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = AppContainer(db);
    final status = WebStorageStatus.fromWebOpen(
      backendName: 'inMemory',
      persistence: const StoragePersistenceResult.unsupported(),
    );

    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        storageStatus: status,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Web preview — data is not saved in this browser'),
      findsOneWidget,
    );
    expect(find.textContaining('Storage: inMemory'), findsOneWidget);
    // Web backup is unsupported, so the banner must not promise an export.
    expect(find.textContaining('Export a backup'), findsNothing);
    expect(find.text('Storage settings'), findsOneWidget);

    // In-memory data dies with the tab: the warning cannot be dismissed.
    expect(find.text('Dismiss'), findsNothing);

    // Dispose the tree inside the test so drift's stream-cleanup timer fires.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a best-effort backend warning stays until export exists '
      '(R1-5)', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = AppContainer(db);
    final status = WebStorageStatus.fromWebOpen(
      backendName: 'unsafeIndexedDb',
      persistence: const StoragePersistenceResult.unsupported(),
    );

    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        storageStatus: status,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Web preview — storage is best effort'), findsOneWidget);
    // No backup export on web yet, so the warning is not dismissible.
    expect(find.text('Dismiss'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('durable web storage stays quiet', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = AppContainer(db);
    final status = WebStorageStatus.fromWebOpen(
      backendName: 'opfsShared',
      persistence: const StoragePersistenceResult.granted(),
    );

    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        storageStatus: status,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Web preview'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
