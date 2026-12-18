// ignore_for_file: prefer_initializing_formals -- private fields keep the constructor API public while state stays encapsulated.
/// One-time unlock billing (Google Play Billing via `in_app_purchase`).
///
/// Scope rules (FEATURE_SET §6 as amended 2026-12-10):
/// * one-time unlock SKU only - no subscription;
/// * restore comes from the store receipt with **no account**;
/// * the free core (own mistakes/history/due queue/attempts/progress/backup)
///   is never paywalled;
/// * iOS monetization is on standby, and the web/desktop tiers stay free, so
///   billing only runs on Android.
///
/// Receipts are never logged or persisted. Offline there is no server to verify
/// a receipt, so the service does the strongest local check it can (expected
/// product id, non-empty purchase id, non-empty local receipt), delivers the
/// entitlement, then completes the purchase with the store. The store remains
/// the receipt of record for restore.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../data/billing/entitlement_writer.dart';
import '../../data/db/app_database.dart';

/// Product id of the one-time unlock.
///
/// Override with `--dart-define=PREMIUM_PRODUCT_ID=...`; the default matches the
/// Play Console product that still has to be created.
const String kPremiumProductId = String.fromEnvironment(
  'PREMIUM_PRODUCT_ID',
  defaultValue: 'premium_unlock_01',
);

/// Whether the premium SKU is enabled in this build.
///
/// Build/config-owned on purpose (round 27 panel): the old per-install
/// database flag could never be turned on by production code, and a backup
/// import cleared it - so Buy/Restore were unreachable forever after a
/// restore. Enable with `--dart-define=PREMIUM_ENABLED=true` when the Play
/// product exists; the entitlement row no longer gates the store surface.
const bool kPremiumEnabled = bool.fromEnvironment(
  'PREMIUM_ENABLED',
  defaultValue: false,
);

/// Purchase state machine.
///
/// `idle -> loading -> available -> purchasing -> owned`
/// with `available`/`error(message)` as terminal-for-this-action outcomes and
/// `restoring -> owned | available | error(message)`.
/// `loading -> unsupported` is terminal on platforms without billing (iOS
/// standby, web and desktop), where the store is never touched.
sealed class PurchaseState {
  const PurchaseState();
}

/// Nothing has been initialised yet.
final class PurchaseIdle extends PurchaseState {
  const PurchaseIdle();
}

/// Store/product lookup in progress.
final class PurchaseLoading extends PurchaseState {
  const PurchaseLoading();
}

/// Product is known; a purchase can be started.
final class PurchaseAvailable extends PurchaseState {
  const PurchaseAvailable({this.price});

  /// The store's localised price for the unlock, once it has answered.
  final String? price;
}

/// A purchase is in flight (the store sheet is open).
final class PurchasePurchasing extends PurchaseState {
  const PurchasePurchasing();
}

/// The store accepted the order but the payment is still settling (UPI,
/// cash, bank review).
///
/// It can take days and may never complete in this session, so it must not
/// read as progress: the pending event used to reuse [PurchasePurchasing]
/// ("Completing purchase…") forever (round 25 panel). The store redelivers
/// pending purchases on the next app start, so the state self-heals.

final class PurchasePending extends PurchaseState {
  const PurchasePending();
}

/// The one-time unlock is owned on this install.
final class PurchaseOwned extends PurchaseState {
  const PurchaseOwned();
}

/// Restore is in flight.
final class PurchaseRestoring extends PurchaseState {
  const PurchaseRestoring();
}

/// Billing is not supported on this platform (iOS is on standby; web and
/// desktop stay free). The UI hides the monetization surface entirely.
final class PurchaseUnsupported extends PurchaseState {
  const PurchaseUnsupported();
}

/// The last action failed. [message] is user-facing and never contains receipt
/// data.
final class PurchaseError extends PurchaseState {
  const PurchaseError(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      other is PurchaseError && other.message == message;

  @override
  int get hashCode => Object.hash(PurchaseError, message);

  @override
  String toString() => 'PurchaseError($message)';
}

/// Product data the state machine needs, decoupled from the plugin.
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.price,
    this.platformHandle,
  });

  final String id;
  final String title;
  final String price;

  /// Opaque plugin object used by [InAppPurchaseStore]; never persisted.
  final Object? platformHandle;
}

