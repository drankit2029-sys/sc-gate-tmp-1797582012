/// The native image widget decodes at the painted size, not the original.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/common/local_image.dart';

void main() {
  test('cache dimensions become a ResizeImage decode target', () {
    final widget = buildLocalImage(
      path: '/tmp/never-read.png',
      fallback: const SizedBox.shrink(),
      width: 48,
      height: 48,
      cacheWidth: 144,
      cacheHeight: 144,
    );

    expect(widget, isA<Image>());
    final provider = (widget as Image).image;
    expect(provider, isA<ResizeImage>());
    final resized = provider as ResizeImage;
    expect(resized.width, 144);
    expect(resized.height, 144);
  });
}
