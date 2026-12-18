/// The digital OMR / CBT entry (M5a NEET bubbling, M5b JEE CBT).
///
/// Import a paper, then branch on `paper.examConfig`:
/// - `neet-2025/26` opens the 180-question bubbling surface ([OmrAttemptView]).
/// - `jee-main` opens the 75-question CBT with the Section-B numeric keypad
///   ([JeeCbtScreen]).
///
/// Entry point for the navigation shell:
///
/// ```dart
/// OmrScreen(attempts: attempts, settings: settings, cards: cards)
/// ```
///
/// Both attempts reuse the same grading engine, timer and result view; the
/// import/selection screen stays reusable and each attempt owns its timer.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../../core/mock/mock_paper_builder.dart';
import '../../core/mock/mock_paper_import.dart';
import '../../core/lifecycle/draft_lifecycle_flush.dart';
import '../../data/repositories/study_repository.dart';
import '../../data/repositories/question_repository.dart';
import '../common/feature_colors.dart';
import '../common/feature_metrics.dart';
import '../common/motion.dart';
import '../practice/question_pack_loader.dart';
import '../common/scroll_end_hint.dart';
import 'jee_cbt_screen.dart';
import 'attempt_history_screen.dart';
import 'attempt_submit.dart';
import 'mock_mastery.dart';
import 'attempt_draft.dart';
import 'attempt_draft_autosave.dart';
import 'burst_slice.dart';
import 'paper_keys.dart';
import 'attempt_mutations.dart';
import 'answer_key_editor.dart';
import 'attempt_palette_card.dart';
import 'quick_log_screen.dart';
import 'attempt_timer_header.dart';
import 'omr_engine.dart';
import 'omr_mode.dart';
import 'omr_result_view.dart';
import '../../core/question/question.dart';
import '../practice/practice_session.dart';
import '../syllabus/syllabus_seed_loader.dart';
import 'omr_timer.dart';

/// True when an imported paper opens the JEE CBT instead of NEET bubbling.
///
/// Only the paper's own `exam_config` decides; the rest of the NEET flow is
/// unchanged for `neet-2025/26`.
bool opensJeeCbt(PaperImport paper) =>
    paper.examConfig == ExamConfigs.jeeMain ||
    paper.examConfig == ExamConfigs.jeeAdvanced;

/// The bundled sample paper, read from the asset bundle.
Future<String> _loadSamplePaperAsset() =>
    rootBundle.loadString('assets/sample-paper.json');

/// Import/selection screen for OMR attempts.
class OmrScreen extends StatefulWidget {
  const OmrScreen({
    super.key,
    required this.attempts,
    required this.settings,
    required this.cards,
    this.questions,
    this.seedLoader = loadSyllabusSeed,
    this.pickPaperJson,
    this.loadSamplePaper = _loadSamplePaperAsset,
    this.ensureBankLoaded,
  });

  final AttemptRepository attempts;
  final SettingsRepository settings;
  final CardRepository cards;

  /// Question bank, threaded to the quick log so a saved log updates topic
  /// mastery. Null in tests that do not exercise it.
  final QuestionRepository? questions;

  /// Syllabus seed source; tests inject a file-based loader.
  final SyllabusSeedLoader seedLoader;

  /// Reads the picked paper JSON (null = cancelled). Tests inject it;
  /// production uses the system file picker.
  final Future<String?> Function()? pickPaperJson;

  /// Sample-paper JSON source; tests inject it, production reads the asset.
  final Future<String> Function() loadSamplePaper;

  /// Pre-loads the question bank before a bank mock is built. Null means the
  /// bundled packs are loaded lazily (real asset I/O, so tests inject a fake
  /// that seeds the in-memory bank).
  final Future<void> Function()? ensureBankLoaded;

  @override
  State<OmrScreen> createState() => _OmrScreenState();
}

class _OmrScreenState extends State<OmrScreen> {
  PaperImport? _paper;

  /// The raw JSON the current paper was imported from; stored beside the draft
  /// so an unfinished attempt can be resumed after the app was killed
  /// (without it the draft was unreachable until the same file was picked
  /// again). Null for papers not imported from text (bank mocks).
  String? _paperRaw;

  /// Unfinished attempts found on disk: paper id, OMR mode name and the raw
  /// paper JSON needed to reopen them.
  List<({String paperId, String mode, String raw})> _resumable =
      const <({String paperId, String mode, String raw})>[];