/// Purchase event the state machine consumes.
enum StorePurchaseStatus { purchased, pending, canceled, error, restored }

/// Purchase data the state machine needs, decoupled from the plugin.
class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    this.purchaseId,
    this.pendingCompletePurchase = false,
    this.hasReceipt = false,
    this.errorMessage,
    this.platformHandle,
  });

  final String productId;
  final StorePurchaseStatus status;
  final String? purchaseId;
  final bool pendingCompletePurchase;

  /// Whether the store returned a non-empty local receipt.
  ///
  /// The receipt content is deliberately not carried here: it is never logged,
  /// shown or persisted.
  final bool hasReceipt;
  final String? errorMessage;

  /// Opaque plugin object used by [InAppPurchaseStore]; never persisted.
  final Object? platformHandle;
}

/// Store failure with a safe, user-facing message.
class PurchaseStoreException implements Exception {
  const PurchaseStoreException(this.message);

  final String message;

  @override
  String toString() => 'PurchaseStoreException($message)';
}

/// Seam over `in_app_purchase` so the state machine is testable without
/// platform channels.
abstract interface class PurchaseStore {
  Stream<List<StorePurchase>> get purchaseStream;
  Future<bool> isAvailable();
  Future<List<StoreProduct>> queryProducts(Set<String> ids);
  Future<bool> buyNonConsumable(StoreProduct product);
  Future<void> completePurchase(StorePurchase purchase);
  Future<void> restorePurchases();
}

/// [PurchaseStore] backed by the real `in_app_purchase` plugin.
class InAppPurchaseStore implements PurchaseStore {
  InAppPurchaseStore(this._iap);

  final InAppPurchase _iap;

  @override
  Stream<List<StorePurchase>> get purchaseStream => _iap.purchaseStream.map(
    (purchases) => purchases.map(_toStorePurchase).toList(growable: false),
  );

  @override
  Future<bool> isAvailable() => _iap.isAvailable();

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async {
    final response = await _iap.queryProductDetails(ids);
    final error = response.error;
    if (error != null) {
      throw PurchaseStoreException(error.message);
    }
    return [
      for (final details in response.productDetails)
        StoreProduct(
          id: details.id,
          title: details.title,
          price: details.price,
          platformHandle: details,
        ),
    ];
  }

  @override
  Future<bool> buyNonConsumable(StoreProduct product) {
    final details = product.platformHandle;
    if (details is! ProductDetails) {
      throw const PurchaseStoreException(
        'The unlock product was not loaded from the store.',
      );
    }
    return _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
    );
  }

  @override
  Future<void> completePurchase(StorePurchase purchase) {
    final details = purchase.platformHandle;
    if (details is! PurchaseDetails) {
      throw const PurchaseStoreException(
        'The purchase did not originate from the store.',
      );
    }
    return _iap.completePurchase(details);
  }

  @override
  Future<void> restorePurchases() => _iap.restorePurchases();

  StorePurchase _toStorePurchase(PurchaseDetails purchase) {
    final status = switch (purchase.status) {
      PurchaseStatus.purchased => StorePurchaseStatus.purchased,
      PurchaseStatus.restored => StorePurchaseStatus.restored,
      PurchaseStatus.pending => StorePurchaseStatus.pending,
      PurchaseStatus.canceled => StorePurchaseStatus.canceled,
      PurchaseStatus.error => StorePurchaseStatus.error,
    };
    return StorePurchase(
      productId: purchase.productID,
      status: status,
      purchaseId: purchase.purchaseID,
      pendingCompletePurchase: purchase.pendingCompletePurchase,
      hasReceipt: purchase.verificationData.localVerificationData.isNotEmpty,
      errorMessage: purchase.error?.message,
      platformHandle: purchase,
    );
  }
}

/// The purchase surface the UI depends on.
///
/// [PurchaseService] is the real implementation; the Settings tests
/// substitute a fake so no store or database is needed.
abstract interface class PurchaseController {
  /// Current state, replayed to every new listener.
  Stream<PurchaseState> get state;

