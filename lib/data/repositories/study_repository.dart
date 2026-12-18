/// Drift-backed repositories for the v2 data layer.
///
/// One small repository per aggregate keeps the schema in
/// `lib/data/db/app_database.dart` and query policy here. All repositories take
/// the same [AppDatabase] instance; nothing here touches platform channels, so
/// everything is testable with `NativeDatabase.memory()`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/fsrs/fsrs.dart';
import '../../core/vault/tags_codec.dart';
import '../db/app_database.dart';
import 'card_state_mapper.dart';

/// Vault card CRUD plus the due/review queues.
///
/// The queue streams re-evaluate as the wall clock advances (a periodic tick)
/// as well as when the cards table changes, so a card becoming due while a
/// screen is open is not missed.
class CardRepository {
  CardRepository(
    this._db, {
    this.queueRefreshInterval = const Duration(minutes: 1),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;

  /// How often the queue streams re-check the clock.
  final Duration queueRefreshInterval;

  /// Source of "wall clock" time; injectable for tests.
  final DateTime Function() _clock;

  /// All cards, oldest id first.
  Stream<List<CardRow>> watchAllCards() =>
      (_db.select(_db.cards)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  /// Rows one Vault page streams before the student narrows the list.
  static const int defaultVaultLimit = 500;

  /// Due cards served at once by the review queue (it slides as cards are
  /// graded, so a large backlog is never loaded into memory).
  static const int dueWindow = 200;

  /// The Vault list: mistake cards (memory decks excluded), newest first,
  /// filtered in SQL. [query] matches front, back or tags, case-insensitively;
  /// [cause] is an exact code. [limit] bounds the stream so a huge Vault does
  /// not push every row into the widget.
  Stream<List<CardRow>> watchVaultCards({
    String query = '',
    String? cause,
    int limit = defaultVaultLimit,
  }) {
    final q = _db.select(_db.cards)
      ..where((t) => t.cardType.equals('memory').not())
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    if (cause != null) q.where((t) => t.cause.equals(cause));
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      // A student's % or _ is a literal, not a wildcard.
      final like = '%${_escapeLike(needle)}%';
      q.where(
        (t) =>
            t.front.lower().like(like, escapeChar: r'\') |
            t.back.lower().like(like, escapeChar: r'\') |
            t.tagsJson.lower().like(like, escapeChar: r'\'),
      );
    }
    return q.watch();
  }

  /// Escapes LIKE wildcards (and the escape char itself) for a literal match.
  static String _escapeLike(String raw) =>
      raw.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  /// One-shot snapshot of every card, for summaries that do not need to
  /// re-render on change (the attempt insight).
  Future<List<CardRow>> allCards() =>
      (_db.select(_db.cards)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  /// Cards due at or before [now], earliest due first, re-evaluated on a tick.
  ///
  /// New cards (null due date) and future cards are excluded; use
  /// [watchReviewQueue] for the mixed review queue.
  Stream<List<CardRow>> watchDueCards(DateTime now) => _watchTicking(
    now,
    (effectiveNow) =>
        (_db.select(_db.cards)
              ..where(
                (t) =>
                    t.dueAt.isNotNull() &
                    t.dueAt.isSmallerOrEqualValue(effectiveNow),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
            .get(),
  );

  /// Count of cards due at or before [now].
  ///
  /// The dashboard needs the number, not the rows: counting in SQL keeps a
  /// large vault from being loaded into Dart just to call `.length`.
  /// One-shot for callers that only need a snapshot (the focus unlock gate);
  /// [watchDueCount] re-evaluates the same count on a tick.
  Future<int> dueCount(DateTime now) => _dueCountAt(now);

  Stream<int> watchDueCount(DateTime now) =>
      _watchTicking(now, (effectiveNow) => _dueCountAt(effectiveNow));

  Future<int> _dueCountAt(DateTime at) async {
    final count = _db.cards.id.count();
    final query = _db.selectOnly(_db.cards)
      ..addColumns([count])
      ..where(
        _db.cards.dueAt.isNotNull() & _db.cards.dueAt.isSmallerOrEqualValue(at),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Total number of cards.
  Stream<int> watchCardCount() {
    final count = _db.cards.id.count();
    return (_db.selectOnly(
      _db.cards,
    )..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
  }

  /// Never-reviewed cards (no due date yet).
  Stream<int> watchNewCount() {
    final count = _db.cards.id.count();
    final query = _db.selectOnly(_db.cards)
      ..addColumns([count])
      ..where(_db.cards.dueAt.isNull());
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  /// Earliest due time strictly after [now], or null.
  Stream<DateTime?> watchNextDue(DateTime now) =>
      _watchTicking(now, (effectiveNow) async {
        final earliest = _db.cards.dueAt.min();
        final query = _db.selectOnly(_db.cards)
          ..addColumns([earliest])
          ..where(_db.cards.dueAt.isBiggerThanValue(effectiveNow));
        return (await query.getSingle()).read(earliest);
      });

  /// Cards with [ids], in no particular order; empty input reads nothing.
  ///
  /// Used to serve a revision plan's drills even when the cards are not due.
  Future<List<CardRow>> cardsByIds(Iterable<int> ids) {
    final list = ids.toList();
    if (list.isEmpty) return Future.value(const <CardRow>[]);
    return (_db.select(_db.cards)..where((t) => t.id.isIn(list))).get();
  }

  /// Count per cause code over every card (untagged cards are not counted).
  Stream<Map<String, int>> watchCauseCounts() {
    final count = _db.cards.id.count();
    final query = _db.selectOnly(_db.cards)
      ..addColumns([_db.cards.cause, count])
      ..where(_db.cards.cause.isNotNull())
      ..groupBy([_db.cards.cause]);
    return query
        .map((row) {
          final cause = row.read(_db.cards.cause);
          return cause == null ? null : MapEntry(cause, row.read(count) ?? 0);
        })
        .watch()
        .map(
          (entries) => <String, int>{
            for (final entry in entries)
              if (entry != null) entry.key: entry.value,
          },
        );
  }

  /// How many never-reviewed cards one review batch shows.
  ///
  /// This is a batch size: the queue refills as they are reviewed. The daily
  /// cap is [dailyNewCardLimit]; the dashboard names the batch so its
  /// new-card count never disagrees with what Review actually shows.
  static const int newCardLimit = 20;

  /// How many never-reviewed cards a day may introduce.
  ///
  /// Without this the queue refilled after every batch, so a student could
  /// introduce hundreds of new cards in one day. A card counts once its
  /// first-ever review happens today; grading it Again does not refund the
  /// slot (the day already introduced it).
  static const int dailyNewCardLimit = 20;

  /// Cards whose first-ever review happened at or after [dayStart].
  Future<int> introducedSince(DateTime dayStart) async {
    final firstReview = _db.reviews.reviewedAt.min();
    final query = _db.selectOnly(_db.reviews)
      ..addColumns([_db.reviews.cardId, firstReview])
      ..groupBy([
        _db.reviews.cardId,
      ], having: firstReview.isBiggerOrEqualValue(dayStart));
    return (await query.get()).length;
  }

  /// The review queue at [now]: due cards first (earliest due first), then up
  /// to [newCardLimit] never-reviewed cards ordered by creation time.
  ///
  /// At most [dueLimit] due cards are served at once: grading reschedules a
  /// card out of the window, so the queue slides forward instead of loading a
  /// huge backlog into memory. Re-evaluates both on card-table changes and on
  /// a periodic tick.
  Stream<List<CardRow>> watchReviewQueue(
    DateTime now, {
    int newCardLimit = CardRepository.newCardLimit,
    int dailyNewLimit = CardRepository.dailyNewCardLimit,
    int dueLimit = CardRepository.dueWindow,
  }) => _watchTicking(now, (effectiveNow) async {
    final due =
        await (_db.select(_db.cards)
              ..where(
                (t) =>
                    t.dueAt.isNotNull() &
                    t.dueAt.isSmallerOrEqualValue(effectiveNow),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.dueAt),
                (t) => OrderingTerm.asc(t.id),
              ])
              ..limit(dueLimit))
            .get();
    // The daily allowance, not the batch size, caps how many new cards a
    // day introduces; a card introduced today already used its slot.
    final dayStart = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );
    final introduced = await introducedSince(dayStart);
    final allowance = dailyNewLimit - introduced;
    final fresh = allowance <= 0
        ? const <CardRow>[]
        : await (_db.select(_db.cards)
                ..where((t) => t.dueAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
                ..limit(newCardLimit < allowance ? newCardLimit : allowance))
              .get();
    return <CardRow>[...due, ...fresh];
  });

  /// Inserts a mistake card; the scheduler treats it as new.
  Future<int> insertCard({
    required String front,
    required String back,
    String cardType = 'mistake',
    String? cause,
    String? imagePath,
    String? syllabusItemId,
    List<String> tags = const <String>[],
    int? sourceAttemptId,
  }) {
    final now = DateTime.now();
    return _db
        .into(_db.cards)
        .insert(
          CardsCompanion.insert(
            front: front,
            back: back,
            cardType: cardType,
            cause: Value(cause),
            imagePath: Value(imagePath),
            syllabusItemId: Value(syllabusItemId),
            tagsJson: Value(encodeTags(tags)),
            sourceAttemptId: Value(sourceAttemptId),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Inserts Anki-style memory cards in one transaction; returns how many
  /// were added.
  ///
  /// Fronts already present as memory cards are skipped, as are repeats
  /// within [entries] - importing a deck twice never duplicates it. One
  /// transaction and one front preload keeps a 1000-card deck from paying a
  /// transaction and a full-table scan per card. New cards have no due time,
  /// so they enter the new-card queue.
  Future<int> insertMemoryCards(
    Iterable<
      ({String front, String back, String? syllabusItemId, List<String> tags})
    >
    entries,
  ) => _db.transaction(() async {
    final list = entries.toList();
    if (list.isEmpty) return 0;
    final fronts = {for (final entry in list) entry.front};
    final existing = await (_db.select(
      _db.cards,
    )..where((t) => t.cardType.equals('memory') & t.front.isIn(fronts))).get();
    final seen = {for (final row in existing) row.front};
    final now = DateTime.now();
    var added = 0;
    for (final entry in list) {
      if (!seen.add(entry.front)) continue;
      await _db
          .into(_db.cards)
          .insert(
            CardsCompanion.insert(
              front: entry.front,
              back: entry.back,
              cardType: 'memory',
              syllabusItemId: Value(entry.syllabusItemId),
              tagsJson: Value(encodeTags(entry.tags)),
              createdAt: now,
              updatedAt: now,
            ),
          );
      added++;
    }
    return added;
  });

  /// Updates the user-editable fields of [card] and bumps its updated time.
  ///
  /// Writes only those columns with a `WHERE id` update (returns whether a
  /// row was affected). `replace()` used to re-INSERT a card deleted in the
  /// meantime and overwrote the scheduling columns from the editor's stale
  /// snapshot (lost update).
  Future<bool> updateCard(
    CardRow card, {
    required String front,
    required String back,
    String? cause,
    String? syllabusItemId,
    List<String> tags = const <String>[],
  }) async {
    final affected =
        await (_db.update(_db.cards)..where((t) => t.id.equals(card.id))).write(
          CardsCompanion(
            front: Value(front),
            back: Value(back),
            cause: Value(cause),
            syllabusItemId: Value(syllabusItemId),
            tagsJson: Value(encodeTags(tags)),
            updatedAt: Value(DateTime.now()),
          ),
        );
    return affected > 0;
  }

  /// Whether any card (other than [exceptCardId]) still points at
  /// [imagePath].
  ///
  /// One image can be shared by several cards (restore, undo, imported
  /// backups), so deleting a card must not delete the file out from under
  /// the others (round 33 panel).
  Future<bool> isImageReferenced(String imagePath, {int? exceptCardId}) async {
    // Two rows are enough: either one is not the excepted card, or none is.
    final rows =
        await (_db.select(_db.cards)
              ..where((t) => t.imagePath.equals(imagePath))
              ..limit(2))
            .get();
    return rows.any((row) => row.id != exceptCardId);
  }

  /// Deletes the card and, through the foreign-key cascade, its reviews.
  Future<int> deleteCard(int id) =>
      (_db.delete(_db.cards)..where((t) => t.id.equals(id))).go();

  /// Reviews of [cardId], oldest first, for an undo snapshot.
  Future<List<ReviewRow>> reviewsForCard(int cardId) =>
      (_db.select(_db.reviews)
            ..where((t) => t.cardId.equals(cardId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  /// Reinserts [card] and its [reviews] in one transaction.
  ///
  /// The card gets a new auto-increment id, so every review is re-pointed at
  /// it. Either the whole history comes back or nothing does: a partial undo
  /// would leave the card looking reviewed with no matching review rows.
  Future<int> restoreCard(CardsCompanion card, List<ReviewRow> reviews) {
    return _db.transaction(() async {
      final cardId = await _db.into(_db.cards).insert(card);
      for (final review in reviews) {
        await _db
            .into(_db.reviews)
            .insert(
              ReviewsCompanion.insert(
                cardId: cardId,
                reviewedAt: review.reviewedAt,
                rating: review.rating,
                elapsedDays: review.elapsedDays,
                scheduledDaysBefore: review.scheduledDaysBefore,
                stabilityAfter: review.stabilityAfter,
                difficultyAfter: review.difficultyAfter,
                stateAfter: review.stateAfter,
              ),
            );
      }
      return cardId;
    });
  }

  /// Runs [read] once on listen, on every cards-table write and on every tick.
  ///
  /// [now] is the clock at subscription; each read adds the time elapsed on
  /// [_clock] since then, keeping an injected clock authoritative.
  Stream<T> _watchTicking<T>(
    DateTime now,
    Future<T> Function(DateTime effectiveNow) read,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<Set<TableUpdate>>? updates;
    Timer? timer;
    final startedAt = _clock();
    var active = true;
    var reading = false;
    var dirty = false;

    DateTime effectiveNow() {
      final elapsed = _clock().difference(startedAt);
      return now.add(elapsed.isNegative ? Duration.zero : elapsed);
    }

    Future<void> refresh() async {
      if (!active) return;
      if (reading) {
        // Coalesce a table update or tick that arrives mid-read.
        dirty = true;
        return;
      }
      reading = true;
      try {
        do {
          dirty = false;
          final rows = await read(effectiveNow());
          if (!active) return;
          controller.add(rows);
        } while (dirty);
      } catch (error, stackTrace) {
        if (active) controller.addError(error, stackTrace);
      } finally {
        reading = false;
      }
    }

    controller = StreamController<T>(
      onListen: () {
        updates = _db
            .tableUpdates(TableUpdateQuery.onTable(_db.cards))
            .listen((_) => refresh());
        timer = Timer.periodic(queueRefreshInterval, (_) => refresh());
        refresh();
      },
      onCancel: () async {
        // Release everything the stream holds: stop the tick and the
        // table-update subscription, then close the controller. `active`
        // makes an already-running read discard its rows instead of adding
        // them after cancellation.
        active = false;
        timer?.cancel();
        timer = null;
        await updates?.cancel();
        updates = null;
        unawaited(controller.close());
      },
    );
    return controller.stream;
  }
}

/// One local calendar day with the number of recorded study activities on it.
typedef ActivityDay = ({DateTime day, int count});

/// One history row without its result payloads.
///
/// The list only shows these fields; `resultsJson`/`summaryJson` (tens of KB
/// for a full mock) are loaded by [AttemptRepository.attemptById] when a row
/// is opened.
typedef AttemptSummary = ({
  int id,
  String examConfig,
  String sourceLabel,
  String sittingLabel,
  String kind,
  DateTime createdAt,
  DateTime? finishedAt,
  double? rawScore,
  double maxScore,
});

/// Attempt logging.
class AttemptRepository {
  AttemptRepository(this._db);

  final AppDatabase _db;

  /// Records a finished attempt; [createdAt] defaults to now.
  Future<int> insertAttempt({
    required String examConfig,
    required String sourceLabel,
    required String sittingLabel,
    required String kind,
    required int durationMin,
    required DateTime startedAt,
    required double maxScore,
    int? windowMin,
    DateTime? finishedAt,
    double? rawScore,
    String? resultsJson,
    String? summaryJson,
    DateTime? createdAt,
    String? clearDraftKey,
  }) {
    return _db.transaction(() async {
      final id = await _db
          .into(_db.attempts)
          .insert(
            AttemptsCompanion.insert(
              examConfig: examConfig,
              sourceLabel: sourceLabel,
              sittingLabel: sittingLabel,
              kind: kind,
              durationMin: durationMin,
              windowMin: Value(windowMin),
              maxScore: maxScore,
              startedAt: startedAt,
              finishedAt: Value(finishedAt),
              rawScore: Value(rawScore),
              resultsJson: Value(resultsJson),
              summaryJson: Value(summaryJson),
              createdAt: createdAt ?? DateTime.now(),
            ),
          );
      // The resumable draft dies with the committed attempt, atomically: a
      // kill between two separate operations left a duplicate attempt the
      // student could resume and submit again (round 33 panel).
      if (clearDraftKey != null) {
        await (_db.delete(
          _db.settings,
        )..where((t) => t.key.equals(clearDraftKey))).go();
      }
      return id;
    });
  }

  /// Saved attempts, newest first, for the history surface.
  ///
  /// Full rows: prefer [watchAttemptSummaries] for a list, and [attemptById]
  /// for one opened row. Kept for callers that need the whole row stream.
  Stream<List<AttemptRow>> watchAttempts() => (_db.select(
    _db.attempts,
  )..orderBy([(t) => OrderingTerm.desc(t.finishedAt)])).watch();

  /// Saved attempts, newest first, as lightweight summaries.
  ///
  /// [limit] bounds what the stream materialises. The history list used to
  /// re-read every row (a full mock's `resultsJson` is tens of KB) on every
  /// attempt write; it now reads only the columns it shows and fetches the
  /// payload with [attemptById] when a row is opened.
  Stream<List<AttemptSummary>> watchAttemptSummaries({int limit = 50}) {
    final a = _db.attempts;
    final query = _db.selectOnly(a)
      ..addColumns([
        a.id,
        a.examConfig,
        a.sourceLabel,
        a.sittingLabel,
        a.kind,
        a.createdAt,
        a.finishedAt,
        a.rawScore,
        a.maxScore,
      ])
      ..orderBy([OrderingTerm.desc(a.finishedAt), OrderingTerm.desc(a.id)])
      ..limit(limit < 1 ? 1 : limit);
    return query.watch().map(
      (rows) => <AttemptSummary>[
        for (final row in rows)
          (
            id: row.read(a.id)!,
            examConfig: row.read(a.examConfig)!,
            sourceLabel: row.read(a.sourceLabel)!,
            sittingLabel: row.read(a.sittingLabel)!,
            kind: row.read(a.kind)!,
            createdAt: row.read(a.createdAt)!,
            finishedAt: row.read(a.finishedAt),
            rawScore: row.read(a.rawScore),
            maxScore: row.read(a.maxScore)!,
          ),
      ],
    );
  }

  /// One saved attempt with its full payload, for an opened history row.
  Future<AttemptRow?> attemptById(int id) => (_db.select(
    _db.attempts,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The latest [limit] attempts with payloads, for the cross-attempt insight.
  ///
  /// Bounded on purpose: the insight decodes every `resultsJson`, so it must
  /// never read an unbounded history on each stream emission.
  Future<List<AttemptRow>> recentAttempts({int limit = 50}) =>
      (_db.select(_db.attempts)
            ..orderBy([
              (t) => OrderingTerm.desc(t.finishedAt),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(limit < 1 ? 1 : limit))
          .get();

  /// Every saved attempt, oldest first (one-shot snapshot).
  ///
  /// The progress report aggregates the whole history, so it reads once
  /// instead of watching: ordered by start time then id for deterministic
  /// input.
  Future<List<AttemptRow>> allAttempts() =>
      (_db.select(_db.attempts)..orderBy([
            (t) => OrderingTerm.asc(t.startedAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .get();

  /// Removes one saved attempt; the history is the student's to delete.
  ///
  /// Vault cards created from the attempt keep their content but lose the
  /// link: a dangling `sourceAttemptId` made a later backup restore reject the
  /// whole archive (round 22 panel: delete -> export -> restore broke).
  Future<int> deleteAttempt(int id) => _db.transaction(() async {
    await (_db.update(_db.cards)..where((t) => t.sourceAttemptId.equals(id)))
        .write(const CardsCompanion(sourceAttemptId: Value(null)));
    return (_db.delete(_db.attempts)..where((t) => t.id.equals(id))).go();
  });
}

/// Syllabus progress (app-internal stage labels only).
class ProgressRepository {
  ProgressRepository(this._db);

  final AppDatabase _db;

  Stream<List<ProgressRow>> watchProgress() => (_db.select(
    _db.progress,
  )..orderBy([(t) => OrderingTerm.asc(t.syllabusItemId)])).watch();

  /// Recorded study activity per local calendar day: a graded review, a
  /// practice question, or a finished mock, day-bucketed and counted in SQL.
  ///
  /// The dashboard streak used to count review rows only, so practice, quick
  /// tests and mocks earned nothing (r87 panel). It also read every raw
  /// timestamp: a year of study is tens of thousands of rows sent to the UI on
  /// each emission. One aggregate keeps the stream a single table-watching
  /// subscription and its payload one row per active day.
  Stream<List<ActivityDay>> watchActivityDates() {
    final query = _db.customSelect(
      '''
SELECT day, COUNT(*) AS n FROM (
  SELECT date(at, 'unixepoch', 'localtime') AS day FROM (
    SELECT reviewed_at AS at FROM reviews
    UNION ALL
    SELECT created_at AS at FROM question_attempts
    UNION ALL
    SELECT finished_at AS at FROM attempts WHERE finished_at IS NOT NULL
  )
) GROUP BY day ORDER BY day
''',
      readsFrom: {_db.reviews, _db.questionAttempts, _db.attempts},
    );
    return query
        .map(
          (row) => (
            day: DateTime.parse(row.read<String>('day')),
            count: row.read<int>('n'),
          ),
        )
        .watch()
        .map((rows) => rows.toList(growable: false));
  }

  /// Upserts the stage for [syllabusItemId].
  Future<void> setStage(String syllabusItemId, int stageIndex) async {
    await _db
        .into(_db.progress)
        .insertOnConflictUpdate(
          ProgressCompanion.insert(
            syllabusItemId: syllabusItemId,
            stageIndex: Value(stageIndex),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
}

/// Key/value settings, including desired retention.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// Key under which [getDesiredRetention]/[setDesiredRetention] store the
  /// JSON-encoded retention target.
  static const String desiredRetentionKey = 'desiredRetention';

  /// Key under which the student's appearance choice (a ThemeMode name) is
  /// stored.
  static const String themeModeKey = 'themeMode';

  /// FSRS-6 default desired retention (single source: [Fsrs6]).
  static const double defaultDesiredRetention = Fsrs6.defaultDesiredRetention;

  /// Bounds tracked by the FSRS-6 scheduler (FEATURE_SET §2 row 2).
  static const double minDesiredRetention = Fsrs6.minDesiredRetention;
  static const double maxDesiredRetention = Fsrs6.maxDesiredRetention;

  Future<String?> getJson(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.valueJson;
  }

  Future<void> setJson(String key, String valueJson) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: key,
            valueJson: valueJson,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  /// Keys starting with [prefix].
  ///
  /// Prefixes are our own constants ('omr.paper.', 'omr.draft.'), so no LIKE
  /// wildcard can appear in them.
  Future<List<String>> keysWithPrefix(String prefix) async {
    final rows = await (_db.select(
      _db.settings,
    )..where((t) => t.key.like('$prefix%'))).get();
    return <String>[for (final row in rows) row.key];
  }

  /// Removes a stored JSON value (drafts, cleared choices).
  Future<void> removeJson(String key) async {
    await (_db.delete(_db.settings)..where((t) => t.key.equals(key))).go();
  }

  /// Desired retention, defaulting to [defaultDesiredRetention] when unset or
  /// malformed, always clamped to the scheduler bounds.
  Future<double> getDesiredRetention() async {
    final raw = await getJson(desiredRetentionKey);
    if (raw == null) return defaultDesiredRetention;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is num) return _clampRetention(decoded.toDouble());
    } on FormatException {
      // Fall through to the default for corrupt stored JSON.
    }
    return defaultDesiredRetention;
  }

  /// Stores [retention] after clamping it to
  /// [minDesiredRetention]..[maxDesiredRetention]. Clamping lives here (not in
  /// the UI caller) so no caller can persist an out-of-range target; returns
  /// the value actually stored. NaN falls back to the default.
  Future<double> setDesiredRetention(double retention) async {
    final clamped = _clampRetention(retention);
    await setJson(desiredRetentionKey, jsonEncode(clamped));
    return clamped;
  }

  static double _clampRetention(double value) {
    if (value.isNaN) return defaultDesiredRetention;
    if (value < minDesiredRetention) return minDesiredRetention;
    if (value > maxDesiredRetention) return maxDesiredRetention;
    return value;
  }
}

/// Entitlement singleton and grandfather fields.
class EntitlementRepository {
  EntitlementRepository(this._db);

  final AppDatabase _db;

  /// Creates the singleton row if it does not exist; idempotent.
  ///
  /// [firstInstallAt] is the local grandfather anchor (FEATURE_SET §6).
  Future<void> ensureSingleton(DateTime firstInstallAt) async {
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.entitlement,
      )..where((t) => t.id.equals(1))).getSingleOrNull();
      if (existing != null) return;
      await _db
          .into(_db.entitlement)
          .insert(
            EntitlementCompanion.insert(
              id: const Value(1),
              firstInstallAt: firstInstallAt.toUtc(),
              updatedAt: DateTime.now().toUtc(),
            ),
          );
    });
  }

  /// Premium is disabled in v1.0: enabling it requires the dated owner O2
  /// trigger (FEATURE_SET §6/§9-O2), so `true` is rejected here rather than
  /// silently persisted. `false` is always allowed (e.g. backup import).
  Future<void> setPremiumEnabled(bool enabled) async {
    if (enabled) {
      throw StateError(
        'Premium is disabled in v1.0 (premium SKU off): enable only via the '
        'dated owner O2 trigger (FEATURE_SET §6/§9-O2).',
      );
    }
    await (_db.update(_db.entitlement)..where((t) => t.id.equals(1))).write(
      EntitlementCompanion(
        premiumEnabled: const Value(false),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }
}

/// Review grading: one transaction updates the card state and logs the review.
/// One persisted review write plus exactly what it replaced.
///
/// Returned by [ReviewRepository.recordReviewUndoable] so a mis-tap can be
/// undone with [ReviewRepository.undoRecordedReview] instead of rewriting
/// months of scheduling by hand.
final class RecordedReview {
  const RecordedReview({
    required this.after,
    required this.before,
    required this.reviewId,
  });

  /// The new card state (what [ReviewRepository.recordReview] returns).
  final CardState after;

  /// The card row before the write, restorable verbatim.
  final CardRow before;

  /// Id of the inserted Reviews row this review created.
  final int reviewId;
}

class ReviewRepository {
  ReviewRepository(this._db, this._settings);

  final AppDatabase _db;

  /// Desired retention for grading. Explicit instead of created internally
  /// (round 32 panel: repositories hid their collaborators).
  final SettingsRepository _settings;

  /// Every review row, newest state first read by the streak card.
  Stream<List<ReviewRow>> watchReviews() => (_db.select(
    _db.reviews,
  )..orderBy([(t) => OrderingTerm.desc(t.reviewedAt)])).watch();

  /// Every review event, oldest first (one-shot history for model training).
  Future<List<ReviewRow>> allReviews() => (_db.select(
    _db.reviews,
  )..orderBy([(t) => OrderingTerm.asc(t.reviewedAt)])).get();

  /// How many reviews were completed at or after [since] (today's ring).
  Future<int> reviewCountSince(DateTime since) async {
    final count = _db.reviews.id.count();
    final query = _db.selectOnly(_db.reviews)
      ..addColumns([count])
      ..where(_db.reviews.reviewedAt.isBiggerOrEqualValue(since));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Just the review timestamps: the streak math needs dates, not rows, and
  /// the reviews table only grows (round 33 panel).
  Stream<List<DateTime>> watchReviewDates() {
    return (_db.selectOnly(_db.reviews)..addColumns([_db.reviews.reviewedAt]))
        .map((row) => row.read(_db.reviews.reviewedAt)!)
        .watch()
        .map((dates) => dates.toList(growable: false));
  }

  /// Grades card [cardId] with [rating] at [now] using the pure-Dart
  /// [Scheduler], then persists the new FSRS state on the card and inserts the
  /// matching [Reviews] row atomically.
  ///
  /// The desired retention comes from [SettingsRepository]; the scheduler's
  /// fuzz seed stays at its deterministic default. Returns the new state.
  Future<CardState> recordReview(
    int cardId,
    Rating rating,
    DateTime now,
  ) async => (await recordReviewUndoable(cardId, rating, now)).after;

  /// [recordReview], plus exactly what the write replaced so it can be undone.
  Future<RecordedReview> recordReviewUndoable(
    int cardId,
    Rating rating,
    DateTime now,
  ) {
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.cards,
      )..where((t) => t.id.equals(cardId))).getSingleOrNull();
      if (row == null) {
        throw StateError('cannot review missing card $cardId');
      }
      final retention = await _settings.getDesiredRetention();
      final scheduler = Scheduler(desiredRetention: retention);
      final before = CardStateMapper.fromRow(row);
      final after = scheduler
          .reviewCard(before, rating, now)
          .copyWith(algorithmVersion: Scheduler.algorithmVersion);

      await (_db.update(_db.cards)..where((t) => t.id.equals(cardId))).write(
        CardStateMapper.applyTo(after, updatedAt: now),
      );
      final reviewId = await _db
          .into(_db.reviews)
          .insert(
            ReviewsCompanion.insert(
              cardId: cardId,
              reviewedAt: now.toUtc(),
              rating: rating.grade,
              elapsedDays: after.elapsedDays,
              scheduledDaysBefore: before.scheduledDays,
              stabilityAfter: after.stability!,
              difficultyAfter: after.difficulty!,
              // Compact JSON snapshot; the card columns remain the source of
              // truth for resuming a review chain.
              stateAfter: jsonEncode(<String, Object?>{
                'phase': after.phase.name,
                'step': after.step,
                'dueAt': after.due.toUtc().toIso8601String(),
                'scheduledDays': after.scheduledDays,
                'reps': after.reps,
                'lapses': after.lapses,
              }),
            ),
          );
      return RecordedReview(after: after, before: row, reviewId: reviewId);
    });
  }

  /// Undoes one [recordReviewUndoable]: deletes its review row and puts the
  /// card back exactly as it was, in one transaction.
  ///
  /// Only the card's latest review can be undone - restoring an older one
  /// would silently discard everything graded after it.
  Future<void> undoRecordedReview(RecordedReview recorded) {
    return _db.transaction(() async {
      final latest =
          await (_db.select(_db.reviews)
                ..where((t) => t.cardId.equals(recorded.before.id))
                ..orderBy([(t) => OrderingTerm.desc(t.id)])
                ..limit(1))
              .getSingleOrNull();
      if (latest == null || latest.id != recorded.reviewId) {
        throw StateError('only the latest review can be undone');
      }
      await (_db.delete(
        _db.reviews,
      )..where((t) => t.id.equals(recorded.reviewId))).go();
      await (_db.update(_db.cards)
            ..where((t) => t.id.equals(recorded.before.id)))
          .write(recorded.before.toCompanion(false));
    });
  }

  /// The due time each grade would produce for [cardId] at [now], without
  /// writing anything.
  ///
  /// Uses exactly the scheduler path [recordReview] uses (same settings, same
  /// fuzz default), so the preview under the grade buttons cannot drift from
  /// the schedule a tap actually commits. Empty when the card is missing.
  Future<Map<Rating, DateTime>> previewSchedule(
    int cardId,
    DateTime now,
  ) async {
    final row = await (_db.select(
      _db.cards,
    )..where((t) => t.id.equals(cardId))).getSingleOrNull();
    if (row == null) return const {};
    final retention = await _settings.getDesiredRetention();
    final scheduler = Scheduler(desiredRetention: retention);
    final before = CardStateMapper.fromRow(row);
    return {
      for (final rating in Rating.values)
        rating: scheduler.reviewCard(before, rating, now).due,
    };
  }
}
