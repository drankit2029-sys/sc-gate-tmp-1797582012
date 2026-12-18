/// Appearance wiring: the theme control renders only when the shell passes a
/// mode, and reports the change back.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/feature/monetization/purchase_service.dart';
import 'package:study_companion/feature/settings/settings_screen.dart';

/// Billing is not under test here; a settled owned state keeps Settings quiet.
class _Owned implements PurchaseController {
  @override
  PurchaseState get currentState => const PurchaseOwned();

  @override
  String get productId => kPremiumProductId;

  @override
  Stream<PurchaseState> get state =>
      Stream<PurchaseState>.value(const PurchaseOwned());

  @override
  Future<void> init() async {}

  @override
  Future<void> buyUnlock() async {}

  @override
  Future<void> restore() async {}

  @override
  Future<void> dispose() async {}
}

Future<void> _pump(WidgetTester tester, SettingsScreen screen) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(theme: appLightTheme(), home: screen));
  await tester.pump();
}

void main() {
  testWidgets('the appearance control shows the mode and reports a change', (
    tester,
  ) async {
    ThemeMode? chosen;
    await _pump(
      tester,
      SettingsScreen(
        purchaseService: _Owned(),
        themeMode: ThemeMode.system,
        onThemeModeChanged: (mode) => chosen = mode,
      ),
    );

    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pump();

    expect(chosen, ThemeMode.dark);
  });

  testWidgets('no theme wiring means no appearance section', (tester) async {
    await _pump(tester, SettingsScreen(purchaseService: _Owned()));

    expect(find.text('Appearance'), findsNothing);
    expect(find.byKey(const ValueKey('settings-theme-mode')), findsNothing);
  });
}
