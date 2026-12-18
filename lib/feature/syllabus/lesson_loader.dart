/// Loads the versioned lesson pack from the app bundle.
///
/// The asset is registered in `pubspec.yaml`; the parser itself lives in
/// `lib/core/lesson/lesson.dart` and performs no IO.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/lesson/lesson.dart';

/// Asset path of the authored lessons.
const String lessonPackAsset = 'assets/lessons/lessons_v1.json';

/// Loads a [LessonPack]; injectable so widget tests can read the real asset
/// without depending on the test asset bundle.
typedef LessonPackLoader = Future<LessonPack> Function();

/// Default loader: reads [lessonPackAsset] through [rootBundle].
Future<LessonPack> loadLessonPack() async => LessonPack.fromJson(
  _asObject(await rootBundle.loadString(lessonPackAsset)),
);

Map<String, dynamic> _asObject(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('lesson pack must be a JSON object');
  }
  return decoded;
}
