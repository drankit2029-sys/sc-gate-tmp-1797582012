// Widget tests for the capture flow's permission gate and camera fallback.
// All plugin seams are faked: no camera, permission channel or file system.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/feature/vault/capture/camera_permission_memory.dart';
import 'package:study_companion/feature/vault/capture/capture_flow.dart';
import 'package:study_companion/feature/vault/capture/capture_services.dart';

void main() {
  group('CaptureScreen permission gate', () {
    testWidgets('denied -> rationale -> permanently denied -> settings', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.denied,
        requestResults: const <PermissionOutcome>[
          PermissionOutcome.denied,
          PermissionOutcome.permanentlyDenied,
        ],
      );

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => null,
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );

      // The first ask is primed in-app (round 27 panel): the rationale shows
      // before the OS dialog, with a retry plus the gallery.
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Use gallery'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Denied once: the rationale returns before the next OS ask.
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Second request is permanently denied: only Settings can help.
      expect(find.text('Open settings'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);

      permissions.checkResult = PermissionOutcome.permanentlyDenied;
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 1);
      expect(permissions.requestCalls, 2);
      // The grant can only be observed after the app resumes from Settings,
      // so no re-check happens while still "in" Settings.
      expect(permissions.checkCalls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // Initial check + re-check after returning from Settings.
      expect(permissions.checkCalls, 2);
      expect(find.text('Open settings'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result.completed, isTrue);
      expect(result.outcome, isNull);
      expect(result.path, isNull);
    });

    testWidgets('a failing permission check still explains in-app', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      )..checkError = UnimplementedError('no plugin');

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => '/tmp/picked.jpg',
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );
      await tester.pumpAndSettle();

      // The browser prompt must not be the first thing the student sees.
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Open settings'), findsNothing);

      await tester.tap(find.text('Use gallery'));
      await tester.pumpAndSettle();

      expect(result.completed, isTrue);
      expect(result.path, '/tmp/picked.jpg');
    });

    testWidgets('a settings route that cannot open is dropped', (tester) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.permanentlyDenied,
      )..openSettingsResult = false; // web/desktop: no settings activity

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => null,
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open settings'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      expect(permissions.openSettingsCalls, 1);
      // The deep link failed: offering it again would just loop the dialog.
      expect(find.text('Open settings'), findsNothing);
      expect(find.text('Use gallery'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result.completed, isTrue);
    });

    testWidgets('a picked gallery file is never deleted when no crop happens', (
      tester,
    ) async {
      // No camera plugin here, so the gate offers the gallery fallback the
      // way a desktop/web build does.
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      )..checkError = UnimplementedError('no plugin');
      final discarded = <String>[];
      await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => '/tmp/the-users-photo.jpg',
          // Desktop contract: no cropper UI, the source comes back unchanged.
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
          discardImage: (path) async => discarded.add(path),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use gallery'));
      await tester.pumpAndSettle();

      // The app kept its copy; the user's original is not ours to delete.
      expect(discarded, isEmpty);
    });

    testWidgets('a cropper temp copy is deleted after saving', (tester) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      )..checkError = UnimplementedError('no plugin');
      final discarded = <String>[];
      await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => '/tmp/picked.jpg',
          imageCropper: (source) async => '/tmp/cropped-copy.jpg',
          imageSaver: (source) async => source,
          discardImage: (path) async => discarded.add(path),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use gallery'));
      await tester.pumpAndSettle();

      expect(discarded, ['/tmp/cropped-copy.jpg']);
    });

    testWidgets('the prime dialog can switch to the gallery', (tester) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.denied,
        requestResults: const <PermissionOutcome>[PermissionOutcome.denied],
      );

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => '/tmp/picked.jpg',
          imageCropper: (source) async => source,
          imageSaver: (source) async => '/docs/captures/picked.jpg',
        ),
      );

      expect(find.text('Use gallery'), findsOneWidget);
      await tester.tap(find.text('Use gallery'));
      await tester.pumpAndSettle();

      // Choosing the gallery never touches the OS permission prompt.
      expect(permissions.requestCalls, 0);
      expect(result.completed, isTrue);
      expect(result.path, '/docs/captures/picked.jpg');
    });
  });

  group('CaptureScreen camera memory', () {
    testWidgets('a past refusal skips the cold OS re-ask', (tester) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.denied,
      );
      final memory = _FakeCameraMemory(asked: true);

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraMemory: memory,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => null,
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );

      // The rationale shows immediately: no cold OS dialog.
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Use gallery'), findsOneWidget);
      expect(permissions.requestCalls, 0);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // The retry is remembered for the next session too.
      expect(permissions.requestCalls, 1);
      expect(memory.marks, 1);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result.completed, isTrue);
    });
  });

  group('CaptureScreen web honesty', () {
    testWidgets('a session-only image is called out after saving', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.denied,
        requestResults: const <PermissionOutcome>[PermissionOutcome.denied],
      );

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          // The web build has no writable captures folder: the saved handle
          // dies on reload and the flow must say so (round 24 panel).
          sessionOnlyImages: true,
          cameraFactory: () async => _FakeCamera(),
          galleryPicker: () async => '/tmp/picked.jpg',
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );

      await tester.tap(find.text('Use gallery'));
      await tester.pumpAndSettle();

      expect(result.completed, isTrue);
      expect(result.path, '/tmp/picked.jpg');
      expect(
        find.textContaining('lasts only until the page reloads'),
        findsOneWidget,
      );
    });
  });

  group('CaptureScreen camera fallback', () {
    testWidgets('camera init failure shows gallery fallback, no crash', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      );
      String? picked;
      String? croppedFrom;
      String? savedFrom;

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => throw const CaptureCameraUnavailable(
            'No camera found on this device.',
          ),
          galleryPicker: () async {
            picked = '/tmp/mistake.jpg';
            return picked;
          },
          imageCropper: (source) async {
            croppedFrom = source;
            return '/tmp/cropped.jpg';
          },
          imageSaver: (source) async {
            savedFrom = source;
            return '/docs/captures/mistake.jpg';
          },
        ),
      );

      expect(find.text('Capture unavailable'), findsOneWidget);
      expect(find.text('No camera found on this device.'), findsOneWidget);

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(picked, '/tmp/mistake.jpg');
      expect(croppedFrom, '/tmp/mistake.jpg');
      expect(savedFrom, '/tmp/cropped.jpg');
      expect(result.completed, isTrue);
      expect(result.path, '/docs/captures/mistake.jpg');
    });

    testWidgets('a cancelled crop discards the photo instead of saving it', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      );
      String? savedFrom;

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => throw const CaptureCameraUnavailable(
            'No camera found on this device.',
          ),
          galleryPicker: () async => '/tmp/mistake.jpg',
          imageCropper: (source) async => null,
          imageSaver: (source) async {
            savedFrom = source;
            return '/docs/captures/mistake.jpg';
          },
        ),
      );

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      // The uncropped original is never persisted; the flow stays open.
      expect(savedFrom, isNull);
      expect(result.completed, isFalse);
      expect(find.text('Crop cancelled'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Capture unavailable'), findsOneWidget);
    });

    testWidgets('both sources unusable offers text-only and returns it', (
      tester,
    ) async {
      final permissions = _FakePermissions(
        checkResult: PermissionOutcome.granted,
      );

      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: permissions,
          cameraFactory: () async => throw const CaptureCameraUnavailable(
            'No camera found on this device.',
          ),
          galleryPicker: () async => throw Exception('no picker'),
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(result.completed, isTrue);
      // The Vault now opens the editor for this outcome instead of doing
      // nothing with a null path (UX-03).
      expect(result.textOnly, isTrue);
      expect(result.path, isNull);
    });

    testWidgets('error state Log as text returns the text-only outcome', (
      tester,
    ) async {
      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: _FakePermissions(
            checkResult: PermissionOutcome.granted,
          ),
          cameraFactory: () async => throw const CaptureCameraUnavailable(
            'No camera found on this device.',
          ),
          galleryPicker: () async => null,
          imageCropper: (source) async => source,
          imageSaver: (source) async => source,
        ),
      );

      expect(find.text('Capture unavailable'), findsOneWidget);
      await tester.tap(find.text('Log as text'));
      await tester.pumpAndSettle();

      expect(result.completed, isTrue);
      expect(result.textOnly, isTrue);
      expect(result.path, isNull);
    });

    testWidgets('shutter takes, crops and saves a photo', (tester) async {
      final camera = _FakeCamera(photoPath: '/tmp/shot.jpg');
      final result = await _openFlow(
        tester,
        CaptureScreen(
          permissionService: _FakePermissions(
            checkResult: PermissionOutcome.granted,
          ),
          cameraFactory: () async => camera,
          galleryPicker: () async => null,
          imageCropper: (source) async => '/tmp/cropped.jpg',
          imageSaver: (source) async => '/docs/captures/shot.jpg',
        ),
      );

      await tester.tap(find.byIcon(Icons.camera_alt));
      await tester.pumpAndSettle();

      expect(camera.picturesTaken, 1);
      expect(camera.disposed, isTrue);
      expect(result.completed, isTrue);
      expect(result.path, '/docs/captures/shot.jpg');
    });
  });
}

