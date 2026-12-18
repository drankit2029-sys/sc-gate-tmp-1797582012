/// Shared fixtures for the practice feature tests.
library;

import 'package:flutter/services.dart' show AssetBundle, ByteData;

/// One valid MCQ plus one valid numeric question plus one invalid entry.
const String testPackJson = '''
{
  "pack_id": "test_v1",
  "version": 1,
  "questions": [
    {
      "id": "t_phy_mcq_1",
      "exam": "JEE_MAIN",
      "examMask": 3,
      "subject": "PHYSICS",
      "chapterId": "P-11-02",
      "topicId": "kinematics",
      "type": "MCQ_SINGLE",
      "difficulty": 2,
      "stemJson": {"text": "The SI unit of force is:"},
      "optionsJson": [
        {"key": "A", "text": "newton"},
        {"key": "B", "text": "joule"},
        {"key": "C", "text": "watt"},
        {"key": "D", "text": "pascal"}
      ],
      "answerJson": {"correct": "A"},
      "solutionJson": {"steps": ["Force is measured in newtons."]},
      "explanation": "Newton is the SI unit of force.",
      "tagsJson": ["recall"],
      "source": "original"
    },
    {
      "id": "t_math_num_1",
      "exam": "JEE_MAIN",
      "examMask": 3,
      "subject": "MATHEMATICS",
      "chapterId": "M-12-04",
      "type": "NUM_INT",
      "difficulty": 3,
      "stemJson": {"text": "Evaluate the integral of 3x^2 from 0 to 2."},
      "optionsJson": null,
      "answerJson": {"value": 8, "tolerance": 0},
      "solutionJson": {"steps": ["x^3 from 0 to 2 is 8."]},
      "tagsJson": [],
      "source": "original"
    },
    {
      "id": "t_bad_1",
      "exam": "JEE_MAIN",
      "subject": "PHYSICS",
      "chapterId": "P-11-02",
      "type": "MCQ_SINGLE",
      "difficulty": 9,
      "stemJson": {"text": "bad"},
      "answerJson": {"correct": "A"}
    }
  ]
}
''';

/// Asset bundle serving [content] for one pack [path]; other paths fail
/// like a missing asset, which the loader records per pack.
class FakePackBundle extends AssetBundle {
  FakePackBundle({
    this.fail = false,
    this.content = testPackJson,
    this.path = 'assets/question_bank/seed_questions.json',
  });

  final bool fail;
  final String content;
  final String path;

  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError('binary assets are not used by the pack loader');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (fail || key != path) throw Exception('asset missing: $key');
    return content;
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async {
    return parser(await loadString(key));
  }
}
