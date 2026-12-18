// Lesson model: the real asset parses, malformed packs are rejected.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/lesson/lesson.dart';

Map<String, dynamic> _realPack() =>
    jsonDecode(File('assets/lessons/lessons_v1.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('the bundled lesson pack parses and looks up by chapter', () {
    final pack = LessonPack.fromJson(_realPack());
    expect(pack.version, 1);
    expect(pack.lessons, isNotEmpty);
    final lesson = pack.forChapter('phy-01-units-and-measurements');
    expect(lesson, isNotNull);
    expect(lesson!.title, 'Units and Measurements');
    expect(lesson.sections, isNotEmpty);
    expect(lesson.sections.first.title, isNotEmpty);
    expect(lesson.sections.first.body, isNotEmpty);
    expect(pack.forChapter('phy-99-not-a-chapter'), isNull);
  });

  test('the worked examples survive parsing', () {
    final pack = LessonPack.fromJson(_realPack());
    final examples = <String>[
      for (final lesson in pack.lessons.values)
        for (final section in lesson.sections)
          if (section.example != null) section.example!,
    ];
    expect(examples, isNotEmpty);
    // The chemistry lesson has a formula block, not only prose.
    expect(
      pack
          .forChapter('chem-01-some-basic-concepts-of-chemistry')!
          .sections
          .any((section) => section.formulas.isNotEmpty),
      isTrue,
    );
  });

  test('a section without a title is rejected', () {
    expect(
      () => LessonPack.fromJson(<String, dynamic>{
        'version': 1,
        'lessons': [
          <String, dynamic>{
            'chapterId': 'x',
            'title': 'X',
            'sections': [
              <String, dynamic>{'body': 'no title here'},
            ],
          },
        ],
      }),
      throwsFormatException,
    );
  });

  test('two lessons for the same chapter are rejected', () {
    Map<String, dynamic> lesson() => <String, dynamic>{
      'chapterId': 'x',
      'title': 'X',
      'sections': [
        <String, dynamic>{'title': 't', 'body': 'b'},
      ],
    };
    expect(
      () => LessonPack.fromJson(<String, dynamic>{
        'version': 1,
        'lessons': [lesson(), lesson()],
      }),
      throwsFormatException,
    );
  });

  test('a lesson with no sections is rejected', () {
    expect(
      () => LessonPack.fromJson(<String, dynamic>{
        'version': 1,
        'lessons': [
          <String, dynamic>{
            'chapterId': 'x',
            'title': 'X',
            'sections': <Object?>[],
          },
        ],
      }),
      throwsFormatException,
    );
  });
}
