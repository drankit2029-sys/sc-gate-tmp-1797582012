/// A chapter lesson: the teaching half of the syllabus checklist.
///
/// The checklist's stages are self-marked and concept clearing is one worked
/// example, so a chapter had no place where the concept is actually taught.
/// A lesson is plain authored text (no IO here): one section per idea, each
/// with a short body and optional formula lines.
library;

/// One titled block of a lesson.
final class LessonSection {
  const LessonSection({
    required this.title,
    required this.body,
    this.formulas = const <String>[],
    this.example,
  });

  factory LessonSection.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final body = json['body'];
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('lesson section needs a title');
    }
    if (body is! String || body.trim().isEmpty) {
      throw const FormatException('lesson section needs a body');
    }
    final formulas = json['formulas'];
    final example = json['example'];
    return LessonSection(
      title: title,
      body: body,
      formulas: formulas is List
          ? List<String>.unmodifiable(formulas.whereType<String>())
          : const <String>[],
      example: example is String && example.trim().isNotEmpty ? example : null,
    );
  }

  final String title;
  final String body;

  /// Formula lines shown in a monospace block (may be empty).
  final List<String> formulas;

  /// A worked example, if the section has one.
  final String? example;
}

/// One chapter's lesson.
final class Lesson {
  const Lesson({
    required this.chapterId,
    required this.title,
    required this.sections,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final chapterId = json['chapterId'];
    final title = json['title'];
    final sections = json['sections'];
    if (chapterId is! String || chapterId.trim().isEmpty) {
      throw const FormatException('lesson needs a chapterId');
    }
    if (title is! String || title.trim().isEmpty) {
      throw FormatException('lesson $chapterId needs a title');
    }
    if (sections is! List) {
      throw FormatException('lesson $chapterId needs a sections list');
    }
    final parsed = <LessonSection>[
      for (final entry in sections)
        if (entry is Map<String, dynamic>)
          LessonSection.fromJson(entry)
        else
          throw FormatException('lesson $chapterId has a malformed section'),
    ];
    if (parsed.isEmpty) {
      throw FormatException('lesson $chapterId has no sections');
    }
    return Lesson(
      chapterId: chapterId,
      title: title,
      sections: List<LessonSection>.unmodifiable(parsed),
    );
  }

  final String chapterId;
  final String title;
  final List<LessonSection> sections;
}

/// The versioned lesson asset.
final class LessonPack {
  const LessonPack({required this.version, required this.lessons});

  factory LessonPack.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version is! int || version < 1) {
      throw const FormatException('lesson pack needs a positive version');
    }
    final lessons = json['lessons'];
    if (lessons is! List) {
      throw const FormatException('lesson pack needs a lessons list');
    }
    final byChapter = <String, Lesson>{};
    for (final entry in lessons) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('lesson pack has a malformed lesson');
      }
      final lesson = Lesson.fromJson(entry);
      if (byChapter.containsKey(lesson.chapterId)) {
        throw FormatException(
          'lesson pack has two lessons for ${lesson.chapterId}',
        );
      }
      byChapter[lesson.chapterId] = lesson;
    }
    return LessonPack(
      version: version,
      lessons: Map<String, Lesson>.unmodifiable(byChapter),
    );
  }

  final int version;
  final Map<String, Lesson> lessons;

  /// The lesson for a syllabus item id, or null when none is written yet.
  Lesson? forChapter(String chapterId) => lessons[chapterId];

  bool get isEmpty => lessons.isEmpty;
}
