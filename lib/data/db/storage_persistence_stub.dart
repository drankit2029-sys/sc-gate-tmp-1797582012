import 'web_storage_status.dart';

/// Non-web stub: there is no `StorageManager` outside a browser.
Future<StoragePersistenceResult> requestStoragePersistence() async {
  return const StoragePersistenceResult.unsupported();
}
