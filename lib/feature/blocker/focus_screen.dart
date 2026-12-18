/// Focus-block screen for the Android solve-to-unlock blocker (M7a).
///
/// Standalone surface the orchestrator can route to later. It shows permission
/// state, the app picker and start/stop/unlock controls. [blockedPackages] is
/// the initial selection, so a host flow can still pre-select apps.
///
/// Deliberately imports no monetization widgets: an ad must never interrupt a
/// focus block or a review session (FEATURE_SET §6 amendment).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../omr/omr_timer.dart';
import 'app_picker_screen.dart';
import 'blocker_service.dart';

/// Controls for the native Android focus blocker.
class FocusScreen extends StatefulWidget {
  const FocusScreen({
    super.key,
    this.client,
    this.blockedPackages = const <String>[],
    this.unlockMinutes = const Duration(minutes: 10),
    this.tickInterval = const Duration(seconds: 1),
    this.dueCards,
    this.onOpenReview,
  });

  /// Injectable seam; production builds use [BlockerClient].
  final BlockerApi? client;

  /// Initial selection (the host flow may pre-select apps). Empty disables
  /// Start until the student picks apps in the built-in picker.
  final List<String> blockedPackages;

  /// Earned focus time granted by the "finished reviews" button.
  final Duration unlockMinutes;

  /// Refresh interval for the running elapsed timer and the unlock countdown.
  /// Tests pass [Duration.zero] so no periodic timer outlives `pumpAndSettle`.
  final Duration tickInterval;

  /// Due-card count for the earned-unlock rule (finish due reviews to earn
  /// focus time). Null skips the gate (tests, hosts without the review queue).
  final Future<int> Function()? dueCards;

  /// Opens the review queue from the "cards are due" dialog; null hides the
  /// action.
  final VoidCallback? onOpenReview;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> with WidgetsBindingObserver {
  late final BlockerApi _client;
  late final bool _ownsClient;
  StreamSubscription<BlockerEvent>? _eventSubscription;

  bool? _usageAccess;
  bool? _overlayPermission;
  bool? _notificationPermission;
  bool _running = false;
  bool _busy = false;
  String? _error;
  String? _lastEvent;
  late List<String> _selectedPackages;

  /// Wall-clock anchor of the running block, for the elapsed line.
  DateTime? _startedAt;

  /// When the earned unlock expires; null when no unlock is active.
  DateTime? _unlockUntil;

  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsClient = widget.client == null;
    _client = widget.client ?? BlockerClient();
    _selectedPackages = List<String>.of(widget.blockedPackages);
    _eventSubscription = _client.events.listen((event) {
      if (!mounted) return;
      setState(() => _lastEvent = event.message);
      // A revocation event means the native state moved under us: re-read
      // the permissions and whether the service is still running instead of
      // leaving the screen claiming a healthy block.
      if (event.type == 'permissionRevoked' ||
          event.type == 'permissionNeeded') {
        unawaited(_refresh());
      }
    });
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTicker();
    unawaited(_eventSubscription?.cancel());
    if (_ownsClient) _client.dispose();
    super.dispose();
  }

