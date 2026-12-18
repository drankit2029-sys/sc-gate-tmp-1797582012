import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'core/drafts/draft_keys.dart';
import 'core/lifecycle/tab_visibility.dart';
import 'core/theme/app_theme.dart';
import 'data/backup/backup_actions_platform.dart';
import 'data/db/app_database.dart';
import 'data/db/capture_janitor.dart';
import 'data/db/capture_store.dart';
import 'data/db/erase_all.dart';
import 'data/db/db_opener.dart';
import 'data/db/web_storage_status.dart';
import 'data/repositories/question_repository.dart';
import 'data/repositories/study_repository.dart';
import 'feature/practice/practice_screen.dart';
import 'feature/blocker/blocker_service.dart';
import 'feature/common/motion.dart';
import 'feature/dashboard/dashboard_screen.dart';
import 'feature/monetization/ad_banner.dart';
import 'feature/monetization/consent.dart';
import 'feature/monetization/purchase_service.dart';
import 'feature/reminders/flutter_local_notifications_gateway.dart';
import 'feature/reminders/reminder_scheduler.dart';
import 'feature/reminders/reminder_settings_store.dart';
import 'feature/review/review_screen.dart';
import 'data/backup/backup_actions.dart';
import 'feature/settings/settings_screen.dart';
import 'feature/syllabus/syllabus_screen.dart';
import 'feature/vault/capture/camera_permission_memory.dart';
import 'feature/vault/capture/capture_flow.dart';
import 'feature/vault/ui/vault_list_screen.dart';

Future<void> main() async {
  // Composition root. Platform plumbing (the SQLite file, documents dir and
  // backup file picker) sits behind conditional imports so this file itself
  // has no dart:io: `db_opener.dart` opens a native file or Drift's
  // WasmDatabase on web, and `backup_actions_platform.dart` wires native backup
  // or the web's typed unsupported actions.
  WidgetsFlutterBinding.ensureInitialized();
  await _startApp();
}

/// Opens the database and starts the UI, showing [StartupFailureApp] instead
/// of a dead launch when opening, migrating or seeding fails.
///
/// A corrupt or locked database, a failed migration or a missing web wasm
/// worker must stay recoverable: the failure screen offers a retry and keeps
/// the vault on disk (it never clears data), so the student is not forced to
/// wipe the app to get back in.
Future<void> _startApp() async {
  AppDatabase? openedDb;
  try {
    final opened = await openAppDatabase();
    final db = openedDb = opened.db;
    await EntitlementRepository(db).ensureSingleton(DateTime.now());

    final purchaseService = PurchaseService.forDatabase(db);

    // Backup actions are optional by design (the settings rows hide without
    // them): a path_provider failure must not make the app unlaunchable
    // (round 35 panel).
    SettingsBackupActions? backupActions;
    try {
      backupActions = await createPlatformBackupActions(db);
    } catch (_) {
      backupActions = null;
    }
    final container = AppContainer(
      db,
      purchaseService: purchaseService,
      backupActions: backupActions,
    );
    // Reminders are optional and can be slow (channel + tzdata): the payload
    // future is started now but awaited by the shell after the first frame,
    // like billing. A hung plugin is bounded inside the helper.
    final launchPayload = _launchReminderPayload(container);
    runApp(
      StudyCompanionApp(
        container: container,
        initialReminderPayload: launchPayload,
        storageStatus: opened.storage,
      ),
    );
    // Billing is a background concern: resolve the store once, after the app
    // is running, so a slow store lookup never delays the first frame.
    unawaited(purchaseService.init());
    // Housekeeping: captures abandoned by a quit editor or a killed process
    // are referenced by neither a card nor a resume draft - and a crashed
    // export leaves a full unencrypted backup copy in the cache.
    unawaited(_sweepAbandonedCaptures(db));
    unawaited(sweepStaleBackupDirs());
  } catch (error) {
    // Release a half-opened connection so Retry can reopen the same file
    // instead of hitting its own lock.
    final db = openedDb;
    if (db != null) {
      try {
        await db.close();
      } catch (_) {
        // A corrupt database may fail to close too; Retry reports the cause.
      }
    }
    runApp(
      StartupFailureApp(
        error: error,
        onRetry: _startApp,
        // Web storage cannot be quarantined; there the browser owns it.
        onReset: kIsWeb ? null : _quarantineAndRestart,
      ),
    );
  }
}

