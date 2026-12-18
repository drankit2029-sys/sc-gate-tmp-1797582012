import 'package:drift/drift.dart';

/// Web builds have no local database file; `AppDatabase.forFile` is native-only.
typedef DatabaseFile = Object;

/// Always throws: web builds open the database through `db_opener.dart`
/// (Drift's `WasmDatabase`) instead.
QueryExecutor openDatabaseFile(DatabaseFile file) {
  throw UnsupportedError(
    'AppDatabase.forFile is not available on the web; '
    'use openAppDatabase() from data/db/db_opener.dart',
  );
}
