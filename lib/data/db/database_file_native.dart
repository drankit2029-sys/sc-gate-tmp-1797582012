import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Native database file handle.
typedef DatabaseFile = File;

/// Native SQLite executor for [file].
QueryExecutor openDatabaseFile(DatabaseFile file) => NativeDatabase(file);
