// Widget tests for the ad banner's layout honesty: it must never reserve a
// permanent empty strip when an ad cannot load.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/monetization/ad_banner.dart';
import 'package:study_companion/feature/monetization/consent.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Future<bool> Function(BuildContext) consent,
  bool visible = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StudyAdBanner(
          visible: visible,
          debugIsAndroid: true,
          debugConsent: consent,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('a consent form is only wanted while mounted, visible and current', () {
    // The shell keeps the banner mounted on non-ad tabs, so visible=false
    // must stop a pending UMP form from covering Review.
    expect(
      consentStillWanted(mounted: true, visible: true, routeCurrent: true),
      isTrue,
    );
    expect(
      consentStillWanted(mounted: false, visible: true, routeCurrent: true),
      isFalse,
    );
    expect(
      consentStillWanted(mounted: true, visible: false, routeCurrent: true),
      isFalse,
    );
    expect(
      consentStillWanted(mounted: true, visible: true, routeCurrent: false),
      isFalse,
    );
  });

  testWidgets('a failed ad request leaves no reserved strip', (tester) async {
    // Consent is granted but the AdMob SDK cannot initialize in a widget
    // test: the request never fills, so the banner must collapse to nothing
    // instead of reserving its height forever (round 27 panel).
    await _pump(tester, consent: (_) async => true);

    expect(find.byKey(const ValueKey('ad-banner-none')), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-banner-placeholder')), findsNothing);
  });

  testWidgets('without consent nothing is reserved', (tester) async {
    await _pump(tester, consent: (_) async => false);

    expect(find.byKey(const ValueKey('ad-banner-none')), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-banner-placeholder')), findsNothing);
  });

  testWidgets('hiding and showing keeps the same banner state (no reload)', (
    tester,
  ) async {
    var calls = 0;
    Future<bool> consent(BuildContext _) async {
      calls++;
      return true;
    }

    await _pump(tester, consent: consent);
    expect(calls, 1);

    // Hidden on a non-ad tab: the widget stays mounted, just collapsed.
    await _pump(tester, consent: consent, visible: false);
    expect(find.byKey(const ValueKey('ad-banner-hidden')), findsOneWidget);
    expect(calls, 1);

    // Back on an ad surface: the retained state does not re-init the SDK.
    await _pump(tester, consent: consent);
    expect(calls, 1, reason: 'a tab switch must not reload the banner');
  });

  testWidgets('a consent change re-runs the gate instead of keeping the ad', (
    tester,
  ) async {
    var calls = 0;
    // A consent answer that never resolves keeps the load at the gate: the
    // AdMob SDK cannot initialise in a widget test, and this test only cares
    // that a consent change asks again.
    final never = Completer<bool>();
    await _pump(
      tester,
      consent: (_) {
        calls++;
        return never.future;
      },
    );
    expect(calls, 1);

    // The privacy form was shown (or erase-all ran): the loaded ad was
    // requested under the old decision, so the banner drops it and asks again.
    // Linux keeps resetAdsConsent off the UMP platform channel (the banner
    // itself is forced Android above); the signal is what this test checks.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await resetAdsConsent();
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('a false consent is retried on the next dependency change', (
    tester,
  ) async {
    var calls = 0;
    var granted = false;
    await _pump(
      tester,
      consent: (_) async {
        calls++;
        return granted;
      },
    );
    expect(calls, 1);

    // Returning from a protected flow must re-run the consent gate, not
    // stay latched: a route pushed above and popped makes the banner current
    // again (its didChangeDependencies depends on the route status).
    granted = true;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await tester.pumpAndSettle();
    expect(calls, 1, reason: 'no consent work under a protected flow');
    navigator.pop();
    await tester.pumpAndSettle();

    expect(calls, 2, reason: 'the skipped consent must be retried');
  });
}
