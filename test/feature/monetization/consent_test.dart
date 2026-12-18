/// Consent gating logic for AdMob, exercised with a fake UMP gateway.
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/monetization/consent.dart';

class _FakeConsentGateway implements AdsConsentGateway {
  int resetCalls = 0;
  Object? resetFailure;

  @override
  Future<void> resetConsent() async {
    resetCalls++;
    final failure = resetFailure;
    if (failure != null) throw failure;
  }

  int updateCalls = 0;
  int formCalls = 0;
  bool canRequest = true;
  Object? updateFailure;

  @override
  Future<void> requestConsentInfoUpdate() async {
    updateCalls++;
    final failure = updateFailure;
    if (failure != null) throw failure;
  }

  @override
  Future<void> showConsentFormIfAvailable() async {
    formCalls++;
  }

  @override
  Future<bool> canRequestAds() async => canRequest;

  int privacyCalls = 0;
  bool privacyRequired = true;
  Object? privacyFailure;

  @override
  Future<bool> privacyOptionsRequired() async => privacyRequired;

  @override
  Future<void> showPrivacyOptionsForm() async {
    privacyCalls++;
    final failure = privacyFailure;
    if (failure != null) throw failure;
  }
}

class _HangingConsentGateway implements AdsConsentGateway {
  @override
  Future<void> resetConsent() async {}

  final Completer<void> _never = Completer<void>();

  @override
  Future<void> requestConsentInfoUpdate() => _never.future;

  @override
  Future<void> showConsentFormIfAvailable() async {}

  @override
  Future<bool> canRequestAds() async => true;

  @override
  Future<bool> privacyOptionsRequired() async => true;

  @override
  Future<void> showPrivacyOptionsForm() async {}
}

