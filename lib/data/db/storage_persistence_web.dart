/// `navigator.storage.persist()` / `persisted()` via `dart:js_interop`.
///
/// FEATURE_SET §5.2(a) and
/// https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist:
/// ask once, then report the final answer. If the request is declined the
/// caller shows the export prompt instead of pretending the data is durable.
library;

import 'dart:async';
import 'dart:js_interop';

import 'web_storage_status.dart';

@JS('navigator')
external _Navigator get _navigator;

extension type _Navigator._(JSObject _) implements JSObject {
  external _StorageManager get storage;
}

extension type _StorageManager._(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> persisted();

  external JSPromise<JSBoolean> persist();
}

Future<StoragePersistenceResult> requestStoragePersistence() async {
  try {
    // A permission prompt (or a headless browser) can leave persist()
    // unresolved forever. Startup must not depend on it: after the timeout,
    // report the unanswered request so the export prompt still fires (an
    // unanswered request is not a grant).
    return await _request().timeout(const Duration(seconds: 3));
  } on TimeoutException {
    return const StoragePersistenceResult.timedOut();
  } catch (_) {
    // No StorageManager (insecure context, old browser) or a JS type error:
    // report unsupported rather than claiming persistence.
    return const StoragePersistenceResult.unsupported();
  }
}

Future<StoragePersistenceResult> _request() async {
  final storage = _navigator.storage;
  var persisted = (await storage.persisted().toDart).toDart;
  if (!persisted) {
    // The prompt (if the browser shows one) happens here. The answer is
    // re-read because persist() resolves before persisted() reflects it in
    // some browser versions.
    await storage.persist().toDart;
    persisted = (await storage.persisted().toDart).toDart;
  }
  return persisted
      ? const StoragePersistenceResult.granted()
      : const StoragePersistenceResult.denied();
}
