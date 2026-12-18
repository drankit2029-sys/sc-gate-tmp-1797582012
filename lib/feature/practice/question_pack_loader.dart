/// Loads bundled question packs into the local bank (additive, v3).
///
/// Packs ship as assets (the curated seed and the compiler-generated pack);
/// loading is idempotent because every question id is stable and written with
/// an upsert. Parsing lives in the pure-Dart core
/// (`lib/core/question/question.dart`) so invalid entries are skipped and
/// reported instead of crashing the screen. A missing pack file is recorded
/// as a per-pack error and does not stop the other packs from loading.
library;

import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../../core/question/question.dart';
import '../../core/question/stable_hash.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/study_repository.dart';

/// Outcome of one load.
final class QuestionPackLoadResult {
  const QuestionPackLoadResult({
    required this.inserted,
    required this.errors,
    this.packErrors = const <String, String>{},
  });

  final int inserted;

  /// `entry index -> validation message` for skipped questions.
  final Map<int, String> errors;

  /// `asset path -> failure message` for packs that could not be read.
  final Map<String, String> packErrors;
}

/// Loads the bundled packs only when nothing is served yet.
///
/// Practice and quick test load explicitly; other entry points (a bank mock
/// started from OMR on a fresh install) used to read an empty bank. The load
/// is idempotent and skipped once any question is published. Returns null
/// when nothing was loaded.
Future<QuestionPackLoadResult?> ensureBundledQuestionsLoaded(
  QuestionRepository repository, {
  QuestionPackLoader? loader,
}) async {
  if (await repository.countQuestions() > 0) return null;
  return (loader ?? QuestionPackLoader(repository: repository)).load();
}

/// Packs at least this large are parsed on a worker isolate (see [load]).
const int _offThreadParseBytes = 2 * 1024 * 1024;

/// Reads JSON question packs and upserts them into the bank.
class QuestionPackLoader {
  QuestionPackLoader({
    required this.repository,
    AssetBundle? bundle,
    List<String>? assetPaths,
    this.settings,
  }) : _bundle = bundle ?? rootBundle,
       assetPaths =
           assetPaths ??
           const <String>[
             'assets/question_bank/seed_questions.json',
             'assets/question_bank/generated_v1.json',
             'assets/question_bank/generated_v2.json',
             'assets/question_bank/authored_v1.json',
           ];

  final QuestionRepository repository;
  final AssetBundle _bundle;
  final List<String> assetPaths;

  /// Optional stamp store. With it, a pack whose content already loaded
  /// unchanged is skipped instead of re-parsed and re-upserted on every
  /// screen mount; without it every load runs, as before.
  final SettingsRepository? settings;

  Future<QuestionPackLoadResult> load() async {
    var inserted = 0;
    final errors = <int, String>{};
    final packErrors = <String, String>{};
    final now = DateTime.now().toUtc();
    for (final path in assetPaths) {
      final String raw;
      try {
        raw = await _bundle.loadString(path);
      } catch (_) {
        packErrors[path] = 'pack asset could not be read';
        continue;
      }
      // The bank upsert is idempotent but not free: at a million questions a
      // re-parse and re-write on every screen mount is the jank. A stamp of
      // the exact content lets an unchanged bundled pack be skipped.
      final stamp = '${raw.length}:${stableHash(raw)}';
      final stampKey = 'bank.pack.$path';
      // Settings values are JSON-encoded text; compare like with like.
      final storedStamp = jsonEncode(stamp);
      try {
        final unchanged = await settings?.getJson(stampKey) == storedStamp;
        // The stamp is cache, not data: a restored backup carries it even
        // though the questions table is rebuilt from assets, so an empty
        // bank must never be skipped.
        if (unchanged && await repository.countQuestions() > 0) continue;
      } catch (_) {
        // An unreadable stamp just means a reload.
      }
      // 38 MB of JSON at 31k questions is seconds of work: parsing it on
      // the UI isolate froze the first Practice/OMR open (r89 panel). Only
      // large packs pay the isolate cost (the web target has none at all),
      // so small packs - and widget tests, whose fake-async zone cannot
      // complete a real isolate - keep parsing inline.
      final parsed = !kIsWeb && raw.length >= _offThreadParseBytes
          ? await Isolate.run(() => parseQuestionPack(raw))
          : parseQuestionPack(raw);
      errors.addAll(parsed.errors);
      // One transaction, but written in chunks of parsed questions: a
      // single 31k-row batch held every companion at once on a low-end
      // phone (r89 panel).
      const chunk = 2000;
      for (var start = 0; start < parsed.questions.length; start += chunk) {
        final end = start + chunk > parsed.questions.length
            ? parsed.questions.length
            : start + chunk;
        final entries = [
          for (final q in parsed.questions.sublist(start, end))
            QuestionsCompanion.insert(
              id: q.id,
              exam: q.exam,
              examMask: Value(q.examMask),
              subject: q.subject,
              chapterId: q.chapterId,
              topicId: Value(q.topicId),
              conceptId: Value(q.conceptId),
              type: q.type.code,
              difficulty: q.difficulty,
              stemJson: jsonEncode({
                'text': q.stem,
                if (q.imageAsset != null) 'image': q.imageAsset,
                if (q.imageCaption != null) 'caption': q.imageCaption,
                if (q.imageAlt != null) 'alt': q.imageAlt,
              }),
              optionsJson: Value(
                q.options.isEmpty
                    ? null
                    : jsonEncode([for (final o in q.options) o.toJson()]),
              ),
              answerJson: jsonEncode(q.answer.toJson()),
              solutionJson: Value(
                q.solutionSteps.isEmpty
                    ? null
                    : jsonEncode({'steps': q.solutionSteps}),
              ),
              explanation: Value(q.explanation),
              tagsJson: Value(jsonEncode(q.tags)),
              source: Value(q.source),
              isParametric: Value(q.isParametric),
              templateId: Value(q.templateId),
              parentId: Value(q.parentId),
              status: Value(q.status),
              version: Value(q.version),
              canonicalHash: Value(q.canonicalHash),
              randomKey: Value(stableHash(q.id) & 0x7fffffff),
              createdAt: now,
            ),
        ];
        await repository.upsertQuestions(entries);
        inserted += entries.length;
      }
      try {
        await settings?.setJson(stampKey, storedStamp);
      } catch (_) {
        // The load happened; only the next skip is lost.
      }
    }
    return QuestionPackLoadResult(
      inserted: inserted,
      errors: errors,
      packErrors: packErrors,
    );
  }
}
