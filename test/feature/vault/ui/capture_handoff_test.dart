// Capture -> editor handoff (R1): a photo outcome opens the editor with the
// image preview and cause field; the text-only outcome opens an empty editor;
// a cancelled capture saves nothing.

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/feature/vault/capture/capture_flow.dart';

import 'vault_test_support.dart';

/// 1x1 transparent PNG so the editor preview decodes instead of erroring.
const String _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=';

String _writeTinyPng() {
  final dir = Directory.systemTemp.createTempSync('capture_handoff_test');
  // Left in the OS temp directory on purpose: the Image.file read may still be
  // in flight when the test ends.
  final file = File('${dir.path}/capture.png')
    ..writeAsBytesSync(base64Decode(_tinyPngBase64));
  return file.path;
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  testWidgets('photo capture opens the editor with the image and cause field', (
    tester,
  ) async {
    final imagePath = _writeTinyPng();
    await pumpVault(
      tester,
      db,
      captureFlow: (context) async => CaptureOutcome.image(imagePath),
    );

    // Empty vault: the card CTA is the single add affordance (no FAB).
    await tester.tap(find.byKey(const ValueKey('vault-empty-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.text('New mistake'), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-image')), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-cause')), findsOneWidget);
    // The capture itself no longer inserts anything.
    expect(await allVaultCards(db), isEmpty);

    await unmount(tester);
  });

  testWidgets('text-only logging opens an empty, focused editor', (
    tester,
  ) async {
    await pumpVault(
      tester,
      db,
      captureFlow: (context) async => const CaptureOutcome.textOnly(),
    );

    // Empty vault: the card CTA is the single add affordance (no FAB).
    await tester.tap(find.byKey(const ValueKey('vault-empty-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.text('New mistake'), findsOneWidget);
    final front = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-front')),
    );
    expect(front.controller!.text, isEmpty);
    expect(front.autofocus, isTrue);
    final editable = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('editor-front')),
        matching: find.byType(EditableText),
      ),
    );
    expect(editable.focusNode.hasFocus, isTrue);
    expect(find.byKey(const ValueKey('editor-image')), findsNothing);

    await unmount(tester);
  });

  testWidgets('a cancelled capture opens nothing and saves nothing', (
    tester,
  ) async {
    await pumpVault(tester, db, captureFlow: (context) async => null);

    // Empty vault: the card CTA is the single add affordance (no FAB).
    await tester.tap(find.byKey(const ValueKey('vault-empty-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.text('New mistake'), findsNothing);
    expect(await allVaultCards(db), isEmpty);

    await unmount(tester);
  });
}
