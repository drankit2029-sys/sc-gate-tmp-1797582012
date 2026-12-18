/// Attempt drafts survive corrupt payloads and skewed clocks (round 30).
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/feature/omr/attempt_draft.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

/// A two-question paper; the parameters make one content edit at a time.
PaperImport _paper({String firstStem = 'Q1', int firstKey = 1}) => PaperImport(
  paperId: 'paper-1',
  sourceLabel: 'test',
  examConfig: ExamConfigs.neet,
  sittingLabel: 'mock',
  durationMin: 180,
  questions: <PaperQuestion>[
    PaperQuestion(
      correctKey: firstKey,
      syllabusItemId: 'ch-1',
      stemText: firstStem,
      options: const <String>['a', 'b', 'c', 'd'],
    ),
    const PaperQuestion(
      correctKey: 3,
      syllabusItemId: 'ch-2',
      stemText: 'Q2',
      options: <String>['a', 'b', 'c', 'd'],
    ),
  ],
  marks: Marks.standard,
);

void main() {
  test('a JSON round-trip keeps the stored fields', () {
    final draft = AttemptDraft(
      paperId: 'paper-1',
      mode: 'neet',
      index: 3,
      startedAt: DateTime.utc(2026, 1, 2, 10),
      savedAt: DateTime.utc(2026, 1, 2, 10, 5),
      remainingMs: 1800000,
      windowMs: 2000000,
      answers: const [
        {'q': 0, 'o': 2},
        {'q': 4, 'm': true},
      ],
      visited: const [0, 4],
      numeric: const {7: '42'},
      timeSpentMs: const {0: 40000, 4: 5000},
      paperFingerprint: 'abc123',
    );

    final restored = AttemptDraft.parse(jsonEncode(draft.toJson()));

    expect(restored, isNotNull);
    expect(restored!.paperId, 'paper-1');
    expect(restored.mode, 'neet');
    expect(restored.index, 3);
    expect(restored.remainingMs, 1800000);
    expect(restored.windowMs, 2000000);
    expect(restored.answers, hasLength(2));
    expect(restored.visited, [0, 4]);
    expect(restored.numeric, {7: '42'});
    expect(restored.timeSpentMs, {0: 40000, 4: 5000});
    expect(restored.paperFingerprint, 'abc123');
  });

  test('the paper fingerprint follows the exact content', () {
    // Same id and body: same identity.
    expect(
      paperContentFingerprint(_paper()),
      paperContentFingerprint(_paper()),
    );
    // Same paper id, one key edited.
    expect(
      paperContentFingerprint(_paper()),
      isNot(paperContentFingerprint(_paper(firstKey: 2))),
    );
    // Same paper id, one stem edited (the original R2-9 scenario).
    expect(
      paperContentFingerprint(_paper()),
      isNot(paperContentFingerprint(_paper(firstStem: 'Q1 edited'))),
    );
  });

  test('a draft belongs only to the exact paper content it was saved for', () {
    AttemptDraft draftFor(PaperImport paper) => AttemptDraft(
      paperId: paper.paperId,
      mode: 'full',
      index: 0,
      startedAt: DateTime.utc(2026, 1, 2, 10),
      savedAt: DateTime.utc(2026, 1, 2, 10, 5),
      remainingMs: 60000,
      answers: const [],
      paperFingerprint: paperContentFingerprint(paper),
    );

    final original = _paper();
    expect(draftFor(original).belongsTo(original, mode: 'full'), isTrue);
    // Same id, edited key: the stored answers are for different questions.
    expect(
      draftFor(original).belongsTo(_paper(firstKey: 2), mode: 'full'),
      isFalse,
    );
    // A draft from an older build carries no fingerprint: never apply it.
    final legacy = AttemptDraft(
      paperId: original.paperId,
      mode: 'full',
      index: 0,
      startedAt: DateTime.utc(2026, 1, 2, 10),
      savedAt: DateTime.utc(2026, 1, 2, 10, 5),
      remainingMs: 60000,
      answers: const [],
    );
    expect(legacy.belongsTo(original, mode: 'full'), isFalse);
  });

  test('a well-formed payload with wrong field types reads as absent', () {
    // Each of these used to throw a TypeError past the jsonDecode-only guard.
    expect(AttemptDraft.parse('{"answers":"nope"}'), isNull);
    expect(AttemptDraft.parse('{"remainingMs":"soon"}'), isNull);
    expect(AttemptDraft.parse('{"visited":7}'), isNull);
    expect(AttemptDraft.parse('{"numeric":{"q":1}}'), isNull);
    expect(AttemptDraft.parse('{"timeSpent":7}'), isNull);
    expect(AttemptDraft.parse('[1,2,3]'), isNull);
    expect(AttemptDraft.parse('not json'), isNull);
    expect(AttemptDraft.parse(null), isNull);
  });

  test('a multi selection round-trips as a list and decodes to a set', () {
    final encoded = AttemptDraft.encodeAnswers(<int, Answer>{
      0: Answer.multi(<int>[2, 0]),
      1: Answer.multi(<int>[1, 3], markedForReview: true),
    });

    // A real set is stored as a sorted list; the mark stays on its own field.
    expect(encoded[0]['o'], <int>[0, 2]);
    expect(encoded[1]['o'], <int>[1, 3]);
    expect(encoded[1]['m'], isTrue);

    final draft = AttemptDraft(
      paperId: 'paper-1',
      index: 0,
      startedAt: DateTime.utc(2026, 1, 2, 10),
      savedAt: DateTime.utc(2026, 1, 2, 10, 5),
      remainingMs: 600000,
      answers: encoded,
    );
    final decoded = draft.decodeAnswers(2);

    expect(decoded[0]!.selectedOptions, <int>{0, 2});
    expect(decoded[0]!.isMarkedForReview, isFalse);
    expect(decoded[1]!.selectedOptions, <int>{1, 3});
    expect(decoded[1]!.isMarkedForReview, isTrue);
  });

  test('a legacy single o still decodes', () {
    final draft = AttemptDraft(
      paperId: 'paper-1',
      index: 0,
      startedAt: DateTime.utc(2026, 1, 2, 10),
      savedAt: DateTime.utc(2026, 1, 2, 10, 5),
      remainingMs: 600000,
      answers: const <Map<String, Object?>>[
        <String, Object?>{'q': 0, 'o': 2},
        <String, Object?>{'q': 1, 'o': 3, 'm': true},
      ],
    );

    final decoded = draft.decodeAnswers(2);

    expect(decoded[0], Answer.mcq(2));
    expect(decoded[0]!.selectedOptions, <int>{2});
    expect(decoded[1]!.isMarkedForReview, isTrue);
    expect(decoded[1]!.option, 3);
  });

  test('a stored answer row with wrong field types is skipped', () {
    // Import copies stored settings verbatim, so the resume path can see
    // any JSON: it must decode a bad row as absent instead of throwing
    // (round 35 panel).
    final draft = AttemptDraft.parse(
      jsonEncode(<String, Object?>{
        'paperId': 'paper-1',
        'index': 0,
        'startedAt': DateTime.utc(2026, 1, 2, 10).toIso8601String(),
        'savedAt': DateTime.utc(2026, 1, 2, 10, 5).toIso8601String(),
        'remainingMs': 60000,
        'answers': <Map<String, Object?>>[
          {'q': '3', 'o': 1},
          {'q': 1, 'o': '2'},
          {'q': 9, 'o': 1},
          {'q': 2, 'o': 1, 'm': true},
        ],
      }),
    );

    expect(draft, isNotNull);
    final decoded = draft!.decodeAnswers(5);
    expect(decoded.keys, [2]);
    expect(decoded[2]!.isMarkedForReview, isTrue);
  });

  test('a save time in the future never credits extra time', () {
    final draft = AttemptDraft(
      paperId: 'paper-1',
      mode: null,
      index: 0,
      startedAt: DateTime.now().toUtc(),
      savedAt: DateTime.now().toUtc().add(const Duration(hours: 2)),
      remainingMs: null,
      windowMs: null,
      answers: const [],
      visited: const [],
      numeric: const {},
    );

    expect(draft.deadMs, 0);
  });

  test('a draft whose clock ran out while dead is expired', () {
    AttemptDraft draft({required int remainingMs, required Duration dead}) =>
        AttemptDraft(
          paperId: 'paper-1',
          index: 0,
          startedAt: DateTime.now().toUtc(),
          savedAt: DateTime.now().toUtc().subtract(dead),
          remainingMs: remainingMs,
          answers: const [],
        );

    // No time left after the dead time: resuming would auto-submit.
    expect(
      draft(remainingMs: 60 * 1000, dead: const Duration(minutes: 5)).isExpired,
      isTrue,
    );
    // Time left: resumable.
    expect(
      draft(
        remainingMs: 60 * 60 * 1000,
        dead: const Duration(minutes: 5),
      ).isExpired,
      isFalse,
    );
    // Zero remaining is expired too: there is nothing to attempt.
    expect(draft(remainingMs: 0, dead: Duration.zero).isExpired, isTrue);
  });
}
