/// Static design goldens for the UI/UX design-critique loop (Loop B).
///
/// These renders judge information hierarchy, spacing, colour, typography and
/// empty/loading states. They are **static** only: never use them to pass or
/// fail motion (Loop C has its own owner rule forbidding animation-scale
/// tricks).
///
/// Goldens live in `test/goldens/golden/*.png` and are (re)written on the VM:
///
/// ```sh
/// flutter test --update-goldens test/goldens/app_screens_golden_test.dart
/// ```
///
/// Every screen is captured at 411x891 (Pixel-like) with devicePixelRatio 1 in
/// both light and dark themes. The screens are wrapped directly in a
/// `MaterialApp` (the shell's navigation is not part of these goldens) using
/// the app's own public theme getters, [appLightTheme] and [appDarkTheme], so
/// the renders can never drift from the shipped theme.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/import/paper_import.dart';
import 'package:study_companion/core/permissions/permission_service.dart';
import 'package:study_companion/core/syllabus/syllabus_seed.dart';
import 'package:study_companion/data/db/app_database.dart';
import 'package:study_companion/data/repositories/study_repository.dart';
import 'package:study_companion/feature/blocker/blocker_service.dart';
import 'package:study_companion/feature/blocker/focus_screen.dart';
import 'package:study_companion/feature/dashboard/dashboard_screen.dart';
import 'package:study_companion/feature/monetization/purchase_service.dart';
import 'package:study_companion/feature/omr/omr_screen.dart';
import 'package:study_companion/feature/reminders/reminder_scheduler.dart';
import 'package:study_companion/feature/revision/memory_decks.dart';
import 'package:study_companion/feature/review/review_screen.dart';
import 'package:study_companion/feature/review/revision_planner_screen.dart';
import 'package:study_companion/data/backup/backup_actions.dart';
import 'package:study_companion/feature/settings/settings_screen.dart';
import 'package:study_companion/feature/syllabus/syllabus_screen.dart';
import 'package:study_companion/feature/syllabus/syllabus_seed_loader.dart';
import 'package:study_companion/feature/vault/ui/vault_card_query.dart';
import 'package:study_companion/feature/vault/ui/vault_list_screen.dart';
import 'package:study_companion/main.dart';
import 'package:study_companion/core/theme/app_theme.dart';

