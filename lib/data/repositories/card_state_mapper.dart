/// Maps the persisted FSRS columns on [CardRow] to and from the pure-Dart
/// [CardState] consumed by the scheduler.
library;

import 'package:drift/drift.dart';

import '../../core/fsrs/fsrs.dart';
import '../db/app_database.dart';

/// Conversion between a Vault card row and the in-memory scheduler state.
abstract final class CardStateMapper {
  /// Rebuilds the scheduler state stored on [row].
  ///
  /// [CardState.due] is non-nullable while `dueAt` is null for a never-
  /// scheduled card, so the creation time is used as a placeholder: the
  /// scheduler ignores a new card's due date. `elapsedDays` is not persisted;
  /// the scheduler recomputes it from [CardState.lastReview] on the next
  /// review.
  static CardState fromRow(CardRow row) {
    final phase = _phaseOrNull(row.phase);
    if (phase == null) {
      // A persisted phase the enum no longer knows cannot drive the
      // scheduler. Treat the card as new instead of demoting only the phase
      // while keeping S/D/due: that would review stale memory state as if it
      // were a fresh learning card.
      return CardState(
        cardId: row.id,
        due: row.createdAt,
        algorithmVersion: row.algorithmVersion,
      );
    }
    return CardState(
      cardId: row.id,
      phase: phase,
      step: phase == CardPhase.learning || phase == CardPhase.relearning
          ? row.step
          : null,
      stability: row.stability,
      difficulty: row.difficulty,
      due: row.dueAt ?? row.createdAt,
      lastReview: row.lastReview,
      scheduledDays: row.scheduledDays,
      reps: row.reps,
      lapses: row.lapses,
      algorithmVersion: row.algorithmVersion,
    );
  }

  /// The FSRS columns for [state], ready for a card update.
  ///
  /// [updatedAt] is written to [Cards.updatedAt]; every other column is left
  /// absent so content fields (front/back/image) are never overwritten.
  static CardsCompanion applyTo(
    CardState state, {
    required DateTime updatedAt,
  }) {
    return CardsCompanion(
      stability: Value(state.stability),
      difficulty: Value(state.difficulty),
      dueAt: Value(state.due),
      phase: Value(state.phase.name),
      step: Value(state.step ?? 0),
      scheduledDays: Value(state.scheduledDays),
      reps: Value(state.reps),
      lapses: Value(state.lapses),
      lastReview: Value(state.lastReview),
      algorithmVersion: Value(state.algorithmVersion),
      updatedAt: Value(updatedAt.toUtc()),
    );
  }

  static CardPhase? _phaseOrNull(String name) {
    for (final phase in CardPhase.values) {
      if (phase.name == name) return phase;
    }
    return null;
  }
}