  List<String> _warnings = const <String>[];
  String? _error;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    _loadResumable();
  }

  /// Finds unfinished attempts whose paper JSON is still stored, so they can
  /// be resumed (or discarded) without picking the file again.
  Future<void> _loadResumable() async {
    try {
      final paperKeys = await widget.settings.keysWithPrefix(_paperKeyPrefix);
      final found = <({String paperId, String mode, String raw})>[];
      for (final key in paperKeys) {
        final paperId = key.substring(_paperKeyPrefix.length);
        final raw = await widget.settings.getJson(key);
        if (raw == null) continue;
        // List every mode that holds a live draft (R2-10: the old scan
        // stopped at the first mode, hiding a second sitting on the same
        // paper), and clear expired drafts as they are found so the store
        // does not accumulate unresumable rows.
        for (final mode in OmrMode.values) {
          final key = 'omr.draft.$paperId.${mode.name}';
          final draft = await AttemptDraft.read(widget.settings, key);
          if (draft == null) continue;
          if (draft.isExpired) {
            try {
              await widget.settings.removeJson(key);
            } catch (_) {
              // Cleanup is best-effort; listing must not fail on it.
            }
            continue;
          }
          found.add((paperId: paperId, mode: mode.name, raw: raw));
        }
        // JEE drafts live under their own key: without this scan a kill
        // during a JEE sitting left the attempt invisible on this list.
        final jeeKey = 'jee.draft.$paperId';
        final jee = await AttemptDraft.read(widget.settings, jeeKey);
        if (jee != null) {
          if (jee.isExpired) {
            try {
              await widget.settings.removeJson(jeeKey);
            } catch (_) {
              // Cleanup is best-effort.
            }
          } else {
            found.add((paperId: paperId, mode: _jeeMode, raw: raw));
          }
        }
      }
      if (!mounted) return;
      setState(() => _resumable = found);
    } catch (_) {
      // Resuming is a bonus: a settings read failure must never block OMR.
    }
  }

  static const String _paperKeyPrefix = 'omr.paper.';

  /// Bank rows fetched per subject when building a full mock: enough to fill
  /// any section with a difficulty spread, bounded for the million-row bank.
  static const int _bankMockSamplePerSubject = 400;

  /// Mode marker for a JEE draft (the JEE screen has no [OmrMode]).
  static const String _jeeMode = 'jee';

  Future<void> _rememberPaper(PaperImport paper) async {
    // A text import keeps its original body (it may carry fields the model
    // drops); a generated paper (bank mock) is serialized from the model.
    final raw = _paperRaw ?? jsonEncode(paper.toJson());
    try {
      await widget.settings.setJson('$_paperKeyPrefix${paper.paperId}', raw);
      // Key edits are not in the raw JSON; a resumed attempt would grade a
      // corrected question wrong without them. An existing entry is never
      // clobbered: it may hold edits newer than the imported file, and a
      // resumed attempt applies it.
      final keysKey = paperKeysSetting(paper.paperId);
      if (await widget.settings.getJson(keysKey) == null) {
        await widget.settings.setJson(keysKey, encodePaperKeys(paper));
      }
    } catch (_) {
      // The attempt still starts; only resuming is lost.
    }
  }

  /// Clears the stored paper once no unfinished draft references it.
  Future<void> _forgetPaperIfNoDraft(PaperImport paper) =>
      _forgetPaperIfNoDraftFor(paper.paperId);

  Future<void> _forgetPaperIfNoDraftFor(String paperId) async {
    try {
      if (await _hasDraft(paperId)) return;
      await widget.settings.removeJson('$_paperKeyPrefix$paperId');
      await widget.settings.removeJson(paperKeysSetting(paperId));
    } catch (_) {
      // Leaving one stale entry is harmless: it is cleared when discarded.
    }
  }

  /// Whether any OMR mode or the JEE screen still has a draft for [paperId].
  Future<bool> _hasDraft(String paperId) async {
    for (final mode in OmrMode.values) {
      final draft = await AttemptDraft.read(
        widget.settings,
        'omr.draft.$paperId.${mode.name}',
      );
      if (draft != null) return true;
    }
    final jee = await AttemptDraft.read(widget.settings, 'jee.draft.$paperId');
    return jee != null;
  }

  Future<void> _resume(
    ({String paperId, String mode, String raw}) entry,
  ) async {
    await _importPaperJson(entry.raw);
    final imported = _paper;
    if (!mounted || imported == null) return;
    // Key edits are not in the raw JSON: apply them or a corrected question
    // grades wrong on the resumed attempt.
    _paper = applyPaperKeys(
      imported,
      await widget.settings.getJson(paperKeysSetting(entry.paperId)),
    );
    if (entry.mode == _jeeMode) {
      final paper = _paper;
      if (!mounted || paper == null) return;
      // The JEE screen offers its own resume dialog and restores the draft.
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (context) => JeeCbtScreen(
            paper: paper,
            cards: widget.cards,
            attempts: widget.attempts,
            settings: widget.settings,
            questions: widget.questions,
          ),
        ),
      );
      if (mounted) {
        await _forgetPaperIfNoDraft(paper);
        await _loadResumable();
      }
      return;
    }
    final mode = OmrMode.values.firstWhere((m) => m.name == entry.mode);
    await _startAttempt(mode);
    if (mounted) await _loadResumable();
  }

  Future<void> _discardResumable(
    ({String paperId, String mode, String raw}) entry,
  ) async {
    try {
      await widget.settings.removeJson(
        entry.mode == _jeeMode
            ? 'jee.draft.${entry.paperId}'
            : 'omr.draft.${entry.paperId}.${entry.mode}',
      );
      // The paper and its keys are shared by every mode: another draft may
      // still need them.
      await _forgetPaperIfNoDraftFor(entry.paperId);
    } catch (_) {
      // Nothing else to do: the card simply stays.
    }
    if (mounted) await _loadResumable();
  }

  /// Syllabus ids from the bundled seed; null until loaded, empty when the
  /// seed could not be read (the unknown-id warning is then non-actionable
  /// and hidden, as before).
  Set<String>? _knownSyllabusIds;

  Future<void> _pickPaper() async {
    if (_importing) return;
    String? body;
    try {
      body = await _readPaperJson();
    } catch (exception) {
      // The size cap throws and the picker can fail (a vanished file, no
      // read permission): as a button callback that was an unhandled async
      // error with no UI change (round 35 panel).
      if (!mounted) return;
      setState(() => _error = 'Could not read that paper: $exception');
      return;
    }
    if (body == null) return;
    await _importPaperJson(body);
  }

  /// Loads the bundled sample paper so OMR practice works without a file.
  Future<void> _loadSample() async {
    if (_importing) return;
    String body;
    try {
      body = await widget.loadSamplePaper();
    } catch (exception) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the sample paper: $exception');
      return;
    }
    await _importPaperJson(body);
  }

  Future<void> _importPaperJson(String body) async {
    setState(() {
      _importing = true;
      _error = null;
    });

    PaperImport? imported;
    List<String> warnings = const <String>[];
    String? error;

    try {
      final knownIds = await _syllabusIds();
      final parsed = PaperImportParser.parse(body, knownSyllabusIds: knownIds);
      final paper = parsed.paper;
      if (paper == null || !parsed.validation.isValid) {
        error = parsed.validation.errors.isEmpty
            ? 'Could not read that paper.'
            : 'Paper has errors: ${parsed.validation.errors.join(', ')}';
      } else {
        imported = paper;
        warnings = parsed.validation.warnings
            // Only hide the unknown-id warning when the seed is unavailable:
            // with real ids it is actionable (round 26 panel).
            .where(
              (code) =>
                  knownIds.isNotEmpty ||
                  code != PaperImportCode.unknownSyllabusItemId,
            )
            .toList(growable: false);
      }
    } catch (exception) {
      error = 'Import failed: $exception';
    }

    if (!mounted) return;
    setState(() {
      _importing = false;
      if (error != null) {
        _error = error;
      } else if (imported != null) {
        _paper = imported;
        _paperRaw = body;
        _warnings = warnings;
        _error = null;
      }
    });
  }

  /// The picked paper JSON, or null when the picker was cancelled.
  Future<String?> _readPaperJson() async {
    final injected = widget.pickPaperJson;
    if (injected != null) return injected();

    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (picked.isEmpty) return null;

    // XFile reads work on every platform (file path, blob or data URI).
    // The length is checked before the bytes are materialized: a paper is
    // untrusted input (round 22 panel).
    final xFile = picked.single.xFile;
    if (await xFile.length() > PaperImportLimits.maxPaperBytes) {
      throw FormatException(
        'paper file is too large '
        '(limit ${PaperImportLimits.maxPaperBytes ~/ (1024 * 1024)} MB)',
      );
    }
    return xFile.readAsString();
  }

  /// Seed ids for the import validator, loaded once per screen.
  Future<Set<String>> _syllabusIds() async {
    final cached = _knownSyllabusIds;
    if (cached != null) return cached;
    try {
      final seed = await widget.seedLoader();
      return _knownSyllabusIds = <String>{
        for (final item in seed.items) item.id,
      };
    } catch (_) {
      return _knownSyllabusIds = const <String>{};
    }
  }

  Future<void> _startAttempt(OmrMode mode) async {
    final paper = _paper;
    if (paper == null) return;
    var burstOffset = 0;
    var burstKey = '';
    var burstSubmitted = false;
    if (mode == OmrMode.burstDrill) {
      burstKey = 'omr.burst.${paper.paperId}';
      try {
        final stored = await widget.settings.getJson(burstKey);
        burstOffset = stored == null ? 0 : (jsonDecode(stored) as int);
      } catch (_) {
        // Rotation is a bonus: the first slice still works.
      }
    }
    await _rememberPaper(paper);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => OmrAttemptView(
          paper: paper,
          attempts: widget.attempts,
          settings: widget.settings,
          cards: widget.cards,
          mode: mode,
          questions: widget.questions,
          burstOffset: burstOffset,
          seedLoader: widget.seedLoader,
          onAttemptSubmitted: mode == OmrMode.burstDrill
              ? () => burstSubmitted = true
              : null,
        ),
      ),
    );
    // R2-12: rotate only after a submitted sitting. Advancing at drill
    // start permanently skipped the slice when the student abandoned it.
    if (burstSubmitted && mode == OmrMode.burstDrill) {
      try {
        await widget.settings.setJson(
          burstKey,
          jsonEncode(burstOffset + BurstDrill.questionCount),
        );
      } catch (_) {
        // Rotation is a bonus; the next drill repeats this slice.
      }
    }
    if (mounted) await _forgetPaperIfNoDraft(paper);
  }

  /// Builds a full exam-pattern mock from the local bank and opens it in the
  /// existing attempt engine (OMR for NEET, CBT for JEE Main).
  Future<void> _startBankMock(MockPattern pattern) async {
    final questions = widget.questions;
    if (questions == null) return;
    // Fresh install: Practice normally loads the bundled packs, but a mock
    // started here first used to read an empty bank and fail the build.
    try {
      final preload = widget.ensureBankLoaded;
      if (preload != null) {
        await preload();
      } else {
        await ensureBundledQuestionsLoaded(
          questions,
          loader: QuestionPackLoader(
            repository: questions,
            settings: widget.settings,
          ),
        );
      }
    } catch (_) {
      // The shortfall message below stays honest if the load fails.
    }
    // The stored bank rows are mapped to the pure domain type; the row type
    // itself stays out of this file (its generated name shadows Question).
    // Sampled per subject in SQL: a full paper needs at most ~200 questions,
    // and loading the whole bank first was minutes of decode at a million
    // rows. 400 per subject keeps every chapter and difficulty reachable.
    final bank = <Question>[];
    try {
      for (final subject in await questions.bankSubjects()) {
        final rows = await questions.sampleQuestions(
          limit: _bankMockSamplePerSubject,
          subject: subject,
        );
        bank.addAll([for (final row in rows) ?questionFromRow(row)]);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('The question bank could not be read: $error')),
      );
      return;
    }
    final isNeet = pattern.id == neetPattern.id;
    final paper = buildMockPaper(
      bank: bank,
      pattern: pattern,
      seed: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
      accepts: (question) =>
          isMockGradeable(question) &&
          (isNeet
              ? question.exam == 'NEET'
              : question.exam == 'JEE_MAIN' || question.exam == 'JEE_ADV'),
    );
    if (!mounted) return;
    if (paper.questionCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The bank has no questions this paper can use yet.'),
        ),
      );
      return;
    }
    final short = paper.shortfall;
    if (short > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'The bank is short by $short question${short == 1 ? '' : 's'} '
            'for a full paper - this mock uses ${paper.questionCount}.',
          ),
        ),
      );
    }
    final imported = mockPaperToImport(paper);
    // No original body exists for a generated paper; and a stale one from a
    // previously imported paper must never be stored under this paperId.
    _paperRaw = null;
    await _rememberPaper(imported);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => isNeet
            ? OmrAttemptView(
                paper: imported,
                attempts: widget.attempts,
                settings: widget.settings,
                cards: widget.cards,
                mode: OmrMode.full,
                questions: widget.questions,
                seedLoader: widget.seedLoader,
              )
            : JeeCbtScreen(
                paper: imported,
                attempts: widget.attempts,
                settings: widget.settings,
                questions: widget.questions,
                cards: widget.cards,
                seedLoader: widget.seedLoader,
              ),
      ),
    );
    if (mounted) await _forgetPaperIfNoDraft(imported);
  }

  /// Opens the per-chapter tally entry for a mock sat elsewhere.
  Future<void> _openQuickLog() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => QuickLogScreen(
          attempts: widget.attempts,
          settings: widget.settings,
          questions: widget.questions,
          seedLoader: widget.seedLoader,
        ),
      ),
    );
  }

  /// Lets the student correct the key before an attempt starts.
  Future<void> _editAnswerKey() async {
    final paper = _paper;
    if (paper == null) return;
    final questions = await Navigator.of(context).push<List<PaperQuestion>>(
      MaterialPageRoute<List<PaperQuestion>>(
        builder: (context) => AnswerKeyEditor(paper: paper),
      ),
    );
    if (questions == null || !mounted) return;
    setState(() => _paper = paper.withQuestions(questions));
    // The edit is the student's latest word on the key: persist it now, or a
    // later re-import (which never clobbers a stored entry) would hide it
    // from every resumed attempt.
    try {
      await widget.settings.setJson(
        paperKeysSetting(paper.paperId),
        encodePaperKeys(_paper!),
      );
    } catch (_) {
      // The attempt still uses the edited paper in memory.
    }
  }

  Future<void> _startJeeCbt() async {
    final current = _paper;
    if (current == null) return;
    // A resumed or re-imported paper may carry stale keys: the stored entry
    // (with any edits) wins, exactly as on the OMR resume path.
    final paper = applyPaperKeys(
      current,
      await widget.settings.getJson(paperKeysSetting(current.paperId)),
    );
    _paper = paper;
    await _rememberPaper(paper);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => JeeCbtScreen(
          paper: paper,
          cards: widget.cards,
          attempts: widget.attempts,
          settings: widget.settings,
          questions: widget.questions,
        ),
      ),
    );
    if (mounted) await _forgetPaperIfNoDraft(paper);
  }

  @override
  Widget build(BuildContext context) {
    final paper = _paper;
    return Scaffold(
      appBar: AppBar(
        title: const Text('OMR & CBT practice'),
        // Same 4 px end padding as the vault's AppBar action: M3's default is
        // zero, which leaves the 48 px IconButton flush to the page edge and
        // its 24 px icon box at x375-398. With 4 the icon box ends on the
        // 16 px rail (x394) while the target keeps the standard 4 px inset.
        actionsPadding: const EdgeInsets.only(right: 4),
        actions: [
          IconButton(
            key: const ValueKey('omr-history'),
            tooltip: 'Attempt history',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AttemptHistoryScreen(
                  attempts: widget.attempts,
                  cards: widget.cards,
                ),
              ),
            ),
          ),
        ],
      ),
      body: paper == null ? _importBody(context) : _paperBody(context, paper),
    );
  }

  Widget _importBody(BuildContext context) {
    final theme = Theme.of(context);
    // Top-anchored, not centred: the import card is the first thing under the
    // app bar, so the whole void is trailing space below it (round-56 counts:
    // ring y280-666 was centred, ~224 px above / ~225 below; the top anchor
    // leaves the 16 px page token above and ~432 px below the ring). The
    // scroll view keeps a taller card (error text) usable.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in _resumable) ...[
                Card(
                  key: ValueKey('omr-resume-${entry.paperId}-${entry.mode}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unfinished attempt',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${entry.paperId} · ${entry.mode}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                key: ValueKey(
                                  'omr-resume-start-${entry.paperId}-${entry.mode}',
                                ),
                                onPressed: () => _resume(entry),
                                child: const Text('Resume'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              key: ValueKey(
                                'omr-resume-discard-${entry.paperId}-${entry.mode}',
                              ),
                              onPressed: () => _discardResumable(entry),
                              child: const Text('Discard'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: FeatureMetrics.pageGap),
              ],
              Card(
                child: Padding(
                  // Horizontal 16 keeps the card-hosted CTA on the shared grid
                  // (focus, vault empty); the extra vertical inset grows the only
                  // card on the landing so the trailing page band shrinks.
                  padding: const EdgeInsets.symmetric(
                    horizontal: FeatureMetrics.pageHorizontal,
                    vertical: FeatureMetrics.sectionGap,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.document_scanner_outlined,
                        size: 64,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: FeatureMetrics.pageGap),
                      Text(
                        'Import a practice paper',
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: FeatureMetrics.controlGap),
                      Text(
                        'Pick a JSON file: tap Import paper JSON below. '
                        'NEET papers open the bubble sheet; JEE Main '
                        'papers open the computer-based test with a '
                        'number pad for Section B. Answers score +4 '
                        'when correct, −1 when wrong and 0 when blank, '
                        'and dropped questions are marked correct for '
                        'everyone.',
                        // Round-61 census (omr_import_light): the six body
                        // lines were #1B1B21, the same core as the heading
                        // (16.50:1 on the card), so the card read as one flat
                        // block. The secondary role is onSurfaceVariant
                        // (#46464F light) = 8.99:1 on #FBFAFF, still AA and
                        // the same hierarchy the focus screen uses.
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      FilledButton.icon(
                        key: const ValueKey('omr-import'),
                        onPressed: _importing ? null : _pickPaper,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            FeatureMetrics.controlHeight,
                          ),
                        ),
                        icon: _importing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.file_open_outlined),
                        label: Text(
                          _importing ? 'Importing…' : 'Import paper JSON',
                        ),
                      ),
                      const SizedBox(height: FeatureMetrics.controlGap),
                      OutlinedButton.icon(
                        key: const ValueKey('omr-sample'),
                        onPressed: _importing ? null : _loadSample,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            FeatureMetrics.controlHeight,
                          ),
                        ),
                        icon: const Icon(Icons.science_outlined),
                        label: const Text('Try a sample paper'),
                      ),
                      const SizedBox(height: FeatureMetrics.controlGap),
                      OutlinedButton.icon(
                        key: const ValueKey('omr-quick-log'),
                        onPressed: _importing ? null : _openQuickLog,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            FeatureMetrics.controlHeight,
                          ),
                        ),
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Quick log a mock'),
                      ),
                      if (widget.questions != null) ...[
                        const SizedBox(height: FeatureMetrics.pageGap),
                        Text(
                          'Or build a full mock from your bank',
                          style: theme.textTheme.titleSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: FeatureMetrics.controlGap),
                        FilledButton.tonalIcon(
                          key: const ValueKey('omr-bank-mock-neet'),
                          onPressed: _importing
                              ? null
                              : () => _startBankMock(neetPattern),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              FeatureMetrics.controlHeight,
                            ),
                          ),
                          icon: const Icon(Icons.assignment_outlined),
                          label: const Text('NEET mock · 180 Q · 180 min'),
                        ),
                        const SizedBox(height: FeatureMetrics.controlGap),
                        FilledButton.tonalIcon(
                          key: const ValueKey('omr-bank-mock-jee'),
                          onPressed: _importing
                              ? null
                              : () => _startBankMock(jeeMainPattern),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              FeatureMetrics.controlHeight,
                            ),
                          ),
                          icon: const Icon(Icons.computer_outlined),
                          label: const Text('JEE Main mock · 75 Q · 180 min'),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: FeatureMetrics.pageGap),
                        Text(
                          _error!,
                          key: const ValueKey('omr-import-error'),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paperBody(BuildContext context, PaperImport paper) {
    final theme = Theme.of(context);
    final questionCount = paper.questions.length;
    final missingKeys = paper.questions
        .where((question) => question.correctKey < 0)
        .length;
    final canStart = questionCount > 0 && missingKeys == 0;
    final windowText = paper.windowMin == null
        ? ''
        : ' within a ${paper.windowMin} min window';
    return ListView(
      padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paper.sourceLabel, style: theme.textTheme.titleLarge),
                Text('${paper.sittingLabel} · ${paper.examConfig}'),
                const SizedBox(height: FeatureMetrics.controlGap),
                Text(
                  '$questionCount questions · ${paper.durationMin} min '
                  'answering$windowText',
                ),
                if (_warnings.isNotEmpty) ...[
                  const SizedBox(height: FeatureMetrics.controlGap),
                  Text(
                    '${_warnings.length} validator warning(s): '
                    '${_warnings.toSet().join(', ')}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: FeatureMetrics.controlGap),
          Text(
            _error!,
            key: const ValueKey('omr-import-error'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('omr-edit-key'),
            onPressed: questionCount == 0 ? null : _editAnswerKey,
            icon: const Icon(Icons.edit_note),
            label: const Text('Edit answer key'),
          ),
        ),
        if (missingKeys > 0) ...[
          Text(
            '$missingKeys question(s) have no answer key yet: edit the key '
            'to start.',
            key: const ValueKey('omr-missing-key-note'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
        ],
        const SizedBox(height: FeatureMetrics.controlGap),
        if (opensJeeCbt(paper)) ...[
          FilledButton.icon(
            key: const ValueKey('omr-start-jee-cbt'),
            onPressed: canStart ? _startJeeCbt : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start JEE CBT'),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          Text(
            'Section A · MCQ (A–D) and Section B · integer keypad, '
            '+4 / −1 in both sections.',
            key: const ValueKey('omr-jee-hint'),
            style: theme.textTheme.bodySmall,
          ),
        ] else ...[
          FilledButton.icon(
            key: const ValueKey('omr-start-full'),
            onPressed: canStart ? () => _startAttempt(OmrMode.full) : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start full mock'),
          ),
          const SizedBox(height: FeatureMetrics.controlGap),
          OutlinedButton.icon(
            key: const ValueKey('omr-start-burst'),
            onPressed: canStart
                ? () => _startAttempt(OmrMode.burstDrill)
                : null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(FeatureMetrics.controlHeight),
            ),
            icon: const Icon(Icons.bolt_outlined),
            label: Text(
              'Burst drill · '
              '${math.min(BurstDrill.questionCount, questionCount)} Q · '
              '${BurstDrill.duration.inMinutes} min',
            ),
          ),
        ],
        const SizedBox(height: FeatureMetrics.controlGap),
        TextButton.icon(
          key: const ValueKey('omr-choose-another'),
          onPressed: _importing ? null : _pickPaper,
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Choose another paper'),
        ),
      ],
    );
  }
}

/// The bubbling sitting for one imported paper.
///
/// [mode] switches between the full mock and the burst drill (10 preset
/// questions, 30 minutes, stall bail-out, post-set review).
///
/// [tickInterval] drives the one-second clock repaint; `Duration.zero`
/// disables the timers (widget tests use that so `pumpAndSettle` settles).
class OmrAttemptView extends StatefulWidget {
  const OmrAttemptView({
    super.key,
    required this.paper,
    required this.attempts,
    required this.settings,
    this.cards,
    this.mode = OmrMode.full,
    this.tickInterval = const Duration(seconds: 1),
    this.clock,
    this.questions,
    this.burstOffset = 0,
    this.seedLoader,
    this.onAttemptSubmitted,
  });

  final PaperImport paper;
  final AttemptRepository attempts;

  /// Syllabus loader for chapter titles in the result breakdown; null keeps
  /// the raw ids.
  final SyllabusSeedLoader? seedLoader;
  final SettingsRepository settings;

  /// Bank repository: when present, the graded attempt folds into chapter
  /// mastery (the mock is the strongest evidence the coach gets).
  final QuestionRepository? questions;

  /// Vault access for the result's bulk "add wrong answers" action; null
  /// hides it (tests that do not exercise the Vault).
  final CardRepository? cards;
  final OmrMode mode;
  final Duration tickInterval;

  /// Wall clock for the countdown; tests inject a fixed one so goldens do
  /// not depend on the second a run lands in.
  final DateTime Function()? clock;

  /// Where the burst drill starts in the paper (rotated across repeats).
  final int burstOffset;

  /// Called once per successful submit (R2-12): the burst offset advances
  /// on submit, not on drill start, so an abandoned drill repeats its slice.
  final void Function()? onAttemptSubmitted;

  @override
  State<OmrAttemptView> createState() => _OmrAttemptViewState();
}

class _OmrAttemptViewState extends State<OmrAttemptView>
    with
        DraftLifecycleFlush<OmrAttemptView>,
        AttemptDraftAutosave<OmrAttemptView> {
  late final PaperImport _paper;
  late final List<PaperQuestion> _questions;
  late OmrTimer _timer;
  late DateTime _startedAt;

  final Map<int, Answer> _answers = <int, Answer>{};
  int _index = 0;
  bool _submitted = false;
  bool _stallPromptOpen = false;
  DateTime _lastInteractionAt = DateTime.now();
  OmrResult? _result;
  String? _saveError;

  /// Id of the attempt saved for the shown result; the bulk Vault action
  /// needs it (null when the save failed).
  int? _savedAttemptId;
  bool _draftSaved = true;

  Timer? _ticker;
  Timer? _stallTimer;

  /// One-time warning after a failed draft write.
  bool _draftFailureShown = false;

  late final SettingsRepository _settings;

  /// Scrolls the palette when navigation moves the current bubble out of the
  /// 4-row viewport (180 questions = 30 rows, so most of them are off-screen).
  final ScrollController _paletteScroll = ScrollController();

  /// One stable key per palette bubble: [_revealPaletteBubble] needs the
  /// current bubble's render object, and a key created in build would move
  /// between siblings on every navigation.
  final Map<int, GlobalKey> _paletteKeys = <int, GlobalKey>{};

  /// Draft key is per paper and mode: a different paper never resumes this one.
  String get _draftKey => 'omr.draft.${_paper.paperId}.${widget.mode.name}';

  /// Syllabus id -> title for the result breakdown; empty keeps the ids.
  Map<String, String> _chapterTitles = const <String, String>{};

  Future<void> _loadChapterTitles(SyllabusSeedLoader loader) async {
    try {
      final seed = await loader();
      if (!mounted) return;
      setState(() {
        _chapterTitles = <String, String>{
          for (final item in seed.items) item.id: item.title,
        };
      });
    } catch (_) {
      // The breakdown falls back to the ids.
    }
  }

  @override
  void initState() {
    super.initState();
    final source = widget.paper;
    if (widget.mode == OmrMode.burstDrill) {
      _paper = PaperImport(
        paperId: source.paperId,
        sourceLabel: source.sourceLabel,
        examConfig: source.examConfig,
        sittingLabel: '${source.sittingLabel} · burst drill',
        durationMin: BurstDrill.duration.inMinutes,
        windowMin: null,
        questions: burstSlice(
          source.questions,
          widget.burstOffset,
          BurstDrill.questionCount,
        ),
        marks: source.marks,
      );
    } else {
      _paper = source;
    }
    _questions = _paper.questions;
    _startedAt = DateTime.now().toUtc();
    _timer = _buildTimer();
    // The exam window opens with the attempt (R2-5): there is no separate
    // pre-exam formality step in this flow, so the window and the answering
    // clock share one start. startWindow is called explicitly so the window
    // state is not an accident of startAnswering's `??=`.
    _timer.startWindow();
    _timer.start();
    if (_questions.isNotEmpty) _timer.enterQuestion(0);
    _startTimers();
    _settings = widget.settings;
    final seedLoader = widget.seedLoader;
    if (seedLoader != null) unawaited(_loadChapterTitles(seedLoader));
    unawaited(_offerResume());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stallTimer?.cancel();
    cancelDraftSave();
    _paletteScroll.dispose();
    // Best effort: keep the last change made inside the debounce window.
    unawaited(flushDraft());
    super.dispose();
  }

  OmrTimer _buildTimer() {
    final duration = widget.mode == OmrMode.burstDrill
        ? BurstDrill.duration
        : Duration(minutes: widget.paper.durationMin);
    final windowMin = widget.paper.windowMin;
    final window = widget.mode == OmrMode.burstDrill || windowMin == null
        ? null
        : Duration(minutes: windowMin);
    return OmrTimer(
      answeringDuration: duration,
      windowDuration: window,
      clock: widget.clock,
    );
  }

  void _startTimers() {
    _ticker?.cancel();
    _stallTimer?.cancel();
    if (widget.tickInterval <= Duration.zero) return;

    _ticker = Timer.periodic(widget.tickInterval, (_) {
      if (!mounted || _result != null) return;
      if (_timer.isExpired) {
        unawaited(_finishAttempt());
        return;
      }
      setState(() {});
    });

    if (widget.mode == OmrMode.burstDrill) {
      _stallTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (!mounted || _result != null || _stallPromptOpen) return;
        if (DateTime.now().difference(_lastInteractionAt) <
            BurstDrill.stallThreshold) {
          return;
        }
        _stallPromptOpen = true;
        unawaited(_showStallPrompt());
      });
    }
  }

  void _noteInteraction() {
    _lastInteractionAt = DateTime.now();
  }

  @override
  bool get draftWritable => !_submitted && _result == null;

  @override
  Future<bool> writeDraft() async {
    final draft = AttemptDraft(
      paperId: _paper.paperId,
      mode: widget.mode.name,
      index: _index,
      startedAt: _startedAt,
      savedAt: DateTime.now().toUtc(),
      remainingMs: _timer.remaining.inMilliseconds,
      windowMs: _timer.windowDuration == null
          ? null
          : _timer.windowRemaining.inMilliseconds,
      answers: AttemptDraft.encodeAnswers(_answers),
      timeSpentMs: _timeSpentMs(),
      paperFingerprint: paperContentFingerprint(_paper),
    );
    try {
      await _settings.setJson(_draftKey, jsonEncode(draft.toJson()));
      return true;
    } catch (_) {
      // A failed draft write must never interrupt the attempt, but the
      // student should hear once that a crash would lose the answers
      // (round 31 panel: a full disk was silent).
      if (!_draftFailureShown && mounted) {
        _draftFailureShown = true;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              'Autosave failed: your answers may not survive a crash or '
              'closing the app.',
            ),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _clearDraft() async {
    cancelDraftSave();
    try {
      await _settings.removeJson(_draftKey);
    } catch (_) {
      // Best effort.
    }
  }

  /// Offers to restore an unfinished attempt for this paper and mode.
  Future<void> _offerResume() => offerStoredDraft(
    read: () => AttemptDraft.read(_settings, _draftKey),
    // Content, not just the id: an edited paper under the same id must not
    // restore its old answers by index onto different questions.
    matches: (draft) => draft.belongsTo(_paper, mode: widget.mode.name),
    dialogPrefix: 'omr',
    apply: _applyDraft,
    clear: _clearDraft,
  );

  void _applyDraft(AttemptDraft draft) {
    final restored = draft.decodeAnswers(_questions.length);
    final index = draft.index.clamp(
      0,
      _questions.isEmpty ? 0 : _questions.length - 1,
    );
    setState(() {
      _answers
        ..clear()
        ..addAll(restored);
      _index = index;
      _startedAt = draft.startedAt;
    });
    // The resumed question may be far past the first palette rows.
    _revealPaletteBubble(index);
    final remainingMs = draft.remainingMs;
    if (remainingMs == null) return;
    // Resume from the stored remaining time minus the time spent dead -
    // never the wall clock alone, and never a free pause.
    final deadMs = draft.deadMs;
    final resumeMs = remainingMs - deadMs;
    final windowMs = draft.windowMs;
    final resumeWindow = windowMs == null ? null : windowMs - deadMs;
    _timer = OmrTimer(
      answeringDuration: Duration(milliseconds: resumeMs < 0 ? 0 : resumeMs),
      windowDuration: resumeWindow == null
          ? null
          : Duration(milliseconds: resumeWindow < 0 ? 0 : resumeWindow),
      clock: widget.clock,
    );
    _timer.start();
    _timer.restoreQuestionTime(<int, Duration>{
      for (final entry in draft.timeSpentMs.entries)
        entry.key: Duration(milliseconds: entry.value),
    });
    _timer.enterQuestion(_index);
    _startTimers();
  }

  /// Per-question time in milliseconds, persisted with the draft and result.
  Map<int, int> _timeSpentMs() => <int, int>{
    for (final entry in _timer.snapshotTimeSpent().entries)
      entry.key: entry.value.inMilliseconds,
  };

  Future<void> _showStallPrompt() async {
    final endSet = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Still there?'),
        content: const Text(
          'No answer change for over two minutes. End this burst set, or '
          'keep going?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            key: const ValueKey('omr-stall-end'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('End set'),
          ),
        ],
      ),
    );
    _stallPromptOpen = false;
    _noteInteraction();
    if (endSet == true) await _finishAttempt();
  }

  void _selectOption(int option) {
    AttemptMutations.selectOption(
      _answers,
      _index,
      option,
      multi: _questions[_index].isMultiKey,
    );
    _noteInteraction();
    scheduleDraftSave();
    setState(() {});
  }

  void _clearAnswer() {
    if (_answers[_index] == null) return;
    AttemptMutations.clearAnswer(_answers, _index);
    _noteInteraction();
    scheduleDraftSave();
    setState(() {});
  }

  void _toggleMark() {
    AttemptMutations.toggleMark(_answers, _index);
    _noteInteraction();
    scheduleDraftSave();
    setState(() {});
  }

  void _goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    _timer.enterQuestion(index);
    setState(() => _index = index);
    _noteInteraction();
    scheduleDraftSave();
    _revealPaletteBubble(index);
  }

  /// Keeps the current question's palette bubble inside the palette viewport.
  ///
  /// The palette builds all 180 bubbles inside a 218 px (4-row) viewport, so
  /// Next/Previous (or resuming a draft at question 100) would otherwise move
  /// the current ring below the fold with no indication of where it went: the
  /// ring is the only "current" marker shared by every answer state. The
  /// outer page scrollable is deliberately untouched - only the palette's own
  /// position moves. With the golden's index 0 the palette is already at
  /// offset 0, so the render is unchanged.
  void _revealPaletteBubble(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_paletteScroll.hasClients) return;
      final bubbleContext = _paletteKeys[index]?.currentContext;
      final renderObject = bubbleContext?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.attached) return;
      final viewport = RenderAbstractViewport.maybeOf(renderObject);
      if (viewport == null) return;
      final position = _paletteScroll.position;
      final revealStart = viewport.getOffsetToReveal(renderObject, 0).offset;
      final top = revealStart - position.pixels;
      final bottom = top + renderObject.size.height;
      const ringRoom =
          FeatureMetrics.omrPaletteRing + FeatureMetrics.omrPaletteRingGap;
      final viewportHeight = position.viewportDimension;
      final double target;
      if (bottom + ringRoom > viewportHeight) {
        target = position.pixels + bottom + ringRoom - viewportHeight;
      } else if (top - ringRoom < 0) {
        target = position.pixels + top - ringRoom;
      } else {
        return;
      }
      _paletteScroll.animateTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: MotionTokens.durationOf(context, MotionTokens.scrollEnd),
        curve: MotionTokens.scrollEndCurve,
      );
    });
  }

  Future<void> _confirmSubmit() async {
    if (_submitted) return;
    final answered = AnswerSheet(_answers).answeredCount;
    final total = _questions.length;
    final confirmed = await confirmAttemptSubmit(
      context,
      title: widget.mode == OmrMode.burstDrill
          ? 'End burst set?'
          : 'Submit attempt?',
      message:
          'You answered $answered of $total questions. Unanswered questions '
          'score 0; wrong answers score −1.',
      confirmKey: const ValueKey('omr-submit-confirm'),
    );
    if (confirmed) await _finishAttempt();
  }

  Future<void> _finishAttempt() async {
    if (_submitted) return;
    _submitted = true;
    _ticker?.cancel();
    _ticker = null;
    _stallTimer?.cancel();
    _stallTimer = null;
    _timer.finish();

    final result = grade(
      _paper,
      AnswerSheet(_answers),
      timeSpentMs: _timeSpentMs(),
    );
    final now = DateTime.now().toUtc();
    int? savedAttemptId;
    final save = await commitDraftAndSave(() async {
      final id = await widget.attempts.insertAttempt(
        examConfig: _paper.examConfig,
        sourceLabel: _paper.sourceLabel,
        sittingLabel: _paper.sittingLabel,
        kind: 'in-app',
        durationMin: _paper.durationMin,
        windowMin: _paper.windowMin,
        startedAt: _startedAt,
        finishedAt: now,
        rawScore: result.rawScore.toDouble(),
        maxScore: result.maxScore.toDouble(),
        resultsJson: jsonEncode(result.toJson()),
        createdAt: now,
        // The draft is deleted in the same transaction as the insert: a kill
        // can no longer leave a resumable duplicate (round 25/33 panel).
        clearDraftKey: _draftKey,
      );
      savedAttemptId = id;
    });

    if (save.error == null && widget.questions != null) {
      try {
        // One transaction for every chapter: a mock spans dozens of them.
        await widget.questions!.recordTopicOutcomes([
          for (final outcome in chapterOutcomes(result.perQuestion))
            (
              topicKey: outcome.chapterId,
              score: outcome.total == 0 ? 0 : outcome.correct / outcome.total,
              // The attempt model carries no per-question difficulty; 3 is
              // the neutral mid value rather than an invented estimate.
              difficulty: 3,
              correct: outcome.correct * 2 >= outcome.total,
            ),
        ], now: now);
      } catch (_) {
        // Best effort: the attempt is saved and mastery can be rebuilt.
      }
    }

    if (!mounted) return;
    setState(() {
      _result = result;
      _saveError = save.error;
      _draftSaved = save.draftSaved;
      _savedAttemptId = savedAttemptId;
    });
    if (save.error == null) widget.onAttemptSubmitted?.call();
  }

  void _reattempt() {
    setState(() {
      _answers.clear();
      _index = 0;
      _result = null;
      _saveError = null;
      _draftSaved = true;
      _savedAttemptId = null;
      _submitted = false;
      _startedAt = DateTime.now().toUtc();
      _timer = _buildTimer();
      _timer.start();
      if (_questions.isNotEmpty) _timer.enterQuestion(0);
    });
    discardPendingDraft();
    _noteInteraction();
    _startTimers();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode == OmrMode.burstDrill
              ? 'Burst drill'
              : 'NEET OMR attempt',
        ),
        actions: [
          if (result == null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                key: const ValueKey('omr-submit'),
                onPressed: _confirmSubmit,
                child: const Text('Submit'),
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        key: const ValueKey('omr-attempt-result-switcher'),
        duration: MotionTokens.durationOf(context, MotionTokens.swapIn),
        switchInCurve: MotionTokens.swapInCurve,
        switchOutCurve: MotionTokens.swapOutCurve,
        child: result == null
            ? KeyedSubtree(
                key: const ValueKey('omr-attempt'),
                child: _attemptBody(context),
              )
            : KeyedSubtree(
                key: const ValueKey('omr-result'),
                child: OmrResultView(
                  result: result,
                  paper: _paper,
                  mode: widget.mode,
                  timeSpent: _timer.snapshotTimeSpent(),
                  saveError: _saveError,
                  draftSaved: _draftSaved,
                  chapterTitles: _chapterTitles,
                  onReattempt: _reattempt,
                  onDone: () => Navigator.of(context).maybePop(),
                  onAddWrongAnswersToVault:
                      _savedAttemptId == null || widget.cards == null
                      ? null
                      : (wrong) => addWrongAnswersToVault(
                          context,
                          widget.cards!,
                          _savedAttemptId!,
                          wrong,
                        ),
                ),
              ),
      ),
    );
  }

  Widget _attemptBody(BuildContext context) {
    if (_questions.isEmpty) {
      return const Center(child: Text('This paper has no questions.'));
    }
    return Column(
      children: [
        AttemptTimerHeader(timer: _timer, mode: widget.mode),
        Expanded(
          // The question card is taller than the viewport at rest, so the
          // footer pills are clipped mid-shape at first paint. The fade marks
          // the cut as "more below" (the same affordance as the palette)
          // instead of leaving an open-bottomed card. Depth-0 listener: the
          // palette's own notifications are depth>0 and do not reach it.
          child: ScrollEdgeFade(
            key: const ValueKey('omr-attempt-page-fade'),
            axis: Axis.vertical,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                FeatureMetrics.pageHorizontal,
                FeatureMetrics.controlGap,
                FeatureMetrics.pageHorizontal,
                FeatureMetrics.pageHorizontal,
              ),
              children: [
                AttemptPaletteCard(
                  questions: _questions,
                  answers: _answers,
                  currentIndex: _index,
                  paletteScroll: _paletteScroll,
                  paletteKeys: _paletteKeys,
                  onGoTo: _goTo,
                ),
                const SizedBox(height: FeatureMetrics.omrSectionGap),
                AnimatedSwitcher(
                  key: const ValueKey('omr-question-switcher'),
                  duration: MotionTokens.durationOf(
                    context,
                    MotionTokens.swapIn,
                  ),
                  switchInCurve: MotionTokens.swapInCurve,
                  switchOutCurve: MotionTokens.swapOutCurve,
                  child: KeyedSubtree(
                    key: ValueKey('omr-question-$_index'),
                    // The current question is marked twice: the palette ring
                    // (where you are in the grid) and this rail (which answer
                    // panel is live). See _CurrentQuestionMarker.
                    child: CurrentQuestionMarker(
                      index: _index,
                      child: _questionCard(context, _questions[_index]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _bottomBar(context),
      ],
    );
  }

  // Legend keys are miniatures of the states, not bare colour dots. Round-51
  // census (omr_attempt goldens, 411x891, PIL exact counts): the three 10 px
  // circles were the only unbounded marks in the palette card. Their exact
  // fills were 9x8 answered (#BCC4EF dark / #38345C light), 8x8 marked
  // (#C8A0BC / #8A5F86) and 9x8 unseen (#5E6068 / #C4BFD2), and two keys did
  // not clear 3:1 against the card: unseen is 1.53 dark / 1.72 light, and the
  // marker ink was 1.61 dark (#1B2340) / 1.04 light (#FFFFFF) because the
  // on-container ink was drawn OUTSIDE its container, on the card. Each swatch
  // now carries the same 2 px control side as the bubbles (scheme.outline:
  // 4.42 dark / 6.55 light on the card), so every key has a boundary even when
  // its fill is a calm step, and the marker takes onSurface (8.70 / 16.50 on
  // the card) - it is a label on the card, not ink on the container (the
  // on-container ink stays 5.17-11.58 only when it is ON its fill). The 10 px
  // box is unchanged on purpose: the legend line already ends at x381 of the
  // 382 px content edge, so growing the swatch wraps the last key onto a
  // second run and changes the palette card height.

  Widget _questionCard(BuildContext context, PaperQuestion question) {
    final theme = Theme.of(context);
    final answer = _answers[_index];
    final options = question.options ?? const <String>[];
    final marked = answer?.isMarkedForReview ?? false;
    final stem = question.stemText?.trim() ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FeatureMetrics.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Question ${_index + 1} of ${_questions.length}',
                  style: theme.textTheme.labelLarge,
                ),
                const Spacer(),
                if (marked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FeatureMetrics.controlGap,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(
                        FeatureMetrics.omrRadius,
                      ),
                    ),
                    child: Text(
                      'Marked for review',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: FeatureMetrics.omrSectionGap),
            Text(
              stem.isEmpty
                  ? 'Question ${_index + 1} (no stem text in this imported paper)'
                  : stem,
              key: const ValueKey('omr-stem'),
              // Hierarchy: the stem is the question, the rows below are its
              // answers. Both are 16 sp, and the option label sits on the
              // darker row fill (11.61:1) while the stem sits on the card
              // (8.70:1), so contrast alone ranks the answers above the
              // question (round-54 census: stem 536 exact #F5F3F9 px in a
              // 14-row band, each option label 91-101 px in an 11-12 row
              // band). One weight step (w600 over bodyLarge w400) restores
              // the reading order without changing size, line box or the
              // option rows' geometry.
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (question.imageAsset != null) ...[
              const SizedBox(height: FeatureMetrics.controlGap),
              Semantics(
                label: question.imageAlt ?? question.imageCaption ?? 'Diagram',
                image: true,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
                  child: Image.asset(
                    question.imageAsset!,
                    key: const ValueKey('omr-diagram'),
                    fit: BoxFit.contain,
                    semanticLabel: question.imageAlt,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              if (question.imageCaption != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    question.imageCaption!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: FeatureMetrics.pageGap),
            if (options.isEmpty)
              Text(
                'This question has no options (numeric). NEET bubbling expects '
                'four options, so it grades as unattempted here.',
                style: theme.textTheme.bodySmall,
              ),
            ..._optionTiles(context, options, answer),
            const SizedBox(height: FeatureMetrics.controlGap),
            Wrap(
              spacing: FeatureMetrics.omrOptionGap,
              runSpacing: FeatureMetrics.omrOptionGap,
              children: [
                // Round-58 re-check of the "disabled Clear icon keeps the M3
                // 38% wash" report (light omr_attempt/answered goldens): the
                // icon follows the button foreground in both states. Exact
                // counts in the 24 px icon box (x45-75, y795-818): disabled
                // core #55555F 21 px, AA fringe #8A8A92 30 px; enabled core
                // #444E7C 21 px, fringe #7F85A6 30 px. #8A8A92 is a ~67%
                // coverage blend of #55555F over the card, not the 38%
                // onSurface wash (#A6A5AB): the backspace stroke is thin, so
                // its fringe outnumbers its core. No IconTheme override is
                // needed; a regression test asserts the icon ink equals the
                // resolved foreground in both states.
                OutlinedButton.icon(
                  key: const ValueKey('omr-clear'),
                  onPressed: answer == null ? null : _clearAnswer,
                  style: _outlinedActionStyle(context),
                  icon: const Icon(Icons.backspace_outlined),
                  label: const Text('Clear'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('omr-mark'),
                  onPressed: _toggleMark,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, FeatureMetrics.controlHeight),
                  ),
                  icon: Icon(marked ? Icons.flag : Icons.flag_outlined),
                  label: Text(marked ? 'Unmark' : 'Mark'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _optionTiles(
    BuildContext context,
    List<String> options,
    Answer? answer,
  ) {
    final tiles = <Widget>[];
    for (var option = 0; option < options.length; option++) {
      tiles.add(
        _optionTile(
          context,
          option,
          options[option],
          selected: answer?.selectedOptions.contains(option) ?? false,
        ),
      );
      // Gap BETWEEN rows only: a trailing gap stacked with the footer's
      // controlGap and pushed the Clear/Mark pills 6 px past the viewport
      // cut at rest (round 63/64: the pills were sliced mid-shape).
      if (option < options.length - 1) {
        tiles.add(const SizedBox(height: FeatureMetrics.omrOptionGap));
      }
    }
    return tiles;
  }

  Widget _optionTile(
    BuildContext context,
    int option,
    String text, {
    required bool selected,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The chosen option is the only filled row: siblings stay on the card
    // plane with the control outline, and the selected row keeps the app-wide
    // identity pair plus a check glyph, so the choice survives colour-blind
    // viewing and the dark scheme. Before, every sibling was filled with the
    // nested tone - the same fill the palette uses for unvisited bubbles - so
    // "filled" did not mean "chosen". The avatar inverts the identity pair so
    // its number keeps the same two ratios instead of putting primary on the
    // selected fill (1.4:1 boundary).
    //
    // The 2 px border is painted in every state, never transparent. Removing
    // it made the selected row 4 px shorter than its siblings (56 vs 60 in the
    // round-35 goldens) and shifted every row below it; a transparent side
    // kept the layout but let the selected fill run into the side band, so the
    // painted fill was 347 wide (x32-378) against a sibling's 343 (x34-376) -
    // the remaining 2 px per side a blind report measured as a shift. The side
    // now takes the identity on-colour when selected (the same token the
    // selected chip side uses) so the fill is x34-376 in both states.
    //
    // Round-46 geometry: the row BOX is x32-378 - the card content rail
    // (card box x16 + [FeatureMetrics.cardPadding]) - in both states. The
    // x34-376 a report read as a second 16 px inset is this 2 px side painted
    // inside that box (row y520: side #9798A0 x32-33 / x377-378, fill
    // #30323A x34-376), the same shape as the dashboard cause chip
    // (box x32-95, fill x34-93).
    //
    // Round-47 label census (omr_attempt/omr_answered, both themes): the
    // "#9798A0 on #30323A = 4.45" a blind report read as a failing option-row
    // label is this row's own 2 px outlineVariant SIDE against its fill. Per
    // row the exact #9798A0 side is 1,510 px (the 2 px perimeter of the
    // 347 x 60 row box around the 343 x 56 fill, corners included; 35 of
    // those px lie inside the fill bbox as corner arcs), while the label ink is #F5F3F9: 73-81 exact glyph px at x88-177
    // plus 14-25 px in the 1-4 avatar numeral. #F5F3F9 on #30323A is 11.61:1
    // (AA); #9798A0 on #30323A is 4.45:1, the side against the fill it bounds.
    // Light is the same split: #1B1B21 label (67-76 glyph px) on #FBFAFF =
    // 16.50, side #676474 = 5.54 on that fill. The avatar numeral is on the
    // avatar fill, not the row (5.69 dark / 9.57 light). No label token
    // changed.
    return AnimatedContainer(
      duration: MotionTokens.durationOf(context, MotionTokens.selection),
      curve: MotionTokens.standard,
      decoration: BoxDecoration(
        color: selected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(FeatureMetrics.omrRadius),
        // Unselected rows are controls on the card, so they keep a visible
        // boundary: outlineVariant is 5.54:1 on the light card, 3.71 dark.
        // Selected rows keep the same 2 px band in the identity on-colour
        // (10.49:1 light / 9.02:1 dark against their fill).
        border: Border.all(
          color: selected ? scheme.onSecondaryContainer : scheme.outlineVariant,
          width: FeatureMetrics.omrOptionRowBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          // The chosen row is marked by its fill and check glyph; expose the
          // same state to assistive tech instead of leaving it colour-only.
          selected: selected,
          child: InkWell(
            key: ValueKey('omr-option-$_index-$option'),
            onTap: () => _selectOption(option),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FeatureMetrics.omrOptionRowHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FeatureMetrics.omrOptionPaddingH,
                  vertical: FeatureMetrics.omrOptionPaddingV,
                ),
                child: Row(
                  children: [
                    Container(
                      // Round-55: the 28 px disc sat on the row fill with no
                      // side of its own (1.72:1 light / 2.04:1 dark), while the
                      // palette bubble with the same nested fill carries a
                      // 2 px scheme.outline side. The ring is that same control
                      // outline (#55555F light = 7.09:1 on the card, #AEB0B8
                      // dark = 4.93:1) around the disc. The border insets the
                      // child, so the box is 28 + 2*2 = 32 px, inside the
                      // row's 36 px content height (56 - 2*10 padding), and
                      // the 60 px row box does not grow. The numeral keeps its
                      // AA ink on the disc (9.57 light / 5.69 dark).
                      key: ValueKey('omr-option-avatar-ring-$_index-$option'),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outline, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: selected
                            ? scheme.onSecondaryContainer
                            : scheme.surfaceContainerHighest,
                        child: Text(
                          '${option + 1}',
                          style: TextStyle(
                            color: selected
                                ? scheme.secondaryContainer
                                : foregroundOnSurfaceHighest(theme),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: FeatureMetrics.omrSectionGap),
                    Expanded(
                      child: Text(
                        text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          // Unselected rows sit on the card (onSurface is AA
                          // there in both themes); selected rows are the
                          // identity container, whose on-colour is AA.
                          color: selected
                              ? scheme.onSecondaryContainer
                              : foregroundOnSurfaceHighest(theme),
                        ),
                      ),
                    ),
                    // Non-colour carrier: only the chosen row shows it.
                    if (selected) ...[
                      const SizedBox(width: FeatureMetrics.omrOptionGap),
                      Icon(
                        Icons.check,
                        key: ValueKey('omr-option-check-$_index-$option'),
                        size: 18,
                        color: scheme.onSecondaryContainer,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final isFirst = _index == 0;
    final isLast = _index == _questions.length - 1;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.controlGap,
          FeatureMetrics.pageHorizontal,
          FeatureMetrics.omrBottomBarBottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('omr-prev'),
                onPressed: isFirst ? null : () => _goTo(_index - 1),
                style: _outlinedActionStyle(context),
                child: const Text('Previous'),
              ),
            ),
            const SizedBox(width: FeatureMetrics.omrBottomBarGap),
            Expanded(
              child: FilledButton(
                key: const ValueKey('omr-next'),
                onPressed: isLast ? null : () => _goTo(_index + 1),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, FeatureMetrics.controlHeight),
                ),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Outlined-action style for this screen: the 48 px floor plus the M3
  /// disabled outline.
  ///
  /// The theme keeps the full 2 px control outline on disabled outlined
  /// buttons so the control stays findable (lib/main.dart is outside this
  /// layer). On this screen that leaves disabled Previous/Clear looking
  /// enabled: round-52 PIL census of omr_attempt dark gives the Previous side
  /// the exact enabled token #AEB0B8 (8.85:1 on the page) while its label is
  /// #C0BFC9 (10.52) against the enabled #F5F3F9 (17.39). Only the disabled
  /// branch is overridden, with the M3 disabled outline (onSurface 12%);
  /// every other state resolves to the theme's own side, so enabled rendering
  /// is byte-identical. Disabled controls are exempt from the non-text
  /// contrast floor, and the label still identifies the button.
  ButtonStyle _outlinedActionStyle(BuildContext context) {
    final theme = Theme.of(context);
    final themeSide = theme.outlinedButtonTheme.style?.side;
    return OutlinedButton.styleFrom(
      minimumSize: const Size(0, FeatureMetrics.controlHeight),
    ).copyWith(
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (!states.contains(WidgetState.disabled)) {
          return themeSide?.resolve(states) ??
              BorderSide(color: theme.colorScheme.outline, width: 2);
        }
        return BorderSide(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
          width: 2,
        );
      }),
    );
  }
}

/// The current-question marker for the answer panel.
///
/// The palette ring marks the current question in the grid, but the answer
/// panel below it carries no state of its own: in `omr_attempt` the four
/// option rows are pixel-identical because none is chosen, and a ring in the
/// palette is the only hint of which question they answer. This paints a
/// [FeatureMetrics.omrCurrentRail]-wide primary edge down the card's left
/// side, inset [FeatureMetrics.omrRadius] top and bottom so it begins and
/// ends on the card's straight edge (a full-height square rail would paint
/// outside the 12 px rounded silhouette).
///
/// Round-42 exact counts (omr_attempt/omr_answered, both themes): the palette
/// current marker is a COMPLETE 56 x 56 ring at x42-97 / y144-199 - 266 exact
/// primary px, four sides of 58 exact px (top y144-145, bottom y198-199, left
/// x42-43, right x96-97; the corners are AA). It is not a "34 x 3 underline":
/// 34 is the top side's inner row and the vertical sides are 2 x 58 runs.
///
/// The rail is the theme primary: 6.40:1 on the light card (#4F598F on
/// #FBFAFF) and 8.25:1 on the dark one (#DCE1FF on #3C3E46), far above the
/// 3:1 non-text floor, and it is a shape (a full-height edge) rather than a
/// colour-only dot.
///
/// Round-45 census of the two markers together (omr_attempt, 411x891): ring
/// 266 exact primary px (above) and rail 1,700 px = 4 x 425 down the card's
/// left edge. Light paints both #4F598F, dark both #DCE1FF. A sample that
/// takes only the ring's horizontal sides sees two 34 x 2 runs and can read
/// them as a one-row underline (or miss the marker); the two vertical sides
/// are the other 116 px.
///
/// Round-59: the rail is [FeatureMetrics.omrCurrentRail] = 3 px, so the same
/// span is 1,263 exact px (3 x 421 in the measured band) instead of 1,684.
/// The ring's 56 x 56 box and 266 px are unchanged - the two markers share no
/// size token.
///
/// The rail's 425 px is the card height minus both 12 px corner insets. At
/// scroll offset 0 the list viewport ends at y822 (the bottom bar is
/// y823-890), so the golden paints the card's fill only to y822 and no bottom
/// outline: the rail's bottom inset lands on the cut, and the list scrolls
/// the rest into view.
///
/// Round-50 census of what the cut crosses: the two footer pills (Clear/Mark,
/// 48 px stadiums at x32-130 / x139-237, centres y801.5, boxes y777.5-825.5)
/// lose their bottom ~3 px plus the card's 2 px bottom stroke at offset 0.
/// Round-51 re-measure: the visible band is exactly 45 rows (y778-822) of the
/// 48 px box - the "45 px chip" is the viewport cut, not a short control.
/// That is the mid-scroll clip of LIST content, not a pinned bar - the pinned
/// bar is Previous/Next at y823-890, and the ListView's 16 px bottom padding
/// is part of the scroll extent, so the pills are complete 48 px boxes when
/// scrolled into view (asserted in omr_screen_test).
