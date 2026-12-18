import 'dart:convert';

/// Pure-Dart model and parser for the versioned syllabus seed.
///
/// The seed JSON is the asset `assets/syllabus_seed.json` (registered by
/// the app shell); this file performs no file IO and imports no Flutter
/// packages, so it can be used from any platform.
///
/// Item titles are the CBSE Senior Secondary 2025-26 titles. `kind` is
/// `chapter` (Physics/Biology), `unit-item` (Chemistry), or `topic`
/// (Mathematics). `exams` contains `NEET` and/or `JEE`. `unitRef` maps an
/// exam name to its primary exam-syllabus unit label (for example
/// `Physics Unit 7`); it is empty for the two seeded Mathematics topics
/// that have no JEE Paper-1 unit (see their `note`).
class SyllabusItem {
  const SyllabusItem({
    required this.id,
    required this.subject,
    required this.kind,
    required this.title,
    required this.exams,
    required this.unitRef,
    this.classLevel,
    this.membershipUncertain = false,
    this.note,
  });

  factory SyllabusItem.fromJson(Map<String, dynamic> json) {
    return SyllabusItem(
      id: _requiredString(json, 'id'),
      subject: _requiredString(json, 'subject'),
      kind: _requiredString(json, 'kind'),
      title: _requiredString(json, 'title'),
      exams: List<String>.unmodifiable(_stringList(json['exams'])),
      unitRef: Map<String, String>.unmodifiable(_stringMap(json['unitRef'])),
      classLevel: json['classLevel'] as String?,
      membershipUncertain: json['membershipUncertain'] as bool? ?? false,
      note: json['note'] as String?,
    );
  }

  final String id;
  final String subject;
  final String kind;
  final String title;
  final List<String> exams;
  final Map<String, String> unitRef;
  final String? classLevel;
  final bool membershipUncertain;
  final String? note;

  bool hasExam(String exam) => exams.contains(exam);

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'subject': subject,
      'kind': kind,
      'title': title,
      'exams': exams,
      'unitRef': unitRef,
      if (classLevel != null) 'classLevel': classLevel,
      if (membershipUncertain) 'membershipUncertain': true,
      if (note != null) 'note': note,
    };
  }
}

/// A tag-only exam unit (for example Chemistry Unit 20, practical
/// chemistry). Tags are never counted as seeded items.
class SyllabusTag {
  const SyllabusTag({
    required this.id,
    required this.title,
    required this.subject,
    required this.exams,
    required this.unitRef,
    this.reason,
    this.appliesToItemId,
  });

  factory SyllabusTag.fromJson(Map<String, dynamic> json) {
    return SyllabusTag(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      subject: _requiredString(json, 'subject'),
      exams: List<String>.unmodifiable(_stringList(json['exams'])),
      unitRef: Map<String, String>.unmodifiable(_stringMap(json['unitRef'])),
      reason: json['reason'] as String?,
      appliesToItemId: json['appliesToItemId'] as String?,
    );
  }

  final String id;
  final String title;
  final String subject;
  final List<String> exams;
  final Map<String, String> unitRef;
  final String? reason;
  final String? appliesToItemId;
}

/// A deleted legacy chapter held in quarantine; never a seeded item.
class QuarantinedItem {
  const QuarantinedItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.reason,
    required this.sourceLabel,
  });

  factory QuarantinedItem.fromJson(Map<String, dynamic> json) {
    return QuarantinedItem(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      subject: json['subject'] as String? ?? '',
      reason: _requiredString(json, 'reason'),
      sourceLabel: _requiredString(json, 'sourceLabel'),
    );
  }

  final String id;
  final String title;
  final String subject;
  final String reason;
  final String sourceLabel;
}

/// One source PDF the seed was generated from.
class SyllabusSource {
  const SyllabusSource({
    required this.file,
    required this.url,
    required this.role,
  });

  factory SyllabusSource.fromJson(Map<String, dynamic> json) {
    return SyllabusSource(
      file: _requiredString(json, 'file'),
      url: _requiredString(json, 'url'),
      role: _requiredString(json, 'role'),
    );
  }

  final String file;
  final String url;
  final String role;
}