  /// Latest state without subscribing.
  PurchaseState get currentState;

  /// Product id this controller manages.
  String get productId;

  /// Loads the store and resolves ownership. Idempotent.
  Future<void> init();

  /// Starts the one-time unlock purchase.
  Future<void> buyUnlock();

  /// Re-queries the store for a previous purchase.
  Future<void> restore();

  /// Releases subscriptions, timers and the state stream.
  Future<void> dispose();
}

/// Drives the one-time unlock purchase and restore flows.
class PurchaseService implements PurchaseController {
  PurchaseService({
    required EntitlementWriter entitlementWriter,
    PurchaseStore? store,
    String productId = kPremiumProductId,
    bool Function()? isSupportedPlatform,
    Duration restoreTimeout = const Duration(seconds: 15),
    Duration storeTimeout = const Duration(seconds: 20),
    bool premiumEnabled = kPremiumEnabled,
  }) : _entitlementWriter = entitlementWriter,
       _injectedStore = store,
       _productId = productId,
       _isSupportedPlatform = isSupportedPlatform ?? _isAndroid,
       _restoreTimeout = restoreTimeout,
       _storeTimeout = storeTimeout,
       _premiumEnabled = premiumEnabled;

  /// Convenience for the composition root.
  factory PurchaseService.forDatabase(
    AppDatabase db, {
    PurchaseStore? store,
    String productId = kPremiumProductId,
    bool Function()? isSupportedPlatform,
    Duration restoreTimeout = const Duration(seconds: 15),
    Duration storeTimeout = const Duration(seconds: 20),
    bool premiumEnabled = kPremiumEnabled,
  }) => PurchaseService(
    entitlementWriter: EntitlementWriter(db),
    store: store,
    productId: productId,
    isSupportedPlatform: isSupportedPlatform,
    restoreTimeout: restoreTimeout,
    premiumEnabled: premiumEnabled,
  );

  static bool _isAndroid() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final EntitlementWriter _entitlementWriter;
  final PurchaseStore? _injectedStore;
  PurchaseStore? _lazyStore;

  /// The store seam, created on first use.
  ///
  /// Lazy on purpose: constructing this service (composition root, tests, or a
  /// desktop/web build where billing is unsupported) must never touch
  /// `InAppPurchase.instance`.
  PurchaseStore get _store =>
      _injectedStore ??
      (_lazyStore ??= InAppPurchaseStore(InAppPurchase.instance));
  final String _productId;
  final bool Function() _isSupportedPlatform;
  final Duration _restoreTimeout;

  /// Bounds the one-shot store calls of [init] (see the constructor).
  final Duration _storeTimeout;

  /// Build-owned enablement (see [kPremiumEnabled]).
  final bool _premiumEnabled;

  final StreamController<PurchaseState> _updates =
      StreamController<PurchaseState>.broadcast();

  PurchaseState _current = const PurchaseIdle();
  StreamSubscription<List<StorePurchase>>? _purchaseSubscription;
  StoreProduct? _product;
  Timer? _restoreTimer;

  /// True between a restore request and the store's answer on the stream.
  bool _restoreAwaitingAnswer = false;

  /// Whether a local grant existed when that restore started: only then may
  /// a definitive answer revoke (round 31/33 panel).
  bool _restoreWasOwned = false;

  /// Confirms an empty restore answer before revoking: the billing stream
  /// also forwards unrelated batches, so one empty list is not proof.
  Timer? _revokeConfirm;
  bool _initialized = false;
  bool _disposed = false;

  /// Current state, replayed to every new listener.
  ///
  /// The update stream is subscribed BEFORE the snapshot is emitted, and the
  /// snapshot is re-emitted if an event landed during the subscription: the
  /// old async* generator could lose exactly that event for this listener
  /// (a duplicate state is harmless, a missing one is not - round 35 panel).
  @override
  Stream<PurchaseState> get state => Stream<PurchaseState>.multi((controller) {
    var emitted = _current;
    controller.add(emitted);
    final subscription = _updates.stream.listen((event) {
      emitted = event;
      controller.add(event);
    });
    if (!identical(_current, emitted)) controller.add(_current);
    controller.onCancel = subscription.cancel;
  });

