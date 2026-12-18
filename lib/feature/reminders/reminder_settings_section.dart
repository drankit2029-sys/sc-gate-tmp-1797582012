/// Settings section for due-card reminders.
///
/// Mounted by the Settings screen once the orchestrator wires it. It owns only
/// the reminder controls: an enable toggle, an hour picker and the permission
/// status row. It imports no ads or monetization code, and it never navigates
/// on a notification tap (that stays with the app shell).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/repositories/study_repository.dart';
import '../common/feature_metrics.dart';
import 'reminder_scheduler.dart';
import 'reminder_settings_store.dart';

/// Reminder controls for the Settings screen.
///
/// [initialOutcome] lets the caller restore the last known state; when null the
/// section starts with no status row until the toggle is used. When
/// [settingsRepository] is supplied the section also restores and persists the
/// toggle, hour and "denied before" flag across rebuilds and app restarts;
/// without it the section stays ephemeral (existing tests keep working).
class ReminderSettingsSection extends StatefulWidget {
  const ReminderSettingsSection({
    super.key,
    required this.scheduler,
    this.settingsRepository,
    this.initialEnabled = false,
    this.initialHour = ReminderScheduler.defaultHour,
    this.initialOutcome,
    this.onChanged,
  });

  final ReminderScheduler scheduler;

  /// Optional persistence for the reminder preferences.
  final SettingsRepository? settingsRepository;

  final bool initialEnabled;
  final int initialHour;
  final ScheduleOutcome? initialOutcome;

  /// Called after every successful state change so the caller can persist it.
  final void Function(bool enabled, int hour)? onChanged;

  @override
  State<ReminderSettingsSection> createState() =>
      _ReminderSettingsSectionState();
}

