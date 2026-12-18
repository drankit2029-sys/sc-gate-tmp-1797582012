/// Settings UI: monetization states, store actions, backup wiring and the
/// privacy entry, exercised with fakes (no platform channels, no database).
library;

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/feature/monetization/purchase_service.dart';
import 'package:study_companion/feature/privacy/privacy_policy.dart';
import 'package:study_companion/data/backup/backup_actions.dart';
import 'package:study_companion/feature/settings/settings_screen.dart';
import 'package:study_companion/feature/revision/revision_model_store.dart';
import 'package:study_companion/core/theme/app_theme.dart';

class _FakePurchaseController implements PurchaseController {
  _FakePurchaseController(this._current);

  PurchaseState _current;
  final StreamController<PurchaseState> _updates =
      StreamController<PurchaseState>.broadcast();

  int buyCalls = 0;
  int restoreCalls = 0;

  void emit(PurchaseState state) {
    _current = state;
    _updates.add(state);
  }

  @override
  PurchaseState get currentState => _current;

  @override
  String get productId => kPremiumProductId;

  @override
  Stream<PurchaseState> get state async* {
    yield _current;
    yield* _updates.stream;
  }

  int initCalls = 0;

  @override
  Future<void> init() async {
    initCalls++;
  }

  @override
  Future<void> buyUnlock() async {
    buyCalls++;
  }

  @override
  Future<void> restore() async {
    restoreCalls++;
  }

  @override
  Future<void> dispose() => _updates.close();
}

class _BackupCalls {
  int exportCalls = 0;
  int pickCalls = 0;
  final List<String> imported = <String>[];
  String? pickResult = '/tmp/study-backup.zip';
  String exportMessage = 'Backup saved to /tmp/study-backup.zip';
  String importMessage = 'Imported 2 cards and 1 image.';
  Object? exportError;