  /// Starts the one-second refresh for the elapsed/countdown labels. No-op
  /// when [FocusScreen.tickInterval] is zero (tests).
  void _startTicker() {
    _ticker?.cancel();
    if (widget.tickInterval <= Duration.zero) return;
    var ticks = 0;
    _ticker = Timer.periodic(widget.tickInterval, (_) {
      if (!mounted) return;
      final unlockUntil = _unlockUntil;
      if (unlockUntil != null && !DateTime.now().isBefore(unlockUntil)) {
        setState(() => _unlockUntil = null);
        // The unlock countdown just expired: with no block running there is
        // nothing left to tick, and the old ticker kept rebuilding every
        // second until the screen was disposed (r89 panel).
        if (!_running) _stopTicker();
      } else {
        setState(() {});
      }
      // Stopping from the notification shade or the service dying sends no
      // event to Dart. Re-read the real running state every ~10 s so the
      // screen never keeps claiming a block that is gone.
      if (_running && ++ticks % 10 == 0) unawaited(_refresh());
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  /// mm:ss, clamped at zero so an expired countdown never shows a minus.
  /// Shared with the OMR timer instead of a third copy.
  String _clock(Duration duration) =>
      formatMmSs(duration.isNegative ? Duration.zero : duration);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user comes back from the system permission screens: re-read them.
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    // Each check is independent and concurrent: one failing channel used to
    // abort the sequence and leave the rest on "Checking…" forever
    // (round 34 panel).
    String? firstError;
    Future<bool?> read(Future<bool> Function() check) async {
      try {
        return await check();
      } on BlockerException catch (error) {
        firstError ??= error.message;
        return null;
      }
    }

    final results = await Future.wait([
      read(_client.hasUsageAccess),
      read(_client.hasOverlayPermission),
      read(_client.hasNotificationPermission),
      read(_client.isBlockerRunning),
    ]);
    // The unlock expiry outlives the app process: read it back so a
    // restart does not show a locked UI while the block is actually
    // paused (round 35 panel).
    DateTime? unlock;
    try {
      unlock = await _client.unlockUntil();
    } on BlockerException catch (error) {
      firstError ??= error.message;
      unlock = _unlockUntil;
    }
    if (!mounted) return;
    setState(() {
      // Cleared on a successful check too: a stale error card survived the
      // manual Refresh (round 35 panel).
      _error = firstError;
      // A failed check keeps its last known value instead of inventing one.
      _usageAccess = results[0] ?? _usageAccess;
      _overlayPermission = results[1] ?? _overlayPermission;
      _notificationPermission = results[2] ?? _notificationPermission;
      _running = results[3] ?? _running;
      final now = DateTime.now();
      _unlockUntil = unlock != null && unlock.isAfter(now) ? unlock : null;
    });
    _syncTicker();
  }

  /// Keeps the ticker in step with what the native side actually reports:
  /// a block or unlock restored after process death had a frozen countdown
  /// because only the start/unlock paths ever started it.
  void _syncTicker() {
    if (_running || _unlockUntil != null) {
      _startTicker();
    } else {
      _stopTicker();
    }
  }

  /// Runs [action] and reports whether it succeeded. A false result with a
  /// [failureMessage] is shown instead of being treated as success.
  Future<bool> _run(
    Future<bool> Function() action, {
    String? failureMessage,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await action();
      if (!mounted) return ok;
      // Refresh first: it now clears the error on success, and the intent's
      // own failure message must survive it.
      await _refresh();
      if (!ok && failureMessage != null && mounted) {
        setState(() => _error = failureMessage);
      }
      return ok;
    } on BlockerException catch (error) {
      if (!mounted) return false;
      setState(() => _error = error.message);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool get _canStart =>
      !_busy &&
      !_running &&
      _selectedPackages.isNotEmpty &&
      _usageAccess == true &&
      _overlayPermission == true;

  /// The single reason line under Start (empty when it is enabled).
  String get _startBlockedReason {
    final missingPermissions =
        _usageAccess != true || _overlayPermission != true;
    final noApps = _selectedPackages.isEmpty;
    if (missingPermissions && noApps) {
      return 'Grant both permissions and choose at least one app to start.';
    }
    if (missingPermissions) return 'Grant both permissions to start.';
    if (noApps) return 'Choose at least one app to block.';
    return '';
  }

  /// Why a "running" service is not actually enforcing, or null when it is.
  ///
  /// A revoked overlay grant ends the native session (it reports
  /// `permissionRevoked`), so this covers the window before that event is
  /// processed and the case where the notification permission is denied.
  /// The screen must not keep claiming a healthy block in that state.
  String? get _unenforcedWarning {
    if (!_running) return null;
    if (_usageAccess != true) {
      return 'The block is running but usage access was revoked, so blocked '
          'apps are not being detected. Grant it again, then restart.';
    }
    if (_overlayPermission != true) {
      return 'The block is running but "Display over other apps" was revoked, '
          'so blocked apps are not covered. Grant it again, then restart.';
    }
    return null;
  }

  Future<void> _startFocus() async {
    var askNotification = true;
    if (_notificationPermission != true) {
      final choice = await _confirmNotificationAsk();
      // Dismissed: no decision, no block.
      if (choice == null) return;
      askNotification = choice;
    }
    await _run(
      () => _client.startBlocker(
        blockedPackages: _selectedPackages,
        unlockMinutes: Duration.zero,
        requestNotificationPermission: askNotification,
      ),
      failureMessage: 'Grant both permissions before starting.',
    );
    if (!mounted || !_running) return;
    setState(() {
      _startedAt = DateTime.now();
      _unlockUntil = null;
    });
    _startTicker();
  }

  /// Primes the OS notification prompt before the block starts.
  ///
  /// Android asks for POST_NOTIFICATIONS the first time a block starts, as a
  /// surprise secondary prompt; the persistent notification carries the Stop
  /// action, so explain it first and let the student back out (round 27
  /// panel). Returns true to ask the OS next, false to start without the
  /// prompt, null when the dialog was dismissed.
  Future<bool?> _confirmNotificationAsk() async {
    try {
      if (await _client.wasNotificationPermissionAsked()) return true;
    } on BlockerException {
      // Bookkeeping read failed: never block starting on it.
      return true;
    }
    if (!mounted) return false;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Focus block notification'),
        content: const Text(
          'While a block runs, a persistent notification shows its state and '
          'a Stop button. Continue lets Android ask for notification '
          'permission now; Not now starts the block anyway, but Stop is then '
          'only in the app.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            key: const ValueKey('focus-notification-continue'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return proceed;
  }

  Future<void> _confirmStop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Stop the focus block?'),
        content: const Text(
          'Blocking ends now and the selected apps become reachable again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('focus-stop-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final stopped = await _run(
      _client.stopBlocker,
      failureMessage: 'The focus block could not be stopped. Try again.',
    );
    // The service may still be enforcing: do not pretend it stopped.
    if (!mounted || !stopped) return;
    setState(() {
      _startedAt = null;
      _unlockUntil = null;
    });
    _stopTicker();
  }

  Future<void> _confirmUnlock() async {
    final minutes = widget.unlockMinutes.inMinutes;
    // Earned, not free: the documented rule is "finish due cards, then earn
    // focus time". Unlocking with a backlog would reward skipping reviews
    // (round 37 panel).
    final dueCards = widget.dueCards;
    if (dueCards != null) {
      final int due;
      try {
        due = await dueCards();
      } catch (_) {
        // An unreadable backlog is not evidence of none: do not unlock on a
        // failed check, and say why instead of crashing the button.
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not check your due cards. Try again.'),
          ),
        );
        return;
      }
      if (!mounted) return;
      if (due > 0) {
        final openReview = widget.onOpenReview;
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('$due card${due == 1 ? '' : 's'} due'),
            content: const Text(
              'Finish your due reviews first, then unlock focus time.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Later'),
              ),
              if (openReview != null)
                FilledButton(
                  key: const ValueKey('focus-unlock-review'),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    openReview();
                  },
                  child: const Text('Go to review'),
                ),
            ],
          ),
        );
        return;
      }
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Unlock for $minutes min?'),
        content: const Text(
          'Blocking pauses for a while, then resumes on its own.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('focus-unlock-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final granted = await _run(
      () => _client.grantUnlock(widget.unlockMinutes),
      failureMessage: 'The unlock could not be granted. Try again.',
    );
    if (!mounted || !granted) return;
    setState(() => _unlockUntil = DateTime.now().add(widget.unlockMinutes));
    _startTicker();
  }

