// Decision-table tests for the permission lifecycle in
// lib/core/permissions/permission_service.dart. Pure Dart: no device, no
// plugin channel.

import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:study_companion/core/permissions/permission_service.dart';

PermissionDecision _decide({
  PermissionKind kind = PermissionKind.camera,
  required PermissionOutcome outcome,
  bool galleryAvailable = true,
  bool canAskAgain = true,
}) {
  return decidePermissionAction(
    kind: kind,
    outcome: outcome,
    galleryAvailable: galleryAvailable,
    canAskAgain: canAskAgain,
  );
}

void main() {
  group('PermissionOutcome', () {
    test('granted and limited are usable, the rest are not', () {
      expect(PermissionOutcome.granted.isUsable, isTrue);
      expect(PermissionOutcome.limited.isUsable, isTrue);
      expect(PermissionOutcome.denied.isUsable, isFalse);
      expect(PermissionOutcome.permanentlyDenied.isUsable, isFalse);
      expect(PermissionOutcome.restricted.isUsable, isFalse);
    });
  });

  group('decidePermissionAction', () {
    test('granted proceeds silently', () {
      final decision = _decide(outcome: PermissionOutcome.granted);
      expect(decision.canProceed, isTrue);
      expect(decision.request, isFalse);
      expect(decision.showRationale, isFalse);
      expect(decision.offerSettings, isFalse);
      expect(decision.offerGalleryFallback, isFalse);
      expect(decision.offerTextOnlyFallback, isFalse);
    });

    test('limited proceeds (Android 14 partial photo access)', () {
      final decision = _decide(
        kind: PermissionKind.camera,
        outcome: PermissionOutcome.limited,
      );
      expect(decision.canProceed, isTrue);
      expect(decision.request, isFalse);
      expect(decision.offerSettings, isFalse);
    });

    test('a denial that cannot be re-asked routes to Settings', () {
      // iOS/web after a denial: requesting again is a silent no-op.
      final decision = _decide(
        outcome: PermissionOutcome.denied,
        canAskAgain: false,
      );
      expect(decision.request, isFalse);
      expect(decision.showRationale, isFalse);
      expect(decision.offerSettings, isTrue);
      expect(decision.offerGalleryFallback, isTrue);
    });

    test('first camera ask primes the OS dialog with a rationale', () {
      final decision = _decide(outcome: PermissionOutcome.denied);
      expect(decision.canProceed, isFalse);
      expect(decision.request, isTrue);
      expect(decision.showRationale, isTrue);
      expect(decision.offerSettings, isFalse);
      // The prime dialog still offers the gallery: the student may prefer
      // an existing photo without ever facing the OS prompt.
      expect(decision.offerGalleryFallback, isTrue);
      expect(decision.offerTextOnlyFallback, isFalse);
    });

    test('a repeated denial keeps the rationale and offers gallery', () {
      final decision = _decide(outcome: PermissionOutcome.denied);
      expect(decision.request, isTrue);
      expect(decision.showRationale, isTrue);
      expect(decision.offerSettings, isFalse);
      expect(decision.offerGalleryFallback, isTrue);
      expect(decision.offerTextOnlyFallback, isFalse);
    });

    test('rationale without a gallery falls back to text', () {
      final decision = _decide(
        outcome: PermissionOutcome.denied,
        galleryAvailable: false,
      );
      expect(decision.showRationale, isTrue);
      expect(decision.offerGalleryFallback, isFalse);
      expect(decision.offerTextOnlyFallback, isTrue);
    });

    test('permanently denied never requests and offers settings + gallery', () {
      final decision = _decide(outcome: PermissionOutcome.permanentlyDenied);
      expect(decision.canProceed, isFalse);
      expect(decision.request, isFalse);
      expect(decision.showRationale, isFalse);
      expect(decision.offerSettings, isTrue);
      expect(decision.offerGalleryFallback, isTrue);
      expect(decision.offerTextOnlyFallback, isFalse);
    });

    test('restricted offers no settings link (policy cannot be changed)', () {
      final decision = _decide(outcome: PermissionOutcome.restricted);
      expect(decision.canProceed, isFalse);
      expect(decision.request, isFalse);
      expect(decision.showRationale, isFalse);
      expect(decision.offerSettings, isFalse);
      expect(decision.offerGalleryFallback, isTrue);
      expect(decision.offerTextOnlyFallback, isFalse);
    });
  });

  group('mapPermissionStatus', () {
    test('maps granted, limited, restricted and permanently denied', () {
      expect(
        mapPermissionStatus(PermissionStatus.granted),
        PermissionOutcome.granted,
      );
      expect(
        mapPermissionStatus(PermissionStatus.limited),
        PermissionOutcome.limited,
      );
      expect(
        mapPermissionStatus(PermissionStatus.restricted),
        PermissionOutcome.restricted,
      );
      expect(
        mapPermissionStatus(PermissionStatus.permanentlyDenied),
        PermissionOutcome.permanentlyDenied,
      );
      expect(
        mapPermissionStatus(PermissionStatus.denied),
        PermissionOutcome.denied,
      );
    });

    test('provisional authorization is usable', () {
      // iOS quiet notifications still schedule and deliver: not a refusal.
      expect(
        mapPermissionStatus(PermissionStatus.provisional),
        PermissionOutcome.granted,
      );
    });
  });
}
