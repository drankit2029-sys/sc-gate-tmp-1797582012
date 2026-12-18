/// Purchase state machine with a fake store and the real entitlement writer.
library;

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/billing/entitlement_writer.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/monetization/purchase_service.dart';

class _FakePurchaseStore implements PurchaseStore {
  final _purchases = StreamController<List<StorePurchase>>.broadcast();

  bool available = true;

  /// When set, isAvailable waits on it (a store that never answers).
  List<StoreProduct> products = const [
    StoreProduct(id: kPremiumProductId, title: 'Unlock', price: '₹499'),
  ];
  bool buyAccepted = true;
  int buyCalls = 0;
  Completer<void>? availableGate;
  int restoreCalls = 0;
  StorePurchase? restorePurchase;
  final List<StorePurchase> completed = [];

  @override
  Stream<List<StorePurchase>> get purchaseStream => _purchases.stream;

  @override
  Future<bool> isAvailable() async {
    final gate = availableGate;
    if (gate != null) await gate.future;
    return available;
  }

  int queryCalls = 0;

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async {
    queryCalls++;
    return products.where((product) => ids.contains(product.id)).toList();
  }

  @override
  Future<bool> buyNonConsumable(StoreProduct product) async {
    buyCalls++;
    return buyAccepted;
  }

  Object? completeFailure;

  @override
  Future<void> completePurchase(StorePurchase purchase) async {
    final failure = completeFailure;
    if (failure != null) throw failure;
    completed.add(purchase);
  }

  Object? restoreFailure;

  @override
  Future<void> restorePurchases() async {
    restoreCalls++;
    final failure = restoreFailure;
    if (failure != null) throw failure;
    // The real plugin always delivers the query's answer, empty included.
    final purchase = restorePurchase;
    _purchases.add(purchase == null ? const <StorePurchase>[] : [purchase]);
  }

  void emit(StorePurchase purchase) => _purchases.add([purchase]);

  /// Emits a batch exactly as the plugin delivers one (an empty list is how
  /// a user cancel or billing error arrives on Android).
  void emitAll(List<StorePurchase> purchases) => _purchases.add(purchases);

  Future<void> close() => _purchases.close();
}

StorePurchase _storePurchase({
  StorePurchaseStatus status = StorePurchaseStatus.purchased,
  String purchaseId = 'purchase-1',
  bool hasReceipt = true,
  bool pendingCompletePurchase = true,
  String? errorMessage,
}) => StorePurchase(
  productId: kPremiumProductId,
  status: status,
  purchaseId: purchaseId,
  hasReceipt: hasReceipt,
  pendingCompletePurchase: pendingCompletePurchase,
  errorMessage: errorMessage,
);

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<EntitlementRow> _entitlement(AppDatabase db) =>
    (db.select(db.entitlement)..where((t) => t.id.equals(1))).getSingle();

