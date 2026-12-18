/// One concept-clearing session: study a worked example step by step, then
/// try a sibling question from the same chapter.
///
/// Pure Dart so the selection rules are unit-testable. Technique (brief:
/// concept-clearing-brief.md): worked example -> fading, with the follow-up
/// acting as retrieval practice. Watching steps is never counted as mastery;
/// only the graded follow-up is evidence.
library;

import 'dart:math';

import 'question.dart';

/// A chapter's concept session.
final class ConceptSession {
  ConceptSession._(this.example, this.followUp) : _step = 1;

  /// The worked example (always has at least two solution steps).
  final Question example;

  /// The sibling to try afterwards; null when the chapter has only one
  /// question.
  final Question? followUp;

  int _step;

  /// How many solution steps are currently revealed (starts at one).
  int get step => _step;
  int get stepCount => example.solutionSteps.length;
  bool get stepsDone => _step >= stepCount;

  /// The revealed steps, in order.
  List<String> get visibleSteps => example.solutionSteps.take(_step).toList();

  /// Reveals the next step; a no-op past the last one.
  void nextStep() {
    if (!stepsDone) _step++;
  }

  /// Starts a session from [questions] (one chapter, or any set).
  ///
  /// The example is drawn from the questions with at least two solution
  /// steps (a one-line solution teaches nothing), and the follow-up is a
  /// different question from the same chapter. Returns null when no question
  /// is readable. Deterministic for a given [seed].
  static ConceptSession? start(List<Question> questions, {int? seed}) {
    final readable = [
      for (final question in questions)
        if (question.solutionSteps.length >= 2) question,
    ];
    if (readable.isEmpty) return null;
    final random = Random(seed ?? 0);
    final example = readable[random.nextInt(readable.length)];
    final siblings = [
      for (final question in questions)
        if (question.id != example.id &&
            question.chapterId == example.chapterId &&
            // The follow-up is answered through the option list on screen,
            // so a numeric or matrix sibling could never be answered there.
            question.answer is OptionAnswer)
          question,
    ];
    final followUp = siblings.isEmpty
        ? null
        : siblings[random.nextInt(siblings.length)];
    return ConceptSession._(example, followUp);
  }
}