/// Registers the reminder plugin and reads the notification that launched the
/// app, bounded so a hung plugin cannot hang the shell.
///
/// Reminders are optional: any failure resolves to no payload.
Future<ReminderPayload?> _launchReminderPayload(AppContainer container) async {
  try {
    await container.initializeReminders().timeout(const Duration(seconds: 3));
    return await container.takeLaunchReminderPayload().timeout(
      const Duration(seconds: 3),
    );
  } catch (_) {
    return null;
  }
}

/// Moves an unopenable database aside and starts again on a fresh file.
///
/// The old data is kept on disk (nothing is deleted), so a backup can be
/// restored over the fresh database from Settings once the app starts.
Future<void> _quarantineAndRestart() async {
  await quarantineLocalDatabase();
  await _startApp();
}

/// Last-resort screen when the app cannot open its database.
///
/// It never offers to delete data: the vault file is the only copy. Retry
/// re-runs the same startup path, and the message points at the recoverable
/// causes (free space, a restart, or a backup restore from another build)
/// before any reset is considered in system settings.
class StartupFailureApp extends StatefulWidget {
  const StartupFailureApp({
    super.key,
    required this.error,
    required this.onRetry,
    this.onReset,
  });

  /// The startup error; shown as details, never swallowed.
  final Object error;

  /// Re-runs the startup path. On success it replaces this screen via runApp.
  final Future<void> Function() onRetry;

  /// Quarantines the unopenable database and starts fresh. Null on web.
  final Future<void> Function()? onReset;

  @override
  State<StartupFailureApp> createState() => _StartupFailureAppState();
}

class _StartupFailureAppState extends State<StartupFailureApp> {
  bool _retrying = false;