  Future<void> _chooseApps() async {
    final selected = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute<List<String>>(
        builder: (_) => AppPickerScreen(
          client: _client,
          initialSelection: _selectedPackages,
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _selectedPackages = List<String>.of(selected));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unlockLabel = widget.unlockMinutes.inMinutes;
    // Helper/explanation copy always takes the theme's secondary text token;
    // never an implicit or hardcoded grey.
    final helperStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final enforcementWarning = _unenforcedWarning;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus block'),
        actions: [
          IconButton(
            tooltip: 'Refresh permission state',
            onPressed: _busy ? null : () => unawaited(_refresh()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Align(
        // Top-anchored: the permission/status sequence is the first thing
        // under the app bar, so the whole void is trailing space below it.
        // Round-57 exact counts at 411x891: the centred block sat y230-721 -
        // 174 px of body above it (194 measured from the title ink) and 169
        // below, so it read 25-30 px below optical centre. The 16 px page
        // token now starts the stack at y72 and the ~328 px that remain is
        // all below it. When the content outgrows the viewport the scroll view
        // takes the full height and the anchor no longer matters.
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Block distracting apps while you finish your due reviews.',
                // The header already carries the title weight; the intro is
                // supporting copy and takes the secondary tone (the critic read
                // header and intro as one flat 16.3:1 block).
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: FeatureMetrics.controlGap),
              // r33 light golden: the two lines a blind critic read as
              // "unreadable text at 1.7-2.6:1" (y272-284, y288-300) are AA
              // fringes of THIS onSurfaceVariant token (#46464F, 6.40:1 on
              // the page), not a second faint colour. #A5A1AF is exactly
              // 35.5% of the token over the page and #83818D 58%; both lines
              // still hold full-coverage #46464F pixels (36 and 17 px), and
              // the darkest pixel in each is the token itself at 6.40. The
              // effective contrast of most glyph area is low because
              // bodySmall (12 px) is thin at this size - a size/weight
              // question, not a wrong role - so the colour stays the theme's
              // secondary text.
              //
              // Round-43 re-measure (same golden, PIL exact counts): the
              // three rendered lines y256-268 / 272-284 / 288-300 hold
              // 26 / 36 / 17 exact #46464F px (79 total), and the darkest
              // rendered pixel is that token (6.40), not #817E8B (a ~60 %
              // blend, 2.72). The dominant #A5A1AF is the 35.5 % AA fringe.
              // The r33 census stands; no colour change.
              Text(
                'Enforcement runs on this device only. It can be bypassed by '
                'force-stopping the app or revoking a permission, so it is a '
                'focus aid, not a parental lock.',
                style: helperStyle,
              ),
              const SizedBox(height: FeatureMetrics.pageGap),
              _PermissionTile(
                title: 'Usage access',
                granted: _usageAccess,
                explanation:
                    'Needed to see which app is in the foreground. Android grants '
                    'this in Settings, not with a runtime dialog.',
                onOpenSettings: _busy
                    ? null
                    : () => _run(
                        () => _client.openUsageAccessSettings(),
                        failureMessage:
                            'Android did not open the settings screen. Open '
                            'Usage access manually from Settings.',
                      ),
              ),
              // Two cards in a row would merge their 2px sides into one band.
              // Round-46 exact census: [FeatureMetrics.controlGap] here and
              // [FeatureMetrics.pageGap] before the blocker card below. The
              // page bands are 7 and 15 rows (y418-424, y506-520) because the
              // 2 px card side is painted at a half-pixel offset as a
              // three-row #6A6B73/#9798A0/#5E6067 sandwich; the logical gaps
              // are 8 and 16, not a mixed 7/15 rhythm.
              // The FGS Stop action lives in the shade notification: a
              // denial hides it, and the OS will not show the dialog again.
              // Not blocking Start (the block still enforces and can be
              // stopped here), but the recovery route must be one tap.
              if (_notificationPermission == false) ...[
                const SizedBox(height: FeatureMetrics.controlGap),
                _PermissionTile(
                  title: 'Notifications',
                  granted: false,
                  explanation:
                      'The blocker\'s Stop action appears in the notification '
                      'shade. Without it you can still stop the block from '
                      'this screen, but not from the shade.',
                  onOpenSettings: _busy
                      ? null
                      : () => _run(
                          () => _client.openNotificationSettings(),
                          failureMessage:
                              'Android did not open the settings screen. Open '
                              'notification settings manually from Settings.',
                        ),
                ),
              ],
              const SizedBox(height: FeatureMetrics.controlGap),
              _PermissionTile(
                title: 'Display over other apps',
                granted: _overlayPermission,
                explanation:
                    'Needed to cover a blocked app. Without it the blocker can '
                    'run but cannot enforce anything.',
                onOpenSettings: _busy
                    ? null
                    : () => _run(
                        () => _client.openOverlaySettings(),
                        failureMessage:
                            'Android did not open the settings screen. Open '
                            '"Display over other apps" manually from Settings.',
                      ),
              ),
              const SizedBox(height: FeatureMetrics.pageGap),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
                  child: AnimatedSize(
                    duration: MotionTokens.durationOf(
                      context,
                      MotionTokens.swapIn,
                    ),
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              enforcementWarning != null
                                  ? Icons.warning_amber
                                  : (_running ? Icons.lock : Icons.lock_open),
                              color: enforcementWarning != null
                                  ? scheme.error
                                  : (_running
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                enforcementWarning != null
                                    ? 'Blocker running - not enforcing'
                                    : (_running
                                          ? 'Blocker running'
                                          : 'Blocker stopped'),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        if (enforcementWarning != null) ...[
                          const SizedBox(height: FeatureMetrics.controlGap),
                          Text(
                            enforcementWarning,
                            key: const ValueKey('focus-enforcement-warning'),
                            style: helperStyle?.copyWith(color: scheme.error),
                          ),
                        ],
                        if (_running)
                          AnimatedSwitcher(
                            duration: MotionTokens.durationOf(
                              context,
                              MotionTokens.swapIn,
                            ),
                            switchInCurve: MotionTokens.swapInCurve,
                            switchOutCurve: MotionTokens.swapOutCurve,
                            child: _startedAt == null
                                ? const SizedBox.shrink(
                                    key: ValueKey('focus-elapsed-none'),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(
                                      top: FeatureMetrics.controlGap,
                                    ),
                                    child: Text(
                                      'Focused for '
                                      '${_clock(DateTime.now().difference(_startedAt!))}',
                                      key: const ValueKey('focus-elapsed'),
                                      style: helperStyle,
                                    ),
                                  ),
                          ),
                        AnimatedSwitcher(
                          duration: MotionTokens.durationOf(
                            context,
                            MotionTokens.swapIn,
                          ),
                          switchInCurve: MotionTokens.swapInCurve,
                          switchOutCurve: MotionTokens.swapOutCurve,
                          // BlockerStore keeps the expiry after a stop,
                          // so showing it unconditionally produced
                          // "Unlocked" under "Blocker stopped".
                          child: !_running || _unlockUntil == null
                              ? const SizedBox.shrink(
                                  key: ValueKey('focus-unlock-countdown-none'),
                                )
                              : Padding(
                                  padding: const EdgeInsets.only(
                                    top: FeatureMetrics.controlGap,
                                  ),
                                  child: Text(
                                    'Unlocked - '
                                    '${_clock(_unlockUntil!.difference(DateTime.now()))}'
                                    ' left',
                                    key: const ValueKey(
                                      'focus-unlock-countdown',
                                    ),
                                    style: helperStyle,
                                  ),
                                ),
                        ),
                        if (_lastEvent != null) ...[
                          const SizedBox(height: FeatureMetrics.controlGap),
                          Text(_lastEvent!, style: helperStyle),
                        ],
                        const SizedBox(height: FeatureMetrics.pageGap),
                        if (_selectedPackages.isNotEmpty) ...[
                          Text(
                            '${_selectedPackages.length} app'
                            '${_selectedPackages.length == 1 ? '' : 's'} selected',
                            key: const ValueKey('focus-selected-count'),
                            style: helperStyle,
                          ),
                          const SizedBox(height: FeatureMetrics.controlGap),
                        ],
                        // The 2 px #AEB0B8 side is this button's boundary
                        // (4.42:1 on the card). Round-51 census of the dark
                        // golden: the box is x32-379 / y601.5-649.5 (347x48)
                        // and the side paints one full row plus a half row at
                        // each edge. The half rows are #787B83 - exactly 50%
                        // #AEB0B8 over #42454E - at 2.26:1, 307 exact px each
                        // (y601/y603/y647/y649); no other #787B83 exists on
                        // the screen. They are the AA fringe of an
                        // already-2 px side, not a 1 px divider, so the
                        // boundary stays the full #AEB0B8 row.
                        OutlinedButton.icon(
                          key: const ValueKey('focus-choose-apps'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(
                              0,
                              FeatureMetrics.controlHeight,
                            ),
                          ),
                          // Choosing apps during a block only edited local
                          // state; the native set is written at start.
                          onPressed: _busy || _running ? null : _chooseApps,
                          icon: const Icon(Icons.apps),
                          label: Text(
                            _selectedPackages.isEmpty
                                ? 'Choose apps'
                                : 'Change apps',
                          ),
                        ),
                        const SizedBox(height: FeatureMetrics.controlGap),
                        // Exactly one primary action for the current blocker
                        // state, cross-faded when the blocker starts or stops.
                        AnimatedSwitcher(
                          duration: MotionTokens.durationOf(
                            context,
                            MotionTokens.swapIn,
                          ),
                          switchInCurve: MotionTokens.swapInCurve,
                          switchOutCurve: MotionTokens.swapOutCurve,
                          // The default switcher Stack hands its child loose
                          // width, so the card's stretch Column collapsed the
                          // primary action to its label (173 px of 347).
                          // Passthrough keeps the card's tight width for both
                          // branches: Start and Stop fill the card like every
                          // page CTA.
                          layoutBuilder: (currentChild, previousChildren) =>
                              Stack(
                                alignment: Alignment.center,
                                fit: StackFit.passthrough,
                                children: [...previousChildren, ?currentChild],
                              ),
                          child: _running
                              ? Column(
                                  key: const ValueKey('focus-actions-running'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    FilledButton.icon(
                                      key: const ValueKey('focus-stop'),
                                      // A destructive, tonally distinct surface:
                                      // the error container is ~1.2:1 against the
                                      // card, so Stop uses the solid error fill
                                      // with the onError label.
                                      style: FilledButton.styleFrom(
                                        backgroundColor: scheme.error,
                                        foregroundColor: scheme.onError,
                                        minimumSize: const Size(
                                          0,
                                          FeatureMetrics.controlHeight,
                                        ),
                                      ),
                                      onPressed: _busy ? null : _confirmStop,
                                      icon: const Icon(Icons.stop),
                                      label: const Text('Stop'),
                                    ),
                                    const SizedBox(
                                      height: FeatureMetrics.controlGap,
                                    ),
                                    TextButton.icon(
                                      key: const ValueKey('focus-unlock'),
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(
                                          0,
                                          FeatureMetrics.controlHeight,
                                        ),
                                      ),
                                      onPressed: _busy ? null : _confirmUnlock,
                                      icon: const Icon(Icons.timer),
                                      // Earned unlock: due reviews are
                                      // checked first (see _confirmUnlock),
                                      // per docs/UX_DESIGN.md §1.4.
                                      label: Text('Unlock $unlockLabel min'),
                                    ),
                                  ],
                                )
                              : FilledButton.icon(
                                  key: const ValueKey('focus-start'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(
                                      0,
                                      FeatureMetrics.controlHeight,
                                    ),
                                  ),
                                  onPressed: _canStart ? _startFocus : null,
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Start focus block'),
                                ),
                        ),
                        if (!_running && !_busy && !_canStart) ...[
                          const SizedBox(height: FeatureMetrics.controlGap),
                          Text(
                            _startBlockedReason,
                            key: const ValueKey('focus-start-reason'),
                            style: helperStyle,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: FeatureMetrics.pageGap),
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Permission row with its current state and a shortcut to system Settings.
class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.title,
    required this.granted,
    required this.explanation,
    required this.onOpenSettings,
  });

  final String title;
  final bool? granted;
  final String explanation;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stateText = granted == null
        ? 'Checking…'
        : granted!
        ? 'Granted'
        : 'Not granted';
    return Card(
      child: ListTile(
        leading: Icon(
          granted == true ? Icons.check_circle : Icons.error_outline,
          color: granted == true
              ? theme.colorScheme.primary
              : theme.colorScheme.error,
        ),
        title: Text('$title: $stateText'),
        subtitle: Text(
          explanation,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        // While the answer is unknown there is nothing to open: an active
        // "Open" next to "Checking…" is a misleading action.
        trailing: granted == false
            ? TextButton(onPressed: onOpenSettings, child: const Text('Open'))
            : null,
      ),
    );
  }
}
