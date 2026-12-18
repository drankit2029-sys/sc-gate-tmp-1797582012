import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../core/permissions/permission_service.dart';
import '../../../data/db/capture_store.dart';
import '../../common/motion.dart';
import 'camera_permission_memory.dart';
import 'capture_camera.dart';
import 'capture_media.dart';
import 'capture_services.dart';

/// What the capture flow hands back to the Vault.
///
/// A photo capture carries the saved [imagePath] (inside the app documents
/// directory, `captures/`); the text-only fallback carries no image so the
/// Vault can open an empty editor. A null [Future] result still means the user
/// cancelled and nothing should be saved.
class CaptureOutcome {
  const CaptureOutcome.image(this.imagePath) : textOnly = false;

  const CaptureOutcome.textOnly() : imagePath = null, textOnly = true;

  final String? imagePath;
  final bool textOnly;
}

/// Opens the mistake-capture flow and returns its [CaptureOutcome], or null
/// when the user cancelled.
Future<CaptureOutcome?> showCaptureFlow(
  BuildContext context, {
  CameraAskMemory? cameraMemory,
}) {
  return Navigator.of(context).push<CaptureOutcome>(
    MaterialPageRoute<CaptureOutcome>(
      fullscreenDialog: true,
      builder: (context) => CaptureScreen(cameraMemory: cameraMemory),
    ),
  );
}

/// image_picker has a system implementation on every target platform and the
/// picker itself needs no library-wide permission, so the gallery is always a
/// valid fallback for the camera gate.
const bool _galleryAvailable = true;

enum _Stage { preparing, cameraReady, captureError }

enum _GateResult { camera, gallery, textOnly, cancelled }

enum _PermissionChoice { retry, settings, gallery, textOnly, cancel }

