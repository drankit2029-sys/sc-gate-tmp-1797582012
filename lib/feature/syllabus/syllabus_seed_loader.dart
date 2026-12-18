/// Loads the versioned syllabus seed from the app bundle.
///
/// The asset is registered in `pubspec.yaml`; the parser itself lives in
/// `lib/core/syllabus/syllabus_seed.dart` and performs no IO.
library;

import 'package:flutter/services.dart';

import '../../core/syllabus/syllabus_seed.dart';

/// Asset path of the locked 106-item syllabus seed.
const String syllabusSeedAsset = 'assets/syllabus_seed.json';

/// Loads a [SyllabusSeed]; injectable so widget tests can read the real asset
/// without depending on the test asset bundle.
typedef SyllabusSeedLoader = Future<SyllabusSeed> Function();

/// Default loader: reads [syllabusSeedAsset] through [rootBundle].
Future<SyllabusSeed> loadSyllabusSeed() async =>
    SyllabusSeed.parse(await rootBundle.loadString(syllabusSeedAsset));