/// Declared counts in the seed JSON `counts` block.
class SyllabusCounts {
  const SyllabusCounts({
    required this.total,
    required this.neet,
    required this.jee,
    required this.bySubject,
  });

  factory SyllabusCounts.fromJson(Map<String, dynamic> json) {
    final bySubjectJson = json['bySubject'] as Map<String, dynamic>;
    final bySubject = <String, int>{
      for (final entry in bySubjectJson.entries)
        entry.key: (entry.value as num).toInt(),
    };
    return SyllabusCounts(
      total: (json['total'] as num).toInt(),
      neet: (json['neet'] as num).toInt(),
      jee: (json['jee'] as num).toInt(),
      bySubject: Map<String, int>.unmodifiable(bySubject),
    );
  }

  final int total;
  final int neet;
  final int jee;
  final Map<String, int> bySubject;
}

/// A parsed, versioned syllabus seed.
class SyllabusSeed {
  const SyllabusSeed({
    required this.version,
    required this.source,
    required this.generatedFrom,
    required this.counts,
    required this.items,
    required this.tags,
    required this.quarantined,
  });

  /// Parses [jsonBody] (the contents of `assets/syllabus_seed.json`).
  factory SyllabusSeed.parse(String jsonBody) {
    final decoded = jsonDecode(jsonBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Syllabus seed root must be a JSON object.');
    }
    return SyllabusSeed(
      version: _requiredString(decoded, 'version'),
      source: _requiredString(decoded, 'source'),
      generatedFrom: List<SyllabusSource>.unmodifiable(
        _objectList(decoded['generatedFrom']).map(SyllabusSource.fromJson),
      ),
      counts: SyllabusCounts.fromJson(
        decoded['counts'] as Map<String, dynamic>,
      ),
      items: List<SyllabusItem>.unmodifiable(
        _objectList(decoded['items']).map(SyllabusItem.fromJson),
      ),
      tags: List<SyllabusTag>.unmodifiable(
        _objectList(decoded['tags']).map(SyllabusTag.fromJson),
      ),
      quarantined: List<QuarantinedItem>.unmodifiable(
        _objectList(decoded['quarantined']).map(QuarantinedItem.fromJson),
      ),
    );
  }

  final String version;
  final String source;
  final List<SyllabusSource> generatedFrom;
  final SyllabusCounts counts;
  final List<SyllabusItem> items;
  final List<SyllabusTag> tags;
  final List<QuarantinedItem> quarantined;

  /// Items whose `exams` contains [exam] (`NEET` or `JEE`).
  List<SyllabusItem> itemsForExam(String exam) =>
      List<SyllabusItem>.unmodifiable(
        items.where((item) => item.hasExam(exam)),
      );

  List<SyllabusItem> itemsForSubject(String subject) =>
      List<SyllabusItem>.unmodifiable(
        items.where((item) => item.subject == subject),
      );

  int countForExam(String exam) => itemsForExam(exam).length;

  int countForSubject(String subject) => itemsForSubject(subject).length;

  /// Per-subject item counts computed from [items].
  Map<String, int> get bySubject {
    final result = <String, int>{};
    for (final item in items) {
      result[item.subject] = (result[item.subject] ?? 0) + 1;
    }
    return Map<String, int>.unmodifiable(result);
  }

  /// Items flagged `membershipUncertain` in the seed (none in v1.0.0).
  List<SyllabusItem> get membershipUncertainItems =>
      List<SyllabusItem>.unmodifiable(
        items.where((item) => item.membershipUncertain),
      );
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('Syllabus seed field "$key" must be a string.');
  }
  return value;
}

List<String> _stringList(Object? value) {
  if (value is! List<dynamic>) {
    return const <String>[];
  }
  return value.whereType<String>().toList();
}

Map<String, String> _stringMap(Object? value) {
  if (value is! Map<String, dynamic>) {
    return const <String, String>{};
  }
  return <String, String>{
    for (final entry in value.entries)
      if (entry.value is String) entry.key: entry.value as String,
  };
}

List<Map<String, dynamic>> _objectList(Object? value) {
  if (value is! List<dynamic>) {
    return const <Map<String, dynamic>>[];
  }
  return value.whereType<Map<String, dynamic>>().toList();
}
