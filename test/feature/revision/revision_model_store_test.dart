// Model store: training-data reconstruction, persistence, opt-out flag.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/revision/revision_model_store.dart';
import 'package:study_companion/core/revision/revision_planner.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';

CardRow _card({int id = 1, String chapter = 'phy-04-laws-of-motion'}) =>
    CardRow(
      id: id,
      syllabusItemId: chapter,
      front: 'f',
      back: 'b',
      cardType: 'mistake',
      cause: null,
      sourceAttemptId: null,
      imagePath: null,
      tagsJson: '[]',
      stability: 2,
      difficulty: 4,
      dueAt: null,
      phase: 'review',
      step: 0,
      scheduledDays: 10,
      reps: 2,
      lapses: 1,
      lastReview: null,
      algorithmVersion: 'FSRS-6',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

ReviewRow _review({
  required int id,
  required DateTime at,
  required int rating,
  int elapsedDays = 0,
  double stabilityAfter = 10,
  double difficultyAfter = 5,
}) => ReviewRow(
  id: id,
  cardId: 1,
  reviewedAt: at,
  rating: rating,
  elapsedDays: elapsedDays,
  scheduledDaysBefore: 10,
  stabilityAfter: stabilityAfter,
  difficultyAfter: difficultyAfter,
  stateAfter: 'review',
);

void main() {
  test('the first review is skipped; later reviews become samples', () {
    final t0 = DateTime.utc(2026, 1, 1);
    final samples = revisionTrainingData(
      reviews: [
        _review(
          id: 1,
          at: t0,
          rating: 3,
          stabilityAfter: 10,
          difficultyAfter: 5,
        ),
        _review(
          id: 2,
          at: t0.add(const Duration(days: 10)),
          rating: 1,
          elapsedDays: 10,
          stabilityAfter: 2,
          difficultyAfter: 6,
        ),
      ],
      cardsById: {1: _card()},
      chapters: {
        'phy-04-laws-of-motion': (
          mastery: 0.4,
          wrongStreak: 3,
          causes: {'A': 2, 'R': 1},
        ),
      },
    );
    expect(samples, hasLength(1));
    expect(samples.single.lapsed, isTrue);
    final features = samples.single.features;
    // R(10 days, S=10) = 0.9 by FSRS construction -> feature0 ~ 0.1.
    expect(features[0], closeTo(0.1, 0.02));
    expect(features[1], 0.4);
    expect(features[2], 1.0); // streak 3 capped
    expect(features[3], closeTo(0.5, 1e-9)); // FSRS difficulty 5/10
    expect(features[4], closeTo(2 / 3, 1e-9)); // application share
  });

  test('a card with one review and an unknown card give no samples', () {
    final t0 = DateTime.utc(2026, 1, 1);
    final samples = revisionTrainingData(
      reviews: [
        _review(id: 1, at: t0, rating: 4, stabilityAfter: 5),
        ReviewRow(
          id: 2,
          cardId: 99,
          reviewedAt: t0.add(const Duration(days: 3)),
          rating: 1,
          elapsedDays: 3,
          scheduledDaysBefore: 0,
          stabilityAfter: 1,
          difficultyAfter: 5,
          stateAfter: 'review',
        ),
      ],
      cardsById: {1: _card()},
      chapters: const {},
    );
    expect(samples, isEmpty);
  });

  test('weights persist as JSON and corrupt payloads stay untrained', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);

    expect((await loadRevisionModel(settings)).isReady, isFalse);
    expect(await revisionModelEnabled(settings), isTrue);

    final model = ForgetRiskModel(
      weights: const [0.1, 0.2, 0.3, 0.4, 0.5, 0.6],
      samples: 42,
    );
    await saveRevisionModel(settings, model);
    final loaded = await loadRevisionModel(settings);
    expect(loaded.isReady, isTrue);
    expect(loaded.weights, model.weights);

    await settings.setJson(revisionModelKey, '{broken');
    expect((await loadRevisionModel(settings)).samples, 0);
  });

  test('the opt-out flag defaults on and honours an explicit false', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);

    expect(await revisionModelEnabled(settings), isTrue);
    await settings.setJson(revisionModelEnabledKey, 'false');
    expect(await revisionModelEnabled(settings), isFalse);
    await settings.setJson(revisionModelEnabledKey, 'true');
    expect(await revisionModelEnabled(settings), isTrue);
  });
}