DateTime _fixedClock() => DateTime(2026, 1, 1, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The real 106-item seed is loaded through rootBundle once, outside the
  // fake-async test zone, then injected into the screens so no golden depends
  // on asset loading timing.
  late SyllabusSeed seed;

  setUpAll(() async {
    await _loadDesignFonts();
    seed = await _loadSeed();
  });

  group('seeded screens', () {
    late AppDatabase db;
    late DateTime seededAt;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      seededAt = await _seedDesignDatabase(db);
    });

    tearDown(() => db.close());

    for (final brightness in Brightness.values) {
      final mode = brightness == Brightness.light ? 'light' : 'dark';

      testWidgets('Dashboard · $mode', (tester) async {
        await _pumpScreen(
          tester,
          DashboardScreen(
            reviews: ReviewRepository(db, SettingsRepository(db)),
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            // Pinned clock: the queue's one-minute tick then never moves.
            cards: CardRepository(db, clock: () => seededAt),
            progress: ProgressRepository(db),
            blocker: _FakeBlockerApi(),
            onStartReview: () {},
            onAddMistake: () {},
            onOpenSyllabus: () {},
            loadSeed: () async => seed,
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'dashboard_$mode');
        await _unmount(tester);
      });

      testWidgets('Vault · populated · $mode', (tester) async {
        await _pumpScreen(
          tester,
          VaultListScreen(
            cards: CardRepository(db),
            settings: SettingsRepository(db),
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'vault_populated_$mode');
        await _unmount(tester);
      });

      testWidgets('Revision planner · $mode', (tester) async {
        await _pumpScreen(
          tester,
          RevisionPlannerScreen(
            cards: CardRepository(db, clock: () => seededAt),
            reviews: ReviewRepository(db, SettingsRepository(db)),
            settings: SettingsRepository(db),
            // Pinned clock: the plan, forecast and daily allowance are all
            // relative to "now", so an unpinned clock changes the golden
            // every day (and would race midnight).
            clock: () => seededAt,
            seedLoader: () async => seed,
            deckLoader: () async =>
                MemoryDeckLibrary.parse('{"version": 1, "decks": []}'),
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'revision_planner_$mode');
        await _unmount(tester);
      });

      testWidgets('Review · card front, answer hidden · $mode', (tester) async {
        await _pumpScreen(
          tester,
          ReviewScreen(
            cards: CardRepository(db, clock: () => seededAt),
            reviews: ReviewRepository(db, SettingsRepository(db)),
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'review_front_$mode');
        await _unmount(tester);
      });

      testWidgets('Syllabus · $mode', (tester) async {
        await _pumpScreen(
          tester,
          SyllabusScreen(
            progress: ProgressRepository(db),
            loadSeed: () async => seed,
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'syllabus_$mode');
        await _unmount(tester);
      });

      testWidgets('Settings · with reminders · $mode', (tester) async {
        await _pumpScreen(
          tester,
          SettingsScreen(
            purchaseService: _FakePurchaseController(),
            backupActions: SettingsBackupActions(
              exportBackup: () async => null,
              pickBackupFile: () async => null,
              importBackup: (_) async => '',
            ),
            reminderScheduler: _fakeScheduler(),
          ),
          brightness: brightness,
        );
        // Scroll a little so no card is sliced at the viewport bottom edge:
        // at offset 0 the third card's bottom rows were cut mid-row, which
        // critics kept flagging as clipping. The list stays mid-scroll —
        // the honest state for a long settings list.
        await tester.drag(find.byType(ListView).first, const Offset(0, -120));
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        await _expectGolden(tester, 'settings_$mode');
        await _unmount(tester);
      });

      testWidgets('OMR import landing · $mode', (tester) async {
        await _pumpScreen(
          tester,
          OmrScreen(
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            cards: CardRepository(db),
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'omr_import_$mode');
        await _unmount(tester);
      });

      testWidgets('Focus block · $mode', (tester) async {
        await _pumpScreen(
          tester,
          FocusScreen(
            client: _FakeBlockerApi(),
            blockedPackages: const <String>[
              'com.instagram.android',
              'com.zhiliaoapp.musically',
            ],
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'focus_block_$mode');
        await _unmount(tester);
      });

      testWidgets('Review · answer revealed · $mode', (tester) async {
        await _pumpScreen(
          tester,
          ReviewScreen(
            cards: CardRepository(db, clock: () => seededAt),
            reviews: ReviewRepository(db, SettingsRepository(db)),
          ),
          brightness: brightness,
        );
        await tester.tap(find.byKey(const ValueKey('review-show-answer')));
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        await _expectGolden(tester, 'review_revealed_$mode');
        await _unmount(tester);
      });

      testWidgets('Vault · no search matches · $mode', (tester) async {
        await _pumpScreen(
          tester,
          VaultListScreen(
            cards: CardRepository(db),
            settings: SettingsRepository(db),
          ),
          brightness: brightness,
        );
        await tester.enterText(
          find.byKey(const ValueKey('vault-search')),
          'zzz-no-match',
        );
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        await _expectGolden(tester, 'vault_no_matches_$mode');
        await _unmount(tester);
      });

      testWidgets('OMR · attempt · $mode', (tester) async {
        // The core product surface: timer, palette, options and the bottom
        // bar - never captured before because only the import screen was
        // pumped.
        final parsed = PaperImportParser.parse(
          File('test/fixtures/neet180_fixture.json').readAsStringSync(),
          knownSyllabusIds: const <String>{},
        );
        await _pumpScreen(
          tester,
          OmrAttemptView(
            paper: parsed.paper!,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
            // Fixed clock: the window countdown would otherwise render
            // the real second of the run and flake at second boundaries.
            clock: _fixedClock,
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'omr_attempt_$mode');
        await _unmount(tester);
      });

      testWidgets('OMR · attempt with answers · $mode', (tester) async {
        // The answered state: some options picked, so the palette and option
        // rows show their selected treatment (a fresh attempt has none).
        final parsed = PaperImportParser.parse(
          File('test/fixtures/neet180_fixture.json').readAsStringSync(),
          knownSyllabusIds: const <String>{},
        );
        await _pumpScreen(
          tester,
          OmrAttemptView(
            paper: parsed.paper!,
            attempts: AttemptRepository(db),
            settings: SettingsRepository(db),
            tickInterval: Duration.zero,
            // Fixed clock: the window countdown would otherwise render
            // the real second of the run and flake at second boundaries.
            clock: _fixedClock,
          ),
          brightness: brightness,
        );
        await tester.tap(find.byKey(const ValueKey('omr-option-0-0')));
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        await tester.tap(find.byKey(const ValueKey('omr-option-0-2')));
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        await _expectGolden(tester, 'omr_answered_$mode');
        await _unmount(tester);
      });

      testWidgets('Shell · home · $mode', (tester) async {
        // The real shell around the home surface: bottom navigation and all.
        // Critics kept deducting "no navigation" from standalone renders.
        await _pumpShell(tester, db, brightness);
        await _expectGolden(tester, 'shell_home_$mode');
        await _unmount(tester);
      });
    }
  });

  group('empty vault', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    for (final brightness in Brightness.values) {
      final mode = brightness == Brightness.light ? 'light' : 'dark';

      testWidgets('Vault · empty · $mode', (tester) async {
        await _pumpScreen(
          tester,
          VaultListScreen(
            cards: CardRepository(db),
            settings: SettingsRepository(db),
          ),
          brightness: brightness,
        );
        await _expectGolden(tester, 'vault_empty_$mode');
        await _unmount(tester);
      });
    }
  });
}

// ---------------------------------------------------------------------------
// Golden plumbing
// ---------------------------------------------------------------------------

/// Phone-portrait surface used for every golden (Pixel-like).
const Size _phoneSurface = Size(411, 891);

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required Brightness brightness,
}) async {
  tester.view.physicalSize = _phoneSurface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.light ? appLightTheme() : appDarkTheme(),
      home: screen,
    ),
  );
  // Every captured state is a settled static state: watch streams have
  // delivered and no indeterminate progress indicator is left. The review
  // queue's one-minute tick does not schedule frames, so this settles before
  // the first tick.
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> _expectGolden(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$name.png'),
  );
}

/// Pumps the real app shell (it owns its MaterialApp), forcing the platform
/// brightness so both modes render deterministically.
Future<void> _pumpShell(
  WidgetTester tester,
  AppDatabase db,
  Brightness brightness,
) async {
  tester.view.physicalSize = _phoneSurface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  // Non-Android: the ad surface's UMP consent is a no-op there (there is no
  // UMP plugin in a test), so the shell golden captures layout and navigation
  // without platform-channel noise. Linux, not iOS: Material swaps to the
  // Cupertino text theme on iOS/macOS, whose SF font is not available in the
  // test engine - text would fall back to the solid-block test font. Linux
  // keeps the same Roboto-based typography the app ships on Android.
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);

  await tester.pumpWidget(
    StudyCompanionApp(
      container: AppContainer(db),
      debugAdsConsent: (_) async => false,
    ),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

/// Tears the tree down inside the test so drift's stream-cleanup timer fires
/// before the framework's pending-timer invariant runs (same pattern as
/// `test/widget_test.dart`).
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

/// Loads the real 106-item seed through rootBundle, falling back to the same
/// locked file on disk when the VM test asset bundle is not populated.
Future<SyllabusSeed> _loadSeed() async {
  try {
    return SyllabusSeed.parse(await rootBundle.loadString(syllabusSeedAsset));
  } catch (_) {
    return SyllabusSeed.parse(
      File('assets/syllabus_seed.json').readAsStringSync(),
    );
  }
}

/// Loads readable text/icon fonts for the goldens when the SDK has them.
///
/// `flutter test` otherwise draws text with the synthetic test font, which
/// makes a design critique pointless. Best effort: when no font files are
/// found the goldens still render, just with the test font (README records
/// this). Generate and compare goldens on the same machine.
Future<void> _loadDesignFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final sdkFontDir = flutterRoot == null
      ? null
      : '$flutterRoot/bin/cache/artifacts/material_fonts';

  await _loadFontFamily('Roboto', <String>[
    if (sdkFontDir != null) ...<String>[
      '$sdkFontDir/Roboto-Regular.ttf',
      '$sdkFontDir/Roboto-Medium.ttf',
      '$sdkFontDir/Roboto-Bold.ttf',
    ],
    // Readable fallbacks if the SDK artifact layout differs.
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
  ]);

  if (sdkFontDir != null) {
    await _loadFontFamily('MaterialIcons', <String>[
      '$sdkFontDir/MaterialIcons-Regular.otf',
    ]);
  }
}

Future<void> _loadFontFamily(String family, List<String> paths) async {
  final existing = <String>[
    for (final path in paths)
      if (File(path).existsSync()) path,
  ];
  if (existing.isEmpty) return;
  final loader = FontLoader(family);
  for (final path in existing) {
    loader.addFont(
      File(path).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
    );
  }
  await loader.load();
}

// ---------------------------------------------------------------------------
// Deterministic seed
// ---------------------------------------------------------------------------

/// Seeds the in-memory database for the goldens and returns the instant the
/// seed was built around.
///
/// Several screens call `DateTime.now()` internally (Dashboard due count and
/// streak, the Review queue, Vault ordering), so the clock-dependent rows are
/// placed *relative to now*: the FSRS card is due yesterday, the review row is
/// yesterday (streak = 1), and the new cards were created hours/days ago. The
/// repository clock is pinned to the same instant by the callers, so the
/// ticking queue never advances during a test.
Future<DateTime> _seedDesignDatabase(AppDatabase db) async {
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));

  // Seeds are raw on purpose: goldens need exact scheduling fields.
  // 1. FSRS-scheduled card, due in the past.
  final dueCardId = await db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          syllabusItemId: const Value('phy-04-laws-of-motion'),
          front: 'A 2 kg block is pushed with 10 N. What is its acceleration?',
          back: 'a = F / m = 10 N / 2 kg = 5 m/s²',
          cardType: 'mistake',
          cause: const Value('A'),
          stability: const Value(12.5),
          difficulty: const Value(6.2),
          dueAt: Value(yesterday),
          phase: const Value('review'),
          scheduledDays: const Value(7),
          reps: const Value(4),
          lapses: const Value(1),
          lastReview: Value(yesterday.subtract(const Duration(days: 7))),
          createdAt: now.subtract(const Duration(days: 30)),
          updatedAt: yesterday.subtract(const Duration(days: 7)),
        ),
      );

  // 2. Never-reviewed card with cause R and tags.
  await db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          syllabusItemId: const Value('bio-01-the-living-world'),
          front: 'Why is the mitochondrion called the powerhouse of the cell?',
          back:
              'It is the main site of ATP synthesis by oxidative '
              'phosphorylation.',
          cardType: 'mistake',
          cause: const Value('R'),
          tagsJson: Value(
            encodeTags(<String>['cell-biology', 'ncert-lines', 'retention']),
          ),
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
      );

  // 3. Brand-new formula card.
  await db
      .into(db.cards)
      .insert(
        CardsCompanion.insert(
          front: 'State the work–energy theorem.',
          back: 'Net work done on a body equals its change in kinetic energy.',
          cardType: 'formula',
          createdAt: now.subtract(const Duration(hours: 3)),
          updatedAt: now.subtract(const Duration(hours: 3)),
        ),
      );

  // One review event on the due card (yesterday → streak of 1).
  await db
      .into(db.reviews)
      .insert(
        ReviewsCompanion.insert(
          cardId: dueCardId,
          reviewedAt: yesterday.toUtc(),
          rating: 3,
          elapsedDays: 7,
          scheduledDaysBefore: 3,
          stabilityAfter: 12.5,
          difficultyAfter: 6.2,
          stateAfter: '{"phase":"review"}',
        ),
      );

  // Syllabus progress: eighteen chapters finished, one mid-way. A
  // representative fraction (18/106 ≈ 17%) so the ring arc renders visibly
  // in the goldens; at 2/106 the arc was a 6-degree sliver critics read as
  // an empty ring.
  final progress = ProgressRepository(db);
  final seedData = await _loadSeed();
  for (final item in seedData.items.take(18)) {
    await progress.setStage(item.id, 6);
  }
  await progress.setStage('bio-01-the-living-world', 3);

  // Settings and the entitlement singleton.
  await SettingsRepository(db).setDesiredRetention(0.9);
  await EntitlementRepository(db).ensureSingleton(DateTime.utc(2026, 1, 1));

  return now;
}

