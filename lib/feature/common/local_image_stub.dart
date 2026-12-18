import 'package:flutter/widgets.dart';

/// Web image from the picker's URL (a `blob:` URL for the current session).
///
/// There is no local file system on web, so the URL is the only handle. A
/// stale blob URL from a previous session fails to load and falls back; the
/// bytes themselves are not persisted yet (the web tier is a preview).
Widget buildLocalImage({
  required String path,
  required Widget fallback,
  double? width,
  double? height,
  BoxFit? fit,
  int? cacheWidth,
  int? cacheHeight,
}) {
  return Image.network(
    path,
    width: width,
    height: height,
    fit: fit,
    cacheWidth: cacheWidth,
    cacheHeight: cacheHeight,
    errorBuilder: (context, error, stackTrace) => fallback,
  );
}

/// Web has no local file system: the blob URL dies with the session, so
/// there is nothing to delete here.
Future<void> deleteLocalImage(String path) async {}
