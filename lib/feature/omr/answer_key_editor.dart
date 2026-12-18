/// Manual answer-key entry for an imported OMR/JEE paper.
///
/// The import format carries the key, but a student transcribing a paper
/// snapshot often has none (or a typo): the key can be corrected here instead
/// of re-importing. Pops the edited question list, or null on cancel.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/import/paper_import.dart';
import '../common/feature_metrics.dart';

class AnswerKeyEditor extends StatefulWidget {
  const AnswerKeyEditor({super.key, required this.paper});

  final PaperImport paper;

  @override
  State<AnswerKeyEditor> createState() => _AnswerKeyEditorState();
}

class _AnswerKeyEditorState extends State<AnswerKeyEditor> {
  /// One key per question; for numeric questions the text field is canonical.
  late final List<int> _keys;
  late final List<TextEditingController> _numeric;
  late final List<bool> _numericValid;
  String? _error;

  List<PaperQuestion> get _questions => widget.paper.questions;

  @override
  void initState() {
    super.initState();
    _keys = [for (final question in _questions) question.correctKey];
    _numeric = [
      for (final question in _questions)
        TextEditingController(
          // A missing numeric key (-1) starts empty: the field asks for a
          // number instead of showing an invalid one.
          text:
              question.type == QuestionType.numeric && question.correctKey >= 0
              ? '${question.correctKey}'
              : '',
        ),
    ];
    _numericValid = [for (final _ in _questions) true];
  }

  @override
  void dispose() {
    for (final controller in _numeric) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Whether anything differs from the paper as imported.
  bool get _dirty {
    for (var index = 0; index < _questions.length; index++) {
      final question = _questions[index];
      if (_keys[index] != question.correctKey) return true;
      if (question.type == QuestionType.numeric &&
          _numeric[index].text != '${question.correctKey}') {
        return true;
      }
    }
    return false;
  }

  /// A back gesture on an edited key asks before throwing the work away
  /// (there is no draft: the editor holds the only copy).
  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard the key edits?'),
        content: const Text('The corrected key has not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            key: const ValueKey('answer-key-discard'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  void _save() {
    final edited = <PaperQuestion>[];
    for (var index = 0; index < _questions.length; index++) {
      final question = _questions[index];
      var key = _keys[index];
      if (question.type == QuestionType.numeric) {
        final parsed = int.tryParse(_numeric[index].text.trim());
        if (parsed == null || parsed < 0) {
          setState(() {
            _numericValid[index] = false;
            _error = 'Question ${index + 1} needs a whole number.';
          });
          return;
        }
        key = parsed;
      }
      edited.add(question.withCorrectKey(key));
    }
    Navigator.of(context).pop(edited);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      // Only the back gesture is intercepted; _save pops directly with its
      // result.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        // Resolve the navigator before the dialog: no context across the gap.
        final navigator = Navigator.of(context);
        final discard = await _confirmDiscard();
        if (!discard) return;
        navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Answer key'),
          actions: [
            TextButton(
              key: const ValueKey('answer-key-save'),
              onPressed: _save,
              child: const Text('Save'),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FeatureMetrics.pageHorizontal,
                FeatureMetrics.controlGap,
                FeatureMetrics.pageHorizontal,
                0,
              ),
              child: Text(
                'Fix a key before starting: tap the right option, or type the '
                'answer for integer questions.\n'
                '${_questions.length} question(s) to check - a wrong key '
                'grades a right answer wrong.',
                key: const ValueKey('answer-key-cost'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  FeatureMetrics.pageHorizontal,
                  FeatureMetrics.controlGap,
                  FeatureMetrics.pageHorizontal,
                  0,
                ),
                child: Text(
                  _error!,
                  key: const ValueKey('answer-key-error'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(FeatureMetrics.pageHorizontal),
                itemCount: _questions.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  final stem = question.stemText?.trim() ?? '';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Q${index + 1}${stem.isEmpty ? '' : ' · $stem'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: question.type == QuestionType.numeric
                        ? TextField(
                            key: ValueKey('answer-key-numeric-$index'),
                            controller: _numeric[index],
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Answer',
                              errorText: _numericValid[index]
                                  ? null
                                  : 'Whole number required',
                            ),
                            onChanged: (_) =>
                                setState(() => _numericValid[index] = true),
                          )
                        : Wrap(
                            spacing: FeatureMetrics.controlGap,
                            children: [
                              for (
                                var option = 0;
                                option < question.options!.length;
                                option++
                              )
                                ChoiceChip(
                                  key: ValueKey('answer-key-$index-$option'),
                                  label: Text(String.fromCharCode(65 + option)),
                                  selected: _keys[index] == option,
                                  onSelected: (_) =>
                                      setState(() => _keys[index] = option),
                                ),
                            ],
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