  /// Latest state without subscribing.
  @override
  PurchaseState get currentState => _current;

  /// Product id this service manages.
  @override
  String get productId => _productId;

  /// Loads the store, subscribes to purchase updates and resolves ownership.
  ///
  /// Idempotent. Platforms other than Android stay free: iOS monetization is on
  /// standby and web/desktop have no billing in the v1 tiers.
  @override
  Future<void> init() async {
    if (_initialized || _disposed) return;
    _set(const PurchaseLoading());

    // Check the platform before touching the store: on web, desktop and iOS
    // there may be no billing implementation registered at all.
    if (!_isSupportedPlatform()) {
      _set(const PurchaseUnsupported());
      return;
    }
    // Enablement is build/config-owned, never a per-install row (round 27
    // panel). Not latched: an injected or future remote flip can re-init.
    if (!_premiumEnabled) {
      _set(const PurchaseUnsupported());
      return;
    }
    _initialized = true;
    try {
      final store = _store;
      // Re-init (after a revocation) must not stack subscriptions.
      await _purchaseSubscription?.cancel();
      _purchaseSubscription = store.purchaseStream.listen(
        _onPurchases,
        onError: (Object error, StackTrace stackTrace) {
          // The subscription is dead: let Try again re-init (round 31 panel).
          _initialized = false;
          // An owner stays owned: the stream error must not hide the grant
          // behind the Restore-only error tile (round 27 panel).
          if (_current is PurchaseOwned) return;
          _set(PurchaseError(_message(error)));
        },
      );
      // Bounded: a store call that never answers would latch _initialized
      // and make Retry a no-op until restart (round 33 panel).
      if (!await store.isAvailable().timeout(_storeTimeout)) {
        // Not latched: a transient store outage must not dead-end buy and
        // restore for the rest of the process (round 22 panel).
        _initialized = false;
        _set(const PurchaseError('The store is not available right now.'));
        return;
      }
      if (await _entitlementWriter.isOneTimeUnlockOwned()) {
        _set(const PurchaseOwned());
        return;
      }
      await _loadProduct();
    } catch (error) {
      _initialized = false;
      _set(PurchaseError(_message(error)));
    }
  }

  Future<void> _loadProduct() async {
    final products = await _store
        .queryProducts({_productId})
        .timeout(_storeTimeout);
    StoreProduct? match;
    for (final product in products) {
      if (product.id == _productId) {
        match = product;
        break;
      }
    }
    if (match == null) {
      // Not latched: a retry (init again) may find the product once the
      // store answers (round 27 panel: this dead-ended until restart).
      _initialized = false;
      // A stale handle must not be bought later (round 35 panel).
      _product = null;
      _set(const PurchaseError('The unlock product is not available.'));
      return;
    }
    _product = match;
    // The purchase stream is already subscribed while this query is in
    // flight: a grant, purchase or restore may have completed meanwhile.
    // Never clobber those states back to Available (round 21 panel race).
    final current = _current;
    if (current is PurchaseOwned ||
        current is PurchasePurchasing ||
        current is PurchasePending ||
        current is PurchaseRestoring) {
      return;
    }
    _set(PurchaseAvailable(price: match.price));
  }

  /// Starts the store purchase flow for the one-time unlock.
  @override
  Future<void> buyUnlock() async {
    if (_disposed) return;
    // Gate before init/store access: on iOS, web and desktop there may be no
    // billing implementation, and the store must never be touched there.
    if (!_isSupportedPlatform()) {
      _clearRestoreTimer();
      _set(const PurchaseUnsupported());
      return;
    }
    if (!_premiumEnabled) {
      _clearRestoreTimer();
      _set(const PurchaseUnsupported());
      return;
    }
    if (!_initialized) await init();
    if (_current is PurchaseOwned || _current is PurchasePurchasing) return;

    final product = _product;
    if (product == null) {
      _set(
        const PurchaseError('The unlock is not ready yet. Try again shortly.'),
      );
      return;
    }

    _set(const PurchasePurchasing());
    try {
      final accepted = await _store.buyNonConsumable(product);
      if (!accepted && _current is PurchasePurchasing) {
        _set(PurchaseAvailable(price: product.price));
      }
    } catch (error) {
      _set(PurchaseError(_message(error)));
    }
  }

