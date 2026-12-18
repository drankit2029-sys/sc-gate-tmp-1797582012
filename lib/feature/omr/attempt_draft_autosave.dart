/// Debounced attempt-draft persistence shared by the NEET and JEE screens.
///
/// What a draft CONTAINS differs per screen ([writeDraft]); the timing, the
/// dirty flag and the dispose rule are identical and must not drift apart
/// (round 34 panel - the two copies had already diverged in an empty-paper
/// clamp).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'attempt_draft.dart';

mixin AttemptDraftAutosave<T extends StatefulWidget> on State<T> {
  Timer? _draftDebounce;
  bool _draftDirty = false;

  /// False once the attempt is submitted or has a result: nothing to save.
  bool get draftWritable;

  /// Persists the current session, returning whether it reached storage.
  /// A failure never interrupts the attempt.
  Future<bool> writeDraft();

  /// Saves shortly after every change.
  void scheduleDraftSave() {
    if (!draftWritable) return;
    // A dismissed resume prompt leaves the stored draft untouched; without
    // this flag the dispose flush would overwrite it with the fresh session
    // (round 30 panel).
    _draftDirty = true;
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(milliseconds: 400), () {
      _draftDebounce = null;
      // The attempt may have been submitted while the timer was pending:
      // writing now would recreate the draft its insert just deleted.
      if (!draftWritable) return;
      unawaited(writeDraft());
    });
  }

  /// A pending debounced write must not die with a backgrounded process.
  Future<void> flushDraft() async {
    if (!draftWritable || !_draftDirty) return;
    cancelDraftSave();
    if (await writeDraft()) _draftDirty = false;
  }

  /// Drops the pending save and the dirty flag: a re-attempt starts from an
  /// empty session, and without this a later dispose or background transition
  /// wrote that empty session over the stored draft (the next open offered
  /// "0 answered or marked" back).
  void discardPendingDraft() {
    cancelDraftSave();
    _draftDirty = false;
  }

  /// Offers a stored draft back once: Restore applies it, Discard deletes
  /// it, and a dismissed dialog leaves the stored draft untouched (round 30
  /// panel - a dismissal is not a discard).
  ///
  /// [matches] is the screen's identity test (the same paper content, the
  /// same mode). A stored draft that does not match - an edited paper body
  /// under the same id, or a pre-fingerprint draft - is discarded rather
  /// than offered, because restoring it would put answers on the wrong
  /// questions. [read], [apply] and [clear] are the screen's storage.
  Future<void> offerStoredDraft({
    required Future<AttemptDraft?> Function() read,
    required bool Function(AttemptDraft draft) matches,
    required String dialogPrefix,
    required void Function(AttemptDraft draft) apply,
    required Future<void> Function() clear,
  }) async {
    final draft = await read();
    if (draft == null || !mounted || !draftWritable) return;
    if (!matches(draft)) {
      // It belongs to another paper body under the same id (or predates the
      // fingerprint): offering it would restore answers by index onto
      // different questions. Drop it so it is not scanned again either.
      await clear();
      return;
    }
    if (draft.isExpired) {
      // No time left: a "resume" would grade one second later. Drop it and
      // start fresh instead of auto-submitting what the student cannot see
      // (round 35 panel) - but say so, or the answers just vanish
      // (round 36 panel).
      await clear();
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              'Your previous attempt ran out of time and was discarded.',
            ),
          ),
        );
      }
      return;
    }
    final resume = await showAttemptResumeDialog(
      context,
      answered: draft.answeredCount,
      prefix: dialogPrefix,
    );
    if (!mounted || resume == null) return;
    // The countdown may have hit zero while the dialog was open: the attempt
    // was submitted and its draft deleted, so applying it would restore
    // answers into a finished screen (round 37 panel).
    if (!draftWritable) return;
    if (resume) {
      apply(draft);
    } else {
      await clear();
    }
  }

  /// Commits the attempt and settles its draft.
  ///
  /// [error] is null on success. The ordering is the shared rule: on success
  /// the pending autosave is dropped (the insert deleted the draft in its own
  /// transaction); on failure the final draft is flushed FIRST - the newest
  /// answers may live only in the debounce window, and the draft is the last
  /// copy - and [draftSaved] says whether that last copy actually reached
  /// storage, so the result screen never promises a draft that is not there
  /// (round 35 panel).
  Future<({String? error, bool draftSaved})> commitDraftAndSave(
    Future<void> Function() insert,
  ) async {
    // Cancelled BEFORE the insert, not after: a pending save firing while
    // the insert runs (it deletes the draft in its transaction) would write
    // the draft back and leave a resumable copy of a submitted attempt.
    cancelDraftSave();
    try {
      await insert();
      _draftDirty = false;
      return (error: null, draftSaved: true);
    } catch (error) {
      final draftSaved = await writeDraft();
      return (error: error.toString(), draftSaved: draftSaved);
    }
  }

  /// Drops a pending debounced write (a committed attempt, a cleared draft).
  void cancelDraftSave() {
    _draftDebounce?.cancel();
    _draftDebounce = null;
  }

  @override
  void dispose() {
    cancelDraftSave();
    super.dispose();
  }
}
