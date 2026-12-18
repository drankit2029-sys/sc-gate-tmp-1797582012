// Widget tests for lib/feature/blocker/focus_screen.dart using a pure-Dart
// fake of the BlockerApi seam (no MethodChannel, no Android).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/blocker/blocker_service.dart';
import 'package:study_companion/feature/blocker/focus_screen.dart';
import 'package:study_companion/feature/common/feature_metrics.dart';
import 'package:study_companion/core/theme/app_theme.dart';

class FakeBlockerApi implements BlockerApi, LaunchableAppsApi {
  DateTime? unlockAt;

  FakeBlockerApi({
    this.usageAccess = true,
    this.overlayPermission = true,
    this.notificationPermission = true,
    this.notificationPermissionAsked = false,
    this.running = false,
    this.launchableApps = const <LaunchableApp>[],
  });

  bool usageAccess;
  bool overlayPermission;

  /// When set, [hasUsageAccess] throws it (platform channel failure).
  Object? usageAccessError;

  /// What the three open-settings intents return (false: no activity).
  bool openSettingsResult = true;
  bool notificationPermission;

  /// Whether the OS notification dialog was already asked this install.
  bool notificationPermissionAsked;
  bool running;
  Object? startError;

  List<String>? startedPackages;

  /// One entry per startBlocker call: did it ask for the OS permission?
  final List<bool> notificationRequested = <bool>[];
  Duration? startedUnlock;
  int stopCalls = 0;
  int clearCalls = 0;
  Duration? grantedUnlock;
  int usageSettingsCalls = 0;
  int overlaySettingsCalls = 0;
  int notificationSettingsCalls = 0;
  int listLaunchableCalls = 0;
  List<LaunchableApp> launchableApps;
  Object? listLaunchableError;

  final StreamController<BlockerEvent> _events =
      StreamController<BlockerEvent>.broadcast();

  void emit(BlockerEvent event) => _events.add(event);

  @override
  Future<bool> hasUsageAccess() async {
    final error = usageAccessError;
    if (error != null) throw error;
    return usageAccess;
  }

  @override
  Future<bool> openUsageAccessSettings() async {
    usageSettingsCalls++;
    return openSettingsResult;
  }

  @override
  Future<bool> hasOverlayPermission() async => overlayPermission;

  @override
  Future<bool> openOverlaySettings() async {
    overlaySettingsCalls++;
    return openSettingsResult;
  }

  @override
  Future<bool> hasNotificationPermission() async => notificationPermission;

  @override
  Future<bool> wasNotificationPermissionAsked() async =>
      notificationPermissionAsked;

  @override
  Future<bool> openNotificationSettings() async {
    notificationSettingsCalls++;
    return openSettingsResult;
  }

  @override
  Future<bool> startBlocker({
    required List<String> blockedPackages,
    required Duration unlockMinutes,
    bool requestNotificationPermission = true,
  }) async {
    if (startError != null) throw startError!;
    startedPackages = List<String>.of(blockedPackages);
    startedUnlock = unlockMinutes;
    notificationRequested.add(requestNotificationPermission);
    running = true;
    return true;
  }

  @override
  Future<bool> stopBlocker() async {
    stopCalls++;
    running = false;
    return true;
  }

  @override
  Future<bool> clearBlockerData() async {
    clearCalls++;
    running = false;
    return true;
  }

  @override
  Future<bool> grantUnlock(Duration duration) async {
    grantedUnlock = duration;
    return true;
  }

  @override
  Future<DateTime?> unlockUntil() async => unlockAt;

  @override
  Future<bool> isBlockerRunning() async => running;

  @override
  Future<List<LaunchableApp>> listLaunchablePackages() async {
    listLaunchableCalls++;
    if (listLaunchableError != null) throw listLaunchableError!;
    return launchableApps;
  }

  @override
  Stream<BlockerEvent> get events => _events.stream;

  @override
  void dispose() {
    unawaited(_events.close());
  }
}