class _ReminderSettingsSectionState extends State<ReminderSettingsSection>
    with WidgetsBindingObserver {
  late bool _enabled = widget.initialEnabled;
  late int _hour = _clampHour(widget.initialHour);
  late ScheduleOutcome? _outcome = widget.initialOutcome;
  bool _deniedBefore = false;

  /// The student changed something while [_restore] was reading the disk.
  bool _interacted = false;
  bool _busy = false;
  late final ReminderSettingsStore? _store = widget.settingsRepository == null
      ? null
      : ReminderSettingsStore(widget.settingsRepository!);

  static int _clampHour(int hour) => hour < 0 ? 0 : (hour > 23 ? 23 : hour);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_restore());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning from the system notification screen or Settings: re-check
    // before scheduling, so a permission granted meanwhile is observed
    // instead of rescheduling against stale state.
    if (state == AppLifecycleState.resumed) unawaited(_recheckAfterResume());
  }

  Future<void> _restore() async {
    final store = _store;
    if (store == null) return;
    try {
      final saved = await store.load();
      // Disk state must not overwrite newer in-memory intent: an interaction
      // that happened while the read was in flight wins (round 34 panel).
      if (!mounted || _interacted) return;
      setState(() {
        if (saved.enabled != null) {
          _enabled = saved.enabled!;
          // A restored "off" cannot still have a scheduled outcome.
          if (!_enabled) _outcome = null;
        }
        if (saved.hour != null) _hour = _clampHour(saved.hour!);
        if (saved.deniedBefore != null) _deniedBefore = saved.deniedBefore!;
      });
      // A restored "on" is not proof the grant still holds, and a healthy
      // reminder is never renewed otherwise (the iOS 30-day window expires,
      // a force-stop kills the Android alarm) - round 26 panel. checkOnly
      // derives the true outcome and renews the window, never prompting.
      if (_enabled) unawaited(_reschedule(checkOnly: true));
    } catch (_) {
      // A settings read failure must not break the reminder controls.
    }
  }

  /// Marks that the student changed something, so an in-flight [_restore]
  /// stops applying the values it read before that.
  void _touch() => _interacted = true;

  Future<void> _persist({bool? enabled, int? hour, bool? deniedBefore}) async {
    final store = _store;
    if (store == null) return;
    try {
      if (enabled != null) await store.saveEnabled(enabled);
      if (hour != null) await store.saveHour(hour);
      if (deniedBefore != null) await store.saveDeniedBefore(deniedBefore);
    } catch (_) {
      // Best effort: scheduling already succeeded/failed independently.
    }
  }

  Future<void> _recheckAfterResume() async {
    if (!mounted || _busy) return;
    // A denial leaves _enabled false, but the student may have just granted
    // the permission in Settings: re-check for denial outcomes too, or the
    // toggle stays off until a manual retoggle (round 21 panel finding).
    final denied =
        _outcome is ReminderPermissionDenied ||
        _outcome is ReminderPermanentlyDenied;
    if (!_enabled && !denied) return;
    // A lifecycle callback is not an ask: derive the true outcome and renew
    // the window, but never pop the OS dialog just because the app resumed
    // (round 34 panel). The Request button stays the explicit way to re-ask.
    await _reschedule(checkOnly: true);
  }

  Future<void> _reschedule({
    bool requestAgain = false,
    bool checkOnly = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await widget.scheduler.scheduleDailyDueReminder(
      hour: _hour,
      deniedBefore: _deniedBefore,
      requestAgain: requestAgain,
      checkOnly: checkOnly,
    );
    if (!mounted) return;
    final denied =
        outcome is ReminderPermissionDenied ||
        outcome is ReminderPermanentlyDenied;
    final scheduled = outcome is ScheduledExact || outcome is ScheduledInexact;
    setState(() {
      _busy = false;
      _outcome = outcome;
      // A background re-check never erases the saved preference: a temporary
      // revocation would otherwise persist enabled=false and the next launch
      // would never renew, even after the student re-grants (round 34 panel).
      // Only an explicit ask that fails turns the toggle off.
      if (scheduled || !checkOnly) _enabled = scheduled;
      // Remember a refusal only from an actual ask: a background check can
      // report denied without any OS prompt (iOS reports notDetermined as
      // denied), and persisting that would burn the one-time dialog forever
      // (round 35 panel).
      if (denied && !checkOnly) {
        _deniedBefore = true;
      }
    });
    widget.onChanged?.call(_enabled, _hour);
    await _persist(
      enabled: checkOnly && !scheduled ? null : _enabled,
      deniedBefore: denied && !checkOnly ? true : null,
    );
  }

  Future<void> _toggle(bool value) async {
    _touch();
    if (!value) {
      if (_busy) return;
      setState(() => _busy = true);
      try {
        await widget.scheduler.disable();
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _outcome = ReminderScheduleError('$error');
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _enabled = false;
        _outcome = null;
      });
      widget.onChanged?.call(false, _hour);
      await _persist(enabled: false);
      return;
    }
    if (!_deniedBefore && !await _confirmFirstAsk()) return;
    await _reschedule();
  }

  /// Primes the OS notification prompt with an in-app explanation on the
  /// first ask (round 27 panel: the system dialog appeared unannounced).
  /// Returns whether the student wants to continue.
  Future<bool> _confirmFirstAsk() async {
    if (!mounted) return false;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Daily reminder'),
        content: const Text(
          'Study Companion sends one local notification a day, around the '
          'hour you choose. It stays on your device - no account, no server.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            key: const ValueKey('reminder-prime-continue'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return proceed ?? false;
  }

  Future<void> _changeHour(int? hour) async {
    if (hour == null || hour == _hour) return;
    _touch();
    setState(() => _hour = hour);
    widget.onChanged?.call(_enabled, hour);
    await _persist(hour: hour);
    // Same rule as resume: changing the time is not a permission action, so
    // it never prompts (round 34 panel).
    if (_enabled) await _reschedule(checkOnly: true);
  }

  Future<void> _openSettings() async {
    final opened = await widget.scheduler.openNotificationSettings();
    if (!opened && mounted) {
      // A failed settings intent used to look like a dead button (round 35
      // panel).
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Could not open the notification settings.'),
        ),
      );
    }
  }

  static String _formatHour(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            key: const ValueKey('reminder-enable'),
            // One trailing rail for every right-side affordance: the M3
            // ListTile default end inset is 24, which leaves the switch and
            // the hour pill visually off the card's 16 px content rail.
            contentPadding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
            ),
            // Round-46 note on the "30 px ring, indicator 10 px off-centre"
            // report: the ring is the OFF switch's 52x32 track outline (its
            // top straight run is x326-355 at y615, between the corner arcs),
            // and the 14x14 thumb (x324-337, 164 exact px) is centred on the
            // track's LEFT cap (315 + 16 = 331 vs thumb centre 330.5), not on
            // the track centre (340.5). An OFF thumb sits at the left end by
            // design; the 10 px is the distance to the centre of the whole
            // track, not an off-centre indicator. Material/theme paint, no
            // screen-owned layout change.
            // SwitchListTile defaults the switch to shrinkWrap, which leaves
            // only the 46x28 track as the visual target. Padded keeps a full
            // 48dp Material target around it (the whole row is tappable too).
            materialTapTargetSize: MaterialTapTargetSize.padded,
            // Track and thumb colours come from the theme's switchTheme (the
            // accent when on, the outline when off, with an on-colour thumb);
            // a local override here would replace that pair with a surface
            // role and drop the track below 3:1.
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('Daily due reminder'),
            subtitle: Text(
              // The switch keeps the saved preference while the OS blocks
              // delivery, so the copy must not promise it fires (round 35
              // panel).
              _outcome is ReminderPermissionDenied ||
                      _outcome is ReminderPermanentlyDenied
                  ? 'Notifications are blocked - see below.'
                  : _enabled
                  // It is a plain daily reminder carrying the due count,
                  // not a due-gated alarm: the copy must not promise more
                  // (r89 panel).
                  ? 'Reminds you daily at ${_formatHour(_hour)} with your due count.'
                  : 'Off. In-app due badges still work.',
            ),
            value: _enabled,
            onChanged: _busy ? null : _toggle,
          ),
          const Divider(height: 1),
          ListTile(
            key: const ValueKey('reminder-hour'),
            // The pill's box lands on the same 16 px rail as the leading icon
            // (M3's default end inset is 24). Round-50 census of the dark
            // golden: the 90x48 pill's right edge was x371, i.e. 23 px from
            // the card's outer edge (the chevrons' icon boxes were at 24);
            // at 16 it is x378. Vertically the 48 pill is centred in its
            // 56 px row (4/4); the card's bottom padding below that row is
            // the trailing [FeatureMetrics.cardPadding] inset added in r56
            // (see the end of the column), so the row height is unchanged.
            contentPadding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
            ),
            leading: const Icon(Icons.schedule),
            title: const Text('Reminder time'),
            // The selected hour is a real selected state: the accent
            // container role, never a new hex. The menu items keep the card
            // plane and the onSurface label so the open menu stays AA.
            // r33: this is a single-select DropdownButton, not a segmented
            // control. The settings golden shows only this accent chip: 90x48
            // logical, i.e. 89 exact fill columns x282-370 plus the x281 AA
            // column (value "20:00" in 118 white px plus the 8 px arrow at
            // x343-350); the other options live in the popup menu, so there
            // is no second segment that could be invisible. r43 re-count:
            // 47 exact fill rows y673-719 + one AA row at each end = 48.
            trailing: Material(
              key: const ValueKey('reminder-hour-accent'),
              color: scheme.secondaryContainer,
              // The accent chip uses the theme's 12 field/card step; clip so
              // ink and children follow it instead of the square bounds.
              clipBehavior: Clip.antiAlias,
              // The container fill now clears 3:1 on the card in both themes
              // (#3E3A66 light, #AFB9E8 dark), so no decorative side is needed;
              // the label uses the container's on-colour.
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButton<int>(
                  key: const ValueKey('reminder-hour-dropdown'),
                  value: _hour,
                  onChanged: _busy ? null : _changeHour,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  dropdownColor: scheme.surfaceContainerLow,
                  iconEnabledColor: scheme.onSecondaryContainer,
                  iconDisabledColor: scheme.onSecondaryContainer,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  // DropdownButton renders the selected item's own child when
                  // closed, so the menu item's onSurface label would land on
                  // the accent container (1.39:1 in dark). The closed display
                  // uses the container's on-colour; the open menu keeps the
                  // card plane and the onSurface label.
                  selectedItemBuilder: (context) => <Widget>[
                    for (var h = 0; h < 24; h++)
                      Text(
                        _formatHour(h),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                  items: <DropdownMenuItem<int>>[
                    for (var h = 0; h < 24; h++)
                      DropdownMenuItem<int>(
                        value: h,
                        child: Text(
                          _formatHour(h),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          if (_outcome != null) ...[
            const Divider(height: 1),
            _OutcomeView(
              outcome: _outcome!,
              onRequestPermission: () => _reschedule(requestAgain: true),
              onOpenSettings: _openSettings,
              onRetry: _reschedule,
            ),
          ],
          // Card bottom padding. The card used to end flush with its last
          // row, so the 48 px hour pill sat 2 px above the card's inner
          // edge (round-56 census, both themes: pill exact fill y672-719,
          // card fill ends y721, box y723 - the ListTile is 56 and centres
          // the pill). [FeatureMetrics.cardPadding] closes the padding box
          // on the bottom exactly as the 16 px side rail already does;
          // row heights above are untouched and the card grows by the
          // inset. Applied in every state so an outcome row below the hour
          // row keeps the same bottom box.
          const SizedBox(height: FeatureMetrics.cardPadding),
        ],
      ),
    );
  }
}

/// Renders one [ScheduleOutcome] with the actions it allows.
class _OutcomeView extends StatelessWidget {
  const _OutcomeView({
    required this.outcome,
    required this.onRequestPermission,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final ScheduleOutcome outcome;
  final void Function() onRequestPermission;
  final void Function() onOpenSettings;
  final void Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (outcome) {
      ScheduledExact() => const ListTile(
        key: ValueKey('reminder-outcome-exact'),
        leading: Icon(Icons.check_circle_outline),
        title: Text('Reminder scheduled'),
        subtitle: Text('The daily reminder will fire at the chosen time.'),
      ),
      ScheduledInexact() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            key: ValueKey('reminder-outcome-inexact'),
            leading: Icon(Icons.alarm),
            title: Text('Approximate reminder'),
            subtitle: Text(
              'Android may delay this reminder while the phone is idle or '
              'battery saving is on. In-app due badges are always accurate.',
            ),
          ),
        ],
      ),
      UnsupportedPlatform(:final platformLabel) => ListTile(
        key: const ValueKey('reminder-outcome-unsupported'),
        leading: const Icon(Icons.notifications_off_outlined),
        title: const Text('Scheduled reminders unavailable'),
        subtitle: Text(
          '$platformLabel has no reminder scheduler here. '
          'Reminders can only be scheduled on Android and iOS.',
        ),
      ),
      ReminderPermissionDenied(
        :final showRationale,
        :final canRequestAgain,
        :final offerSettings,
      ) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('reminder-outcome-denied'),
              leading: const Icon(Icons.notifications_paused_outlined),
              title: const Text('Notifications are off'),
              subtitle: Text(
                showRationale
                    ? 'Notifications were refused before. They are only used '
                          'for the daily reminder; in-app due badges still work.'
                    : 'In-app due badges still work without them.',
              ),
            ),
            // Both routes, always: on Android the OS can stop showing the
            // dialog while check() still says "denied", so a request-only
            // affordance was a dead end (round 23 panel).
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (canRequestAgain)
                      TextButton(
                        key: const ValueKey('reminder-request-permission'),
                        onPressed: onRequestPermission,
                        child: const Text('Request permission'),
                      ),
                    if (offerSettings)
                      TextButton(
                        key: const ValueKey('reminder-open-settings-denied'),
                        onPressed: onOpenSettings,
                        child: const Text('Open settings'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ReminderPermanentlyDenied(:final offerSettings) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            key: ValueKey('reminder-outcome-permanent'),
            leading: Icon(Icons.block),
            title: Text('Notifications are blocked'),
            subtitle: Text(
              'Only system settings can allow them again. '
              'In-app due badges still work.',
            ),
          ),
          if (offerSettings)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('reminder-open-settings'),
                  onPressed: onOpenSettings,
                  child: const Text('Open settings'),
                ),
              ),
            ),
        ],
      ),
      ReminderScheduleError(:final message) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const ValueKey('reminder-outcome-error'),
            leading: const Icon(Icons.error_outline),
            title: const Text('Could not schedule the reminder'),
            subtitle: Text(message),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey('reminder-retry'),
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ),
          ),
        ],
      ),
    };
  }
}
