import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/common/motion.dart';
import 'package:study_companion/main.dart';

void main() {
  late AppDatabase db;
  late AppContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = AppContainer(db);
  });

  tearDown(() => db.close());

  testWidgets('shell content switch animates and respects reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      StudyCompanionApp(
        container: container,
        debugAdsConsent: (_) async => false,
      ),
    );
    await tester.pumpAndSettle();

    double opacity() => tester
        .widget<FadeTransition>(
          find.byKey(const ValueKey('shell-content-fade')),
        )
        .opacity
        .value;

    expect(opacity(), 1);

    // G2: switching tabs fades the incoming one with the shared swap tokens
    // (the outgoing tab stays mounted, so there is nothing to cross-fade it
    // against - round 34 panel).
    await tester.tap(find.text('Dashboard'));
    await tester.pump();
    await tester.pump(MotionTokens.swapIn ~/ 2);
    expect(opacity(), greaterThan(0));
    expect(opacity(), lessThan(1));
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    // Reduce motion collapses the fade to a single frame.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await tester.tap(find.text('Vault'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(opacity(), 1);

    // Dispose the tree inside the test so drift's zero-duration stream
    // cleanup timer fires before the framework's pending-timer invariant.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
