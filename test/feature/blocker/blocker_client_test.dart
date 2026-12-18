// MethodChannel contract tests for lib/feature/blocker/blocker_service.dart.
// A fake binary messenger stands in for the Android side, so these run on the
// desktop VM with no device and no plugin.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/blocker/blocker_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(kBlockerChannelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  Object? Function(MethodCall call)? responder;

  setUp(() {
    calls.clear();
    responder = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return responder?.call(call);
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    calls.clear();
    responder = null;
  });

  test('hasUsageAccess forwards the native boolean', () async {
    responder = (_) => true;
    final client = BlockerClient();

    expect(await client.hasUsageAccess(), isTrue);
    expect(calls.single.method, 'hasUsageAccess');
    expect(calls.single.arguments, isNull);
  });

  test(
    'openUsageAccessSettings and openOverlaySettings use their methods',
    () async {
      responder = (_) => true;
      final client = BlockerClient();

      expect(await client.openUsageAccessSettings(), isTrue);
      expect(await client.openOverlaySettings(), isTrue);
      expect(calls.map((call) => call.method), [
        'openUsageAccessSettings',
        'openOverlaySettings',
      ]);
    },
  );

  test('hasOverlayPermission and isBlockerRunning read native state', () async {
    var answer = false;
    responder = (_) => answer;
    final client = BlockerClient();

    expect(await client.hasOverlayPermission(), isFalse);
    answer = true;
    expect(await client.isBlockerRunning(), isTrue);
    expect(calls.map((call) => call.method), [
      'hasOverlayPermission',
      'isBlockerRunning',
    ]);
  });

  test('startBlocker passes the exact packages and unlock minutes', () async {
    responder = (_) => true;
    final client = BlockerClient();

    final started = await client.startBlocker(
      blockedPackages: const [
        'com.instagram.android',
        'com.zhiliaoapp.musically',
      ],
      unlockMinutes: const Duration(minutes: 10),
    );

    expect(started, isTrue);
    expect(calls.single.method, 'startBlocker');
    expect(calls.single.arguments, {
      'blockedPackages': ['com.instagram.android', 'com.zhiliaoapp.musically'],
      'unlockMinutes': 10.0,
      'requestNotificationPermission': true,
    });
  });

  test('startBlocker forwards a declined notification ask', () async {
    responder = (_) => true;
    final client = BlockerClient();

    await client.startBlocker(
      blockedPackages: const ['com.example.app'],
      unlockMinutes: Duration.zero,
      requestNotificationPermission: false,
    );

    expect(
      (calls.single.arguments as Map)['requestNotificationPermission'],
      isFalse,
    );
  });

  test('startBlocker keeps sub-minute durations exact', () async {
    responder = (_) => true;
    final client = BlockerClient();

    await client.startBlocker(
      blockedPackages: const ['com.example.app'],
      unlockMinutes: const Duration(seconds: 30),
    );

    expect(
      (calls.single.arguments as Map)['unlockMinutes'],
      closeTo(0.5, 1e-9),
    );
  });

  test(
    'listLaunchablePackages maps native entries and skips empty ones',
    () async {
      responder = (_) => <Object?>[
        {'package': 'com.instagram.android', 'label': 'Instagram'},
        {'package': '', 'label': 'broken entry'},
        {'label': 'missing package'},
      ];
      final client = BlockerClient();

      final apps = await client.listLaunchablePackages();

      expect(calls.single.method, 'listLaunchablePackages');
      expect(apps, const [
        LaunchableApp(package: 'com.instagram.android', label: 'Instagram'),
      ]);
    },
  );

  test('stopBlocker and grantUnlock call their methods', () async {
    responder = (_) => true;
    final client = BlockerClient();

    expect(await client.stopBlocker(), isTrue);
    expect(await client.grantUnlock(const Duration(minutes: 10)), isTrue);
    expect(calls.map((call) => call.method), ['stopBlocker', 'grantUnlock']);
    expect(calls.last.arguments, {'unlockMinutes': 10.0});
  });

  test('platform errors surface as BlockerException, not false', () async {
    responder = (_) => throw PlatformException(
      code: 'blocker_error',
      message: 'Overlay permission missing',
    );
    final client = BlockerClient();

    await expectLater(
      client.startBlocker(
        blockedPackages: const ['com.example.app'],
        unlockMinutes: Duration.zero,
      ),
      throwsA(
        isA<BlockerException>()
            .having((error) => error.code, 'code', 'blocker_error')
            .having(
              (error) => error.message,
              'message',
              'Overlay permission missing',
            ),
      ),
    );
  });

  test('native blocker events are forwarded on the events stream', () async {
    final client = BlockerClient();
    final received = <BlockerEvent>[];
    final subscription = client.events.listen(received.add);

    const codec = StandardMethodCodec();
    // Push an inbound platform message the same way the engine does; the
    // channel's Dart handler is registered by BlockerClient.events.
    ServicesBinding.instance.channelBuffers.push(
      kBlockerChannelName,
      codec.encodeMethodCall(
        const MethodCall('onBlockerEvent', <String, Object?>{
          'type': 'permissionRevoked',
          'message': 'Usage access was revoked',
        }),
      ),
      (_) {},
    );
    await pumpEventQueue();

    expect(received, hasLength(1));
    expect(received.single.type, 'permissionRevoked');
    expect(received.single.message, 'Usage access was revoked');

    await subscription.cancel();
    client.dispose();
  });
}
