// The SOURCE Android manifest: pin its shape so an edit cannot silently widen
// what the app declares itself. Play reads the merged manifest (plugins add
// theirs), which tool/check_merged_manifest.py checks after a build.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  late XmlElement manifest;

  setUpAll(() {
    manifest = XmlDocument.parse(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
    ).rootElement;
  });

  String? attr(XmlElement element, String local) {
    for (final entry in element.attributes) {
      if (entry.name.local == local) return entry.value;
    }
    return null;
  }

  Iterable<XmlElement> usesPermission(String name) => manifest
      .findAllElements('uses-permission')
      .where((e) => attr(e, 'name') == 'android.permission.$name');

  test('declared permissions are exactly the ones the app uses', () {
    final declared = manifest
        .findAllElements('uses-permission')
        .map((e) => attr(e, 'name'))
        .toSet();
    expect(declared, <String>{
      'android.permission.CAMERA',
      'android.permission.INTERNET',
      'android.permission.PACKAGE_USAGE_STATS',
      'android.permission.SYSTEM_ALERT_WINDOW',
      'android.permission.FOREGROUND_SERVICE',
      'android.permission.FOREGROUND_SERVICE_SPECIAL_USE',
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.RECEIVE_BOOT_COMPLETED',
      // Declared only to remove what plugins merge (see the next test).
      'android.permission.RECORD_AUDIO',
      'android.permission.WRITE_EXTERNAL_STORAGE',
      'android.permission.READ_EXTERNAL_STORAGE',
    });
    // The reminder is hour-level: exact alarms are deliberately never asked.
    expect(
      declared,
      isNot(contains('android.permission.SCHEDULE_EXACT_ALARM')),
    );
  });

  test('plugin-merged permissions are removed from the merge', () {
    for (final name in <String>[
      'RECORD_AUDIO',
      'WRITE_EXTERNAL_STORAGE',
      'READ_EXTERNAL_STORAGE',
    ]) {
      final element = usesPermission(name).single;
      expect(attr(element, 'node'), 'remove', reason: name);
    }
  });

  test('platform backup stays off and the camera stays optional', () {
    final application = manifest.findElements('application').single;
    expect(attr(application, 'allowBackup'), 'false');

    final camera = manifest
        .findAllElements('uses-feature')
        .singleWhere((e) => attr(e, 'name') == 'android.hardware.camera.any');
    expect(attr(camera, 'required'), 'false');
    expect(attr(camera, 'node'), 'replace');
  });
}
