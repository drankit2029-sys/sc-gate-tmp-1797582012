/// Shared harness for the Review tests: an in-memory database, card factory
/// and pumps for the Review screen and the app shell.
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/review/review_screen.dart';
import 'package:study_companion/main.dart';

/// Inserts a card and returns its persisted row.
///
/// Defaults match a never-reviewed Vault mistake (phase `newCard`, null due),
/// which `watchReviewQueue` treats as a new card.
Future<CardRow> insertReviewCard(
  AppDatabase db, {
  String front = 'Front',
  String back = 'Back',
  String cardType = 'mistake',
  String phase = 'newCard',
  DateTime? dueAt,
  DateTime? createdAt,
  int step = 0,
  String? imagePath,
}) async {
  final when = createdAt ?? DateTime(2026, 1, 1);
  // Seed rows are raw on purpose: tests need scheduling fields the
  // domain-shaped repository API does not expose.
  final id = await db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          front: front,
          back: back,
          cardType: cardType,
          phase: Value(phase),
          dueAt: Value(dueAt),
          step: Value(step),
          imagePath: Value(imagePath),
          createdAt: when,
          updatedAt: when,
        ),
      );
  return (db.select(db.cards)..where((t) => t.id.equals(id))).getSingle();
}

Future<void> pumpReview(
  WidgetTester tester,
  AppDatabase db, {
  ThemeData? theme,
  List<int> plannedCardIds = const <int>[],
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? ThemeData(useMaterial3: true),
      home: ReviewScreen(
        cards: CardRepository(db),
        reviews: ReviewRepository(db, SettingsRepository(db)),
        plannedCardIds: plannedCardIds,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    StudyCompanionApp(
      container: AppContainer(db),
      debugAdsConsent: (_) async => false,
    ),
  );
  await tester.pumpAndSettle();
}

/// Tears the tree down inside the test so drift's stream-cleanup timer fires
/// before the framework's pending-timer invariant runs.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}