/// Full-screen capture: permission gate, camera preview + shutter, gallery
/// fallback, crop and save. Every plugin dependency is injected so widget
/// tests can drive the flow without a device.
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    this.permissionService = const PermissionHandlerService(),
    this.cameraFactory = createDeviceCamera,
    this.galleryPicker = pickGalleryImage,
    this.imageCropper = cropCapturedImage,
    this.imageSaver = saveCapturedImage,
    this.discardImage = discardCapturedImage,
    this.cameraMemory,
    this.sessionOnlyImages = kIsWeb,
  });

  final PermissionService permissionService;
  final CaptureCameraFactory cameraFactory;
  final GalleryImagePicker galleryPicker;
  final CapturedImageCropper imageCropper;
  final CapturedImageSaver imageSaver;

  /// Deletes a file the flow owns. Injected so tests can observe what is
  /// discarded; production deletes through the capture store.
  final Future<void> Function(String path) discardImage;

  /// Survives restarts: a prior refusal is remembered across process death.
  final CameraAskMemory? cameraMemory;

  /// True where saved photos are session-only handles (web has no writable
  /// folder: the blob URL dies on reload). The flow warns instead of letting a
  /// student believe the photo is stored (round 24 panel).
  final bool sessionOnlyImages;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen>
    with WidgetsBindingObserver {
  _Stage _stage = _Stage.preparing;
  CaptureCamera? _camera;
  String? _captureError;
  bool _busy = false;
  bool _askedCamera = false;
  bool _cameraMemoryLoaded = false;
  AppLifecycleState? _lifecycleState;
  Completer<void>? _resumeCompleter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycleState = WidgetsBinding.instance.lifecycleState;
    unawaited(_startCapture());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Release a gate waiting for the app to return from Settings.
    final pending = _resumeCompleter;
    _resumeCompleter = null;
    pending?.complete();
    final camera = _camera;
    _camera = null;
    if (camera != null) {
      unawaited(_disposeCamera(camera));
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleState = state;
    if (state == AppLifecycleState.resumed) {
      final pending = _resumeCompleter;
      _resumeCompleter = null;
      pending?.complete();
      unawaited(_runCameraAction((camera) => camera.resume()));
    } else {
      unawaited(_runCameraAction((camera) => camera.pause()));
    }
  }

  Future<void> _startCapture() => _continueAfterGate(popOnCancel: true);

  /// Retry from the error state: run the gate again so a revoked permission is
  /// re-asked instead of hitting the camera plugin blindly.
  Future<void> _retryCamera() => _continueAfterGate(popOnCancel: false);

  Future<void> _continueAfterGate({required bool popOnCancel}) async {
    final result = await _gateCamera();
    if (!mounted) return;
    if (result == _GateResult.camera) {
      await _openCamera();
    } else if (result == _GateResult.gallery) {
      await _pickFromGallery();
    } else if (result == _GateResult.textOnly) {
      await _offerTextOnly(
        'Camera and photos are not available here. You can still log this '
        'mistake as text from the Vault.',
      );
    } else if (popOnCancel && mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Records that the OS dialog is about to be shown (in memory).
  void _markAsked() => _askedCamera = true;

  /// Persists that the dialog was shown - only once the OS has answered.
  ///
  /// Writing it before the request could be killed mid-dialog and burn the
  /// one iOS ask for the install (round 35 panel).
  void _persistAsked() {
    final memory = widget.cameraMemory;
    // Fire-and-forget, but a failed write must not surface as an unhandled
    // async error (round 35 panel).
    if (memory != null) unawaited(memory.markAsked().catchError((Object _) {}));
  }

  /// Runs the camera permission gate. Returns where the flow should go next.
  Future<_GateResult> _gateCamera() async {
    // Loaded first: the no-plugin branch (web/desktop) must honour a past
    // refusal too, or its dialog offers Continue that cannot re-prompt
    // (round 35 panel).
    if (!_cameraMemoryLoaded && widget.cameraMemory != null) {
      _cameraMemoryLoaded = true;
      try {
        _askedCamera = await widget.cameraMemory!.wasAsked();
      } catch (_) {
        // A broken settings row must never break capture.
      }
    }
    PermissionOutcome outcome;
    try {
      outcome = await widget.permissionService.check(PermissionKind.camera);
    } catch (_) {
      // No permission plugin on this platform (desktop/web): still explain
      // in-app before the browser's own prompt instead of cold-starting it,
      // but never offer Open settings - the deep link returns false there
      // (round 34 panel).
      final choice = await _showPermissionDialog(
        decidePermissionAction(
          kind: PermissionKind.camera,
          outcome: PermissionOutcome.denied,
          galleryAvailable: _galleryAvailable,
          // Same rule as below: only Android can re-prompt after a denial.
          canAskAgain:
              !_askedCamera ||
              (!kIsWeb && defaultTargetPlatform == TargetPlatform.android),
        ),
        PermissionKind.camera,
        offerSettings: false,
      );
      if (choice == _PermissionChoice.retry) {
        // The main loop persists the ask on retry; this branch must too, or
        // browsers whose check() throws re-offer Continue forever
        // (round 37 panel).
        _markAsked();
        _persistAsked();
      }
      return switch (choice) {
        _PermissionChoice.retry => _GateResult.camera,
        _PermissionChoice.gallery => _GateResult.gallery,
        _PermissionChoice.textOnly => _GateResult.textOnly,
        _ => _GateResult.cancelled,
      };
    }

    // A settings deep link that cannot open (web, desktop) must not loop the
    // same dialog forever: after one failed attempt the route is gone.
    var settingsFailed = false;
    while (mounted) {
      final decision = decidePermissionAction(
        kind: PermissionKind.camera,
        outcome: outcome,
        galleryAvailable: _galleryAvailable,
        // Only Android re-shows the OS dialog after a denial; elsewhere the
        // retry is a silent no-op and Settings is the honest route.
        canAskAgain:
            !_askedCamera ||
            (!kIsWeb && defaultTargetPlatform == TargetPlatform.android),
      );

      if (decision.canProceed) return _GateResult.camera;

      final choice = await _showPermissionDialog(
        decision,
        PermissionKind.camera,
        // The browser's openAppSettings() always returns false, so on the
        // web the Settings button is guaranteed dead: never offer it there
        // (round 37 panel).
        offerSettings: decision.offerSettings && !settingsFailed && !kIsWeb,
      );
      if (choice == _PermissionChoice.retry) {
        _markAsked();
        outcome = await _requestCamera();
        _persistAsked();
      } else if (choice == _PermissionChoice.settings) {
        // openSettings() completes when Settings is launched, not when the
        // student comes back, so a grant made there is invisible if we re-check
        // immediately (the "permanently denied" dialog reappears). Create the
        // resume signal first so a pause/resume that races the launch is not
        // missed, then re-check only after the app resumes.
        final resume = _resumeCompleter ??= Completer<void>();
        var opened = false;
        try {
          opened = await widget.permissionService.openSettings();
        } catch (error) {
          // Settings deep link unsupported on this platform; re-check below.
          debugPrint('Could not open settings: $error');
        }
        if (!mounted) return _GateResult.cancelled;
        if (opened) {
          await resume.future;
          if (!mounted) return _GateResult.cancelled;
        } else {
          settingsFailed = true;
          if (identical(_resumeCompleter, resume)) {
            _resumeCompleter = null;
          }
        }
        try {
          outcome = await widget.permissionService.check(PermissionKind.camera);
        } catch (_) {
          outcome = PermissionOutcome.restricted;
        }
      } else if (choice == _PermissionChoice.gallery) {
        return _GateResult.gallery;
      } else if (choice == _PermissionChoice.textOnly) {
        return _GateResult.textOnly;
      } else {
        return _GateResult.cancelled;
      }
    }
    return _GateResult.cancelled;
  }

  Future<PermissionOutcome> _requestCamera() async {
    try {
      return await widget.permissionService.request(PermissionKind.camera);
    } catch (_) {
      // The ask itself failed: degrade to the non-requestable branch so the
      // dialog offers the gallery/text fallback instead of looping.
      return PermissionOutcome.restricted;
    }
  }

  Future<_PermissionChoice> _showPermissionDialog(
    PermissionDecision decision,
    PermissionKind kind, {
    bool? offerSettings,
  }) async {
    if (!mounted) return _PermissionChoice.cancel;
    final isCamera = kind == PermissionKind.camera;
    final canOpenSettings = offerSettings ?? decision.offerSettings;

    final String title;
    final String message;
    if (canOpenSettings) {
      title = isCamera ? 'Camera access is off' : 'Photo access is off';
      message = isCamera
          ? 'Turn camera access on in Settings, or use a photo from your '
                'gallery instead.'
          : 'Turn photo access on in Settings, or log the mistake as text '
                'instead.';
    } else if (decision.offerTextOnlyFallback) {
      title = isCamera ? 'Camera permission needed' : 'Photo permission needed';
      message = isCamera
          ? 'Study Companion uses the camera only to photograph mistakes. '
                'You can also log the mistake as text.'
          : 'Study Companion needs photo access to add an image of the '
                'mistake. You can also log it as text.';
    } else {
      title = isCamera ? 'Camera permission needed' : 'Photo permission needed';
      message = isCamera
          ? 'Study Companion uses the camera only to photograph mistakes for '
                'your vault. You can also pick an existing photo instead.'
          : 'Study Companion needs photo access for this feature.';
    }

    final choice = await showDialog<_PermissionChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_PermissionChoice.cancel),
            child: const Text('Cancel'),
          ),
          if (decision.offerTextOnlyFallback)
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(_PermissionChoice.textOnly),
              child: const Text('Log as text'),
            ),
          if (decision.offerGalleryFallback)
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(_PermissionChoice.gallery),
              child: const Text('Use gallery'),
            ),
          if (canOpenSettings)
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(_PermissionChoice.settings),
              child: const Text('Open settings'),
            ),
          if (decision.request && decision.showRationale)
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(_PermissionChoice.retry),
              child: const Text('Continue'),
            ),
        ],
      ),
    );
    return choice ?? _PermissionChoice.cancel;
  }

  Future<void> _openCamera() async {
    if (!mounted) return;
    final existing = _camera;
    _camera = null;
    if (existing != null) {
      await _disposeCamera(existing);
    }
    if (!mounted) return;
    setState(() {
      _stage = _Stage.preparing;
      _captureError = null;
    });

    CaptureCamera? camera;
    try {
      camera = await widget.cameraFactory();
      await camera.initialize();
      if (!mounted) {
        await _disposeCamera(camera);
        return;
      }
      _camera = camera;
      setState(() => _stage = _Stage.cameraReady);
      if (_lifecycleState != null &&
          _lifecycleState != AppLifecycleState.resumed) {
        await _runCameraAction((camera) => camera.pause());
      }
    } catch (error) {
      if (camera != null) {
        await _disposeCamera(camera);
      }
      if (!mounted) return;
      setState(() {
        _stage = _Stage.captureError;
        _captureError = error is CaptureCameraUnavailable
            ? error.message
            : 'The camera could not be started on this device.';
      });
    }
  }

  Future<void> _takePicture() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() => _busy = true);

    String? path;
    try {
      path = await camera.takePicture();
    } catch (_) {
      path = null;
    }
    if (!mounted) return;
    if (path == null) {
      setState(() => _busy = false);
      await _showProcessingError();
      return;
    }
    // A camera shot is ours: its full-resolution original may be deleted
    // once the cropped copy is saved.
    await _processImage(path, capturedSource: true);
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    String? path;
    try {
      path = await widget.galleryPicker();
    } catch (_) {
      if (!mounted) return;
      if (_camera == null) {
        await _offerTextOnly(
          'The photo library is not available here. You can still log this '
          'mistake as text from the Vault.',
        );
      } else {
        await _showMessage(
          'Photo library unavailable',
          'Could not open your photo library. You can still take a photo '
              'with the camera.',
        );
      }
      return;
    }
    if (!mounted) return;
    if (path == null) {
      // The user backed out of the picker; do not strand them on an empty
      // screen when there is no camera behind it.
      if (_camera == null) {
        await _offerTextOnly(
          'No photo was added. You can still log this mistake as text from '
          'the Vault.',
        );
      }
      return;
    }
    await _processImage(path);
  }

  /// Crops and saves [sourcePath], then closes the flow with the image
  /// outcome.
  Future<void> _processImage(
    String sourcePath, {
    bool capturedSource = false,
  }) async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final cropped = await widget.imageCropper(sourcePath);
      if (cropped == null) {
        // The crop was cancelled and the original discarded: never save the
        // uncropped full-resolution photo (round 27 panel).
        if (!mounted) return;
        setState(() => _busy = false);
        await _showMessage(
          'Crop cancelled',
          'The photo was discarded. Take it again, or pick one from the '
              'gallery.',
        );
        return;
      }
      final saved = await widget.imageSaver(cropped);
      // Only delete what this flow produced. On mobile the cropper's output
      // is a temp copy; on desktop there is no cropper UI and it returns the
      // picker's path unchanged - deleting that would destroy the user's own
      // file (round 37 panel). A camera original is ours too. Not awaited:
      // real file I/O would stall a fake-async widget test, and the flow
      // never depends on the deletion.
      if (cropped != sourcePath) unawaited(widget.discardImage(cropped));
      if (capturedSource) unawaited(widget.discardImage(sourcePath));
      if (!mounted) return;
      if (widget.sessionOnlyImages) {
        // The root messenger outlives this route, so the notice stays visible
        // after the pop. Cards on web keep the handle only for this session.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'On the web this photo lasts only until the page reloads. Use a '
              'phone or desktop build for a copy you keep.',
            ),
          ),
        );
      }
      Navigator.of(context).pop(CaptureOutcome.image(saved));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _captureError = 'The photo could not be added. Try another photo.';
        if (_camera == null) _stage = _Stage.captureError;
      });
      await _showProcessingError();
    }
  }

  Future<void> _offerTextOnly(String message) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Capture unavailable'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop(const CaptureOutcome.textOnly());
  }

  Future<void> _showProcessingError() => _showMessage(
    'Could not add the photo',
    'Something went wrong while preparing the image. Try again with '
        'another photo.',
  );

  Future<void> _showMessage(String title, String message) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _runCameraAction(
    Future<void> Function(CaptureCamera camera) action,
  ) async {
    final camera = _camera;
    if (camera == null) return;
    try {
      await action(camera);
    } catch (error) {
      debugPrint('Camera lifecycle action failed: $error');
    }
  }

  Future<void> _disposeCamera(CaptureCamera camera) async {
    try {
      await camera.dispose();
    } catch (error) {
      debugPrint('Camera dispose failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture mistake'),
        leading: IconButton(
          tooltip: 'Cancel',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Choose from gallery',
            onPressed: _busy ? null : _pickFromGallery,
            icon: const Icon(Icons.photo_library),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: _buildBody()),
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: MotionTokens.durationOf(
                context,
                MotionTokens.selection,
              ),
              child: _busy
                  // Announced to screen readers and at the documented 40%
                  // scrim, faded in (it used to pop at 54% with no
                  // announcement).
                  ? Semantics(
                      liveRegion: true,
                      label: 'Working',
                      child: ColoredBox(
                        key: const ValueKey('capture-busy'),
                        color: Theme.of(context).colorScheme.scrim
                            .withValues(alpha: 0.4),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('capture-idle')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _stage == _Stage.cameraReady
          ? _buildShutterBar()
          : null,
    );
  }

  Widget _buildBody() {
    if (_stage == _Stage.cameraReady && _camera != null) {
      return Center(child: _camera!.buildPreview(context));
    }
    if (_stage == _Stage.captureError) return _buildErrorState();
    // Static (not a spinner) so tests can `pumpAndSettle` while a permission
    // dialog is open.
    return Center(
      child: Text(
        'Preparing camera...',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.broken_image,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Capture unavailable',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _captureError ?? 'The camera could not be started.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from gallery'),
            ),
            TextButton(
              onPressed: _busy ? null : _retryCamera,
              child: const Text('Try camera again'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(const CaptureOutcome.textOnly()),
              child: const Text('Log as text'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShutterBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            FilledButton(
              onPressed: _busy ? null : _takePicture,
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(22),
              ),
              child: const Icon(Icons.camera_alt, size: 30),
            ),
          ],
        ),
      ),
    );
  }
}
