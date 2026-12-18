import 'db_opener_types.dart';

/// No database file exists for this platform.
Future<String?> quarantineLocalDatabase() async => null;

/// No local database files exist for this platform.
Future<void> clearQuarantinedDatabases() async {}

/// No database executor exists for this platform.
Future<AppDatabaseOpenResult> openAppDatabase() async {
  throw UnsupportedError('No database executor for this platform');
}
