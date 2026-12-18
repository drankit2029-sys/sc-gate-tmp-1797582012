import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/fsrs/fsrs.dart';
import 'package:study_companion/feature/review/review_session.dart';

ReviewItem _item(int id, {bool isNew = false, DateTime? dueAt}) => ReviewItem(
  cardId: id,
  front: 'Front $id',
  back: 'Back $id',
  phase: isNew ? 'newCard' : 'review',
  dueAt: isNew ? null : (dueAt ?? DateTime.utc(2026, 1, 1)),
);

void main() {
  group('ReviewSession', () {
    test('starts on the first queued card and counts due vs new', () {
      final session = ReviewSession([
        _item(1, isNew: true),
        _item(2),
        _item(3),
      ]);

      expect(session.current?.cardId, 1);
      expect(session.newCount, 1);
      expect(session.dueCount, 2);
      expect(session.total, 3);
      expect(session.remaining, 3);
      expect(session.completed, 0);
      expect(session.isFinished, isFalse);
    });

    test('grading advances the queue and updates counts', () {
      final session = ReviewSession([
        _item(1, isNew: true),
        _item(2),
        _item(3),
      ]);

      final graded = session.grade(Rating.good);

      expect(graded?.item.cardId, 1);
      expect(graded?.rating, Rating.good);
      expect(session.current?.cardId, 2);
      expect(session.completed, 1);
      expect(session.remaining, 2);
      expect(session.newCount, 0);
      expect(session.dueCount, 2);
    });

    test('grading a card that stopped being current does not advance', () {
      final session = ReviewSession([_item(1), _item(2)]);
      final graded = _item(1);

      // The card vanished from the snapshot while its review was being
      // persisted: sync skipped it and the cursor sits on 2.
      session.sync([_item(2)]);
      expect(session.current?.cardId, 2);

      final result = session.grade(Rating.good, item: graded);

      expect(result?.item.cardId, 1);
      // 2 must not be consumed by 1's grade.
      expect(session.current?.cardId, 2);
    });

    test('a card skipped by sync does not count as completed', () {
      final session = ReviewSession([_item(1), _item(2)]);
      // 1 vanished from the snapshot (deleted): the cursor skips it.
      session.sync([_item(2)]);
      expect(session.completed, 0);
      expect(session.next, isNull);

      session.grade(Rating.good);
      expect(session.completed, 1);
    });

    test('sync drops cards that vanished from the snapshot', () {
      final session = ReviewSession([_item(1), _item(2), _item(3)]);

      session.sync([_item(1)]);

      expect(session.total, 1);
      expect(session.current?.cardId, 1);
      expect(session.next, isNull);
    });

    test('undo unmarks the card and serves it again', () {
      final session = ReviewSession([_item(1), _item(2)]);
      final graded = session.grade(Rating.again)!;
      expect(session.completed, 1);
      expect(session.current?.cardId, 2);

      session.unmark(graded.item);

      expect(session.completed, 0);
      expect(session.current?.cardId, 1);
    });

    test('grading every card finishes the session', () {
      final session = ReviewSession([_item(1), _item(2)]);

      session.grade(Rating.again);
      session.grade(Rating.easy);

      expect(session.isFinished, isTrue);
      expect(session.current, isNull);
      expect(session.remaining, 0);
      expect(session.grade(Rating.good), isNull);
    });

    test('an empty queue is finished immediately', () {
      final session = ReviewSession();

      expect(session.isFinished, isTrue);
      expect(session.total, 0);
      expect(session.newCount, 0);
      expect(session.dueCount, 0);
      expect(session.grade(Rating.good), isNull);
    });

    test(
      'sync keeps the place and appends cards that appeared mid-sitting',
      () {
        final session = ReviewSession([_item(1), _item(2)]);
        session.grade(Rating.good);

        session.sync([_item(1), _item(2), _item(3)]);

        expect(session.current?.cardId, 2);
        expect(session.remaining, 2);
        expect(session.queue.map((item) => item.cardId), [1, 2, 3]);
      },
    );

    test('sync never repeats a graded card from a stale snapshot', () {
      final session = ReviewSession([_item(1), _item(2)]);
      session.grade(Rating.good);

      // A stale emission still contains the card that was just graded.
      session.sync([_item(1), _item(2)]);

      expect(session.current?.cardId, 2);
      expect(session.queue.map((item) => item.cardId), [1, 2]);
    });

    test('sync restarts a finished session only when work is visible', () {
      final session = ReviewSession([_item(1)]);
      session.grade(Rating.good);
      expect(session.isFinished, isTrue);

      // Stale snapshot of the graded card: filtered out, stays finished.
      session.sync([_item(1)]);
      expect(session.isFinished, isTrue);

      // Drained queue forgets the graded card...
      session.sync(const []);
      expect(session.isFinished, isTrue);

      // ...so a card that comes due again later is reviewable once more.
      session.sync([_item(1)]);
      expect(session.isFinished, isFalse);
      expect(session.current?.cardId, 1);
    });

    test('a card graded Again rejoins once it is due again', () {
      final session = ReviewSession([_item(1), _item(2)]);
      session.grade(Rating.again);
      expect(session.current?.cardId, 2);

      // While it is out of the queue nothing is appended.
      session.sync([_item(2)]);
      expect(session.remaining, 1);

      // Once its learning step expires it is due again and joins the end.
      session.sync([_item(1), _item(2)]);
      expect(session.remaining, 2);
      expect(session.queue.map((item) => item.cardId), [1, 2, 1]);
    });

    test('sync drops a current card that vanished from the snapshot', () {
      final session = ReviewSession([_item(1), _item(2)]);

      // Card 1 was deleted in the Vault while Review kept it current: the
      // sitting must move on instead of dead-ending on a phantom.
      session.sync([_item(2)]);

      expect(session.current?.cardId, 2);
    });

    test('sync refreshes the current card content from the snapshot', () {
      final session = ReviewSession([_item(1)]);

      // An import replaced the row under the same id: the screen must show
      // the new content before a grade lands on it.
      session.sync([
        const ReviewItem(
          cardId: 1,
          front: 'Edited front',
          back: 'Edited back',
          phase: 'review',
        ),
      ]);

      expect(session.current?.front, 'Edited front');
    });

    test('nextDue returns the earliest future due time', () {
      final now = DateTime.utc(2026, 1, 1, 12);
      final items = [
        _item(1, dueAt: now.add(const Duration(days: 3))),
        _item(2, dueAt: now.add(const Duration(hours: 2))),
        _item(3, isNew: true),
        _item(4, dueAt: now.subtract(const Duration(hours: 1))),
      ];

      expect(
        ReviewSession.nextDue(items, now),
        now.add(const Duration(hours: 2)),
      );
      expect(ReviewSession.nextDue(const [], now), isNull);
    });
  });
}
