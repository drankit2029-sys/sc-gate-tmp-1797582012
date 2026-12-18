/// Settings: About, Monetization, Privacy and Data.
///
/// Entry point: the fifth shell destination in `main.dart` (a bottom
/// navigation tab rather than a Dashboard AppBar action, so the Dashboard
/// stays owned by its own feature and Settings is reachable from everywhere).
///
/// This screen deliberately imports no dart:io: the native backup work sits
/// behind [SettingsBackupActions] (see `backup_io.dart`) and is disabled on
/// web, where file paths do not exist.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../revision/revision_model_store.dart';
import '../../data/db/web_storage_status.dart';
import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../monetization/consent.dart';
import '../monetization/purchase_service.dart';
import '../privacy/privacy_policy.dart';
import '../reminders/reminder_scheduler.dart';
import '../reminders/reminder_settings_section.dart';
import '../../data/backup/backup_actions.dart';

/// App version shown in About.
///
/// Manually kept in sync with `pubspec.yaml` (`version: 1.0.0+1`). Reading it
/// at runtime would need `package_info_plus`, which is not a dependency.
const String kAppVersion = '1.0.0';

/// Price shown until the Play Console product exists.
///
/// The SKU is built but disabled in v1.0 pending the dated O2 trigger
/// (FEATURE_SET §9-O2); the real price comes from the store once it is live.
const String kPremiumPricePlaceholder =
    'Price shown in the Play Store at checkout.';