  /// Re-queries the store for a previously bought unlock (no account needed).
  ///
  /// If the store returns nothing within [restoreTimeout], the state falls back
  /// to [PurchaseAvailable] instead of hanging in [PurchaseRestoring].
  @override
  Future<void> restore() async {
    if (_disposed) return;
    // A revoke confirmation armed by an earlier restore must not clear a
    // grant delivered by this one (round 36 panel).
    _revokeConfirm?.cancel();
    _revokeConfirm = null;
    // Gate before init/store access: iOS is on standby and web/desktop have
    // no billing, so restore must not reach StoreKit or start a timer that
    // would flip the UI to Available.
    if (!_isSupportedPlatform()) {
      _clearRestoreTimer();
      _set(const PurchaseUnsupported());
      return;
    }
    if (!_premiumEnabled) {
      _clearRestoreTimer();
      _set(const PurchaseUnsupported());
      return;
    }
    if (!_initialized) await init();
    // Query even when locally owned: a refunded or revoked purchase must be
    // reconcilable, and the store remains the receipt of record (round 27
    // panel). A delivery during the query re-grants through _grant.
    final wasOwned = _current is PurchaseOwned;
    _set(const PurchaseRestoring());
    _restoreTimer?.cancel();
    // The store's answer arrives on the purchase stream: restorePurchases()
    // queries Play and delivers every owned purchase (possibly an empty
    // list), or throws. ONLY that explicit answer may revoke a local grant -
    // a timeout cannot, because offline and "nothing owned" look alike
    // (round 27 panel: a slow delivery used to revoke a paying user).
    // Await the answer for everyone (a non-owner's empty answer resolves the
    // wait immediately); only an owner's grant can be revoked by it.
    _restoreAwaitingAnswer = true;
    _restoreWasOwned = wasOwned;
    _restoreTimer = Timer(_restoreTimeout, () {
      _restoreAwaitingAnswer = false;
      if (_current is! PurchaseRestoring) return;
      // No answer in time: keep what we had.
      _set(
        wasOwned
            ? const PurchaseOwned()
            : _product == null
            ? const PurchaseError(
                'The unlock is not ready yet. Try again shortly.',
              )
            : const PurchaseAvailable(),
      );
    });

    try {
      await _store.restorePurchases();
    } catch (error) {
      _clearRestoreTimer();
      // A failed query proves nothing: keep a local grant.
      _set(wasOwned ? const PurchaseOwned() : PurchaseError(_message(error)));
    }
  }

  Future<void> _onPurchases(List<StorePurchase> purchases) async {
    // Only a batch during the restore UI can be the answer; anything later
    // must not revoke (round 31 panel).
    final restoring = _restoreAwaitingAnswer && _current is PurchaseRestoring;
    _restoreAwaitingAnswer = false;
    var deliveredOurSku = false;
    for (final purchase in purchases) {
      final ours = purchase.productId == _productId;
      // A user cancel or a billing error can arrive with an EMPTY product id
      // (the Android plugin maps an empty purchases list that way), so while
      // a purchase is in flight the status resolves it even without our SKU -
      // otherwise the UI stayed in PurchasePurchasing forever with no
      // Unlock/Restore/Retry (round 34 panel).
      final resolvesInFlight =
          !ours &&
          _current is PurchasePurchasing &&
          (purchase.status == StorePurchaseStatus.canceled ||
              purchase.status == StorePurchaseStatus.error);
      // Never grant a different SKU than the one this service manages.
      if (!ours && !resolvesInFlight) continue;
      if (ours) deliveredOurSku = true;
      switch (purchase.status) {
        case StorePurchaseStatus.purchased:
        case StorePurchaseStatus.restored:
          await _grant(purchase);
          break;
        case StorePurchaseStatus.pending:
          _clearRestoreTimer();
          if (_current is! PurchaseOwned) _set(const PurchasePending());
          break;
        case StorePurchaseStatus.canceled:
          _clearRestoreTimer();
          if (_current is! PurchaseOwned) _set(const PurchaseAvailable());
          break;
        case StorePurchaseStatus.error:
          _clearRestoreTimer();
          if (_current is! PurchaseOwned) {
            _set(
              PurchaseError(purchase.errorMessage ?? 'The purchase failed.'),
            );
          }
          break;
      }
    }
    if (restoring) {
      // The store answered: the outer "no answer" timeout is moot.
      _restoreTimer?.cancel();
      _restoreTimer = null;
      _restoreAwaitingAnswer = false;
      if (!deliveredOurSku) {
        if (!_restoreWasOwned) {
          // Nothing was granted: leave the restoring state now instead of
          // waiting out the timeout (round 33 panel).
          _initialized = false;
          await init();
        } else {
          // The store may have answered with everything the account owns and
          // ours is not in it (refunded, revoked, or a different account),
          // but a single empty batch can also be an unrelated billing event.
          // Confirm briefly that no owned purchase follows before revoking
          // (round 31 panel).
          _revokeConfirm?.cancel();
          _revokeConfirm = Timer(const Duration(seconds: 2), () async {
            if (_disposed) return;
            await _entitlementWriter.clearOneTimeUnlockOwned();
            if (_disposed) return;
            _initialized = false;
            await init();
          });
        }
      }
    }
  }

