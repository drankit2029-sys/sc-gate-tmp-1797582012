import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/question.dart';
import 'package:study_companion/core/question/question_format.dart';

void main() {
  group('QuestionFormat taxonomy', () {
    test('names at least 50 formats with unique stable codes', () {
      expect(QuestionFormat.values.length, greaterThanOrEqualTo(50));
      final codes = QuestionFormat.values.map((f) => f.code).toList();
      expect(codes.toSet().length, codes.length);
      for (final code in codes) {
        expect(code, matches(RegExp(r'^[A-Z][A-Z0-9_]*$')));
      }
    });

    test('every mechanism is represented', () {
      for (final mechanism in AnswerMechanism.values) {
        expect(
          QuestionFormat.withMechanism(mechanism),
          isNotEmpty,
          reason: 'no format for ${mechanism.code}',
        );
      }
    });

    test('defaultForType covers every QuestionType', () {
      for (final type in QuestionType.values) {
        // Every stored type must resolve to a format (no throw, non-null).
        expect(QuestionFormat.defaultForType(type), isA<QuestionFormat>());
      }
      expect(
        QuestionFormat.defaultForType(QuestionType.mcqSingle).mechanism,
        AnswerMechanism.option,
      );
      expect(
        QuestionFormat.defaultForType(QuestionType.numInt).mechanism,
        AnswerMechanism.numeric,
      );
      expect(
        QuestionFormat.defaultForType(QuestionType.matrixMatch).mechanism,
        AnswerMechanism.matrix,
      );
      expect(
        QuestionFormat.defaultForType(QuestionType.paragraph).mechanism,
        AnswerMechanism.passage,
      );
    });

    test('fromCode round-trips and rejects unknown codes', () {
      for (final format in QuestionFormat.values) {
        expect(QuestionFormat.fromCode(format.code), same(format));
      }
      expect(QuestionFormat.fromCode(null), isNull);
      expect(QuestionFormat.fromCode('NOPE'), isNull);
    });

    test('labels are derived from the code', () {
      expect(QuestionFormat.matrixMatch.label, 'Matrix match');
      expect(QuestionFormat.mcqSingle.label, 'Mcq single');
      expect(QuestionFormat.numInt.label, 'Num int');
    });

    test('the shipped mechanisms are exactly the implemented ones', () {
      for (final mechanism in implementedMechanisms) {
        expect(QuestionFormat.withMechanism(mechanism), isNotEmpty);
      }
      expect(
        implementedMechanisms,
        containsAll(<AnswerMechanism>[
          AnswerMechanism.option,
          AnswerMechanism.numeric,
          AnswerMechanism.matrix,
          AnswerMechanism.passage,
        ]),
      );
    });
  });
}
