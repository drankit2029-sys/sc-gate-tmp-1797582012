// Table tests for the answer algebra shared by the OMR and JEE screens.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/omr/attempt_mutations.dart';
import 'package:study_companion/feature/omr/omr_engine.dart';

void main() {
  group('AttemptMutations', () {
    test('selecting keeps a review mark', () {
      final answers = <int, Answer>{};
      AttemptMutations.selectOption(answers, 0, 2);
      expect(answers[0]!.option, 2);
      expect(answers[0]!.isMarkedForReview, isFalse);

      AttemptMutations.toggleMark(answers, 0);
      AttemptMutations.selectOption(answers, 0, 3);
      expect(answers[0]!.option, 3);
      expect(answers[0]!.isMarkedForReview, isTrue);
    });

    test('clearing drops the answer but keeps the review mark', () {
      final answers = <int, Answer>{
        0: Answer.mcq(1),
        1: const Answer.markedForReview(option: 2),
      };

      AttemptMutations.clearAnswer(answers, 0);
      expect(answers.containsKey(0), isFalse);

      AttemptMutations.clearAnswer(answers, 1);
      expect(answers[1]!.isMarkedForReview, isTrue);
      expect(answers[1]!.option, isNull);

      // Clearing an empty slot is a no-op, not an error.
      AttemptMutations.clearAnswer(answers, 9);
      expect(answers.containsKey(9), isFalse);
    });

    test('a multi selection toggles options and keeps the mark', () {
      final answers = <int, Answer>{};

      AttemptMutations.selectOption(answers, 0, 1, multi: true);
      AttemptMutations.selectOption(answers, 0, 3, multi: true);
      expect(answers[0]!.selectedOptions, <int>{1, 3});

      AttemptMutations.toggleMark(answers, 0);
      expect(answers[0]!.isMarkedForReview, isTrue);
      expect(answers[0]!.selectedOptions, <int>{1, 3});

      // Toggling one option off keeps the other one and the mark.
      AttemptMutations.selectOption(answers, 0, 1, multi: true);
      expect(answers[0]!.isMarkedForReview, isTrue);
      expect(answers[0]!.selectedOptions, <int>{3});

      // Unmarking keeps the set.
      AttemptMutations.toggleMark(answers, 0);
      expect(answers[0]!.isMarkedForReview, isFalse);
      expect(answers[0]!.selectedOptions, <int>{3});
    });

    test('toggling flips the mark and restores the option', () {
      final answers = <int, Answer>{};

      AttemptMutations.toggleMark(answers, 0);
      expect(answers[0]!.isMarkedForReview, isTrue);
      expect(answers[0]!.option, isNull);

      AttemptMutations.toggleMark(answers, 0);
      // Unmarking an unanswered question leaves no state behind at all.
      expect(answers.containsKey(0), isFalse);

      answers[1] = Answer.mcq(2);
      AttemptMutations.toggleMark(answers, 1);
      expect(answers[1]!.isMarkedForReview, isTrue);
      expect(answers[1]!.option, 2);

      AttemptMutations.toggleMark(answers, 1);
      expect(answers[1]!.isMarkedForReview, isFalse);
      expect(answers[1]!.option, 2);
    });
  });
}
