/// Shared harness for the Vault UI tests: an in-memory database, card
/// factories and pumps for the list/editor screens.
library;

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/syllabus/syllabus_seed_loader.dart';
import 'package:study_companion/feature/vault/ui/card_editor_screen.dart';
import 'package:study_companion/feature/vault/ui/vault_card_query.dart';
import 'package:study_companion/feature/vault/ui/vault_list_screen.dart';

Future<CardRow> insertVaultCard(
  AppDatabase db, {
  String front = 'Front',
  String back = '',
  String? cause,
  List<String> tags = const [],
  String? imagePath,
  DateTime? dueAt,
  DateTime? createdAt,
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
          cardType: 'mistake',
          cause: Value(cause),
          tagsJson: Value(encodeTags(tags)),
          imagePath: Value(imagePath),
          dueAt: Value(dueAt),
          createdAt: when,
          updatedAt: when,
        ),
      );
  return (db.select(db.cards)..where((t) => t.id.equals(id))).getSingle();
}

Future<List<CardRow>> allVaultCards(AppDatabase db) =>
    (db.select(db.cards)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

Future<void> pumpVault(
  WidgetTester tester,
  AppDatabase db, {
  CaptureFlow? captureFlow,
  DateTime Function()? clock,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: VaultListScreen(
        cards: CardRepository(db),
        settings: SettingsRepository(db),
        captureFlow: captureFlow,
        clock: clock,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pumps a launcher that pushes the editor, so saving can pop back to it.
Future<void> pumpEditor(
  WidgetTester tester,
  AppDatabase db, {
  CardRow? card,
  String? initialImagePath,
  SyllabusSeedLoader? seedLoader,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => CardEditorScreen(
                    cards: CardRepository(db),
                    settings: SettingsRepository(db),
                    card: card,
                    initialImagePath: initialImagePath,
                    seedLoader: seedLoader,
                  ),
                ),
              ),
              child: const Text('open editor'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open editor'));
  await tester.pumpAndSettle();
  // The draft check can complete on a zero-duration timer after the first
  // settle; one more tick makes the restore dialog (if any) fully appear.
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

/// Tears the tree down inside the test so drift's stream-cleanup timer fires
/// before the framework's pending-timer invariant runs.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}