  Future<void> _confirmReset() async {
    final onReset = widget.onReset;
    if (onReset == null || _retrying) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start with a fresh database?'),
        content: const Text(
          'The database that cannot be opened is moved aside, not deleted, '
          'and the app starts empty. You can then import a backup from '
          'Settings -> Data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('startup-reset-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Start fresh'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _retrying = true);
    try {
      await onReset();
    } catch (error) {
      // A rename can fail (disk full, permissions): the button must not look
      // dead, and the failure is not an unhandled async error (round 37
      // panel).
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start fresh: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MaterialApp(
      title: 'Study Companion',
      debugShowCheckedModeBanner: false,
      theme: appLightTheme(),
      darkTheme: appDarkTheme(),
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Study Companion could not start',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    // The reset action (and backup import) exists only on
                    // native: on the web the honest remedy is clearing the
                    // site's data in the browser, so the copy says that
                    // instead of promising buttons that are not there
                    // (round 37 panel).
                    widget.onReset == null
                        ? 'Your saved data has not been deleted. Retry first. '
                              'If it keeps failing, check that the device has '
                              'free storage or restart the device. On the '
                              'web, clearing this site\'s data in the browser '
                              'settings removes the unopenable database '
                              '(other sites are not affected).'
                        : 'Your saved data has not been deleted. Retry first. '
                              'If it keeps failing, check that the device has '
                              'free storage or restart the device. Starting '
                              'fresh moves the unopenable database aside '
                              '(nothing is deleted) and lets you import a '
                              'backup from Settings -> Data afterwards.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      '${widget.error}',
                      key: const ValueKey('startup-error-details'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const ValueKey('startup-retry'),
                    onPressed: _retrying ? null : _retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(_retrying ? 'Retrying...' : 'Retry'),
                  ),
                  if (widget.onReset != null) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      key: const ValueKey('startup-reset'),
                      onPressed: _retrying ? null : _confirmReset,
                      child: const Text('Start fresh (keeps the old data)'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deletes capture images nothing references (best effort, never blocks).
Future<void> _sweepAbandonedCaptures(AppDatabase db) async {
  try {
    final cards = await (db.select(
      db.cards,
    )..where((t) => t.imagePath.isNotNull())).get();
    // The settings table is tiny; filtering here avoids a drift extension
    // import just for LIKE.
    final drafts = (await db.select(db.settings).get()).where(
      (row) => row.key.startsWith(draftSettingPrefix),
    );
    await sweepUnreferencedCaptures(
      referencedCapturePaths(
        cards.map((row) => row.imagePath),
        drafts.map((row) => row.valueJson),
      ),
    );
  } catch (_) {
    // Housekeeping must never affect startup.
  }
}

/// Manual composition root: the single database plus the repositories and
/// app-wide services the UI needs. Tests build the same container around an
/// in-memory database.
class AppContainer {
  AppContainer(
    this.db, {
    PurchaseService? purchaseService,
    this.backupActions,
    ReminderScheduler? reminderScheduler,
    BlockerApi? blockerClient,
  }) : cards = CardRepository(db),
       reviews = ReviewRepository(db, SettingsRepository(db)),
       attempts = AttemptRepository(db),
       settings = SettingsRepository(db),
       progress = ProgressRepository(db),
       questions = QuestionRepository(db),
       purchaseService = purchaseService ?? PurchaseService.forDatabase(db) {
    if (reminderScheduler != null) {
      reminders = reminderScheduler;
      _reminderNotifier = null;
    } else {
      final notifier = FlutterLocalNotificationsReminderNotifier(
        onTap: _handleReminderTap,
      );
      _reminderNotifier = notifier;
      reminders = ReminderScheduler(
        notifier: notifier,
        permissions: PermissionHandlerReminderPermissionService(
          canDeliver: notifier.notificationsDeliverable,
        ),
        dueCards: CardRepositoryDueCounter(cards),
      );
    }
    blocker = blockerClient ?? BlockerClient();
  }

  final AppDatabase db;
  final CardRepository cards;
  final ReviewRepository reviews;
  final AttemptRepository attempts;
  final SettingsRepository settings;
  final ProgressRepository progress;
  final QuestionRepository questions;

  /// Billing state machine, initialised once by [main].
  final PurchaseService purchaseService;

  /// Platform backup wiring; null disables the Settings Data buttons.
  final SettingsBackupActions? backupActions;

  /// Daily due-card reminder scheduling used by the Settings section.
  late final ReminderScheduler reminders;

  /// Android focus-blocker channel shared by the Focus screen.
  late final BlockerApi blocker;

  /// Kept so [main] can initialise the plugin and read the cold-start payload;
  /// null when a scheduler was injected (tests).
  late final FlutterLocalNotificationsReminderNotifier? _reminderNotifier;

  /// Set by the app shell so a notification tap can switch tabs.
  ReminderTapHandler? onReminderTap;

  void _handleReminderTap(ReminderPayload payload) {
    onReminderTap?.call(payload);
  }

  /// Registers the notification plugin and its tap handler.
  ///
  /// Only [main] calls this: widget tests inject a scheduler instead, so no
  /// platform channel is touched during a test.
  Future<void> initializeReminders() async {
    await _reminderNotifier?.initialize();
    // Renew at app start, not only when Settings mounts: the iOS rolling
    // window expires after 30 days and a force-stop kills the Android
    // alarm, so a healthy reminder would silently stop firing for a
    // student who never opens Settings (round 34 panel). checkOnly
    // derives the true outcome and never prompts.
    final saved = await ReminderSettingsStore(settings).load();
    if (saved.enabled != true) return;
    await reminders.scheduleDailyDueReminder(
      hour: saved.hour ?? ReminderScheduler.defaultHour,
      deniedBefore: saved.deniedBefore ?? false,
      checkOnly: true,
    );
  }

  /// Payload of the notification that cold-started the app, if any.
  Future<ReminderPayload?> takeLaunchReminderPayload() async {
    final notifier = _reminderNotifier;
    if (notifier == null) return null;
    return notifier.takeLaunchPayload();
  }

  /// Releases the app-wide services owned by this container.
  Future<void> dispose() async {
    blocker.dispose();
    await purchaseService.dispose();
  }
}

class StudyCompanionApp extends StatefulWidget {
  const StudyCompanionApp({
    super.key,
    required this.container,
    this.initialReminderPayload,
    this.storageStatus = const WebStorageStatus.native(),
    this.debugAdsConsent,
  });

  /// Test seam: replaces the UMP flow the ad banner would run (the real SDK
  /// never answers in a widget test). Production leaves it null.
  @visibleForTesting
  final Future<bool> Function(BuildContext context)? debugAdsConsent;

  final AppContainer container;

  /// Due-reminder notification that launched the app, resolved after the
  /// first frame (the reminder plugin must never delay startup).
  final Future<ReminderPayload?>? initialReminderPayload;

  /// Web storage backend/durability, surfaced by the launch banner when the
  /// browser cannot keep data safely (FEATURE_SET §5.2). Native defaults to
  /// [WebStorageStatus.native] so existing tests need no wiring.
  final WebStorageStatus storageStatus;

  @override
  State<StudyCompanionApp> createState() => _StudyCompanionAppState();
}

class _StudyCompanionAppState extends State<StudyCompanionApp> {
  /// The student's appearance choice; [ThemeMode.system] until the stored
  /// one loads (a read failure keeps the system default).
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    unawaited(_loadThemeMode());
  }

  Future<void> _loadThemeMode() async {
    try {
      final raw = await widget.container.settings.getJson(
        SettingsRepository.themeModeKey,
      );
      if (raw == null) return;
      // Stored as JSON text; older installs wrote the bare name.
      Object? decoded;
      try {
        decoded = jsonDecode(raw);
      } on FormatException {
        decoded = raw;
      }
      if (decoded is! String) return;
      ThemeMode? mode;
      for (final value in ThemeMode.values) {
        if (value.name == decoded) mode = value;
      }
      if (mode != null && mounted) setState(() => _themeMode = mode!);
    } catch (_) {
      // Keep the system default.
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    try {
      await widget.container.settings.setJson(
        SettingsRepository.themeModeKey,
        // JSON text: the backup importer drops settings rows that are not
        // valid JSON, so a bare name silently lost the choice on restore.
        jsonEncode(mode.name),
      );
    } catch (_) {
      // The choice still applies for this run.
    }
  }

  @override
  void dispose() {
    // The composition root owns the purchase service; release it with the app.
    unawaited(widget.container.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Companion',
      // The debug banner is a build-time ribbon, not product UI: it would
      // otherwise sit on top of the shell's own content in every debug
      // render and read as a defect.
      debugShowCheckedModeBanner: false,
      theme: appLightTheme(),
      darkTheme: appDarkTheme(),
      themeMode: _themeMode,
      home: _HomeShell(
        container: widget.container,
        initialReminderPayload: widget.initialReminderPayload,
        storageStatus: widget.storageStatus,
        debugAdsConsent: widget.debugAdsConsent,
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({
    required this.container,
    this.initialReminderPayload,
    required this.storageStatus,
    this.debugAdsConsent,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  /// Current appearance choice, shown in Settings; null callback hides the
  /// control (tests that do not care about theming).
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  final Future<bool> Function(BuildContext context)? debugAdsConsent;

  final AppContainer container;

  /// Due-reminder notification that launched the app, resolved after the
  /// first frame.
  final Future<ReminderPayload?>? initialReminderPayload;

  /// Web storage honesty state for the launch banner.
  final WebStorageStatus storageStatus;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  static const int _dashboardIndex = 0;
  static const int _vaultIndex = 1;
  static const int _reviewIndex = 2;
  static const int _syllabusIndex = 3;
  static const int _settingsIndex = 4;
  static const int _tabCount = 5;

  /// The shell destinations, shared by the bottom bar and the wide rail.
  static const List<({IconData icon, IconData selectedIcon, String label})>
  _destinations = <({IconData icon, IconData selectedIcon, String label})>[
    (
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    (icon: Icons.inbox_outlined, selectedIcon: Icons.inbox, label: 'Vault'),
    (icon: Icons.school_outlined, selectedIcon: Icons.school, label: 'Review'),
    (
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      label: 'Syllabus',
    ),
    (
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: 'Settings',
    ),
  ];

  int _index = _vaultIndex;
  bool _storageBannerDismissed = false;

  /// Lets the dashboard's Add-mistake action open the Vault's add sheet.
  final GlobalKey<VaultListScreenState> _vaultKey =
      GlobalKey<VaultListScreenState>();

  @override
  void initState() {
    super.initState();
    // Warm notification taps arrive through the container's notifier.
    widget.container.onReminderTap = _handleReminderTap;
    // Cold start: the notification that launched the app opens Review. The
    // payload resolves after the first frame (the reminder plugin is not on
    // the startup path), so it arrives as a future.
    widget.initialReminderPayload?.then((payload) {
      if (!mounted || payload == null) return;
      if (payload.type != ReminderPayload.dueReminderType) return;
      // No popUntil here: this is not a tap made now, so an attempt the
      // student already opened must not be dismissed under them.
      _select(_reviewIndex);
    });
  }

  @override
  void dispose() {
    widget.container.onReminderTap = null;
    super.dispose();
  }

  /// A lesson's Practice action: the practice run starts filtered to that
  /// chapter, with the chip dismissible.
  void _openChapterPractice(String chapterId, String title) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => PracticeScreen(
          questions: widget.container.questions,
          settings: widget.container.settings,
          initialChapter: chapterId,
          initialChapterTitle: title,
        ),
      ),
    );
  }

  void _handleReminderTap(ReminderPayload payload) {
    if (!mounted) return;
    if (payload.type != ReminderPayload.dueReminderType) return;
    // A pushed route (Focus, OMR, Practice) sits above the shell: pop back
    // to it first, or the tab switch is invisible.
    Navigator.of(context).popUntil((route) => route.isFirst);
    _select(_reviewIndex);
  }

  bool _isAdSurface(int index) =>
      index == _dashboardIndex || index == _vaultIndex;

  void _select(int index) {
    if (index == _index) return;
    // Ads gather their UMP consent themselves (StudyAdBanner), after the
    // gates that decide whether an ad can load at all - warming it from the
    // shell ran the UMP flow even when monetization is disabled and left a
    // pending timeout in tests (round 33 panel).
    setState(() => _index = index);
  }

  /// One screen per tab. Called lazily by [_KeepAliveTabs] and cached by it,
  /// so building a screen here never happens for a tab never visited.
  Widget _screenFor(int index) {
    final container = widget.container;
    return switch (index) {
      _dashboardIndex => DashboardScreen(
        cards: container.cards,
        progress: container.progress,
        reviews: container.reviews,
        attempts: container.attempts,
        settings: container.settings,
        questions: container.questions,
        blocker: container.blocker,
        onStartReview: () => _select(_reviewIndex),
        onAddMistake: () {
          _select(_vaultIndex);
          // The Vault may not be built yet (lazy keep-alive tabs): open the
          // sheet after the frame that mounts it (round 35 panel).
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _vaultKey.currentState?.openAddMenu();
          });
        },
        onOpenSyllabus: () => _select(_syllabusIndex),
      ),
      _vaultIndex => VaultListScreen(
        key: _vaultKey,
        cards: container.cards,
        settings: container.settings,
        captureFlow: (context) => showCaptureFlow(
          context,
          cameraMemory: CameraPermissionMemory(container.settings),
        ),
      ),
      _reviewIndex => ReviewScreen(
        cards: container.cards,
        reviews: container.reviews,
        settings: container.settings,
        masteryLoader: container.questions.masteryByTopic,
      ),
      _settingsIndex => SettingsScreen(
        purchaseService: container.purchaseService,
        storageStatus: widget.storageStatus,
        backupActions: container.backupActions,
        reminderScheduler: container.reminders,
        settingsRepository: container.settings,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        // The imported profile replaces every row: renew the reminder
        // schedule from it so the old profile's notifications stop
        // (round 34 panel). Disabling first drops every pending id, then the
        // startup renewal re-schedules only what the imported settings ask
        // for - checkOnly, never a prompt.
        onImported: () async {
          try {
            await container.reminders.disable();
            await container.initializeReminders();
          } catch (_) {
            // Reminders are optional; a plugin failure must not fail the
            // import, which already succeeded.
          }
          // A quarantined database copy IS the old data, and the import
          // dialog promises it is not kept: sweep it with the import.
          try {
            await clearQuarantinedDatabases();
          } catch (_) {
            // Best effort, like the erase path.
          }
        },
        // Cancel scheduled notifications and stop/wash the blocker first
        // (both outlive the rows), then wipe content; the entitlement anchor
        // survives by design (it is the install's grandfather record).
        onEraseAll: () async {
          // Best effort per platform step, then the wipe ALWAYS runs: the
          // blocker channel exists only on Android, and an unguarded call
          // aborted the whole erase on every other platform (round 23 panel).
          // Whatever could not be cleared is reported instead of a flat
          // success message (round 30 panel).
          final leftovers = <String>[];
          try {
            await container.reminders.disable();
          } catch (_) {
            leftovers.add('scheduled reminders could not be cancelled');
          }
          try {
            await container.blocker.clearBlockerData();
          } catch (_) {
            // No blocker on this platform (or a stale service): only a
            // leftover on Android, where the channel should exist.
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
              leftovers.add('focus-block settings could not be cleared');
            }
          }
          final walWarning = await eraseAllUserData(
            container.db,
            clearQuarantine: clearQuarantinedDatabases,
          );
          // The WAL can keep pre-delete frames when a reader held it open:
          // do not claim a complete wipe then.
          if (walWarning != null) leftovers.add(walWarning);
          // The SDK keeps its own consent record outside the database; the
          // dialog promises every setting is removed (round 35 panel). The
          // wipe already succeeded: a consent failure is a leftover to
          // report, not an erase failure.
          if (!await resetAdsConsent()) {
            leftovers.add('the ad consent record could not be cleared');
          }
          return leftovers.isEmpty ? null : leftovers.join(' and ');
        },
      ),
      _ => SyllabusScreen(
        progress: container.progress,
        onPracticeChapter: _openChapterPractice,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // The web preview has no backup export, so a warning that the browser
    // may clear this data must not be dismissible for ANY non-durable
    // backend (R1-5): dismissing it would leave nothing on screen while the
    // data is still one cache-clear away. In-memory already could not be
    // dismissed (round 27 panel). Once export exists, best-effort backends
    // can become dismissible again.
    final canDismissStorageWarning = widget.storageStatus.isDurable;
    final showStorageWarning =
        widget.storageStatus.needsExportPrompt &&
        (!canDismissStorageWarning || !_storageBannerDismissed);

    // G2: tab content still animates between destinations, but each tab is
    // built once and kept mounted: the previous AnimatedSwitcher disposed the
    // outgoing tab's State, losing a review sitting, Vault search text and
    // scroll offsets on every switch (round 34 panel).
    final animatedContent = _KeepAliveTabs(
      index: _index,
      count: _tabCount,
      builder: _screenFor,
    );

    final content = Column(
      children: [
        if (showStorageWarning)
          _StorageWarningBanner(
            status: widget.storageStatus,
            onOpenSettings: () => _select(_settingsIndex),
            onDismiss: canDismissStorageWarning
                ? () => setState(() => _storageBannerDismissed = true)
                : null,
          ),
        Expanded(
          child: Column(
            children: [
              Expanded(child: animatedContent),
              // One banner, mounted for the shell's lifetime: only its
              // visibility flips. Removing it on non-ad tabs disposed the
              // State and discarded the loaded ad, re-initialising the SDK
              // on every return (round 37 panel); building it above the
              // keep-alive stack also rebuilt every tab's State on an
              // ad/non-ad switch (round 36 panel).
              StudyAdBanner(
                visible: _isAdSurface(_index),
                debugConsent: widget.debugAdsConsent,
              ),
            ],
          ),
        ),
      ],
    );
    // A tablet or a desktop window is not a stretched phone: above this
    // width the destinations move to a side rail and the content keeps its
    // reading width instead of spanning 1280 px.
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      // Home-surface banner only. StudyAdBanner renders nothing off Android
      // or without consent, and never overlays content.
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  key: const ValueKey('shell-rail'),
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final tab in _destinations)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 2, thickness: 2),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: content,
                    ),
                  ),
                ),
              ],
            )
          : content,
      // The bar is the most elevated surface but has the weakest fill
      // boundary: #F4F1F9 is 1.31:1 on the light page (1.08 on a sheet) and in
      // dark it is the page itself (1.00). The fill cannot carry the edge in
      // light: even pure white is only 1.46 against the #D9D3E4 page, so 3:1
      // is impossible without inverting the bar (dark fill, light labels).
      // NavigationBarThemeData has no border field, so the shell paints the
      // top rule on the divider token (#676474 light / #898A92 dark): 3.94
      // light page / 5.15 light bar / 5.58 dark page. Rounds 32-34 shipped it
      // at 1 px; a critic still read the 1.31 fill as the boundary, and every
      // other boundary in this theme is 2 px (card, chip, button, input)
      // because a 1 px row can split at a fractional offset. 2 px keeps the
      // same token and contrast, doubles the painted edge and matches the
      // boundary family; the bar stays 80 px, so the shell footer is 82.
      bottomNavigationBar: wide
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 2, thickness: 2),
                NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final tab in _destinations)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: tab.label,
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Launch banner for unsafe or non-durable web storage (FEATURE_SET §5.2).
///
/// It states the Drift backend and the browser's persistence answer. The web
/// preview has no backup export, so it points at Settings for the storage
/// details instead of promising an export it cannot perform, and it never
/// claims persistence that the browser did not grant.
class _StorageWarningBanner extends StatelessWidget {
  const _StorageWarningBanner({
    required this.status,
    required this.onOpenSettings,
    required this.onDismiss,
  });

