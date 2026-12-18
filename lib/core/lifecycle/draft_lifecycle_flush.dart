/// Flushes a debounced draft when the app leaves the foreground.
///
/// Draft saves are debounced (400-500 ms) and otherwise only flushed from
/// `dispose`. The OS can kill a backgrounded app without ever disposing the
/// widget tree, so an edit made just before backgrounding could be lost
/// entirely. This mixin starts the pending write as soon as the app is
/// paused, while the process is still guaranteed to be running.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Mix into a screen's [State] that persists a draft on a debounce.
///
/// The screen implements [flushDraft] with the same guard as its dispose
/// flush (do not write a submitted/saved draft).
mixin DraftLifecycleFlush<T extends StatefulWidget> on State<T> {
  /// Writes the current draft now, best effort.
  Future<void> flushDraft();

  late final _DraftFlushObserver _draftObserver = _DraftFlushObserver(
    flushDraft,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_draftObserver);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_draftObserver);
    super.dispose();
  }
}

class _DraftFlushObserver with WidgetsBindingObserver {
  _DraftFlushObserver(this.flush);

  final Future<void> Function() flush;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `detached` also covers an engine teardown; `paused` is the normal
    // background transition on Android and iOS; `hidden` is the save point
    // the framework documents for web and desktop, where `paused` is never
    // delivered (round 34 panel). Flushes are idempotent.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(flush());
    }
  }
}