Future<void> _pumpScreen(
  WidgetTester tester,
  FakeBlockerApi api, {
  List<String> packages = const ['com.instagram.android'],
  Future<int> Function()? dueCards,
  VoidCallback? onOpenReview,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: FocusScreen(
        client: api,
        blockedPackages: packages,
        tickInterval: Duration.zero,
        dueCards: dueCards,
        onOpenReview: onOpenReview,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders both permission states', (tester) async {
    final api = FakeBlockerApi(usageAccess: false, overlayPermission: true);
    await _pumpScreen(tester, api);

    expect(find.text('Usage access: Not granted'), findsOneWidget);
    expect(find.text('Display over other apps: Granted'), findsOneWidget);
    expect(find.text('Blocker stopped'), findsOneWidget);
    api.dispose();
  });

  testWidgets('an unlock granted before a process death is shown', (
    tester,
  ) async {
    // The unlock expiry lives natively; the screen used to remember only
    // what it granted itself, so a restart showed a locked UI.
    final api = FakeBlockerApi(running: true)
      ..unlockAt = DateTime.now().add(const Duration(minutes: 7));
    await _pumpScreen(tester, api);

    expect(
      find.byKey(const ValueKey('focus-unlock-countdown')),
      findsOneWidget,
    );
    api.dispose();
  });

  testWidgets('the unlock countdown is hidden while the blocker is stopped', (
    tester,
  ) async {
    // BlockerStore keeps the expiry after a stop; showing it produced
    // "Unlocked" under "Blocker stopped".
    final api = FakeBlockerApi(running: false)
      ..unlockAt = DateTime.now().add(const Duration(minutes: 5));
    await _pumpScreen(tester, api);

    expect(find.byKey(const ValueKey('focus-unlock-countdown')), findsNothing);
    api.dispose();
  });

  testWidgets('a block stopped outside the app is noticed by the ticker', (
    tester,
  ) async {
    // Stopping from the notification shade (or the service dying) sends no
    // event to Dart, so the screen re-reads the real state periodically.
    final api = FakeBlockerApi(running: true);
    addTearDown(api.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: FocusScreen(
          client: api,
          blockedPackages: const ['com.instagram.android'],
          tickInterval: const Duration(seconds: 1),
        ),
      ),
    );
    // No pumpAndSettle: the one-second ticker never settles.
    await tester.pump();
    await tester.pump();
    expect(find.text('Blocker running'), findsOneWidget);

    api.running = false;
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Blocker stopped'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('changing apps is disabled during a running block', (
    tester,
  ) async {
    // The picker only edited local state while the native block kept its own
    // set, so the change appeared to apply and did not.
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api);

    final button = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('focus-choose-apps')),
    );
    expect(button.onPressed, isNull);
    api.dispose();
  });

  testWidgets('a successful refresh clears the stale error', (tester) async {
    final api = FakeBlockerApi()
      ..usageAccessError = const BlockerException(
        'platform',
        'usage stats unavailable',
      );
    await _pumpScreen(tester, api);
    expect(find.textContaining('usage stats unavailable'), findsOneWidget);

    api.usageAccessError = null;
    await tester.tap(find.byTooltip('Refresh permission state'));
    await tester.pumpAndSettle();

    // The error card must not survive a successful check (round 35 panel).
    expect(find.textContaining('usage stats unavailable'), findsNothing);
  });

  testWidgets('one failing permission check does not freeze the others', (
    tester,
  ) async {
    final api = FakeBlockerApi(overlayPermission: true)
      ..usageAccessError = const BlockerException(
        'platform',
        'usage stats unavailable',
      );
    await _pumpScreen(tester, api);

    // The failed check stays unknown (no invented value, no Open action)...
    expect(find.text('Usage access: Checking…'), findsOneWidget);
    final usageTile = find.ancestor(
      of: find.text('Usage access: Checking…'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: usageTile, matching: find.text('Open')),
      findsNothing,
    );
    // ...while the other checks still resolve.
    expect(find.text('Display over other apps: Granted'), findsOneWidget);
    expect(find.text('Blocker stopped'), findsOneWidget);
    api.dispose();
  });

  testWidgets('a settings intent that opens nothing is reported', (
    tester,
  ) async {
    final api = FakeBlockerApi(notificationPermission: false)
      ..openSettingsResult = false;
    await _pumpScreen(tester, api);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(api.notificationSettingsCalls, 1);
    expect(
      find.textContaining('did not open the settings screen'),
      findsOneWidget,
    );
    api.dispose();
  });

  testWidgets('notification denial offers the settings recovery route', (
    tester,
  ) async {
    final api = FakeBlockerApi(notificationPermission: false);
    await _pumpScreen(tester, api);

    // The FGS Stop action lives in the shade notification: a denial must be
    // visible with a one-tap route to the OS settings (round 22 panel).
    expect(find.text('Notifications: Not granted'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(api.notificationSettingsCalls, 1);
    api.dispose();
  });

  testWidgets('a granted notification permission hides its tile', (
    tester,
  ) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    expect(find.textContaining('Notifications'), findsNothing);
    api.dispose();
  });

  testWidgets('primary action fills the card width', (tester) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    final start = find.byKey(const ValueKey('focus-start'));
    expect(start, findsOneWidget);
    // The button is the card's primary action: it must stretch to the card's
    // inner width like the page CTAs, not shrink-wrap its label (it measured
    // 173 px of a 347 px card before).
    final column = find
        .ancestor(of: start, matching: find.byType(Column))
        .first;
    expect(tester.getSize(start).width, tester.getSize(column).width);
    api.dispose();
  });

  testWidgets('card groups use controlGap then pageGap', (tester) async {
    final api = FakeBlockerApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: FocusScreen(
          client: api,
          blockedPackages: const ['com.instagram.android'],
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Zero card margin in the app theme, so these are the layout gaps. The
    // golden page bands are 7 and 15 exact rows (half-pixel card side), but
    // the logical rhythm is 8 within the permission group and 16 between
    // groups - one controlGap and one pageGap, not a mixed rhythm.
    final cards = find.byType(Card);
    expect(cards, findsNWidgets(3));
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    final third = tester.getRect(cards.at(2));
    expect(second.top - first.bottom, FeatureMetrics.controlGap);
    expect(third.top - second.bottom, FeatureMetrics.pageGap);

    api.dispose();
  });

  testWidgets('content is top-anchored under the app bar at phone size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = FakeBlockerApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: FocusScreen(
          client: api,
          blockedPackages: const ['com.instagram.android'],
          tickInterval: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appBarBottom = tester.getRect(find.byType(AppBar)).bottom;
    final intro = tester.getRect(
      find.text('Block distracting apps while you finish your due reviews.'),
    );
    // First content line: exactly the page token under the app bar, not the
    // vertical centre (round-57: the centred block started at y230).
    expect(intro.top - appBarBottom, FeatureMetrics.pageHorizontal);
    // The scroll view itself sits at the top of the body, so the stack cannot
    // be re-centred by an Align.
    expect(
      tester.getRect(find.byType(SingleChildScrollView)).top,
      appBarBottom,
    );

    // The card follows the copy on the token chain (page inset + lines +
    // gaps), i.e. the same top-anchored stack, not a centred block.
    final explanation = tester.getRect(
      find.textContaining('Enforcement runs on this device only'),
    );
    final firstCard = tester.getRect(find.byType(Card).first);
    expect(
      firstCard.top,
      closeTo(
        intro.bottom +
            FeatureMetrics.controlGap +
            explanation.height +
            FeatureMetrics.pageGap,
        0.01,
      ),
    );

    api.dispose();
  });

  testWidgets('in-card action gaps use controlGap', (tester) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    // Choose apps -> Start is one controlGap, like Start -> reason.
    final choose = tester.getRect(
      find.byKey(const ValueKey('focus-choose-apps')),
    );
    final start = tester.getRect(find.byKey(const ValueKey('focus-start')));
    expect(start.top - choose.bottom, FeatureMetrics.controlGap);

    api.dispose();
  });

  testWidgets('start passes the exact packages and a zero initial unlock', (
    tester,
  ) async {
    final api = FakeBlockerApi();
    await _pumpScreen(
      tester,
      api,
      packages: const ['com.instagram.android', 'com.zhiliaoapp.musically'],
    );

    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    expect(api.startedPackages, [
      'com.instagram.android',
      'com.zhiliaoapp.musically',
    ]);
    expect(api.startedUnlock, Duration.zero);
    expect(find.text('Blocker running'), findsOneWidget);
    api.dispose();
  });

  testWidgets('the first notification ask is primed before the OS prompt', (
    tester,
  ) async {
    // Tall surface: the extra notification tile pushes Start below the
    // default 800x600 viewport, and the screen is not scrollable.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = FakeBlockerApi(notificationPermission: false);
    await _pumpScreen(tester, api, packages: const ['com.instagram.android']);

    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    // The OS dialog appears inside startBlocker: explain it first.
    expect(find.text('Focus block notification'), findsOneWidget);
    expect(find.textContaining('Stop button'), findsOneWidget);
    expect(api.startedPackages, isNull);

    // 'Not now' is not a cancel: the block starts, without the OS prompt.
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(api.startedPackages, ['com.instagram.android']);
    expect(api.notificationRequested, [false]);

    // A fresh screen: Continue lets the OS ask this time.
    await tester.pumpWidget(const SizedBox.shrink());
    final api2 = FakeBlockerApi(notificationPermission: false);
    await _pumpScreen(tester, api2, packages: const ['com.instagram.android']);
    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('focus-notification-continue')));
    await tester.pumpAndSettle();
    expect(api2.startedPackages, ['com.instagram.android']);
    expect(api2.notificationRequested, [true]);
    api.dispose();
    api2.dispose();
  });

  testWidgets('an already-asked notification permission starts directly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = FakeBlockerApi(
      notificationPermission: false,
      notificationPermissionAsked: true,
    );
    await _pumpScreen(tester, api, packages: const ['com.instagram.android']);

    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    expect(find.text('Focus block notification'), findsNothing);
    expect(api.startedPackages, ['com.instagram.android']);
    api.dispose();
  });

  testWidgets('start is disabled until apps are supplied', (tester) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api, packages: const []);

    await tester.ensureVisible(find.text('Start focus block'));
    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    expect(api.startedPackages, isNull);
    // One reason line explains why Start is disabled.
    await tester.ensureVisible(
      find.byKey(const ValueKey('focus-start-reason')),
    );
    expect(find.text('Choose at least one app to block.'), findsOneWidget);
    api.dispose();
  });

  testWidgets('missing permission shows the reason and disables Start', (
    tester,
  ) async {
    final api = FakeBlockerApi(usageAccess: false);
    await _pumpScreen(tester, api);

    await tester.ensureVisible(
      find.byKey(const ValueKey('focus-start-reason')),
    );
    expect(find.text('Grant both permissions to start.'), findsOneWidget);
    final start = tester.widget<FilledButton>(
      find.byKey(const ValueKey('focus-start')),
    );
    expect(start.onPressed, isNull);
    api.dispose();
  });

  testWidgets('only the valid action for the blocker state is rendered', (
    tester,
  ) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    // Stopped: Start is the only action; Stop/unlock are not merely disabled,
    // they are absent (they used to render grey next to "Blocker stopped").
    expect(find.byKey(const ValueKey('focus-start')), findsOneWidget);
    expect(find.byKey(const ValueKey('focus-stop')), findsNothing);
    expect(find.byKey(const ValueKey('focus-unlock')), findsNothing);
    expect(find.text('Stop'), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('focus-start')));
    await tester.tap(find.byKey(const ValueKey('focus-start')));
    await tester.pumpAndSettle();

    // Running: Start is gone, Stop and the earned-unlock action are present.
    expect(find.byKey(const ValueKey('focus-start')), findsNothing);
    expect(find.byKey(const ValueKey('focus-stop')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('focus-unlock')));
    expect(find.byKey(const ValueKey('focus-unlock')), findsOneWidget);
    api.dispose();
  });

  testWidgets('unlock is earned: due cards block it and route to review', (
    tester,
  ) async {
    final api = FakeBlockerApi(running: true);
    var openedReview = 0;
    await _pumpScreen(
      tester,
      api,
      dueCards: () async => 3,
      onOpenReview: () => openedReview++,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('focus-unlock')));
    await tester.tap(find.byKey(const ValueKey('focus-unlock')));
    await tester.pumpAndSettle();

    expect(find.text('3 cards due'), findsOneWidget);
    expect(find.byKey(const ValueKey('focus-unlock-confirm')), findsNothing);
    expect(api.grantedUnlock, isNull);

    await tester.tap(find.byKey(const ValueKey('focus-unlock-review')));
    await tester.pumpAndSettle();
    expect(openedReview, 1);
    api.dispose();
  });

  testWidgets('unlock proceeds when nothing is due', (tester) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api, dueCards: () async => 0);

    await tester.ensureVisible(find.byKey(const ValueKey('focus-unlock')));
    await tester.tap(find.byKey(const ValueKey('focus-unlock')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('focus-unlock-confirm')));
    await tester.pumpAndSettle();

    expect(api.grantedUnlock, isNotNull);
    api.dispose();
  });

  testWidgets('a failed due-card check does not unlock', (tester) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(
      tester,
      api,
      dueCards: () async => throw StateError('db gone'),
    );

    await tester.ensureVisible(find.byKey(const ValueKey('focus-unlock')));
    await tester.tap(find.byKey(const ValueKey('focus-unlock')));
    await tester.pumpAndSettle();

    // Unreadable is not the same as none: no unlock dialog, no grant.
    expect(find.byKey(const ValueKey('focus-unlock-confirm')), findsNothing);
    expect(api.grantedUnlock, isNull);
    expect(
      find.text('Could not check your due cards. Try again.'),
      findsOneWidget,
    );
    api.dispose();
  });

  testWidgets('Stop has a destructive surface and readable label', (
    tester,
  ) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api);

    final stop = find.byKey(const ValueKey('focus-stop'));
    await tester.ensureVisible(stop);
    await tester.pump();

    final scheme = Theme.of(tester.element(stop)).colorScheme;
    final button = tester.widget<FilledButton>(stop);
    // The solid error fill is the distinct surface (>=3:1 against the card);
    // onError keeps the label >=4.5:1.
    expect(
      button.style?.backgroundColor?.resolve(<WidgetState>{}),
      scheme.error,
    );
    expect(
      button.style?.foregroundColor?.resolve(<WidgetState>{}),
      scheme.onError,
    );
    api.dispose();
  });

  testWidgets('stop asks first, then calls the native stop exactly once', (
    tester,
  ) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api);

    final stopButton = find.text('Stop');
    await tester.scrollUntilVisible(
      stopButton,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(stopButton);
    await tester.pumpAndSettle();

    // Confirmation first: nothing reaches the native side yet.
    expect(find.text('Stop the focus block?'), findsOneWidget);
    expect(api.stopCalls, 0);

    await tester.tap(find.byKey(const ValueKey('focus-stop-confirm')));
    await tester.pumpAndSettle();

    expect(api.stopCalls, 1);
    expect(find.text('Blocker stopped'), findsOneWidget);
    api.dispose();
  });

  testWidgets('unlock button grants the configured unlock', (tester) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api);

    final unlockButton = find.text('Unlock 10 min');
    await tester.scrollUntilVisible(
      unlockButton,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(unlockButton);
    await tester.pumpAndSettle();

    // Confirmation first, then the grant and its countdown.
    expect(find.text('Unlock for 10 min?'), findsOneWidget);
    expect(api.grantedUnlock, isNull);

    await tester.tap(find.byKey(const ValueKey('focus-unlock-confirm')));
    await tester.pumpAndSettle();

    expect(api.grantedUnlock, const Duration(minutes: 10));
    expect(
      find.byKey(const ValueKey('focus-unlock-countdown')),
      findsOneWidget,
    );
    api.dispose();
  });

  testWidgets('a running block shows its elapsed timer', (tester) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    await tester.ensureVisible(find.byKey(const ValueKey('focus-start')));
    await tester.tap(find.byKey(const ValueKey('focus-start')));
    await tester.pumpAndSettle();

    expect(find.text('Focused for 00:00'), findsOneWidget);
    api.dispose();
  });

  testWidgets('native failure is surfaced, never swallowed', (tester) async {
    final api = FakeBlockerApi()
      ..startError = const BlockerException(
        'blocker_error',
        'Overlay permission missing',
      );
    await _pumpScreen(tester, api);

    await tester.ensureVisible(find.text('Start focus block'));
    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    final errorText = find.text('Overlay permission missing');
    await tester.scrollUntilVisible(
      errorText,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(errorText, findsOneWidget);
    api.dispose();
  });

  testWidgets('native permission event is shown in the status card', (
    tester,
  ) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    api.emit(
      const BlockerEvent(
        type: 'permissionRevoked',
        message: 'Usage access was revoked',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Usage access was revoked'), findsOneWidget);
    api.dispose();
  });

  testWidgets('a revocation event marks a running block as unenforced', (
    tester,
  ) async {
    final api = FakeBlockerApi(running: true);
    await _pumpScreen(tester, api);
    expect(find.text('Blocker running'), findsOneWidget);

    // The service keeps running when overlay permission is lost, so the UI
    // must stop claiming it enforces anything.
    api.overlayPermission = false;
    api.emit(
      const BlockerEvent(
        type: 'permissionRevoked',
        message: 'Overlay permission was revoked',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Blocker running - not enforcing'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('focus-enforcement-warning')),
      findsOneWidget,
    );
    // Stop stays reachable so the student can end the unenforced service.
    expect(find.byKey(const ValueKey('focus-stop')), findsOneWidget);
    api.dispose();
  });

  testWidgets('choosing apps enables Start and passes them to the blocker', (
    tester,
  ) async {
    final api = FakeBlockerApi(
      launchableApps: const [
        LaunchableApp(package: 'com.instagram.android', label: 'Instagram'),
        LaunchableApp(package: 'com.zhiliaoapp.musically', label: 'TikTok'),
      ],
    );
    await _pumpScreen(tester, api, packages: const []);

    await tester.tap(find.byKey(const ValueKey('focus-choose-apps')));
    await tester.pumpAndSettle();

    // Search narrows the list, then the checkbox selects the app.
    await tester.enterText(
      find.byKey(const ValueKey('app-picker-search')),
      'insta',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('app-picker-com.instagram.android')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('app-picker-com.zhiliaoapp.musically')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('app-picker-com.instagram.android')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('app-picker-done')));
    await tester.pumpAndSettle();

    expect(find.text('1 app selected'), findsOneWidget);
    await tester.ensureVisible(find.text('Start focus block'));
    await tester.tap(find.text('Start focus block'));
    await tester.pumpAndSettle();

    expect(api.startedPackages, ['com.instagram.android']);
    api.dispose();
  });

  testWidgets('picker keeps the initial selection and can clear it', (
    tester,
  ) async {
    final api = FakeBlockerApi(
      launchableApps: const [
        LaunchableApp(package: 'com.instagram.android', label: 'Instagram'),
      ],
    );
    await _pumpScreen(tester, api, packages: const ['com.instagram.android']);

    await tester.tap(find.byKey(const ValueKey('focus-choose-apps')));
    await tester.pumpAndSettle();

    final tile = tester.widget<CheckboxListTile>(
      find.byKey(const ValueKey('app-picker-com.instagram.android')),
    );
    expect(tile.value, isTrue);

    await tester.tap(
      find.byKey(const ValueKey('app-picker-com.instagram.android')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('app-picker-done')));
    await tester.pumpAndSettle();

    expect(find.text('Choose at least one app to block.'), findsOneWidget);
    api.dispose();
  });

  testWidgets('helper and explanation copy use the onSurfaceVariant token', (
    tester,
  ) async {
    final api = FakeBlockerApi();
    await _pumpScreen(tester, api);

    final scheme = Theme.of(tester.element(find.byType(FocusScreen)))
        .colorScheme;

    final intro = tester.widget<Text>(
      find.text('Block distracting apps while you finish your due reviews.'),
    );
    expect(intro.style?.color, scheme.onSurfaceVariant);

    final enforcement = tester.widget<Text>(
      find.textContaining('Enforcement runs on this device only'),
    );
    expect(enforcement.style?.color, scheme.onSurfaceVariant);

    final explanation = tester.widget<Text>(
      find.textContaining('Needed to see which app'),
    );
    expect(explanation.style?.color, scheme.onSurfaceVariant);

    // The stopped-state lock icon is an indicator next to text: it takes the
    // text/icon role, not the weaker outline.
    final lock = tester.widget<Icon>(find.byIcon(Icons.lock_open));
    expect(lock.color, scheme.onSurfaceVariant);

    api.dispose();
  });
}
