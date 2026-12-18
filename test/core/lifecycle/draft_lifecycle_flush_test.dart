/// Lifecycle flush for debounced drafts (round 30 panel: an OS kill while
/// backgrounded could lose the last edit inside the debounce window).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/core/lifecycle/draft_lifecycle_flush.dart';

class _Host extends StatefulWidget {
  const _Host({required this.onFlush});

  final VoidCallback onFlush;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with DraftLifecycleFlush<_Host> {
  @override
  Future<void> flushDraft() async => widget.onFlush();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets('backgrounding the app flushes the pending draft once', (
    tester,
  ) async {
    var flushes = 0;
    await tester.pumpWidget(_Host(onFlush: () => flushes++));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(flushes, 1);

    // `hidden` is the save point web and desktop deliver instead of paused.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(flushes, 2);

    // Other transitions are not write points.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(flushes, 2);

    // The observer is removed with the state.
    await tester.pumpWidget(const SizedBox.shrink());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(flushes, 2);
  });
}
