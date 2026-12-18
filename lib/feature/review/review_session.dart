/// Pure-logic model of one review sitting: a queue snapshot, the current
/// position and the counts the Review screen shows in its header.
///
/// Deliberately free of Flutter and of the persistence layer so the queue
/// behaviour can be unit-tested without widgets or a database. Scheduling
/// itself lives in `ReviewRepository.recordReview`; the screen persists a
/// grade first and then advances this model.
library;

import '../../core/fsrs/fsrs.dart';
import '../common/due_label.dart';

/// One card in a review sitting, snapshotted from a `CardRow`.
class ReviewItem {
  const ReviewItem({
    required this.cardId,
    required this.front,
    required this.back,
    required this.phase,
    this.dueAt,
    this.imagePath,
  });

  final int cardId;
  final String front;
  final String back;

  /// Local file path of the card's photo, when it has one.
  final String? imagePath;

  /// Raw persisted phase name: `newCard`, `learning`, `review` or
  /// `relearning`.
  final String phase;

  /// When the card is next due; null for a never-reviewed card.
  final DateTime? dueAt;

  /// The queue classifies never-reviewed cards by a null due date, so this
  /// matches `CardRepository.watchReviewQueue` exactly.
  bool get isNew => dueAt == null;

  /// Short badge label for the card's lifecycle phase.
  String get phaseLabel => switch (phase) {
    'newCard' => 'New',
    'learning' => 'Learning',
    'review' => 'Review',
    'relearning' => 'Relearning',
    _ => 'Review',
  };
}

/// Mutable cursor over an immutable-ish queue snapshot.
///
/// The screen feeds it every queue emission through [sync] and advances it
/// with [grade]. Because the queue stream re-emits after each grade, a tick
/// and any card edit, [sync] is written to keep the user's place instead of
/// restarting: graded cards never come back from a stale snapshot, cards that
/// appeared mid-sitting are appended, and a finished sitting only restarts
/// when there is genuinely new work.
class ReviewSession {
  ReviewSession([Iterable<ReviewItem> queue = const []])
    : _queue = <ReviewItem>[...queue];

  final List<ReviewItem> _queue;

  /// Cards graded during this sitting. Kept until the card leaves the queue
  /// snapshot, so a stale emission cannot resurrect it, but a card graded
  /// "Again" can be reviewed again once it is due again later.
  final Set<int> _gradedCardIds = <int>{};

  int _index = 0;

  /// Cards actually graded in this sitting. [_index] can move past cards that
  /// vanished from the snapshot without being graded, so it is not the
  /// completed count.
  int _gradedCount = 0;

  /// Snapshot of the queue, including cards already graded in this sitting.
  List<ReviewItem> get queue => List<ReviewItem>.unmodifiable(_queue);

  /// The card waiting for an answer, or null when the sitting is finished.
  ReviewItem? get current => _index < _queue.length ? _queue[_index] : null;

  bool get isFinished => current == null;

  /// Cards graded so far in this sitting.
  int get completed => _gradedCount;

  /// The card after [current] in the snapshot, for the up-next strip.
  ReviewItem? get next =>
      _index + 1 < _queue.length ? _queue[_index + 1] : null;

  /// Cards left to grade.
  int get remaining => _queue.length - _index;

  /// Size of the queue snapshot, graded cards included.
  int get total => _queue.length;

  /// Remaining cards that are scheduled reviews (learning/relearning/review).
  int get dueCount => _remaining.where((item) => !item.isNew).length;

  /// Remaining cards that have never been reviewed.
  int get newCount => _remaining.where((item) => item.isNew).length;

  Iterable<ReviewItem> get _remaining => _queue.skip(_index);

  /// Applies [rating] to [item] (the current card by default) and advances
  /// past it only while it is still the current one.
  ///
  /// Returns the graded card together with the rating that was applied, or
  /// null when there is nothing to grade. The rating is echoed back so
  /// callers can keep it with the persisted review; the session only orders
  /// the queue.
  ///
  /// The card is passed explicitly because persisting a review is async: a
  /// queue sync delivered meanwhile can move the cursor, and advancing
  /// whatever is current then would mark a card graded that has no review
  /// row while the graded one stays queued (round 35 panel).
  ({ReviewItem item, Rating rating})? grade(Rating rating, {ReviewItem? item}) {
    final graded = item ?? current;
    if (graded == null) return null;
    _gradedCardIds.add(graded.cardId);
    _gradedCount++;
    if (current?.cardId == graded.cardId) _index++;
    return (item: graded, rating: rating);
  }

  /// Whether [cardId] was graded in this sitting (and not undone since).
  bool isGraded(int cardId) => _gradedCardIds.contains(cardId);

  /// Rolls a [grade] back after an Undo: the card is unmarked, the completed
  /// count drops, and when its entry is still queued the cursor returns to
  /// it so it can be reviewed again in this sitting.
  void unmark(ReviewItem item) {
    if (!_gradedCardIds.remove(item.cardId)) return;
    if (_gradedCount > 0) _gradedCount--;
    final position = _queue.indexWhere((entry) => entry.cardId == item.cardId);
    if (position >= 0 && position < _index) _index = position;
  }

  /// Reconciles the sitting with a fresh queue [snapshot].
  ///
  /// While a sitting is running the current card is kept and only newly
  /// visible cards are appended. A finished sitting restarts when the
  /// snapshot has visible work again and stays finished otherwise.
  void sync(Iterable<ReviewItem> snapshot) {
    final rows = snapshot.toList();
    final presentIds = rows.map((item) => item.cardId).toSet();

    // Forget graded cards once they leave the queue: if one comes due again
    // (for example after "Again") it should be reviewable in a later sitting.
    _gradedCardIds.removeWhere((id) => !presentIds.contains(id));

    final visible = <ReviewItem>[
      for (final item in rows)
        if (!_gradedCardIds.contains(item.cardId)) item,
    ];

    if (!isFinished) {
      // A current card that vanished from the snapshot (deleted in the
      // Vault, an import replaced the database) cannot be graded: skip it
      // instead of dead-ending the sitting on a phantom (round 35 panel).
      // Its id is not marked graded, so an Undo that brings it back makes it
      // reviewable again.
      final byId = {for (final item in rows) item.cardId: item};
      while (_index < _queue.length &&
          !byId.containsKey(_queue[_index].cardId)) {
        _index++;
      }
      // A card whose id survived is refreshed in place (an import may have
      // replaced its content); one that vanished is dropped, not kept: it
      // used to stay in the queue, counting in the total and showing as
      // "up next" although it no longer exists.
      var write = _index;
      for (var read = _index; read < _queue.length; read++) {
        final fresh = byId[_queue[read].cardId];
        if (fresh != null) _queue[write++] = fresh;
      }
      _queue.length = write;
      // Only the cards still ahead of the cursor count as "already queued":
      // a card graded "Again" reappears in the snapshot after its learning
      // step and should be appended for another attempt, even though the old
      // entry is still behind the cursor.
      final aheadIds = _queue.skip(_index).map((item) => item.cardId).toSet();
      for (final item in visible) {
        if (aheadIds.add(item.cardId)) _queue.add(item);
      }
      return;
    }

    _queue
      ..clear()
      ..addAll(visible);
    _index = 0;
    _gradedCount = 0;
  }

  /// Earliest due time strictly after [now] among [items], for the empty
  /// state's "next card" line. New cards (null due) and already-due cards are
  /// ignored; null when nothing is scheduled ahead.
  static DateTime? nextDue(Iterable<ReviewItem> items, DateTime now) {
    return earliestNextDue(items.map((item) => item.dueAt), now);
  }
}
