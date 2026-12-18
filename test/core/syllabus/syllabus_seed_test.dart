import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';

void main() {
  late String jsonBody;
  late Map<String, dynamic> json;
  late SyllabusSeed seed;

  setUpAll(() {
    jsonBody = File('assets/syllabus_seed.json').readAsStringSync();
    json = jsonDecode(jsonBody) as Map<String, dynamic>;
    seed = SyllabusSeed.parse(jsonBody);
  });

  test('seed counts are locked at 106 / NEET 79 / JEE 74', () {
    expect(seed.items.length, 106);
    expect(seed.counts.total, 106);
    expect(seed.itemsForExam('NEET').length, 79);
    expect(seed.itemsForExam('JEE').length, 74);
    expect(seed.countForExam('NEET'), 79);
    expect(seed.countForExam('JEE'), 74);
  });

  test('per-subject counts are Physics 28, Chemistry 19, Biology 32, '
      'Mathematics 27', () {
    expect(seed.bySubject, <String, int>{
      'Physics': 28,
      'Chemistry': 19,
      'Biology': 32,
      'Mathematics': 27,
    });
    expect(seed.counts.bySubject, seed.bySubject);
    expect(seed.countForSubject('Physics'), 28);
    expect(seed.countForSubject('Chemistry'), 19);
    expect(seed.countForSubject('Biology'), 32);
    expect(seed.countForSubject('Mathematics'), 27);
  });

  test('parser round-trip counts match the JSON counts block', () {
    final counts = json['counts'] as Map<String, dynamic>;
    expect(seed.counts.total, counts['total']);
    expect(seed.counts.neet, counts['neet']);
    expect(seed.counts.jee, counts['jee']);

    final countsBySubject = counts['bySubject'] as Map<String, dynamic>;
    expect(countsBySubject.length, seed.bySubject.length);
    for (final entry in countsBySubject.entries) {
      expect(
        seed.bySubject[entry.key],
        entry.value,
        reason: 'bySubject mismatch for ${entry.key}',
      );
      expect(
        seed.counts.bySubject[entry.key],
        entry.value,
        reason: 'declared bySubject mismatch for ${entry.key}',
      );
    }

    final rawItems = json['items'] as List<dynamic>;
    expect(rawItems.length, seed.items.length);
    expect(
      seed.itemsForExam('NEET').length,
      rawItems.whereType<Map<String, dynamic>>().where((item) {
        final exams = item['exams'] as List<dynamic>;
        return exams.contains('NEET');
      }).length,
    );
    expect(
      seed.itemsForExam('JEE').length,
      rawItems.whereType<Map<String, dynamic>>().where((item) {
        final exams = item['exams'] as List<dynamic>;
        return exams.contains('JEE');
      }).length,
    );
  });

  test('item ids are unique', () {
    final ids = seed.items.map((item) => item.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every item has exams or is flagged membershipUncertain', () {
    for (final item in seed.items) {
      expect(
        item.exams.isNotEmpty || item.membershipUncertain,
        isTrue,
        reason: '${item.id} has neither exams nor membershipUncertain',
      );
    }
    // Count of flagged items in this seed version: none. The two seeded
    // Mathematics topics with no JEE Paper-1 unit keep exams=[JEE] with an
    // empty unitRef and an explanatory note (see next test).
    final uncertainCount = seed.membershipUncertainItems.length;
    expect(uncertainCount, 0);
  });

  test('the two no-JEE-unit Mathematics topics keep an empty unitRef '
      'with a note instead of an invented unit', () {
    final noUnit = seed.items
        .where((item) => item.subject == 'Mathematics' && item.unitRef.isEmpty)
        .toList();
    expect(noUnit.map((item) => item.id), <String>[
      'math-05-linear-inequalities',
      'math-26-linear-programming',
    ]);
    for (final item in noUnit) {
      expect(item.exams, <String>['JEE']);
      expect(item.note, isNotNull);
      expect(item.membershipUncertain, isFalse);
    }
  });

  test('granularity kind is typed per subject', () {
    const expectedKindBySubject = <String, String>{
      'Physics': 'chapter',
      'Biology': 'chapter',
      'Chemistry': 'unit-item',
      'Mathematics': 'topic',
    };
    for (final item in seed.items) {
      final expectedKind = expectedKindBySubject[item.subject];
      expect(
        expectedKind,
        isNotNull,
        reason: 'unexpected subject ${item.subject} for ${item.id}',
      );
      expect(item.kind, expectedKind, reason: item.id);
    }
  });

  test('quarantined ids are disjoint from seeded item ids', () {
    final itemIds = seed.items.map((item) => item.id).toSet();
    final quarantinedIds = seed.quarantined.map((item) => item.id).toSet();
    expect(itemIds.intersection(quarantinedIds), isEmpty);
    expect(seed.quarantined.length, 10);
    expect(
      seed.quarantined.map((item) => item.title),
      containsAll(<String>[
        'Gaseous State',
        'Solid State',
        'Surface Chemistry',
        's-Block standalone',
        'Hydrogen',
        'Transport in Plants',
        'Mineral Nutrition',
        'Digestion and Absorption',
        'Environmental Issues',
        'Mathematical Induction',
      ]),
    );
  });

  test('tag-only units are tags, not counted items', () {
    final tagIds = seed.tags.map((tag) => tag.id).toSet();
    expect(tagIds, contains('tag:practical-chemistry'));
    final itemIds = seed.items.map((item) => item.id).toSet();
    expect(itemIds.intersection(tagIds), isEmpty);
    // The 106 count above already excludes every tag.
    expect(seed.items.length, 106);
    expect(seed.tags.length, greaterThanOrEqualTo(1));
  });

  test('seed is versioned and lists its source PDFs', () {
    expect(seed.version, isNotEmpty);
    expect(seed.source, isNotEmpty);
    expect(seed.generatedFrom.length, 6);
    for (final source in seed.generatedFrom) {
      expect(source.file, isNotEmpty);
      expect(source.url, startsWith('https://'));
      expect(source.role, isNotEmpty);
    }
  });
}
