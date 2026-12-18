// The planner screen: plan, forecast and deck import from stored cards.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/question/mastery.dart';
import 'package:study_companion/feature/revision/memory_decks.dart';
import 'package:study_companion/core/revision/revision_planner.dart';
import 'package:study_companion/feature/revision/revision_model_store.dart'
    show revisionModelKey;
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/review/revision_planner_screen.dart';
import 'package:study_companion/feature/review/review_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<MemoryDeckLibrary> oneDeck() async {
    return MemoryDeckLibrary.parse(
      '{"version": 1, "decks": [{"id": "d1", "title": "Deck One",'
      ' "subject": "PHYSICS",'
      ' "cards": [{"front": "F?", "back": "B"}]}]}',
    );
  }

  Future<void> pump(WidgetTester tester, {MasteryLoader? masteryLoader}) async {
    // Train on the test thread: a worker isolate is not deterministic under
    // the widget-test clock (the production path is exercised on device).
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: RevisionPlannerScreen(
          cards: CardRepository(db),
          reviews: ReviewRepository(db, SettingsRepository(db)),
          settings: SettingsRepository(db),
          masteryLoader: masteryLoader,
          seedLoader: () async => SyllabusSeed.parse(
            File('assets/syllabus_seed.json').readAsStringSync(),
          ),
          deckLoader: oneDeck,
          trainer: (data) async => ForgetRiskModel.train(data),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> seedCards() async {
    final cards = CardRepository(db);
    final now = DateTime.now();
    final dueId = await cards.insertCard(front: 'Due card', back: 'Answer');
    await (db.update(db.cards)..where((t) => t.id.equals(dueId))).write(
      CardsCompanion(
        dueAt: Value(now.subtract(const Duration(days: 1))),
        stability: const Value(10),
        lastReview: Value(now.subtract(const Duration(days: 10))),
      ),
    );
    await cards.insertCard(front: 'New card', back: 'Answer');
  }

  testWidgets('shows plan, forecast and decks from stored cards', (
    tester,
  ) async {
    await seedCards();
    await pump(tester);

    expect(find.byKey(const ValueKey('planner-plan')), findsOneWidget);
    expect(find.text('Today\'s plan'), findsOneWidget);
    expect(find.byKey(const ValueKey('planner-forecast')), findsOneWidget);
    expect(find.byKey(const ValueKey('planner-decks')), findsOneWidget);
    expect(find.text('Deck One'), findsOneWidget);
    expect(find.textContaining('1 new card waiting'), findsOneWidget);
  });

  testWidgets('adding a deck imports it once and says so', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('planner-deck-d1')));
    await tester.pumpAndSettle();

    expect(find.textContaining('cards to your review queue'), findsOneWidget);
    expect(await db.select(db.cards).get(), hasLength(1));

    await tester.tap(find.byKey(const ValueKey('planner-deck-d1')));
    await tester.pump();

    // Still one row: the second import is a no-op (the idempotence the
    // screen promised in its first snackbar).
    expect(await db.select(db.cards).get(), hasLength(1));
  });

  Future<int> seedDueCard({String? cause}) async {
    final cards = CardRepository(db);
    final now = DateTime.now();
    final id = await cards.insertCard(
      front: 'Due card',
      back: 'Answer',
      cause: cause,
      syllabusItemId: 'phy-04-laws-of-motion',
    );
    await (db.update(db.cards)..where((t) => t.id.equals(id))).write(
      CardsCompanion(
        dueAt: Value(now.subtract(const Duration(days: 1))),
        stability: const Value(10),
        lastReview: Value(now.subtract(const Duration(days: 10))),
      ),
    );
    return id;
  }

  testWidgets('the new-card line names the remaining daily allowance', (
    tester,
  ) async {
    final cardId = await seedDueCard();
    await db
        .into(db.reviews)
        .insert(
          ReviewsCompanion.insert(
            cardId: cardId,
            reviewedAt: DateTime.now().toUtc(),
            rating: 3,
            elapsedDays: 0,
            scheduledDaysBefore: 0,
            stabilityAfter: 1,
            difficultyAfter: 5,
            stateAfter: 'review',
          ),
        );
    await CardRepository(db).insertCard(front: 'Fresh', back: 'Answer');
    await pump(tester);

    // One card was introduced today, so 19 of the day's 20 remain.
    expect(find.textContaining('19 left today'), findsOneWidget);
  });

  testWidgets('weak spots name the dominant cause and the streak', (
    tester,
  ) async {
    await seedDueCard(cause: 'A');
    await CardRepository(db).insertCard(
      front: 'Second A',
      back: 'Answer',
      cause: 'A',
      syllabusItemId: 'phy-04-laws-of-motion',
    );

    await pump(
      tester,
      masteryLoader: () async => {
        'phy-04-laws-of-motion': const MasteryState(
          mastery: 0.2,
          streakWrong: 3,
        ),
      },
    );

    expect(find.byKey(const ValueKey('planner-weakspots')), findsOneWidget);
    expect(find.text('Laws of Motion'), findsOneWidget);
    expect(
      find.textContaining('Mostly application mistakes here'),
      findsOneWidget,
    );
    expect(find.textContaining('Several wrong in a row'), findsOneWidget);
    expect(find.textContaining('forget-risk'), findsOneWidget);
    // Not enough reviews yet: no claim of a trained model.
    expect(
      find.textContaining('Ranked by your own forgetting pattern'),
      findsNothing,
    );
  });

  testWidgets('enough reviews train the model and the plan says so', (
    tester,
  ) async {
    final cardId = await seedDueCard();
    final t0 = DateTime.utc(2026, 1, 1);
    for (var i = 0; i < 32; i++) {
      await db
          .into(db.reviews)
          .insert(
            ReviewsCompanion.insert(
              cardId: cardId,
              reviewedAt: t0.add(Duration(days: 5 * i)),
              rating: i.isEven ? 1 : 3,
              elapsedDays: i == 0 ? 0 : 5,
              scheduledDaysBefore: 5,
              stabilityAfter: 10,
              difficultyAfter: 5,
              stateAfter: 'review',
            ),
          );
    }

    await pump(tester);

    expect(
      find.textContaining('Ranked by your own forgetting pattern'),
      findsOneWidget,
    );
    // The trained weights were persisted for the next cold start.
    final stored = await SettingsRepository(db).getJson(revisionModelKey);
    expect(stored, isNotNull);
  });

  testWidgets('a weak-spot drill opens a review session for the chapter', (
    tester,
  ) async {
    final cards = CardRepository(db);
    final now = DateTime.now();
    final id = await cards.insertCard(
      front: 'Weak card',
      back: 'Answer',
      syllabusItemId: 'phy-04-laws-of-motion',
    );
    // A drill only serves already-scheduled, due cards (r89: it must not
    // bypass the daily new-card cap), so seed a review card that is due.
    await (db.update(db.cards)..where((t) => t.id.equals(id))).write(
      CardsCompanion(
        phase: const Value('review'),
        dueAt: Value(now.subtract(const Duration(hours: 1))),
        stability: const Value(1),
        lastReview: Value(now.subtract(const Duration(days: 40))),
      ),
    );
    await pump(tester);

    final drill = find.byKey(
      const ValueKey('planner-drill-phy-04-laws-of-motion'),
    );
    expect(drill, findsOneWidget);
    await tester.ensureVisible(drill);
    await tester.tap(drill);
    await tester.pumpAndSettle();

    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets('budget chips change the selection', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('planner-budget-60')));
    await tester.pumpAndSettle();

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('planner-budget-60')),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('an empty plan disables Start instead of opening the queue', (
    tester,
  ) async {
    await pump(tester);

    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('planner-start')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a non-empty plan enables Start and shows the stop-now recall', (
    tester,
  ) async {
    await seedCards();
    await pump(tester);

    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('planner-start')),
    );
    expect(button.onPressed, isNotNull);
    expect(find.textContaining('expected recall'), findsOneWidget);
  });

  testWidgets('a chapterless card is labelled Other, not blank', (
    tester,
  ) async {
    final cards = CardRepository(db);
    final now = DateTime.now();
    final id = await cards.insertCard(front: 'Loose card', back: 'Answer');
    await (db.update(db.cards)..where((t) => t.id.equals(id))).write(
      CardsCompanion(
        dueAt: Value(now.add(const Duration(days: 3))),
        stability: const Value(2),
        lastReview: Value(now.subtract(const Duration(days: 5))),
      ),
    );
    await pump(tester);

    expect(find.text('Other'), findsOneWidget);
  });

  testWidgets('a plan longer than the shown list says how many more', (
    tester,
  ) async {
    final cards = CardRepository(db);
    final now = DateTime.now();
    for (var i = 0; i < 9; i++) {
      final id = await cards.insertCard(front: 'Due $i', back: 'Answer');
      await (db.update(db.cards)..where((t) => t.id.equals(id))).write(
        CardsCompanion(
          dueAt: Value(now.subtract(Duration(hours: i + 1))),
          stability: const Value(5),
          lastReview: Value(now.subtract(const Duration(days: 2))),
        ),
      );
    }
    await pump(tester);

    expect(find.textContaining('and 1 more in the plan'), findsOneWidget);
  });
}