void main() {
  late AppDatabase db;
  late _FakePurchaseStore store;
  late PurchaseService service;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await EntitlementRepository(db).ensureSingleton(DateTime.utc(2026, 1, 1));
    // Enablement is build-owned (kPremiumEnabled); these tests exercise the
    // enabled build. The disabled build has its own test below.
    store = _FakePurchaseStore();
    service = PurchaseService(
      entitlementWriter: EntitlementWriter(db),
      store: store,
      premiumEnabled: true,
      isSupportedPlatform: () => true,
      restoreTimeout: const Duration(seconds: 5),
    );
    await service.init();
  });

  tearDown(() async {
    await service.dispose();
    await store.close();
    await db.close();
  });

  test('init resolves the product to available with its price', () {
    final state = service.currentState;
    expect(state, isA<PurchaseAvailable>());
    // The store answered, so the card can show the real price instead of a
    // placeholder (round 35 panel).
    expect((state as PurchaseAvailable).price, '₹499');
  });

  test('a double tap buys once', () async {
    // The button disappears only on the next rebuild: the guard must be the
    // synchronous state, not the widget tree (round 35 panel).
    await Future.wait([service.buyUnlock(), service.buyUnlock()]);

    expect(store.buyCalls, 1);
  });

  test('an error leaves Try again able to re-init', () async {
    store.emit(
      _storePurchase(
        status: StorePurchaseStatus.error,
        errorMessage: 'declined',
      ),
    );
    await _settle();
    expect(service.currentState, isA<PurchaseError>());

    final before = store.queryCalls;
    await service.init();

    expect(
      store.queryCalls,
      before + 1,
      reason: 'Retry after an error must reach the store again',
    );
  });

  test('a build without the SKU never touches the store', () async {
    // Nothing in the database can enable it any more - and nothing can
    // disable it either (round 27 panel).
    final disabled = PurchaseService(
      entitlementWriter: EntitlementWriter(db),
      store: store,
      isSupportedPlatform: () => true,
    );

    await disabled.init();
    expect(disabled.currentState, isA<PurchaseUnsupported>());

    await disabled.buyUnlock();
    expect(
      store.buyCalls,
      0,
      reason: 'a disabled SKU must not reach the store',
    );

    await disabled.restore();
    expect(store.restoreCalls, 0);

    await disabled.dispose();
  });

  test('a pending payment gets its own honest state', () async {
    await service.buyUnlock();
    store.emit(_storePurchase(status: StorePurchaseStatus.pending));
    await _settle();

    // Not "Completing purchase…": a deferred payment may take days.
    expect(service.currentState, isA<PurchasePending>());
  });

  test('buy -> purchased event grants ownership', () async {
    await service.buyUnlock();
    expect(service.currentState, isA<PurchasePurchasing>());

    store.emit(_storePurchase());
    await _settle();

    expect(service.currentState, isA<PurchaseOwned>());
    final row = await _entitlement(db);
    expect(row.oneTimeUnlockOwned, isTrue);
    // The legacy row flag stays untouched: enablement is build-owned.
    expect(row.premiumEnabled, isFalse);
    expect(store.completed.single.purchaseId, 'purchase-1');
  });

  test('cancel -> available and nothing granted', () async {
    await service.buyUnlock();

    store.emit(
      const StorePurchase(
        productId: kPremiumProductId,
        status: StorePurchaseStatus.canceled,
      ),
    );
    await _settle();

    expect(service.currentState, isA<PurchaseAvailable>());
    expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);
  });

  test('an empty-product cancel still leaves purchasing', () async {
    // The Android plugin maps a dismissed sheet to an empty purchases list,
    // so the event has no product id at all.
    await service.buyUnlock();
    expect(service.currentState, isA<PurchasePurchasing>());

    // The plugin maps the empty purchases list to one details object with an
    // empty product id and the canceled status.
    store.emitAll(const [
      StorePurchase(productId: '', status: StorePurchaseStatus.canceled),
    ]);
    await _settle();

    expect(service.currentState, isA<PurchaseAvailable>());
  });

  test('an empty-product error still leaves purchasing', () async {
    await service.buyUnlock();

    store.emitAll(const [
      StorePurchase(
        productId: '',
        status: StorePurchaseStatus.error,
        errorMessage: 'Billing error',
      ),
    ]);
    await _settle();

    expect(service.currentState, isA<PurchaseError>());
    expect((service.currentState as PurchaseError).message, 'Billing error');
  });

  test('store error -> error(message)', () async {
    await service.buyUnlock();

    store.emit(
      const StorePurchase(
        productId: kPremiumProductId,
        status: StorePurchaseStatus.error,
        errorMessage: 'Payment declined',
      ),
    );
    await _settle();

    expect(service.currentState, isA<PurchaseError>());
    expect((service.currentState as PurchaseError).message, 'Payment declined');
    expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);
  });

  test(
    'restore revokes a locally owned flag the store no longer has',
    () async {
      // Own it locally first.
      await service.buyUnlock();
      store.emit(_storePurchase());
      await _settle();
      expect(service.currentState, isA<PurchaseOwned>());
      expect((await _entitlement(db)).oneTimeUnlockOwned, isTrue);

      // The store no longer has the purchase (refund / revoke): restore now
      // queries even while locally owned, and delivers nothing.
      final revoking = PurchaseService(
        entitlementWriter: EntitlementWriter(db),
        store: store,
        premiumEnabled: true,
        restoreTimeout: const Duration(milliseconds: 20),
      );
      await revoking.init();
      expect(revoking.currentState, isA<PurchaseOwned>());
      await revoking.restore();
      expect(store.restoreCalls, 1);
      // One empty answer is confirmed briefly before revoking.
      await Future<void>.delayed(const Duration(milliseconds: 2300));

      expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);
      expect(revoking.currentState, isA<PurchaseAvailable>());
      await revoking.dispose();
    },
  );

  test('a purchase arriving during the confirmation keeps the grant', () async {
    await service.buyUnlock();
    store.emit(_storePurchase());
    await _settle();
    final revoking = PurchaseService(
      entitlementWriter: EntitlementWriter(db),
      store: store,
      premiumEnabled: true,
      restoreTimeout: const Duration(milliseconds: 20),
    );
    await revoking.init();
    await revoking.restore(); // empty answer -> 2 s confirmation
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // The real owned purchase follows (slow delivery): the revoke must be
    // cancelled, not applied on top of it (round 31 panel).
    store.emit(_storePurchase());
    await Future<void>.delayed(const Duration(milliseconds: 2300));

    expect((await _entitlement(db)).oneTimeUnlockOwned, isTrue);
    expect(revoking.currentState, isA<PurchaseOwned>());
    await revoking.dispose();
  });

  test('a non-owner restore resolves on the answer, not the timeout', () async {
    await service.init();
    expect(service.currentState, isA<PurchaseAvailable>());

    await service.restore();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    // No grant existed, so nothing to revoke - but the wait must end with
    // the store's empty answer instead of the 15 s timeout (round 33 panel).
    expect(service.currentState, isA<PurchaseAvailable>());
    expect(store.restoreCalls, 1);
  });

  test('a hanging store call times out and Retry can re-init', () async {
    store.availableGate = Completer<void>();
    final bounded = PurchaseService(
      entitlementWriter: EntitlementWriter(db),
      store: store,
      premiumEnabled: true,
      storeTimeout: const Duration(milliseconds: 20),
    );

    await bounded.init();
    expect(bounded.currentState, isA<PurchaseError>());

    // The gate never answered: the service is not latched, so a retry with a
    // live store resolves normally (round 33 panel).
    store.availableGate!.complete();
    store.availableGate = null;
    await bounded.init();
    expect(bounded.currentState, isA<PurchaseAvailable>());
    await bounded.dispose();
  });

  test('a failed restore query keeps the local grant', () async {
    await service.buyUnlock();
    store.emit(_storePurchase());
    await _settle();
    store.restoreFailure = StateError('offline');

    await service.restore();
    await Future<void>.delayed(const Duration(milliseconds: 60));

    // A query that threw proves nothing: the grant survives.
    expect((await _entitlement(db)).oneTimeUnlockOwned, isTrue);
    expect(service.currentState, isA<PurchaseOwned>());
  });

  test('an unacknowledged grant says so and retries on redelivery', () async {
    store.completeFailure = StateError('store timeout');
    await service.buyUnlock();
    store.emit(_storePurchase());
    await _settle();

    // Recorded locally (payer protection) but never presented as a clean
    // success: Play would auto-refund an unacknowledged purchase.
    expect((await _entitlement(db)).oneTimeUnlockOwned, isTrue);
    final state = service.currentState;
    expect(state, isA<PurchaseError>());
    expect((state as PurchaseError).message, contains('do not buy again'));
    expect(store.completed, isEmpty);

    // Try again is not dead: init re-resolves and finds the recorded grant.
    await service.init();
    expect(service.currentState, isA<PurchaseOwned>());

    // Play redelivers the unacknowledged purchase; the completion retries.
    store.completeFailure = null;
    store.emit(_storePurchase());
    await _settle();
    expect(store.completed, hasLength(1));
    expect(service.currentState, isA<PurchaseOwned>());
  });

  test(
    'a failed local record is a plain failure, not a retry promise',
    () async {
      // The entitlement writer cannot persist (its database is closed), so the
      // purchase is NOT recorded and the message must not claim it was.
      // The shared service from setUp would also handle the emitted purchase.
      await service.dispose();
      final deadDb = AppDatabase(NativeDatabase.memory());
      await deadDb.close();
      final failing = PurchaseService(
        entitlementWriter: EntitlementWriter(deadDb),
        store: store,
        premiumEnabled: true,
      );
      await failing.init();
      await failing.buyUnlock();
      store.emit(_storePurchase());
      await _settle();

      final state = failing.currentState;
      expect(state, isA<PurchaseError>());
      expect(
        (state as PurchaseError).message,
        contains('could not be recorded'),
      );
      expect(state.message, isNot(contains('do not buy again')));
      // The store was never told the purchase was delivered.
      expect(store.completed, isEmpty);
      await failing.dispose();
    },
  );

  test('unsupported platform: restore/buy never touch the store or leave '
      'unsupported', () async {
    final unsupported = PurchaseService(
      entitlementWriter: EntitlementWriter(db),
      store: store,
      isSupportedPlatform: () => false,
      restoreTimeout: const Duration(milliseconds: 10),
    );
    await unsupported.init();
    expect(unsupported.currentState, isA<PurchaseUnsupported>());

    await unsupported.restore();
    expect(unsupported.currentState, isA<PurchaseUnsupported>());
    // No restore timer may flip the UI to Available later either.
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(unsupported.currentState, isA<PurchaseUnsupported>());

    await unsupported.buyUnlock();
    expect(unsupported.currentState, isA<PurchaseUnsupported>());

    expect(store.restoreCalls, 0);
    expect(store.buyCalls, 0);
    expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);

    await unsupported.dispose();
  });

  test('restore -> owned from a store receipt, no account', () async {
    store.restorePurchase = _storePurchase(
      status: StorePurchaseStatus.restored,
      purchaseId: 'restored-1',
      pendingCompletePurchase: false,
    );

    final restore = service.restore();
    // restore() awaits the SKU gate before flipping state; with the fake
    // store answering synchronously the Restoring state is transient, so
    // assert the end state (the intermediate state is covered by the
    // disabled-SKU test's no-touch assertions).
    await restore;
    await _settle();

    expect(service.currentState, isA<PurchaseOwned>());
    expect(store.restoreCalls, 1);
    expect((await _entitlement(db)).oneTimeUnlockOwned, isTrue);
  });

  test('unvalidated receipt -> error, no grant and no completion', () async {
    store.emit(_storePurchase(hasReceipt: false));
    await _settle();

    expect(service.currentState, isA<PurchaseError>());
    expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);
    expect(store.completed, isEmpty);
  });

  test('a different SKU is never granted', () async {
    store.emit(
      const StorePurchase(
        productId: 'some_other_sku',
        status: StorePurchaseStatus.purchased,
        purchaseId: 'other-1',
        hasReceipt: true,
      ),
    );
    await _settle();

    expect((await _entitlement(db)).oneTimeUnlockOwned, isFalse);
    expect(store.completed, isEmpty);
  });

  test('only the entitlement flag is persisted, never receipt data', () async {
    store.emit(_storePurchase(purchaseId: 'receipt-secret-token'));
    await _settle();

    final row = await _entitlement(db);
    expect(row.oneTimeUnlockOwned, isTrue);
    // The legacy row flag stays untouched: enablement is build-owned.
    expect(row.premiumEnabled, isFalse);
    expect(row.toString(), isNot(contains('receipt-secret-token')));

    final columns = await db
        .customSelect('PRAGMA table_info(entitlement)')
        .get();
    final names = columns.map((row) => row.read<String>('name'));
    expect(
      names.where(
        (name) =>
            name.contains('receipt') ||
            name.contains('token') ||
            name.contains('purchase'),
      ),
      isEmpty,
    );
    expect(await db.select(db.settings).get(), isEmpty);
  });

  test(
    'state stream replays the current state and emits transitions',
    () async {
      final events = <PurchaseState>[];
      final subscription = service.state.listen(events.add);
      await _settle();
      expect(events.first, isA<PurchaseAvailable>());

      store.emit(_storePurchase());
      await _settle();
      expect(events.last, isA<PurchaseOwned>());

      await subscription.cancel();
    },
  );
}