  final WebStorageStatus status;
  final VoidCallback onOpenSettings;

  /// Null when the warning must stay on screen (in-memory storage).
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.errorContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_outlined,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.bannerTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.bannerBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Storage: ${status.backendLabel} · '
                      'persistent: ${status.persistenceLabel}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    if (status.missingFeatures.isNotEmpty)
                      // Collected from Drift but never shown: the student
                      // (and a support report) needs to know the browser
                      // lacks the pieces the app relies on (round 35 panel).
                      Text(
                        'Missing browser support: '
                        '${status.missingFeatures.join(', ')}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: onOpenSettings,
                          // The banner is the error container, and the dark
                          // text-button ink is #DCE1FF: 1.31:1 on #FFB4AB.
                          // Route both actions to the container's own
                          // on-colour (7.72 dark / 7.24 light).
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.onErrorContainer,
                          ),
                          child: const Text('Storage settings'),
                        ),
                        if (onDismiss case final dismiss?)
                          TextButton(
                            onPressed: dismiss,
                            style: TextButton.styleFrom(
                              foregroundColor: scheme.onErrorContainer,
                            ),
                            child: const Text('Dismiss'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lazily-built keep-alive tab stack with a fade-through transition.
///
/// A tab is built on its first visit and then kept mounted ([IndexedStack]),
/// so its State - review position, search text, scroll offsets - survives a
/// switch. The incoming tab fades in with the shared swap tokens; the
/// outgoing one disappears immediately (a true cross-fade needs both visible,
/// and keeping both alive is exactly what duplicated the state). Reduce
/// motion collapses the fade to [MotionTokens.reduced].
class _KeepAliveTabs extends StatefulWidget {
  const _KeepAliveTabs({
    required this.index,
    required this.count,
    required this.builder,
  });

  final int index;
  final int count;
  final Widget Function(int index) builder;

  @override
  State<_KeepAliveTabs> createState() => _KeepAliveTabsState();
}

class _KeepAliveTabsState extends State<_KeepAliveTabs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: MotionTokens.swapIn,
    value: 1,
  );
  final Set<int> _built = <int>{};

  @override
  void didUpdateWidget(_KeepAliveTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _fade.duration = MotionTokens.durationOf(context, MotionTokens.swapIn);
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _built.add(widget.index);
    return FadeTransition(
      key: const ValueKey('shell-content-fade'),
      opacity: CurvedAnimation(parent: _fade, curve: MotionTokens.swapInCurve),
      child: IndexedStack(
        index: widget.index,
        children: [
          for (var i = 0; i < widget.count; i++)
            if (!_built.contains(i))
              const SizedBox.shrink()
            else
              // A hidden tab keeps its state but must not keep ticking or
              // listening: TickerMode stops animations, TabVisibility lets
              // the screen pause its own timers and stream subscriptions.
              TickerMode(
                enabled: i == widget.index,
                child: TabVisibility(
                  visible: i == widget.index,
                  child: widget.builder(i),
                ),
              ),
        ],
      ),
    );
  }
}