  Future<void> _grant(StorePurchase purchase) async {
    _clearRestoreTimer();
    final purchaseId = purchase.purchaseId;
    // Offline there is no server to verify against, so require the local
    // receipt sanity signals before delivering anything.
    if (purchaseId == null || purchaseId.isEmpty || !purchase.hasReceipt) {
      _set(
        const PurchaseError(
          'The store receipt could not be validated. Try Restore, or contact '
          'support.',
        ),
      );
      return;
    }

    // Persist the entitlement flag (never the receipt) before telling the
    // store the purchase is delivered. This is idempotent on redelivery.
    try {
      await _entitlementWriter.markOneTimeUnlockOwned();
    } catch (error) {
      // Nothing is recorded: this IS a plain failure, and the retry-safe
      // message below would be a lie (round 32 panel). Not latched so Try
      // again re-runs the handshake.
      _initialized = false;
      _set(
        PurchaseError(
          'The purchase could not be recorded on this device. '
          '(${_message(error)})',
        ),
      );
      return;
    }
    if (purchase.pendingCompletePurchase) {
      try {
        await _store.completePurchase(purchase);
      } catch (error) {
        // The unlock IS recorded locally but unacknowledged: Play refunds
        // unacknowledged purchases after ~3 days and redelivers them on the
        // next start, where _grant retries the completion. Never present
        // this as a plain failure that invites buying again (round 27
        // panel). Not latched: the error tile's Try again must actually
        // re-resolve (round 33 panel).
        _initialized = false;
        _set(
          PurchaseError(
            'The purchase was recorded but the store has not confirmed it '
            'yet. It retries automatically - do not buy again. '
            '(${_message(error)})',
          ),
        );
        return;
      }
    }
    _set(const PurchaseOwned());
  }

  void _clearRestoreTimer() {
    _restoreTimer?.cancel();
    _restoreTimer = null;
    _revokeConfirm?.cancel();
    _revokeConfirm = null;
    _restoreAwaitingAnswer = false;
    _restoreWasOwned = false;
  }

  void _set(PurchaseState next) {
    if (_disposed) return;
    // An error always leaves a retry possible: init() is a no-op while
    // _initialized, which made Try again dead exactly when it was needed
    // (after a declined payment or a failed buy, round 35 panel).
    if (next is PurchaseError) _initialized = false;
    _current = next;
    if (!_updates.isClosed) _updates.add(next);
  }

  /// User-facing message. Receipt/verification payloads are never included.
  String _message(Object error) {
    if (error is PurchaseStoreException) return error.message;
    if (error is StateError) return error.message;
    return 'Something went wrong with the store. Please try again.';
  }

  /// Releases the purchase subscription, timer and state stream.
  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _clearRestoreTimer();
    await _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    await _updates.close();
  }
}