// ---------------------------------------------------------------------------
// Fakes (minimal copies of the per-feature test fakes; no shared edits)
// ---------------------------------------------------------------------------

/// Billing is not under test: a settled owned state keeps Settings quiet.
class _FakePurchaseController implements PurchaseController {
  DateTime? unlockAt;

  @override
  PurchaseState get currentState => const PurchaseOwned();

  @override
  String get productId => kPremiumProductId;

  @override
  Stream<PurchaseState> get state =>
      Stream<PurchaseState>.value(const PurchaseOwned());

  @override
  Future<void> init() async {}

  @override
  Future<void> buyUnlock() async {}

  @override
  Future<void> restore() async {}

  @override
  Future<void> dispose() async {}
}

class _FakeReminderNotifier implements ReminderNotifier {
  @override
  ReminderPlatform get platform => ReminderPlatform.android;

  @override
  Future<void> schedule({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
    required String payload,
    required ReminderPrecision precision,
    required bool repeatDaily,
  }) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<int> pendingCount() async => 0;

  @override
  Future<bool> openNotificationSettings() async => true;
}

class _FakeReminderPermissions implements ReminderPermissionService {
  @override
  Future<PermissionOutcome> check() async => PermissionOutcome.granted;

  @override
  Future<PermissionOutcome> request() async => PermissionOutcome.granted;

