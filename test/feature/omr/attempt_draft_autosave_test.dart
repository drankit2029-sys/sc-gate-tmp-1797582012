// The shared draft autosave must never write after the attempt is committed:
// a debounced save firing during the insert used to recreate the draft the
// insert's transaction had just deleted, leaving a resumable duplicate of a
// submitted attempt.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/omr/attempt_draft_autosave.dart';

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness>
    with AttemptDraftAutosave<_Harness> {
  bool submitted = false;
  final List<String> writes = <String>[];

  @override
  bool get draftWritable => !submitted;

  @override
  Future<bool> writeDraft() async {
    writes.add('write');
    return true;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

Future<_HarnessState> _pumpHarness(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: _Harness()));
  return tester.state<_HarnessState>(find.byType(_Harness));
}

void main() {
  testWidgets('a scheduled save lands after the debounce', (tester) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    await tester.pump(const Duration(milliseconds: 399));
    expect(state.writes, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(state.writes, hasLength(1));
  });

  testWidgets('a save that fires after submit writes nothing', (tester) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    state.submitted = true;
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.writes, isEmpty);
  });

  testWidgets('commit cancels the pending save before the insert resolves', (
    tester,
  ) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    final insert = Completer<void>();
    final commit = state.commitDraftAndSave(() => insert.future);
    // The debounce window passes while the insert is still running.
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.writes, isEmpty);
    insert.complete();
    final result = await commit;
    expect(result.error, isNull);
    expect(state.writes, isEmpty);
  });

  testWidgets('a successful flush clears the dirty flag', (tester) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    await state.flushDraft();
    expect(state.writes, hasLength(1));
    // Nothing is dirty any more: a second flush (e.g. on background) is a
    // no-op instead of rewriting the same draft.
    await state.flushDraft();
    expect(state.writes, hasLength(1));
  });

  testWidgets('a re-attempt discards the pending draft', (tester) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    state.discardPendingDraft();
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.writes, isEmpty);
  });

  testWidgets('a failed insert still flushes the final draft', (tester) async {
    final state = await _pumpHarness(tester);
    state.scheduleDraftSave();
    final result = await state.commitDraftAndSave(
      () async => throw StateError('disk full'),
    );
    expect(result.error, contains('disk full'));
    expect(result.draftSaved, isTrue);
    expect(state.writes, hasLength(1));
    // The debounce is gone: nothing else fires later.
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.writes, hasLength(1));
  });
}
