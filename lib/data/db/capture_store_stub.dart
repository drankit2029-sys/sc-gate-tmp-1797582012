/// Web keeps the picker's URL as the handle; there is no file to delete.
Future<void> discardCapturedImage(String path) async {}

/// Web: no writable local folder, so the picker's image URL is the handle.
Future<String> persistCapturedImage(String sourcePath) async => sourcePath;

/// Web has no writable captures folder: nothing to clear.
Future<void> clearCapturedImages({bool? cacheIsAppPrivate}) async {}

/// Web has no captures folder: nothing to sweep.
Future<int> sweepUnreferencedCaptures(
  Set<String> referenced, {
  String? directory,
  Duration minAge = const Duration(minutes: 10),
}) async => 0;
