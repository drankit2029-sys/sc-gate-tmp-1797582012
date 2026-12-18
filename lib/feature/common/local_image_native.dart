import 'dart:io';

import 'package:flutter/widgets.dart';

/// Native image from a file path.
Widget buildLocalImage({
  required String path,
  required Widget fallback,
  double? width,
  double? height,
  BoxFit? fit,
  int? cacheWidth,
  int? cacheHeight,
}) {
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    // Decode at the size the widget paints (in device pixels); without this
    // a 48 px list thumbnail decodes the full camera original.
    cacheWidth: cacheWidth,
    cacheHeight: cacheHeight,
    errorBuilder: (context, error, stackTrace) => fallback,
  );
}

/// Deletes a card image file after its row is gone.
///
/// Best effort: a missing, locked or read-only file must never surface as an
/// error from a delete flow - orphaned bytes are the worse outcome, but a
/// crash is worse still.
Future<void> deleteLocalImage(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Ignored on purpose (see above).
  }
}
