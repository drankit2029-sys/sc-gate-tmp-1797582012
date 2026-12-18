/// Web backup surface stays honest and crash-free without dart:io.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/data/backup/backup_web.dart';

void main() {
  test('export reports a typed unsupported message', () async {
    final actions = createWebBackupActions();
    final message = await actions.exportBackup();
    expect(message, contains('not available in the web preview'));
    expect(message, contains('export'));
  });

  test('import reports a typed unsupported message', () async {
    final actions = createWebBackupActions();
    final message = await actions.importBackup('/does/not/exist.zip');
    expect(message, contains('not available in the web preview'));
    expect(message, contains('restored'));
  });

  test('there is no file picker to offer on web', () async {
    final actions = createWebBackupActions();
    expect(await actions.pickBackupFile(), isNull);
  });

  test('WebBackupUnsupported is an Exception with honest copy', () {
    const unsupported = WebBackupUnsupported(BackupOperation.export);
    expect(unsupported, isA<Exception>());
    expect(unsupported.toString(), unsupported.message);
    expect(unsupported.message, contains('phone or desktop'));
  });
}
