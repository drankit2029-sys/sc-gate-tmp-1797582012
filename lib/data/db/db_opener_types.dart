/// Result of opening the app database, including web storage honesty state.
library;

import 'app_database.dart';
import 'web_storage_status.dart';

class AppDatabaseOpenResult {
  const AppDatabaseOpenResult({required this.db, required this.storage});

  final AppDatabase db;

  /// Native builds report [WebStorageStatus.native]; web builds report the
  /// Drift backend and the browser's persistence answer.
  final WebStorageStatus storage;
}