void main() {
  group('AdsConsentController', () {
    test(
      'privacy options refresh consent first and report the outcome',
      () async {
        final gateway = _FakeConsentGateway();
        final controller = AdsConsentController(
          gateway: gateway,
          isAndroid: () => true,
        );

        expect(await controller.showPrivacyOptions(), isTrue);
        expect(gateway.updateCalls, 1, reason: 'never show the form cold');
        expect(gateway.privacyCalls, 1);

        gateway.privacyRequired = false;
        expect(await controller.showPrivacyOptions(), isFalse);
        expect(gateway.privacyCalls, 1, reason: 'nothing to change: not shown');

        gateway.privacyRequired = true;
        gateway.privacyFailure = StateError('boom');
        expect(await controller.showPrivacyOptions(), isFalse);
      },
    );

    test('privacy options are off on non-Android', () async {
      final gateway = _FakeConsentGateway();
      final controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => false,
      );
      expect(await controller.showPrivacyOptions(), isFalse);
      expect(gateway.updateCalls, 0);
    });

    test('the form shows when ANY surface still wants it', () async {
      final gateway = _FakeConsentGateway();
      final controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => true,
      );
      // First surface is already gone; a second one is still on screen.
      var secondWants = true;
      final future = controller.ensureConsent(stillWanted: () => false);
      controller.ensureConsent(stillWanted: () => secondWants);
      expect(await future, isTrue);
      expect(
        gateway.formCalls,
        1,
        reason: 'the live surface decides, not the first caller',
      );

      secondWants = false;
      gateway.canRequest = true;
      controller.reset();
      expect(await controller.ensureConsent(stillWanted: () => false), isTrue);
      expect(gateway.formCalls, 1, reason: 'nobody on screen: form skipped');
    });

    late _FakeConsentGateway gateway;
    late AdsConsentController controller;

    setUp(() {
      gateway = _FakeConsentGateway();
      controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => true,
      );
    });

    test('runs the UMP flow once and memoizes the granted result', () async {
      // Concurrent calls share the first flow.
      final first = controller.ensureConsent();
      final second = controller.ensureConsent();
      expect(await first, isTrue);
      expect(await second, isTrue);

      gateway.canRequest = false; // would change a non-memoized answer
      expect(await controller.ensureConsent(), isTrue);

      expect(gateway.updateCalls, 1);
      expect(gateway.formCalls, 1);
    });

    test(
      'the form is skipped when the ad surface was left meanwhile',
      () async {
        var onAdSurface = true;
        final pending = controller.ensureConsent(
          stillWanted: () => onAdSurface,
        );
        // The student navigated to a protected flow before the form would show.
        onAdSurface = false;
        expect(await pending, isTrue);

        expect(gateway.updateCalls, 1);
        expect(gateway.formCalls, 0);
      },
    );

    test('a flow whose form was skipped is not memoized', () async {
      gateway.canRequest = false;
      expect(await controller.ensureConsent(stillWanted: () => false), isFalse);
      expect(gateway.formCalls, 0);

      // Back on an ad surface: the skipped flow must not hide the form for
      // the rest of the session.
      gateway.canRequest = true;
      expect(await controller.ensureConsent(), isTrue);
      expect(gateway.updateCalls, 2);
      expect(gateway.formCalls, 1);
    });

    test('denied consent returns false and stays memoized', () async {
      gateway.canRequest = false;

      expect(await controller.ensureConsent(), isFalse);

      gateway.canRequest = true;
      expect(await controller.ensureConsent(), isFalse);
      expect(gateway.updateCalls, 1);
      expect(gateway.formCalls, 1);
    });

    test('a UMP call that never answers resolves false, not a hang', () async {
      final controller = AdsConsentController(
        gateway: _HangingConsentGateway(),
        isAndroid: () => true,
        gatewayTimeout: const Duration(milliseconds: 20),
      );

      expect(await controller.ensureConsent(), isFalse);
    });

    test('non-Android platforms never touch the consent SDK', () async {
      final ios = AdsConsentController(
        gateway: gateway,
        isAndroid: () => false, // iOS standby / web / desktop
      );

      expect(await ios.ensureConsent(), isFalse);
      expect(await ios.ensureConsent(), isFalse);
      expect(gateway.updateCalls, 0);
      expect(gateway.formCalls, 0);
    });

    test('a consent-platform failure is retried, a denial is not', () async {
      gateway.updateFailure = StateError('network');

      expect(await controller.ensureConsent(), isFalse);
      // Connectivity is back: the next surface retries instead of the
      // session staying ad-less on a transport failure.
      gateway.updateFailure = null;
      expect(await controller.ensureConsent(), isTrue);
      expect(gateway.updateCalls, 2);

      // A real denial IS a decision and stays memoized.
      gateway.canRequest = false;
      controller.reset();
      expect(await controller.ensureConsent(), isFalse);
      expect(await controller.ensureConsent(), isFalse);
      expect(gateway.updateCalls, 3);
    });

    test('reset clears memoization for the next session', () async {
      expect(await controller.ensureConsent(), isTrue);
      controller.reset();
      expect(await controller.ensureConsent(), isTrue);
      expect(gateway.updateCalls, 2);
    });

    test('a privacy-options change drops the memoized answer', () async {
      expect(await controller.ensureConsent(), isTrue);

      // The student withdraws consent in the UMP form. Opening it refreshes
      // consent info first (never shows the form cold), so that is update 2.
      gateway.canRequest = false;
      await controller.showPrivacyOptions();
      expect(gateway.privacyCalls, 1);
      expect(gateway.updateCalls, 2);

      // The next ad surface must re-ask UMP instead of reusing the stale true.
      expect(await controller.ensureConsent(), isFalse);
      expect(gateway.updateCalls, 3);
      expect(gateway.formCalls, 2);
    });

    test('a shown privacy form notifies ad surfaces; an unavailable one does '
        'not', () async {
      final gateway = _FakeConsentGateway();
      final controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => true,
      );
      var changes = 0;
      controller.changes.addListener(() => changes++);

      await controller.showPrivacyOptions();
      expect(gateway.privacyCalls, 1);
      // The loaded ad was requested under the old decision: listeners must
      // drop it, so the shown form bumps the epoch.
      expect(changes, 1);

      // No form available: nothing could have changed, no reload.
      gateway.privacyRequired = false;
      await controller.showPrivacyOptions();
      expect(changes, 1);
    });

    test('erase-all consent reset notifies ad surfaces', () async {
      final gateway = _FakeConsentGateway();
      final controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => true,
      );
      var changes = 0;
      controller.changes.addListener(() => changes++);

      await controller.resetConsent();
      expect(gateway.resetCalls, 1);
      expect(changes, 1);
    });

    test('a failed SDK reset is reported, not claimed as cleared', () async {
      final gateway = _FakeConsentGateway()..resetFailure = StateError('boom');
      final controller = AdsConsentController(
        gateway: gateway,
        isAndroid: () => true,
      );

      expect(await controller.resetConsent(), isFalse);
      expect(gateway.resetCalls, 1);
    });
  });
}
