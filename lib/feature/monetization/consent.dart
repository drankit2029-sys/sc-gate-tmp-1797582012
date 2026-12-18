/// Google UMP (User Messaging Platform) consent for AdMob.
///
/// Ads are only loaded after [ensureAdsConsent] returns `true`, and the result
/// is memoized: the UMP flow runs at most once per app session, no matter how
/// many surfaces ask for consent.
///
/// Consent denied is not an error: the app keeps working, it just shows no
/// ads. In this build the banner always requests non-personalised ads
/// (`AdRequest(nonPersonalizedAds: true)` in `ad_banner.dart`) whatever UMP
/// stored: a conservative choice that trades revenue for never personalising
/// without a fresh decision.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The narrow slice of the UMP SDK the consent gate needs.
///
/// Kept as an interface so the gating/memoization logic is unit-testable
/// without platform channels.
abstract interface class AdsConsentGateway {
  /// Asks UMP to refresh the stored consent information.
  Future<void> requestConsentInfoUpdate();

  /// Shows the consent form when UMP says one is required/available.
  ///
  /// Implementations must be a no-op when no form is required.
  Future<void> showConsentFormIfAvailable();

  /// Whether ads may be requested with the consent currently on record.
  Future<bool> canRequestAds();

  /// Whether UMP says the privacy options form is available to this user
  /// (it is not in every region, and only after consent info was refreshed).
  Future<bool> privacyOptionsRequired();

  /// Opens the UMP privacy options form so a previous choice can be changed.
  Future<void> showPrivacyOptionsForm();

  /// Forgets the stored consent decision ("Delete all my data").
  Future<void> resetConsent();
}

/// [AdsConsentGateway] backed by the real UMP SDK.
class UmpAdsConsentGateway implements AdsConsentGateway {
  const UmpAdsConsentGateway();

  @override
  Future<void> requestConsentInfoUpdate() {
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      // The app is 13+ and never collects an age, so it cannot prove a user
      // is above the EEA digital consent age: tag every request as
      // under-age-of-consent so UMP only serves non-personalised ads where
      // that matters (round 25 panel).
      ConsentRequestParameters(tagForUnderAgeOfConsent: true),
      () {
        if (!completer.isCompleted) completer.complete();
      },
      (FormError error) {
        if (!completer.isCompleted) {
          completer.completeError(
            StateError('UMP consent update failed (${error.errorCode})'),
          );
        }
      },
    );
    return completer.future;
  }

  @override
  Future<void> showConsentFormIfAvailable() {
    // UMP decides whether a form is required; this is a no-op otherwise. A
    // dismissed form is not a failure - canRequestAds() is the source of truth.
    return ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {});
  }

  @override
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  @override
  Future<bool> privacyOptionsRequired() async {
    final status = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  @override
  Future<void> showPrivacyOptionsForm() {
    // Errors are surfaced to the caller (Settings shows a message): with a
    // withdrawn-consent control, silence would look like nothing happened.
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (completer.isCompleted) return;
      if (error == null) {
        completer.complete();
      } else {
        completer.completeError(
          StateError('UMP privacy options failed (${error.errorCode})'),
        );
      }
    });
    return completer.future;
  }

  @override
  Future<void> resetConsent() => ConsentInformation.instance.reset();
}