/// Settings surface for the whole app.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.purchaseService,
    this.backupActions,
    this.reminderScheduler,
    this.settingsRepository,
    this.onEraseAll,
    this.onImported,
    this.appVersion = kAppVersion,
    this.debugIsWeb,
    this.storageStatus,
    this.themeMode,
    this.onThemeModeChanged,
  });

  /// Billing state and actions.
  final PurchaseController purchaseService;

  /// Backup wiring; null disables the Data buttons (tests, web).
  final SettingsBackupActions? backupActions;

  /// Due-card reminder controls; null hides the Reminders section (tests).
  final ReminderScheduler? reminderScheduler;

  /// Optional persistence for the reminder preferences. Null keeps the
  /// reminder section ephemeral (tests); the app passes its repository.
  final SettingsRepository? settingsRepository;

  /// Wipes all user content (database rows, captures, drafts) and cancels
  /// scheduled reminders. Returns a warning when part of the erase could
  /// not run (e.g. scheduled notifications survived), or null when it was
  /// complete. Null callback hides the erase row (tests, web).
  final Future<String?> Function()? onEraseAll;

  /// Runs after a successful backup import: the imported profile replaces
  /// every row, so system state scheduled from the old one (reminder
  /// notifications) is rebuilt from it. Null in tests and on web.
  final Future<void> Function()? onImported;

  /// Version string for About.
  final String appVersion;

  /// Browser storage state; null hides the storage row (native, tests).
  final WebStorageStatus? storageStatus;

  /// Current appearance choice; null hides the Appearance section (tests).
  final ThemeMode? themeMode;

  /// Persists and applies a new appearance choice.
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  /// Test seam: overrides [kIsWeb]. Production passes null.
  @visibleForTesting
  final bool? debugIsWeb;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Subscribed once: `PurchaseService.state` returns a fresh stream per call.
  late final Stream<PurchaseState> _purchaseStates =
      widget.purchaseService.state;
  bool _backupBusy = false;

  /// Bumped when an import replaced the profile, so profile-bound widgets
  /// rebuild from the imported rows.
  int _profileGeneration = 0;

  /// Label of the operation in flight (export vs import).
  String _backupBusyLabel = 'Backing up…';

  /// Preference key for the last successful backup timestamp.
  static const String _lastBackupKey = 'ux.lastBackupAt';

  DateTime? _lastBackupAt;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLastBackup());
  }

  Future<void> _loadLastBackup() async {
    final repository = widget.settingsRepository;
    if (repository == null) return;
    try {
      final raw = await repository.getJson(_lastBackupKey);
      // Written JSON-encoded (the settings contract); installs before that
      // kept the bare ISO string, so both are read.
      String? text = raw;
      if (raw != null) {
        try {
          final decoded = jsonDecode(raw);
          text = decoded is String ? decoded : null;
        } on FormatException {
          text = raw;
        }
      }
      final parsed = text == null ? null : DateTime.tryParse(text);
      if (!mounted || parsed == null) return;
      setState(() => _lastBackupAt = parsed);
    } catch (_) {
      // A missing or broken preference must never block Settings.
    }
  }

  Future<void> _recordBackup() async {
    final now = DateTime.now();
    if (mounted) setState(() => _lastBackupAt = now);
    final repository = widget.settingsRepository;
    if (repository == null) return;
    try {
      await repository.setJson(
        _lastBackupKey,
        jsonEncode(now.toIso8601String()),
      );
    } catch (_) {
      // Best effort: the backup itself already succeeded.
    }
  }

  static String _formatBackup(DateTime when) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${when.year}-${two(when.month)}-${two(when.day)} '
        '${two(when.hour)}:${two(when.minute)}';
  }

  bool get _isWeb => widget.debugIsWeb ?? kIsWeb;

  /// Honest Data-section copy: web backup is not implemented, so the web build
  /// must not promise an export or import it cannot perform.
  String get _exportBackupSubtitle => _isWeb
      ? 'Unavailable on web: use a phone or desktop build.'
      : 'Write a zip of your database and images to a folder you choose.';

  String get _importBackupSubtitle => _isWeb
      ? 'Unavailable on web: use a phone or desktop build.'
      : 'Replace this device\'s data from a backup zip.';

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs one backup action; returns whether it produced a result (a null
  /// message means the student cancelled).
  ///
  /// [recordBackup] is false for imports: "Last backup" is the age of the
  /// student's last EXPORT, and a restore is not one (round 34 panel).
  Future<bool> _runBackup(
    Future<String?> Function() action,
    String failurePrefix, {
    String busyLabel = 'Backing up…',
    bool recordBackup = true,
  }) async {
    if (_backupBusy) return false;
    setState(() {
      _backupBusy = true;
      _backupBusyLabel = busyLabel;
    });
    try {
      final message = await action();
      if (!mounted) return false;
      if (message != null) {
        _showMessage(message);
        if (recordBackup) await _recordBackup();
        return true;
      }
      return false;
    } catch (error) {
      if (!mounted) return false;
      _showMessage('$failurePrefix: $error');
      return false;
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _exportBackup() async {
    final actions = widget.backupActions;
    if (actions == null) return;
    // The zip is plain: say what leaves the device before the picker opens
    // (round 35 panel).
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export backup?'),
        content: const Text(
          'The zip is not encrypted and contains your cards, attempts and '
          'photos (any photo already missing on this device is reported '
          'after the export). Your install record (used for the v1.0 '
          'cohort) is not included. Store it somewhere you trust.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings-export-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Export'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runBackup(actions.exportBackup, 'Export failed');
  }

  Future<void> _importBackup() async {
    final actions = widget.backupActions;
    if (actions == null) return;

    String? path;
    try {
      path = await actions.pickBackupFile();
    } catch (error) {
      if (mounted) _showMessage('Could not open the file picker: $error');
      return;
    }
    if (!mounted || path == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Import backup?'),
        content: const Text(
          'This replaces all study data on this device with the selected '
          'backup. Your current data is not kept, so export it first if you '
          'are unsure.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings-import-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      await actions.cleanupPickedBackup?.call(path);
      return;
    }
    if (!mounted) {
      await actions.cleanupPickedBackup?.call(path);
      return;
    }

    final file = path;
    final imported = await _runBackup(
      () => actions.importBackup(file),
      'Import failed',
      busyLabel: 'Importing…',
      recordBackup: false,
    );
    // Renew the reminder schedule from the imported settings - the old
    // profile's notifications would otherwise keep firing (round 34 panel).
    if (imported) {
      await widget.onImported?.call();
      if (mounted) {
        setState(() => _profileGeneration++);
        // The imported profile brings its own backup timestamp (or none):
        // the caption must not keep showing the pre-import one.
        await _loadLastBackup();
      }
    }
  }

  Future<void> _confirmEraseAll() async {
    final erase = widget.onEraseAll;
    if (erase == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all my data?'),
        content: const Text(
          'This removes every mistake, review, attempt, syllabus tick and '
          'setting from this device, including saved photos, and stops any '
          'focus block. Your install record (used for the v1.0 cohort) is '
          'kept. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings-erase-all-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _backupBusy) return;
    setState(() {
      _backupBusy = true;
      _backupBusyLabel = 'Deleting…';
    });
    String? warning;
    try {
      warning = await erase();
    } catch (error) {
      // A failed wipe must say so - it used to be silent (round 23 panel).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete everything: $error')),
      );
      return;
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
    if (!mounted) return;
    setState(() {
      // The wipe removed what these tiles display: reload the keyed
      // sections instead of letting a stale control write a deleted value
      // back into the empty database (round 36 panel).
      _profileGeneration++;
      _lastBackupAt = null;
    });
    // A partial erase must not claim success (round 30 panel).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          warning == null
              ? 'All study data deleted from this device'
              : 'Study data deleted, but $warning.',
        ),
      ),
    );
  }

  Future<void> _showPrivacy() => showPrivacyPolicy(context);

  /// Opens the UMP privacy options form and says what happened when it
  /// could not be shown (nothing to change here, or a failure).
  Future<void> _openAdPrivacyOptions() async {
    final shown = await showAdsPrivacyOptions();
    if (!mounted || shown) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Ad privacy options are not available right now. They appear once '
          'ad consent applies in your region.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backupEnabled =
        !_isWeb && !_backupBusy && widget.backupActions != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      // Round-42 re-check of the "bottom bar clipped at y890" report (PIL
      // exact counts, settings_light/dark): the last golden row still paints
      // the next card, not a bar laid out past the viewport - y890 is card fill
      // #FBFAFF 369 px (#3C3E46 dark), the 2 px card side #676474 4 px
      // (#9798A0 dark), 6 px of text AA (#46464F/#4A4A52 family, #EAE8F0
      // dark), and the 32 px page margin. The ListView starts at offset 0 and
      // the About/Monetization/Privacy/Reminders/Data sections are taller than
      // the 891 px viewport, so the viewport simply ends mid-list; the 24 px
      // bottom padding is part of the scroll extent, reached by scrolling, not
      // clipped by a missing pad. No layout change.
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          0,
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.listBottom,
        ),
        children: [
          const _SectionHeader('About'),
          // Single-row sections sit directly on the page; only multi-row
          // groups (monetization, reminders, data) keep a Card, so the card
          // plane no longer covers most of the screen.
          ListTile(
            key: const ValueKey('settings-about'),
            leading: const Icon(Icons.info_outline),
            title: const Text('Study Companion'),
            subtitle: Text('Version ${widget.appVersion}'),
          ),
          // Two divider roles, both correct (measured on the 411 golden):
          // * page-level (this one, y176/y466): x16-394, the page content box,
          //   because the ListView's 16 dp padding is its parent;
          // * in-card (Monetization/Reminders/Data, y297/y667/y852):
          //   x18-392, the card fill, because the 2 px card side is painted
          //   inside the card's x16-394 box.
          // The 2 px difference is the card side, not a second inset; a blind
          // report's "x16 vs x18 jitter" is this role split.
          const Divider(height: 1),
          // The whole section (header included) is hidden when billing is not
          // supported on this platform, so iOS/web never show dead
          // Unlock/Restore buttons.
          StreamBuilder<PurchaseState>(
            stream: _purchaseStates,
            initialData: widget.purchaseService.currentState,
            builder: (context, snapshot) {
              final state = snapshot.data ?? const PurchaseIdle();
              // Gate on the platform itself, not only on the service state:
              // the idle initial state would otherwise render dead store UI
              // on iOS before init() reports unsupported (round 27 panel).
              if (state is PurchaseUnsupported ||
                  defaultTargetPlatform != TargetPlatform.android) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SectionHeader('Monetization'),
                  Card(
                    child: _MonetizationSection(
                      state: state,
                      onUnlock: widget.purchaseService.buyUnlock,
                      onRestore: widget.purchaseService.restore,
                      onRetry: widget.purchaseService.init,
                    ),
                  ),
                ],
              );
            },
          ),
          const _SectionHeader('Privacy'),
          ListTile(
            key: const ValueKey('settings-privacy'),
            // Trailing affordances share the 16 px content rail with the
            // leading icon; M3's ListTile default end inset is 24, which put
            // the chevron icon box (not its glyph) on a second rail.
            //
            // Round-53 census (settings goldens, both themes): the chevron ink
            // is x363-370 dark / x364-370 light in a 24 px box ending at x378,
            // i.e. exactly 16 px from the x394 page edge - on the rail, same
            // right edge as the in-card controls. The "ends x370 / 40 from the
            // edge" reading is the glyph's own bearing (chevron_right's path is
            // ~8 px wide inside the 24 box), not an off-rail icon box. No
            // residual off-rail item.
            contentPadding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
            ),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            subtitle: const Text('Full policy in the app'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showPrivacy,
          ),
          const Divider(height: 1),
          if (widget.storageStatus case final status? when status.isWeb)
            ListTile(
              key: const ValueKey('settings-storage'),
              contentPadding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
              ),
              leading: Icon(
                status.isDurable
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
              ),
              title: const Text('Browser storage'),
              subtitle: Text(
                status.isDurable
                    ? '${status.backendLabel} - the browser promises to '
                          'keep this data.'
                    : '${status.backendLabel} - the browser may clear this '
                          'data at any time. Back up from a phone or '
                          'desktop build.',
              ),
            ),
          if (!_isWeb && defaultTargetPlatform == TargetPlatform.android)
            ListTile(
              key: const ValueKey('settings-ad-privacy'),
              contentPadding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
              ),
              leading: const Icon(Icons.ads_click),
              title: const Text('Ad privacy options'),
              subtitle: const Text('Review or change your ad consent choice.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openAdPrivacyOptions,
            ),
          if (widget.themeMode != null) ...[
            const _SectionHeader('Appearance'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
                child: SegmentedButton<ThemeMode>(
                  key: const ValueKey('settings-theme-mode'),
                  segments: const <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('Light'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                    ),
                  ],
                  selected: <ThemeMode>{widget.themeMode!},
                  onSelectionChanged: (selection) =>
                      widget.onThemeModeChanged?.call(selection.single),
                ),
              ),
            ),
          ],
          if (widget.settingsRepository != null) ...[
            const _SectionHeader('Review'),
            Card(
              child: _RetentionTile(
                key: ValueKey('retention-gen-$_profileGeneration'),
                repository: widget.settingsRepository!,
              ),
            ),
            Card(
              child: _ModelOptOutTile(
                key: ValueKey('model-gen-$_profileGeneration'),
                repository: widget.settingsRepository!,
              ),
            ),
          ],
          if (widget.reminderScheduler != null &&
              widget.reminderScheduler!.isSupported) ...[
            const _SectionHeader('Reminders'),
            // No ads here: the reminder section only owns notification
            // controls (it imports no monetization code).
            ReminderSettingsSection(
              // Recreated after an import: the imported profile replaces
              // every row, and the section must not keep the old profile's
              // enabled/hour state in memory (round 34 panel).
              key: ValueKey('reminders-gen-$_profileGeneration'),
              scheduler: widget.reminderScheduler!,
              settingsRepository: widget.settingsRepository,
            ),
          ],
          const _SectionHeader('Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings-export'),
                  leading: const Icon(Icons.upload_file_outlined),
                  title: const Text('Export backup'),
                  subtitle: Text(_exportBackupSubtitle),
                  enabled: backupEnabled,
                  onTap: _exportBackup,
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('settings-import'),
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Import backup'),
                  subtitle: Text(_importBackupSubtitle),
                  enabled: backupEnabled,
                  onTap: _importBackup,
                ),
                if (_isWeb)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Backup export/import is not available in the web '
                        'build.',
                      ),
                    ),
                  ),
                if (widget.onEraseAll != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    key: const ValueKey('settings-erase-all'),
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(
                      'Delete all my data',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    subtitle: const Text(
                      'Removes every mistake, review, attempt, syllabus tick '
                      'and setting, including saved photos.',
                    ),
                    // An import still writing rows after the wipe would
                    // silently resurrect them: one operation at a time.
                    enabled: !_backupBusy,
                    onTap: _backupBusy ? null : _confirmEraseAll,
                  ),
                ],
              ],
            ),
          ),
          // Inline backup state: progress while a backup runs, otherwise the
          // last successful backup (persisted across launches when a
          // SettingsRepository is supplied).
          Padding(
            padding: const EdgeInsets.only(top: FeatureMetrics.controlGap),
            child: AnimatedSwitcher(
              duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
              switchInCurve: MotionTokens.swapInCurve,
              switchOutCurve: MotionTokens.swapOutCurve,
              // AnimatedSwitcher centres its children by default, which put
              // the backup caption at x123 (centred on 205) while every other
              // settings string sits on the x16/32/72 rails. Top-start keeps
              // the caption on the rail; the busy Column still stretches
              // because its progress bar takes the full width.
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: AlignmentDirectional.topStart,
                children: [...previousChildren, ?currentChild],
              ),
              child: _backupBusy
                  ? Column(
                      key: const ValueKey('settings-backup-progress'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LinearProgressIndicator(),
                        const SizedBox(height: FeatureMetrics.controlGap),
                        Text(_backupBusyLabel),
                      ],
                    )
                  : Text(
                      _lastBackupAt == null
                          ? 'No backup yet on this device.'
                          : 'Last backup: ${_formatBackup(_lastBackupAt!)}',
                      key: const ValueKey('settings-last-backup'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Monetization card body: state line, v1.0 note and the store actions.
class _MonetizationSection extends StatelessWidget {
  const _MonetizationSection({
    required this.state,
    required this.onUnlock,
    required this.onRestore,
    required this.onRetry,
  });

  final PurchaseState state;
  final Future<void> Function() onUnlock;
  final Future<void> Function() onRestore;

  /// Re-runs the store handshake after a transient failure.
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Local copy so the sealed-class cases promote without casts.
    final current = state;
    if (current is PurchaseUnsupported) return const SizedBox.shrink();
    final Widget status;
    var showUnlock = false;
    var showRestore = false;
    var showRetry = false;

    if (current is PurchaseOwned) {
      // Restore stays reachable while owned so a refunded/revoked purchase
      // can actually be reconciled (the service queries the store even when
      // the local grant exists) - round 27 panel.
      showRestore = true;
      status = const ListTile(
        key: ValueKey('settings-monetization-owned'),
        leading: Icon(Icons.verified_outlined),
        title: Text('Support purchased'),
        subtitle: Text('Thank you for supporting Study Companion.'),
      );
    } else if (current is PurchaseAvailable) {
      showUnlock = true;
      showRestore = true;
      status = ListTile(
        key: const ValueKey('settings-monetization-available'),
        leading: const Icon(Icons.lock_open_outlined),
        // Named for what it is in v1.0: with no premium extras shipped, an
        // "Unlock" title contradicted the card's own caption (round 34
        // panel, shard 8).
        title: const Text('Support Study Companion'),
        // The store's localised price once it has answered; the placeholder
        // only while the query is pending or unavailable.
        subtitle: Text(current.price ?? kPremiumPricePlaceholder),
      );
    } else if (current is PurchasePending) {
      status = const ListTile(
        key: ValueKey('settings-monetization-pending'),
        leading: Icon(Icons.hourglass_bottom),
        title: Text('Payment pending'),
        subtitle: Text(
          'Your payment is not confirmed yet. Once it is, Premium '
          'unlocks automatically - you can close the app meanwhile.',
        ),
      );
    } else if (current is PurchasePurchasing) {
      status = const ListTile(
        key: ValueKey('settings-monetization-purchasing'),
        leading: _ProgressIcon(),
        title: Text('Completing purchase…'),
      );
    } else if (current is PurchaseRestoring) {
      status = const ListTile(
        key: ValueKey('settings-monetization-restoring'),
        leading: _ProgressIcon(),
        title: Text('Restoring purchase…'),
      );
    } else if (current is PurchaseLoading) {
      status = const ListTile(
        key: ValueKey('settings-monetization-loading'),
        leading: _ProgressIcon(),
        title: Text('Checking the store…'),
      );
    } else if (current is PurchaseError) {
      showRestore = true;
      showRetry = true;
      status = ListTile(
        key: const ValueKey('settings-monetization-error'),
        leading: const Icon(Icons.error_outline),
        title: const Text('Store unavailable'),
        subtitle: Text(current.message),
      );
    } else {
      status = const ListTile(
        key: ValueKey('settings-monetization-idle'),
        leading: Icon(Icons.storefront_outlined),
        title: Text('Store not checked yet'),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The store state can arrive from the platform at any time; fade
        // between rows instead of swapping them instantly.
        AnimatedSwitcher(
          duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
          switchInCurve: MotionTokens.swapInCurve,
          switchOutCurve: MotionTokens.swapOutCurve,
          child: KeyedSubtree(
            key: ValueKey(current.runtimeType),
            child: status,
          ),
        ),
        // Group the status row apart from the explanatory note and actions.
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Premium extras are not shipped in v1.0. The purchase is a '
            'thank-you and does not unlock anything extra yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (showUnlock || showRestore || showRetry)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (showUnlock)
                  FilledButton(
                    key: const ValueKey('settings-unlock'),
                    onPressed: onUnlock,
                    child: const Text('Support the app'),
                  ),
                if (showRestore)
                  TextButton(
                    key: const ValueKey('settings-restore'),
                    onPressed: onRestore,
                    child: const Text('Restore purchase'),
                  ),
                if (showRetry)
                  TextButton(
                    key: const ValueKey('settings-retry'),
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ProgressIcon extends StatelessWidget {
  const _ProgressIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Page rail, not the row-content rail: 0 inside the ListView's 16 dp
      // padding puts the header BOX at x16.
      //
      // Round-58 census (settings golden, 411x891): header ink starts x18
      // (box 16) for About, Privacy, Reminders and Data, while a ListTile's
      // leading icon box is x32 and its title ink x74. The split is
      // deliberate: x16 is the container rail (card outer box, page rules and
      // this header - a header labels a whole section, not a card's
      // interior), x32 is the row-content rail inside it. The dashboard's
      // 'Quick actions' header sits on the same x16 rail above its 16-rail
      // action column; the syllabus subject header at x32 is a group label
      // inside a list of cards, a different role.
      padding: const EdgeInsets.fromLTRB(
        0,
        FeatureMetrics.pageGap,
        0,
        FeatureMetrics.controlGap,
      ),
      child: Semantics(
        header: true,
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

/// Desired-retention control (FEATURE_SET §2 row 2).
///
/// FSRS trades workload against recall: a higher target keeps more cards due.
/// The repository clamps, so an out-of-range value can never be stored.
/// Opt-out for the on-device lapse model that personalises the revision
/// planner order. Off falls back to the plain FSRS forgetting curve.
class _ModelOptOutTile extends StatefulWidget {
  const _ModelOptOutTile({super.key, required this.repository});

  final SettingsRepository repository;

  @override
  State<_ModelOptOutTile> createState() => _ModelOptOutTileState();
}

class _ModelOptOutTileState extends State<_ModelOptOutTile> {
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final enabled = await revisionModelEnabled(widget.repository);
      if (!mounted) return;
      setState(() => _enabled = enabled);
    } catch (_) {
      // A settings read failure must not break the screen.
    }
  }

  Future<void> _save(bool value) async {
    setState(() => _enabled = value);
    try {
      await widget.repository.setJson(
        revisionModelEnabledKey,
        jsonEncode(value),
      );
    } catch (_) {
      // Best effort: the switch keeps the shown value.
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    return SwitchListTile(
      key: const ValueKey('settings-revision-model'),
      title: const Text('Personalised revision order'),
      subtitle: const Text(
        'Ranks the plan by your own lapse pattern, learned on this device. '
        'Off falls back to the FSRS forgetting curve.',
      ),
      value: enabled ?? true,
      onChanged: enabled == null ? null : _save,
    );
  }
}

class _RetentionTile extends StatefulWidget {
  const _RetentionTile({super.key, required this.repository});

  final SettingsRepository repository;

  @override
  State<_RetentionTile> createState() => _RetentionTileState();
}

class _RetentionTileState extends State<_RetentionTile> {
  double? _value;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final value = await widget.repository.getDesiredRetention();
      if (!mounted) return;
      setState(() => _value = value);
    } catch (_) {
      // A settings read failure must not break the screen.
    }
  }

  Future<void> _save(double value) async {
    setState(() => _saving = true);
    try {
      await widget.repository.setDesiredRetention(value);
    } catch (_) {
      // Best effort: the slider keeps the shown value.
    }
    if (!mounted) return;
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final value = _value;
    if (value == null) {
      return const ListTile(
        key: ValueKey('settings-retention-loading'),
        leading: Icon(Icons.tune),
        title: Text('Desired retention'),
        subtitle: Text('Loading…'),
      );
    }
    final percent = (value * 100).round();
    return Column(
      key: const ValueKey('settings-retention'),
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.tune),
          title: Text('Desired retention: $percent%'),
          subtitle: const Text(
            'How likely you want to remember a card when it comes back. '
            'Higher means more reviews, lower means fewer.',
          ),
          trailing: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
        Slider(
          key: const ValueKey('settings-retention-slider'),
          value: value,
          min: SettingsRepository.minDesiredRetention,
          max: SettingsRepository.maxDesiredRetention,
          divisions: 10,
          label: '$percent%',
          onChanged: (next) => setState(() => _value = next),
          onChangeEnd: _save,
        ),
      ],
    );
  }
}
