/// Drift schema for Study Companion v2 (FEATURE_SET §5/§6/§8.1 M2).
///
/// Shared by every platform: this file deliberately imports no `dart:io` and
/// no `drift/native.dart`. The executor is supplied by the caller (tests use
/// `NativeDatabase.memory()`, `main.dart` uses `openAppDatabase()` from
/// `db_opener.dart`), which is what lets the same schema compile for Android,
/// iOS, desktop and the web. Web persistence honesty (Drift backend detection,
/// `persist()`/`persisted()`, the export-prompt trigger) lives in
/// `web_storage_status.dart` and `db_opener_web.dart` (FEATURE_SET §5.2).
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import 'database_file.dart';

part 'app_database.g.dart';

/// Premium purchase SKU is built but **disabled in v1.0** (FEATURE_SET §6).
///
// Premium SKU and the v1.0 grandfather cohort stay disabled in v1.0.
// Enable only through the dated owner O2 trigger (FEATURE_SET §9-O2 / §6);
// never flip this in a feature branch. The entitlement columns exist so a
// future enablement needs no schema migration, and the cohort column below
// uses the 'v1.0' literal directly.

/// Vault cards: mistakes, formula cards, custom cards and memory-deck cards.
///
/// [cardType] is one of `mistake`, `formula`, `custom`, `memory`. [cause] uses
/// the Vault cause taxonomy `A`/`R`/`W`/`S`/`T` and is only meaningful for
/// mistakes.
/// FSRS fields ([stability], [difficulty], [dueAt] and the scheduler state
/// below) are null/default until first review. [phase] stores a
/// `CardPhase.name` value; [step] is the learning/relearning step index (0
/// outside learning-like phases).
@DataClassName('CardRow')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syllabusItemId => text().nullable()();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get cardType => text()();
  TextColumn get cause => text().nullable()();
  IntColumn get sourceAttemptId => integer().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  // Persisted FSRS scheduler state so a review chain can resume after a kill.
  // Literal 'newCard' mirrors CardPhase.newCard.name without importing core.
  TextColumn get phase => text().withDefault(const Constant('newCard'))();
  IntColumn get step => integer().withDefault(const Constant(0))();
  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReview => dateTime().nullable()();
  TextColumn get algorithmVersion =>
      text().withDefault(const Constant('FSRS-6'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// One FSRS review event per row; [rating] is the grade 1 (again) .. 4 (easy).
///
/// [cardId] cascades on card deletion: deleting a card also deletes its review
/// history (the Vault delete promise in FEATURE_SET §6).
@DataClassName('ReviewRow')
class Reviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(Cards, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get rating => integer()();
  IntColumn get elapsedDays => integer()();
  IntColumn get scheduledDaysBefore => integer()();
  RealColumn get stabilityAfter => real()();
  RealColumn get difficultyAfter => real()();
  TextColumn get stateAfter => text()();
}

/// Syllabus progress. [stageIndex] is an app-internal stage label only (the
/// UI maps it to a stage name); the seed item id is the primary key.
@DataClassName('ProgressRow')
class Progress extends Table {
  TextColumn get syllabusItemId => text()();
  IntColumn get stageIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {syllabusItemId};
}

/// Paper/CBT attempts and quick-log tally entries.
///
/// [examConfig] is `neet-2025/26` or `jee-main`; [kind] is `in-app`,
/// `imported-paper` or `quick-log`. [resultsJson] holds per-question results
/// for graded attempts, [summaryJson] holds quick-log rows.
@DataClassName('AttemptRow')
class Attempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get examConfig => text()();
  TextColumn get sourceLabel => text()();
  TextColumn get sittingLabel => text()();
  TextColumn get kind => text()();
  IntColumn get durationMin => integer()();
  IntColumn get windowMin => integer().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  RealColumn get rawScore => real().nullable()();
  RealColumn get maxScore => real()();
  TextColumn get resultsJson => text().nullable()();
  TextColumn get summaryJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Key/value app settings; [valueJson] is always JSON-encoded text.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Entitlement singleton (always `id = 1`) plus grandfather fields.
///
/// [premiumEnabled] stays false in v1.0: the SKU is built but disabled until
/// the dated owner O2 trigger (FEATURE_SET §6/§9-O2). [firstInstallAt] and
/// [cohortFlag] are the local grandfather mechanism.
@DataClassName('EntitlementRow')
class Entitlement extends Table {
  IntColumn get id => integer()();
  BoolColumn get premiumEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get oneTimeUnlockOwned =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get firstInstallAt => dateTime()();
  // Literal so drift's generator can resolve the SQL default without
  // evaluating another constant.
  TextColumn get cohortFlag => text().withDefault(const Constant('v1.0'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Question bank item (curated original or materialized generated variant).
///
/// [id] is a stable deterministic qid. [type] is one of MCQ_SINGLE, MCQ_MULTI,
/// NUM_INT, NUM_DECIMAL, MATRIX_MATCH, ASSERTION_REASON, PARAGRAPH.
/// [difficulty] is 1 (easy) .. 5 (very hard). JSON fields store structured
/// stem/options/answer/solution payloads so the renderer can handle LaTeX,
/// images and multi-part answers without schema churn.
@DataClassName('QuestionRow')
class Questions extends Table {
  TextColumn get id => text()();
  TextColumn get exam => text()();
  IntColumn get examMask => integer().withDefault(const Constant(0))();
  TextColumn get subject => text()();
  TextColumn get chapterId => text()();
  TextColumn get topicId => text().nullable()();
  TextColumn get conceptId => text().nullable()();
  TextColumn get type => text()();
  IntColumn get difficulty => integer()();
  TextColumn get stemJson => text()();
  TextColumn get optionsJson => text().nullable()();
  TextColumn get answerJson => text()();
  TextColumn get solutionJson => text().nullable()();
  TextColumn get explanation => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get source => text().withDefault(const Constant('original'))();
  BoolColumn get isParametric => boolean().withDefault(const Constant(false))();
  TextColumn get templateId => text().nullable()();
  TextColumn get parentId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('published'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get canonicalHash => text().nullable()();
  IntColumn get randomKey => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One question attempt event (feeds targeted practice and coach analytics).
@DataClassName('QuestionAttemptRow')
class QuestionAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text().nullable()();
  TextColumn get questionId => text()();
  TextColumn get subject => text()();
  TextColumn get chapterId => text()();
  TextColumn get topicId => text().nullable()();
  TextColumn get conceptId => text().nullable()();
  TextColumn get type => text()();
  IntColumn get difficulty => integer()();
  TextColumn get userAnswerJson => text().nullable()();
  BoolColumn get correct => boolean()();

  /// 0.0..1.0 credit from the grader (R3-18): keeps partial credit for
  /// multi-key/matrix answers instead of collapsing to a bool.
  RealColumn get score => real().withDefault(const Constant(1))();
  BoolColumn get partialCredit =>
      boolean().withDefault(const Constant(false))();
  IntColumn get timeSpentMs => integer().withDefault(const Constant(0))();
  TextColumn get mode => text().withDefault(const Constant('practice'))();
  TextColumn get exam => text().nullable()();
  TextColumn get errorTag => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// A practice/test session (mock, sectional, drill, custom).
@DataClassName('TestSessionRow')
class TestSessions extends Table {
  TextColumn get id => text()();
  TextColumn get mode => text()();
  TextColumn get exam => text()();
  TextColumn get patternId => text().nullable()();
  TextColumn get configJson => text().withDefault(const Constant('{}'))();
  TextColumn get questionIdsJson => text().withDefault(const Constant('[]'))();
  TextColumn get state => text().withDefault(const Constant('created'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get submittedAt => dateTime().nullable()();
  RealColumn get scoreRaw => real().nullable()();
  RealColumn get scoreMax => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Per-topic mastery snapshot for the on-device coach.
@DataClassName('TopicStatRow')
class TopicStats extends Table {
  TextColumn get topicId => text()();
  RealColumn get mastery => real().withDefault(const Constant(0.0))();
  RealColumn get confidence => real().withDefault(const Constant(0.0))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get streakCorrect => integer().withDefault(const Constant(0))();
  IntColumn get streakWrong => integer().withDefault(const Constant(0))();
  IntColumn get avgTimeMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();
  DateTimeColumn get lastCorrectAt => dateTime().nullable()();
  RealColumn get scoreCache => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {topicId};
}

/// The app database.
///
/// Construct with any [QueryExecutor] (tests use `NativeDatabase.memory()`),
/// or use [AppDatabase.forFile] for a real database file on native platforms.
/// Web builds get their executor from [openAppDatabase] in `db_opener.dart`.
@DriftDatabase(
  tables: [
    Cards,
    Reviews,
    Progress,
    Attempts,
    Settings,
    Entitlement,
    Questions,
    QuestionAttempts,
    TestSessions,
    TopicStats,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens (or creates) the native SQLite database stored at [file].
  ///
  /// [DatabaseFile] is `File` on native platforms. On the web it is `Object`
  /// and this throws [UnsupportedError]; use `openAppDatabase()` there.
  factory AppDatabase.forFile(DatabaseFile file) =>
      AppDatabase(openDatabaseFile(file));

  @override
  int get schemaVersion => 6;

  /// Indexes for the queries every screen runs (review queue, Vault,
  /// attempt history, mastery, bank filtering).
  ///
  /// `IF NOT EXISTS` keeps this idempotent: safe in onCreate, in the
  /// v3->v4 upgrade and after an interrupted migration.
  Future<void> _createIndexes() async {
    const statements = <String>[
      // The review queue and due counts scan by due time.
      'CREATE INDEX IF NOT EXISTS idx_cards_due_at ON cards (due_at)',
      // Vault filters and chapter joins.
      'CREATE INDEX IF NOT EXISTS idx_cards_syllabus '
          'ON cards (syllabus_item_id)',
      // Per-card review history (also speeds cascade deletes).
      'CREATE INDEX IF NOT EXISTS idx_reviews_card ON reviews (card_id)',
      // Attempt history is newest-first.
      'CREATE INDEX IF NOT EXISTS idx_attempts_created '
          'ON attempts (created_at)',
      // Per-question and per-chapter analytics.
      'CREATE INDEX IF NOT EXISTS idx_question_attempts_question '
          'ON question_attempts (question_id)',
      'CREATE INDEX IF NOT EXISTS idx_question_attempts_chapter '
          'ON question_attempts (chapter_id)',
      'CREATE INDEX IF NOT EXISTS idx_question_attempts_session '
          'ON question_attempts (session_id)',
      // The bank list filters published rows and orders chapter/difficulty.
      'CREATE INDEX IF NOT EXISTS idx_questions_status_chapter '
          'ON questions (status, chapter_id, difficulty)',
      // Random sampling walks this index around a pivot instead of sorting
      // the whole bank.
      'CREATE INDEX IF NOT EXISTS idx_questions_random_key '
          'ON questions (random_key)',
      // Hot order columns of the Vault, the activity query and attempt lists.
      'CREATE INDEX IF NOT EXISTS idx_cards_created_at '
          'ON cards (created_at)',
      'CREATE INDEX IF NOT EXISTS idx_reviews_reviewed_at '
          'ON reviews (reviewed_at)',
      'CREATE INDEX IF NOT EXISTS idx_question_attempts_created '
          'ON question_attempts (created_at)',
      // Attempt history orders and the streak filters by finish time.
      'CREATE INDEX IF NOT EXISTS idx_attempts_finished_at '
          'ON attempts (finished_at)',
    ];
    for (final statement in statements) {
      await customStatement(statement);
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v1 -> v2.
        //
        // Cards gained the persisted FSRS scheduler state. Every added column
        // is nullable or has a SQL default, so plain `ALTER TABLE ... ADD
        // COLUMN` keeps existing rows. The statements are raw SQL (rather than
        // `m.addColumn(cards, cards.phase)`) so this file does not reference
        // generated members that only exist after the codegen run this change
        // triggers. Names follow Drift's snake_case mapping.
        //
        // The migration is not wrapped in a transaction by drift, so a
        // process kill between statements would re-run an already applied
        // ALTER on the next launch and fail with "duplicate column name"
        // forever. Each column is therefore added only when `PRAGMA
        // table_info` does not list it.
        //
        // Reviews.card_id now cascades on delete, which SQLite can only change
        // by recreating the table; `alterTable` performs the documented
        // 12-step copy (in its own transaction). Foreign keys must be off for
        // that recreate, and the pragma has no effect inside a transaction, so
        // this callback deliberately does not open one. `beforeOpen`
        // re-enables them.
        Future<void> addCardColumn(String name, String definition) async {
          final info = await customSelect('PRAGMA table_info(cards)').get();
          if (info.any((row) => row.read<String>('name') == name)) return;
          await customStatement(
            'ALTER TABLE cards ADD COLUMN $name $definition',
          );
        }

        await customStatement('PRAGMA foreign_keys = OFF');
        await addCardColumn('phase', "TEXT NOT NULL DEFAULT 'newCard'");
        await addCardColumn('step', 'INTEGER NOT NULL DEFAULT 0');
        await addCardColumn('scheduled_days', 'INTEGER NOT NULL DEFAULT 0');
        await addCardColumn('reps', 'INTEGER NOT NULL DEFAULT 0');
        await addCardColumn('lapses', 'INTEGER NOT NULL DEFAULT 0');
        await addCardColumn('last_review', 'INTEGER');
        await m.alterTable(TableMigration(reviews));
        // The columns above are defaulted by SQL; replay the v1 review
        // snapshots so an upgraded card keeps its real scheduler state.
        // One transaction: the loop issues an UPDATE per reviewed card and
        // would otherwise fsync each row.
        await transaction(_backfillSchedulerState);
      }
      if (from < 3) {
        // v2 -> v3: question bank + practice/test analytics (additive).
        await m.createTable(questions);
        await m.createTable(questionAttempts);
        await m.createTable(testSessions);
        await m.createTable(topicStats);
      }
      if (from < 4) {
        // v3 -> v4: indexes for the hot queries (additive, idempotent).
        await _createIndexes();
      }
      if (from >= 4 && from < 5) {
        // v4 -> v5: new indexes only (sampling, hot order columns). A v<4
        // database already got every index from the v4 step above.
        await _createIndexes();
      }
      if (from < 6) {
        // v5 -> v6: per-attempt score and partial credit (R3-18). `from < 6`
        // (not `from == 5`): a v3/v4 database must get these columns too.
        // Guarded by PRAGMA table_info like the v2 columns, so a kill between
        // statements cannot leave a failing "duplicate column" migration, and
        // a v1/v2 source whose v3 step already created the table fresh is a
        // no-op.
        final info = await customSelect('PRAGMA table_info(question_attempts)')
            .get();
        final names = {for (final row in info) row.read<String>('name')};
        if (!names.contains('score')) {
          await customStatement(
            'ALTER TABLE question_attempts ADD COLUMN score REAL '
            'NOT NULL DEFAULT 1',
          );
        }
        if (!names.contains('partial_credit')) {
          await customStatement(
            'ALTER TABLE question_attempts ADD COLUMN partial_credit '
            'BOOLEAN NOT NULL DEFAULT 0',
          );
        }
      }
    },
    beforeOpen: (details) async {
      // SQLite does not enforce foreign keys unless asked to.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// `CardPhase.name` values, mirrored locally so the schema file stays
  /// independent of the FSRS core (the same reason `phase`'s default is a
  /// literal).
  static const Set<String> _cardPhaseNames = <String>{
    'newCard',
    'learning',
    'review',
    'relearning',
  };

  /// Fills the v2 scheduler columns for cards that were reviewed under v1.
  ///
  /// A v1 card already had stability/difficulty/dueAt, and each of its
  /// reviews carries a JSON state snapshot (`phase`, `step`,
  /// `scheduledDays`, `reps`, `lapses`). Leaving the added columns at their
  /// SQL defaults would make the next review compute retrievability from a
  /// null lastReview (R = 0) and restart the review counter, distorting the
  /// FSRS update. The newest snapshot is replayed instead, with the review
  /// rows as the fallback. Every value is re-derived from `reviews`, so a
  /// re-run after an interrupted migration is idempotent.
  Future<void> _backfillSchedulerState() async {
    final reviewed = await customSelect(
      'SELECT c.id AS card_id, '
      '(SELECT r.reviewed_at FROM reviews r WHERE r.card_id = c.id '
      ' ORDER BY r.reviewed_at DESC, r.id DESC LIMIT 1) AS last_reviewed_at, '
      '(SELECT r.state_after FROM reviews r WHERE r.card_id = c.id '
      ' ORDER BY r.reviewed_at DESC, r.id DESC LIMIT 1) AS state_after, '
      '(SELECT r.scheduled_days_before FROM reviews r WHERE r.card_id = c.id '
      ' ORDER BY r.reviewed_at DESC, r.id DESC LIMIT 1) AS scheduled_before, '
      'c.due_at AS due_at, '
      '(SELECT COUNT(*) FROM reviews r WHERE r.card_id = c.id) '
      ' AS review_count, '
      '(SELECT COUNT(*) FROM reviews r WHERE r.card_id = c.id '
      ' AND r.rating = 1) AS lapse_count '
      'FROM cards c '
      'WHERE EXISTS (SELECT 1 FROM reviews r WHERE r.card_id = c.id)',
    ).get();

    for (final row in reviewed) {
      var phase = 'review';
      var step = 0;
      // Fallback only when the stored state carries no interval: the days
      // between the last review and the card's due date is the interval that
      // review scheduled. `scheduled_days_before` is the interval from the
      // review BEFORE last, so it is the wrong fallback (round 37 panel).
      // Drift stores DateTime as whole unix SECONDS by default.
      final lastReviewedAtSeconds = row.read<int?>('last_reviewed_at');
      final dueAtSeconds = row.read<int?>('due_at');
      var scheduledDays = 0;
      if (lastReviewedAtSeconds != null && dueAtSeconds != null) {
        final interval = Duration(seconds: dueAtSeconds - lastReviewedAtSeconds)
            .inDays;
        scheduledDays = interval < 0 ? 0 : interval;
      }
      var reps = row.read<int>('review_count');
      var lapses = row.read<int>('lapse_count');

      final rawState = row.read<String?>('state_after');
      if (rawState != null && rawState.isNotEmpty) {
        Object? decoded;
        try {
          decoded = jsonDecode(rawState);
        } on FormatException {
          decoded = null;
        }
        if (decoded is Map<String, dynamic>) {
          final storedPhase = decoded['phase'];
          if (storedPhase is String && _cardPhaseNames.contains(storedPhase)) {
            phase = storedPhase;
          }
          final storedStep = decoded['step'];
          if (storedStep is int && storedStep >= 0) step = storedStep;
          final storedScheduled = decoded['scheduledDays'];
          if (storedScheduled is int && storedScheduled >= 0) {
            scheduledDays = storedScheduled;
          }
          final storedReps = decoded['reps'];
          if (storedReps is int && storedReps >= 0) reps = storedReps;
          final storedLapses = decoded['lapses'];
          if (storedLapses is int && storedLapses >= 0) lapses = storedLapses;
        } else {
          // Older or hand-written fixtures stored the bare phase name.
          final plain = decoded is String ? decoded : rawState;
          if (_cardPhaseNames.contains(plain)) phase = plain;
        }
      }

      await customStatement(
        'UPDATE cards SET phase = ?, step = ?, scheduled_days = ?, '
        'reps = ?, lapses = ?, last_review = ? WHERE id = ?',
        <Object?>[
          phase,
          step,
          scheduledDays,
          reps,
          lapses,
          row.read<int?>('last_reviewed_at'),
          row.read<int>('card_id'),
        ],
      );
    }
  }
}
