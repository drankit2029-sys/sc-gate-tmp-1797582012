/// Erase-all: wipes the student's content from this device in one place.
///
/// The entitlement singleton is deliberately KEPT: its `firstInstallAt` and
/// `cohortFlag` are the install's grandfather anchor (FEATURE_SET §6), not
/// user content - deleting them would quietly reset the cohort. Everything
/// else (cards, reviews, progress, attempts, settings - which also holds the
/// editor drafts - and the practice history: question attempts, test
/// sessions, topic mastery) plus the captured photos is removed. The seeded
/// question bank itself is content, not user data, so it stays.
library;

import 'app_database.dart';
import 'capture_store.dart';

/// Removes all user content and captured images. Irreversible.
///
/// [clearFiles] is injectable so database tests need no platform file
/// channel; production uses [clearCapturedImages].
/// Returns a warning when the WAL could not be truncated (an open reader
/// keeps the pre-delete frames), else null.
Future<String?> eraseAllUserData(
  AppDatabase db, {
  Future<void> Function() clearFiles = clearCapturedImages,
  Future<void> Function()? clearQuarantine,
}) async {
  // Zero freed pages as they are released: without it the deleted rows stay
  // readable in the file's free pages long after erase (round 34 panel).
  await db.customStatement('PRAGMA secure_delete = ON');
  await db.transaction(() async {
    // Children before parents so foreign keys stay satisfied.
    await db.delete(db.reviews).go();
    await db.delete(db.cards).go();
    await db.delete(db.progress).go();
    await db.delete(db.attempts).go();
    await db.delete(db.questionAttempts).go();
    await db.delete(db.testSessions).go();
    await db.delete(db.topicStats).go();
    await db.delete(db.settings).go();
  });
  await clearFiles();
  // Quarantined copies of the database are user data too (the opener keeps
  // them for manual recovery, but an explicit erase removes them).
  await clearQuarantine?.call();
  // secure_delete covers freed pages, but a WAL still holds the pre-delete
  // ones and the file keeps its old size: truncate the log and compact.
  // Best effort: the rows and files are already gone, so a full disk must
  // not report the wipe itself as failed (round 37 panel).
  String? warning;
  try {
    // The pragma RETURNS a row (busy, log, checkpointed) instead of throwing
    // when it cannot truncate, so the outcome must be read, not assumed.
    final rows = await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
    warning = walCheckpointWarning(
      rows.isEmpty ? null : rows.first.data['busy'] as int?,
    );
    await db.customStatement('VACUUM');
  } catch (_) {
    // Compaction only; the wipe is complete.
  }
  return warning;
}

/// The leftover warning for a checkpoint result, or null when the WAL was
/// truncated (busy is 0 or absent).
String? walCheckpointWarning(int? busy) => busy == null || busy == 0
    ? null
    : 'the write-ahead log could not be truncated';
