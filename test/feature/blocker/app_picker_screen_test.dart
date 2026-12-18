// Widget tests for the app picker: list, search, selection order, error/retry.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/feature/blocker/app_picker_screen.dart';
import 'package:study_companion/feature/blocker/blocker_service.dart';

/// Only [listLaunchablePackages] matters to the picker; everything else is
/// inherited from the interface's noSuchMethod contract.
class _FakeBlocker implements BlockerApi, LaunchableAppsApi {
  _FakeBlocker(this.apps);

  List<LaunchableApp> apps;
  Object? error;
  int listCalls = 0;

  @override
  Future<List<LaunchableApp>> listLaunchablePackages() async {
    listCalls++;
    final failure = error;
    if (failure != null) throw failure;
    return apps;
  }

  // The interface's remaining members are never called by the picker.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _apps = <LaunchableApp>[
  LaunchableApp(package: 'com.bravo.app', label: 'Bravo'),
  LaunchableApp(package: 'com.alpha.app', label: 'Alpha'),
  LaunchableApp(package: 'com.charlie.app', label: 'Charlie'),
];

/// Returns a holder the picked result lands in after the picker pops.
Future<List<List<String>?>> _openPicker(
  WidgetTester tester,
  _FakeBlocker client, {
  List<String> initialSelection = const <String>[],
}) async {
  final popped = <List<String>?>[null];
  await tester.pumpWidget(
    MaterialApp(
      theme: appLightTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              popped[0] = await Navigator.of(context).push<List<String>>(
                MaterialPageRoute<List<String>>(
                  builder: (_) => AppPickerScreen(
                    client: client,
                    initialSelection: initialSelection,
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return popped;
}

void main() {
  testWidgets('lists apps alphabetically with the selection count', (
    tester,
  ) async {
    final client = _FakeBlocker(_apps);
    await _openPicker(tester, client);

    expect(find.text('No apps selected'), findsOneWidget);
    final alpha = tester.getTopLeft(find.text('Alpha'));
    final bravo = tester.getTopLeft(find.text('Bravo'));
    final charlie = tester.getTopLeft(find.text('Charlie'));
    expect(alpha.dy < bravo.dy, isTrue);
    expect(bravo.dy < charlie.dy, isTrue);
  });

  testWidgets('initial selection is kept and sorted first', (tester) async {
    final client = _FakeBlocker(_apps);
    await _openPicker(
      tester,
      client,
      initialSelection: const <String>['com.charlie.app'],
    );

    expect(find.text('1 app selected'), findsOneWidget);
    final charlie = tester.getTopLeft(find.text('Charlie'));
    final alpha = tester.getTopLeft(find.text('Alpha'));
    expect(charlie.dy < alpha.dy, isTrue);
  });

  testWidgets('search filters by label and package', (tester) async {
    final client = _FakeBlocker(_apps);
    await _openPicker(tester, client);

    await tester.enterText(
      find.byKey(const ValueKey('app-picker-search')),
      'bravo',
    );
    await tester.pumpAndSettle();
    expect(find.text('Bravo'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('app-picker-search')),
      'com.alpha',
    );
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Bravo'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('app-picker-search')),
      'zzz',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('app-picker-empty')), findsOneWidget);
  });

  testWidgets('done returns the chosen packages in display order', (
    tester,
  ) async {
    final client = _FakeBlocker(_apps);
    final popped = await _openPicker(tester, client);

    await tester.tap(find.byKey(const ValueKey('app-picker-com.charlie.app')));
    await tester.tap(find.byKey(const ValueKey('app-picker-com.alpha.app')));
    await tester.pumpAndSettle();
    expect(find.text('2 apps selected'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app-picker-done')));
    await tester.pumpAndSettle();

    // Selected apps rank first (Alpha before Charlie alphabetically), even
    // though Charlie was tapped first.
    expect(popped.single, <String>['com.alpha.app', 'com.charlie.app']);
  });

  testWidgets('a failed load shows the error and retry recovers', (
    tester,
  ) async {
    final client = _FakeBlocker(_apps)
      ..error = const BlockerException('blocker_error', 'boom');
    await _openPicker(tester, client);

    expect(find.byKey(const ValueKey('app-picker-error')), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);

    client.error = null;
    await tester.tap(find.byKey(const ValueKey('app-picker-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
    expect(client.listCalls, 2);
  });
}