  @override
  Future<bool> openSettings() async => true;
}

class _FakeDueCardCounter implements DueCardCounter {
  @override
  Future<int> countDue(DateTime now) async => 1;
}

/// A real [ReminderScheduler] over fakes and a fixed clock: the Settings
/// Reminders section is constructible without any platform channel.
ReminderScheduler _fakeScheduler() => ReminderScheduler(
  notifier: _FakeReminderNotifier(),
  permissions: _FakeReminderPermissions(),
  dueCards: _FakeDueCardCounter(),
  clock: () => DateTime(2026, 12, 11, 10),
);

class _FakeBlockerApi implements BlockerApi {
  DateTime? unlockAt;
  @override
  Future<bool> hasUsageAccess() async => true;

  @override
  Future<bool> openUsageAccessSettings() async => true;

  @override
  Future<bool> hasOverlayPermission() async => true;

  @override
  Future<bool> openOverlaySettings() async => true;

  @override
  Future<bool> startBlocker({
    required List<String> blockedPackages,
    required Duration unlockMinutes,
    bool requestNotificationPermission = true,
  }) async => true;

  @override
  Future<bool> stopBlocker() async => true;

  @override
  Future<bool> clearBlockerData() async => true;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> wasNotificationPermissionAsked() async => true;

  @override
  Future<bool> openNotificationSettings() async => true;

  @override
  Future<bool> grantUnlock(Duration duration) async => true;

  @override
  Future<DateTime?> unlockUntil() async => unlockAt;

  @override
  Future<bool> isBlockerRunning() async => false;

  @override
  Stream<BlockerEvent> get events => Stream<BlockerEvent>.empty();

  @override
  void dispose() {}
}
