// The policy renders as blocks with a hierarchy, not raw Markdown.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/privacy/policy_markdown.dart';

void main() {
  test('headings keep their level and bullets stay separate', () {
    final blocks = parsePolicyMarkdown(
      '# Title\n\nIntro line\nwrapped line\n\n## Section\n\n- one\n- two\n',
    );
    expect(blocks, hasLength(5));
    expect((blocks[0] as PolicyHeading).level, 1);
    expect(blocks[0].text, 'Title');
    expect((blocks[1] as PolicyParagraph).text, 'Intro line wrapped line');
    expect((blocks[2] as PolicyHeading).level, 2);
    expect((blocks[3] as PolicyBullet).text, 'one');
    expect((blocks[4] as PolicyBullet).text, 'two');
  });

  test('HTML comments are dropped, including multi-line ones', () {
    final blocks = parsePolicyMarkdown(
      '# Title\n\n<!--\nowner note\nhidden\n-->\n\nVisible text\n\n'
      'Inline <!-- gone --> kept\n',
    );
    expect(blocks.map((b) => b.text), ['Title', 'Visible text', 'Inline kept']);
  });

  test('inline emphasis markers are stripped', () {
    final blocks = parsePolicyMarkdown(
      'This is **bold** and `code` and __strong__.',
    );
    expect(blocks.single.text, 'This is bold and code and strong.');
  });

  test('the shipped policy parses with no raw markers left as paragraphs', () {
    final blocks = parsePolicyMarkdown(
      File('docs/privacy-policy.md').readAsStringSync(),
    );
    expect(blocks, isNotEmpty);
    expect(blocks.whereType<PolicyHeading>(), isNotEmpty);
    for (final block in blocks.whereType<PolicyParagraph>()) {
      expect(block.text.startsWith('#'), isFalse, reason: block.text);
      expect(block.text.contains('**'), isFalse, reason: block.text);
    }
    for (final block in blocks) {
      expect(block.text.contains('<!--'), isFalse, reason: block.text);
      expect(block.text.contains('OWNER ACTION'), isFalse, reason: block.text);
    }
  });
}