class _FlowResult {
  CaptureOutcome? outcome;
  bool completed = false;

  String? get path => outcome?.imagePath;
  bool get textOnly => outcome?.textOnly ?? false;
}

/// Pushes [screen] on a real navigator so pops and the returned outcome can be
/// observed the same way the Vault observes [showCaptureFlow].
Future<_FlowResult> _openFlow(WidgetTester tester, CaptureScreen screen) async {
  final result = _FlowResult();
  await tester.pumpWidget(
    MaterialApp(
      // The real flow opens from the Vault, which has a Scaffold: the
      // session-only notice is a SnackBar and needs one to render into.
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result.outcome = await Navigator.of(context).push<CaptureOutcome>(
                MaterialPageRoute<CaptureOutcome>(builder: (_) => screen),
              );
              result.completed = true;
            },
            child: const Text('open capture'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open capture'));
  await tester.pumpAndSettle();
  return result;
}

class _FakePermissions implements PermissionService {
  _FakePermissions({
    required this.checkResult,
    this.requestResults = const <PermissionOutcome>[],
  });

  PermissionOutcome checkResult;

  /// When set, [check] throws it (no permission plugin on the platform).
  Object? checkError;
  final List<PermissionOutcome> requestResults;
  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  /// What the settings deep link answers (false: no activity on this
  /// platform, e.g. web).
  bool openSettingsResult = true;

  @override
  Future<PermissionOutcome> check(PermissionKind kind) async {
    checkCalls++;
    final error = checkError;
    if (error != null) throw error;
    return checkResult;
  }

  @override
  Future<PermissionOutcome> request(PermissionKind kind) async {
    final index = requestCalls;
    requestCalls++;
    if (index < requestResults.length) return requestResults[index];
    return requestResults.isEmpty
        ? PermissionOutcome.denied
        : requestResults.last;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCalls++;
    return openSettingsResult;
  }
}

class _FakeCamera implements CaptureCamera {
  _FakeCamera({this.photoPath = '/tmp/shot.jpg'});

  final String? photoPath;
  int picturesTaken = 0;
  bool disposed = false;

  @override
  Widget buildPreview(BuildContext context) => const SizedBox.expand();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<String?> takePicture() async {
    picturesTaken++;
    return photoPath;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class _FakeCameraMemory implements CameraAskMemory {
  _FakeCameraMemory({this.asked = false});

  bool asked;
  int marks = 0;

  @override
  Future<bool> wasAsked() async => asked;

  @override
  Future<void> markAsked() async {
    marks++;
    asked = true;
  }
}
