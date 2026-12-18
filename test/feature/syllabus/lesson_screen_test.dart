// Widget test for the lesson reader.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/lesson/lesson.dart';
import 'package:study_companion/core/theme/app_theme.dart';
import 'package:study_companion/feature/syllabus/lesson_loader.dart';
import 'package:study_companion/feature/syllabus/lesson_screen.dart';

Lesson _realLesson() => LessonPack.fromJson(
  jsonDecode(File('assets/lessons/lessons_v1.json').readAsStringSync())
      as Map<String, dynamic>,
).forChapter('phy-01-units-and-measurements')!;

void main() {
  testWidgets('the bundled lesson pack loads through rootBundle', (
    tester,
  ) async {
    final pack = await loadLessonPack();
    expect(pack.lessons, isNotEmpty);
  });

  testWidgets('a lesson renders its sections, formulas and example', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final lesson = _realLesson();
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: LessonScreen(lesson: lesson),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(lesson.title), findsOneWidget);
    for (final section in lesson.sections) {
      expect(find.text(section.title), findsOneWidget);
    }
    // The formula block and the worked example label are rendered.
    expect(find.text('[force] = M L T⁻²'), findsOneWidget);
    expect(find.text('Worked example'), findsNWidgets(2));
    // Without a host question bank the practice action is absent.
    expect(find.byKey(const ValueKey('lesson-practice')), findsNothing);
  });

  testWidgets('the practice action is offered when the host wires it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: appLightTheme(),
        home: LessonScreen(lesson: _realLesson(), onPractice: () => tapped++),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('lesson-practice')));
    expect(tapped, 1);
  });
}
