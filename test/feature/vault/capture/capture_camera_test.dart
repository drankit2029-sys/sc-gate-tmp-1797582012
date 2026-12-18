import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/vault/capture/capture_camera.dart';
import 'package:study_companion/feature/vault/capture/capture_services.dart';

void main() {
  test('firstWorking falls through the preset ladder in order', () async {
    final tried = <ResolutionPreset>[];
    final result = await firstWorking<String, ResolutionPreset>(
      DeviceCamera.presets,
      (preset) async {
        tried.add(preset);
        if (preset != ResolutionPreset.low) {
          throw Exception('cannot open $preset');
        }
        return 'opened ${preset.name}';
      },
    );

    // Best first, then down - never skipped, never reordered.
    expect(tried, DeviceCamera.presets);
    expect(result, 'opened low');
  });

  test('firstWorking reports an unavailable camera when all fail', () async {
    await expectLater(
      firstWorking<int, int>(<int>[
        1,
        2,
      ], (item) async => throw Exception('cannot open $item')),
      throwsA(isA<CaptureCameraUnavailable>()),
    );
  });
}