/// Memoizing consent gate.
///
/// [isAndroid] is injectable for tests; production uses
/// `!kIsWeb && defaultTargetPlatform == TargetPlatform.android`.
class AdsConsentController {
  AdsConsentController({
    AdsConsentGateway? gateway,
    bool Function()? isAndroid,
    this.gatewayTimeout = const Duration(seconds: 15),
  }) : _gateway = gateway ?? const UmpAdsConsentGateway(),
       _isAndroid =
           isAndroid ??
           (() => !kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  final AdsConsentGateway _gateway;
  final bool Function() _isAndroid;

  /// Bounds each UMP call: the SDK callbacks may never fire offline, and the
  /// memoized consent future would then hang every ad surface forever
  /// (round 33 panel).
  final Duration gatewayTimeout;

  Future<bool>? _consent;

  /// Bumped whenever the stored decision may have changed (privacy options
  /// shown, erase-all). Ad surfaces listen and drop an ad that was requested
  /// under the old decision.
  final ValueNotifier<int> _epoch = ValueNotifier<int>(0);

  /// Fires after a consent change; see [_epoch].
  Listenable get changes => _epoch;

  /// The current consent generation: a load captures it and bails after
  /// every await when it changed (its granted answer is from the old
  /// decision).
  int get epoch => _epoch.value;

  /// Every surface currently waiting for consent, with its own "still on
  /// screen" probe. The form shows when ANY of them still wants it: the
  /// first caller's closure alone used to decide for all surfaces, so a
  /// disposed dashboard could suppress the form on a current Vault
  /// (round 37 panel).
  final Set<bool Function()> _wanted = <bool Function()>{};

  /// True when at least one registered surface is still on screen; probes
  /// that answer false are dropped so the set does not grow stale.
  bool _anyWants() {
    var any = false;
    _wanted.removeWhere((probe) {
      final wanted = probe();
      if (wanted) any = true;
      return !wanted;
    });
    return any;
  }

  /// Runs the UMP flow once and returns whether ads may be requested.
  ///
  /// Repeated (including concurrent) calls share the first result. A failed
  /// update resolves to `false` for this session; the next app launch retries.
  Future<bool> ensureConsent({bool Function()? stillWanted}) {
    if (stillWanted != null) _wanted.add(stillWanted);
    final cached = _consent;
    if (cached != null) return cached;
    final pending = _gatherConsent();
    _consent = pending;
    return pending;
  }

  Future<bool> _gatherConsent() async {
    // iOS monetization is on standby and web/desktop have no AdMob SDK: no ad
    // request is possible there, so do not touch UMP at all.
    if (!_isAndroid()) return false;
    try {
      await _gateway.requestConsentInfoUpdate().timeout(gatewayTimeout);
      // The request is async: the student may have left the ad surface for a
      // protected flow (attempt, review, capture) meanwhile. The modal form
      // must never cover those (round 31 panel).
      var formSkipped = false;
      if (_wanted.isEmpty || _anyWants()) {
        await _gateway.showConsentFormIfAvailable().timeout(gatewayTimeout);
      } else {
        formSkipped = true;
      }
      final granted = await _gateway.canRequestAds().timeout(gatewayTimeout);
      // A false produced with the form skipped is not a decision: memoizing
      // it would hide the form for the whole session even after the student
      // returns to an ad surface (round 35 panel). A granted result is a
      // decision (consent may already be settled) and is kept.
      if (formSkipped && !granted) _consent = null;
      return granted;
    } catch (_) {
      // A consent-platform failure must never break the study app - and it
      // is not a decision: forget the memo so the next ad surface retries
      // (an offline launch used to keep ads off even after the network
      // returned; a real denial is answered by canRequestAds and stays
      // memoized). Round 37 panel.
      _consent = null;
      return false;
    }
  }

  /// Drops the memoized result (tests only).
  @visibleForTesting
  void reset() => _consent = null;

  /// Forgets the stored ad-consent decision, so the next launch runs UMP
  /// again. Erase-all promises to remove every setting; the SDK's stored
  /// consent record is one of them.
  ///
  /// Returns whether the record is gone: true when it was cleared (or there
  /// is nothing to clear on this platform), false when the SDK call failed -
  /// the caller reports that instead of claiming a complete erase.
  Future<bool> resetConsent() async {
    _consent = null;
    _epoch.value++;
    if (!_isAndroid()) return true;
    try {
      await _gateway.resetConsent();
      return true;
    } catch (_) {
      // A consent-platform failure must never break erase.
      return false;
    }
  }

  /// Opens the privacy options form so a student can change their ad consent
  /// choice.
  ///
  /// Refreshes the consent info first and asks whether the form is available:
  /// showing it cold (before any ad surface ran, offline, or in a region where
  /// it is not required) silently did nothing (round 37 panel). Returns true
  /// only when the form was actually shown, so Settings can tell the student
  /// what happened instead of swallowing it.
  Future<bool> showPrivacyOptions() async {
    if (!_isAndroid()) return false;
    var shown = false;
    try {
      await _gateway.requestConsentInfoUpdate().timeout(gatewayTimeout);
      if (!await _gateway.privacyOptionsRequired().timeout(gatewayTimeout)) {
        return false;
      }
      await _gateway.showPrivacyOptionsForm().timeout(gatewayTimeout);
      shown = true;
      return true;
    } catch (_) {
      // The form is optional; a failure must never break Settings.
      return false;
    } finally {
      // The choice may have been withdrawn in the form. Dropping the memo is
      // what stops the next ad surface from loading on the pre-revocation
      // answer; it re-runs the UMP flow (and canRequestAds) instead.
      _consent = null;
      // A shown form may have changed the decision: ad surfaces holding an ad
      // requested under the old one must drop it.
      if (shown) _epoch.value++;
    }
  }
}

final AdsConsentController _adsConsent = AdsConsentController();

/// Forgets the stored ad-consent decision (see
/// [AdsConsentController.resetConsent]).
Future<bool> resetAdsConsent() => _adsConsent.resetConsent();

/// Fires when the stored ad-consent decision may have changed. Ad surfaces
/// drop an already-requested ad on it, so a withdrawn consent never keeps a
/// loaded banner alive.
Listenable get adsConsentChanges => _adsConsent.changes;

/// The current ad-consent generation (see [AdsConsentController.epoch]).
int get adsConsentEpoch => _adsConsent.epoch;

/// Ensures UMP consent has been handled and returns whether ads may load.
///
/// Safe to call from any surface, repeatedly. Returns `false` on every
/// non-Android platform (iOS is on standby; web/desktop have no AdMob SDK).
/// [context] is accepted so callers invoke it from the surface that will host
/// the form; the UMP plugin presents on the current Activity and does not need
/// it directly.
Future<bool> ensureAdsConsent(
  BuildContext context, {
  bool Function()? stillWanted,
}) => _adsConsent.ensureConsent(stillWanted: stillWanted);

/// Opens the UMP privacy options form (change a previous ad consent choice).
///
/// Returns true only when the form was shown; false means there is nothing to
/// change here (no UMP on this platform, no options required, or a failure).
Future<bool> showAdsPrivacyOptions() => _adsConsent.showPrivacyOptions();