  SettingsBackupActions get actions => SettingsBackupActions(
    exportBackup: () async {
      exportCalls++;
      final error = exportError;
      if (error != null) throw error;
      return exportMessage;
    },
    pickBackupFile: () async {
      pickCalls++;
      return pickResult;
    },
    importBackup: (path) async {
      imported.add(path);
      return importMessage;
    },
  );
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  required PurchaseController purchase,
  SettingsBackupActions? backup,
  bool? isWeb,
  ThemeData? theme,
  Future<String?> Function()? onEraseAll,
  Future<void> Function()? onImported,
  SettingsRepository? settings,
}) async {
  // Tall surface so every section is on screen and tappable.
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: SettingsScreen(
        purchaseService: purchase,
        backupActions: backup,
        debugIsWeb: isWeb,
        onEraseAll: onEraseAll,
        onImported: onImported,
        settingsRepository: settings,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('owned entitlement keeps the restore route, no unlock', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    expect(
      find.byKey(const ValueKey('settings-monetization-owned')),
      findsOneWidget,
    );
    expect(find.text('Support purchased'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-unlock')), findsNothing);
    // Restore stays reachable while owned so a refund/revocation can be
    // reconciled (round 27 panel).
    expect(find.byKey(const ValueKey('settings-restore')), findsOneWidget);
  });

  testWidgets('the available card shows the store price when known', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(
      const PurchaseAvailable(price: '₹499'),
    );
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    expect(find.text('₹499'), findsOneWidget);
    expect(
      find.text('Price shown in the Play Store at checkout.'),
      findsNothing,
    );
    // The purchase button is still offered.
    expect(find.byKey(const ValueKey('settings-unlock')), findsOneWidget);
  });

  testWidgets(
    'available shows the price placeholder and calls unlock/restore',
    (tester) async {
      final purchase = _FakePurchaseController(const PurchaseAvailable());
      addTearDown(purchase.dispose);
      await _pumpSettings(tester, purchase: purchase);

      expect(
        find.byKey(const ValueKey('settings-monetization-available')),
        findsOneWidget,
      );
      expect(
        find.text('Price shown in the Play Store at checkout.'),
        findsOneWidget,
      );
      // The store price is not local copy: no internal placeholder wording
      // (THIN tier, pending O2 trigger) may leak into the UI.
      expect(find.textContaining('THIN'), findsNothing);
      expect(find.textContaining('O2'), findsNothing);
      expect(find.textContaining('not shipped in v1.0'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-unlock')));
      await tester.tap(find.byKey(const ValueKey('settings-restore')));
      await tester.pump();

      expect(purchase.buyCalls, 1);
      expect(purchase.restoreCalls, 1);
    },
  );

  testWidgets('the state stream swaps available for owned', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseAvailable());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    purchase.emit(const PurchaseOwned());
    // Cross-fade between store states: settle the switcher transition.
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('settings-monetization-owned')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings-monetization-available')),
      findsNothing,
    );
  });

  testWidgets('error state shows the safe message and offers restore', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(
      const PurchaseError('The store is not available right now.'),
    );
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    expect(find.text('Store unavailable'), findsOneWidget);
    expect(find.text('The store is not available right now.'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-restore')), findsOneWidget);

    // A transient failure is retryable instead of dead-ending until restart.
    await tester.tap(find.byKey(const ValueKey('settings-retry')));
    await tester.pump();
    expect(purchase.initCalls, 1);
  });

  testWidgets('unsupported platform hides the whole Monetization section', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseUnsupported());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    expect(find.text('Monetization'), findsNothing);
    expect(find.byKey(const ValueKey('settings-unlock')), findsNothing);
    expect(find.byKey(const ValueKey('settings-restore')), findsNothing);
    expect(
      find.byKey(const ValueKey('settings-monetization-error')),
      findsNothing,
    );
    // The rest of Settings stays usable.
    expect(find.byKey(const ValueKey('settings-privacy')), findsOneWidget);
  });

  testWidgets('export backup calls the injected action and shows the result', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final backup = _BackupCalls();
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, backup: backup.actions);

    await tester.tap(find.byKey(const ValueKey('settings-export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-export-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(backup.exportCalls, 1);
    expect(find.text(backup.exportMessage), findsOneWidget);

    // Let the snackbar's auto-hide timer fire so no timer is pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the retention slider persists its value', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = SettingsRepository(db);
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, settings: repository);
    await tester.pumpAndSettle();

    expect(find.textContaining('Desired retention'), findsOneWidget);
    expect(await repository.getDesiredRetention(), 0.9);

    // Drag the slider to its maximum: the value is persisted, not just shown.
    await tester.drag(
      find.byKey(const ValueKey('settings-retention-slider')),
      const Offset(500, 0),
    );
    await tester.pumpAndSettle();

    expect(await repository.getDesiredRetention(), 0.95);
  });

  testWidgets('the revision-model opt-out persists', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = SettingsRepository(db);
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, settings: repository);
    await tester.pumpAndSettle();

    final toggle = find.byKey(const ValueKey('settings-revision-model'));
    expect(toggle, findsOneWidget);
    // Defaults on; the planner reads the same flag.
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(await repository.getJson(revisionModelEnabledKey), 'false');
  });

  testWidgets('a backup in flight blocks the erase tile', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final completer = Completer<String?>();
    addTearDown(purchase.dispose);
    var eraseCalls = 0;
    await _pumpSettings(
      tester,
      purchase: purchase,
      onEraseAll: () async {
        eraseCalls++;
        return null;
      },
      backup: SettingsBackupActions(
        exportBackup: () => completer.future,
        pickBackupFile: () async => null,
        importBackup: (_) async => '',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('settings-export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-export-confirm')));
    await tester.pump();

    // The export is still writing: erase must not even ask, or the import
    // could resurrect rows after the wipe reported success.
    await tester.tap(
      find.byKey(const ValueKey('settings-erase-all')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.text('Delete all my data?'), findsNothing);
    expect(eraseCalls, 0);

    completer.complete('Backup written');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('an erase in flight disables the backup tiles', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final erase = Completer<String?>();
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      onEraseAll: () => erase.future,
      backup: _BackupCalls().actions,
    );
    await tester.tap(find.byKey(const ValueKey('settings-erase-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-erase-all-confirm')));
    await tester.pump();

    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('settings-import')))
          .enabled,
      isFalse,
    );

    erase.complete(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('settings-import')))
          .enabled,
      isTrue,
    );
  });

  testWidgets('a backup in flight shows an inline progress bar', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final completer = Completer<String?>();
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      backup: SettingsBackupActions(
        exportBackup: () => completer.future,
        pickBackupFile: () async => null,
        importBackup: (_) async => '',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('settings-export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-export-confirm')));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    completer.complete('Backup written');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('Last backup:'), findsOneWidget);
    // Round 63: the caption sits on the page rail like every other settings
    // string - AnimatedSwitcher's default centring put it mid-screen.
    expect(tester.getRect(find.textContaining('Last backup:')).left, 16);

    // Let the snackbar's auto-hide timer fire so no timer is pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('import asks for confirmation before replacing data', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final backup = _BackupCalls();
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, backup: backup.actions);

    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();

    expect(backup.pickCalls, 1);
    expect(find.text('Import backup?'), findsOneWidget);
    expect(backup.imported, isEmpty);

    await tester.tap(find.byKey(const ValueKey('settings-import-confirm')));
    await tester.pumpAndSettle();

    expect(backup.imported, ['/tmp/study-backup.zip']);
    expect(find.text(backup.importMessage), findsOneWidget);
    // A restore is not an export: "Last backup" must not move.
    expect(find.textContaining('Last backup:'), findsNothing);

    // Let the snackbar's auto-hide timer fire so no timer is pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a successful import renews the system state afterwards', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final backup = _BackupCalls();
    var renewed = 0;
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      backup: backup.actions,
      onImported: () async => renewed++,
    );

    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-import-confirm')));
    await tester.pumpAndSettle();

    expect(backup.imported, ['/tmp/study-backup.zip']);
    expect(renewed, 1);

    // Let the snackbar's auto-hide timer fire so no timer is pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('cancelling the import dialog imports nothing', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final backup = _BackupCalls();
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, backup: backup.actions);

    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(backup.imported, isEmpty);
  });

  testWidgets('web build disables backup and explains why', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    final backup = _BackupCalls();
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      backup: backup.actions,
      isWeb: true,
    );

    expect(
      find.textContaining('not available in the web build'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('settings-export')));
    await tester.pump();

    expect(backup.exportCalls, 0);
  });

  testWidgets('privacy row opens the full in-app policy', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase);

    await tester.tap(find.byKey(const ValueKey('settings-privacy')));
    await tester.pumpAndSettle();
    // The policy loads from the asset bundle behind a spinner;
    // pumpAndSettle can return before that future lands. Pump until the
    // loaded text is in the tree.
    for (
      var attempt = 0;
      attempt < 20 && find.byType(SelectableText).evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The canonical-URL line sits after the full policy body, below the
    // fold of the lazy ListView: scroll until it is built (a fixed offset
    // stopped reaching the end as the rendered blocks gained padding).
    await tester.dragUntilVisible(
      find.textContaining(privacyPolicyUrl),
      find.byType(ListView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    // The installed app can reach the canonical online address without the
    // source repository (the full policy itself is shipped as an asset).
    expect(find.textContaining(privacyPolicyUrl), findsOneWidget);
  });

  testWidgets('single-row sections use the page; groups keep the card plane', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, theme: appLightTheme());

    final about = find.byKey(const ValueKey('settings-about'));
    final theme = Theme.of(tester.element(about));
    // Single-row sections are page-level: no Card wrapper, so the card plane
    // no longer covers most of the screen.
    expect(find.ancestor(of: about, matching: find.byType(Card)), findsNothing);
    // The nested tone stays reserved for elements inside a row.
    expect(
      find.ancestor(of: about, matching: find.byType(ListTileTheme)),
      findsNothing,
    );

    // Multi-row groups still use the card plane.
    final owned = find.byKey(const ValueKey('settings-monetization-owned'));
    final card = tester.widget<Card>(
      find.ancestor(of: owned, matching: find.byType(Card)).first,
    );
    expect(
      card.color ?? theme.cardTheme.color,
      theme.colorScheme.surfaceContainerLow,
    );
  });

  testWidgets('the list is inset on the page grid and closes at listBottom', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, theme: appLightTheme());

    final list = tester.widget<ListView>(find.byType(ListView));
    expect(
      list.padding,
      const EdgeInsets.fromLTRB(
        FeatureMetrics.pageHorizontal,
        0,
        FeatureMetrics.pageHorizontal,
        FeatureMetrics.listBottom,
      ),
    );
  });

  testWidgets('the app name is never display-sized', (tester) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(tester, purchase: purchase, theme: appLightTheme());

    final names = find.textContaining('Study Companion');
    expect(names, findsWidgets);
    for (final element in names.evaluate()) {
      final text = element.widget as Text;
      final inherited = DefaultTextStyle.of(element).style;
      final size = text.style?.fontSize ?? inherited.fontSize ?? 14;
      // Owner rule: the app name may label a row, never headline/display,
      // and never shrinks into a micro-caption either.
      expect(size, greaterThanOrEqualTo(12), reason: text.data);
      expect(size, lessThan(24), reason: text.data);
    }
  });

  testWidgets('erase-all asks for confirmation and runs only on confirm', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    var erased = 0;
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      onEraseAll: () async {
        erased++;
        return null;
      },
    );

    await tester.tap(find.byKey(const ValueKey('settings-erase-all')));
    await tester.pumpAndSettle();
    expect(find.text('Delete all my data?'), findsOneWidget);

    // Cancel changes nothing.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(erased, 0);

    // Confirm runs the wipe exactly once.
    await tester.tap(find.byKey(const ValueKey('settings-erase-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-erase-all-confirm')));
    await tester.pumpAndSettle();
    expect(erased, 1);
    expect(
      find.text('All study data deleted from this device'),
      findsOneWidget,
    );
  });

  testWidgets('erase-all reports a partial wipe instead of success', (
    tester,
  ) async {
    final purchase = _FakePurchaseController(const PurchaseOwned());
    addTearDown(purchase.dispose);
    await _pumpSettings(
      tester,
      purchase: purchase,
      onEraseAll: () async => 'scheduled reminders could not be cancelled',
    );

    await tester.tap(find.byKey(const ValueKey('settings-erase-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-erase-all-confirm')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Study data deleted, but scheduled reminders could not be cancelled.',
      ),
      findsOneWidget,
    );
    expect(find.text('All study data deleted from this device'), findsNothing);
  });
}
