/// Minimal Markdown for the bundled privacy policy: headings, bullets and
/// paragraphs.
///
/// Deliberately tiny (no dependency): the policy asset is ours and uses only
/// `#`/`##`/`###` headings, `- ` bullets and blank-line-separated paragraphs.
/// The in-app screen used to show the raw text, so students read '#' and '**'
/// markers instead of a hierarchy.
library;

/// One rendered policy block.
sealed class PolicyBlock {
  const PolicyBlock(this.text);
  final String text;
}

/// A `#`, `##` or `###` heading; [level] is 1-3.
final class PolicyHeading extends PolicyBlock {
  const PolicyHeading(super.text, this.level);
  final int level;
}

/// A `- ` list item.
final class PolicyBullet extends PolicyBlock {
  const PolicyBullet(super.text);
}

/// A run of plain lines between blank lines.
final class PolicyParagraph extends PolicyBlock {
  const PolicyParagraph(super.text);
}

/// Removes inline emphasis markers the plain renderer cannot style.
String stripPolicyEmphasis(String text) =>
    text.replaceAll('**', '').replaceAll('__', '').replaceAll('`', '');

final RegExp _heading = RegExp(r'^(#{1,3})\s+(.*)$');

/// Parses [source] into blocks; unknown Markdown (tables, links) degrades to
/// paragraphs, never to a crash.
///
/// HTML comments are dropped - the policy file carries owner-only notes
/// (store-listing reminders, hosting instructions) that students must not
/// read as if they were policy text.
List<PolicyBlock> parsePolicyMarkdown(String source) {
  final blocks = <PolicyBlock>[];
  final paragraph = <String>[];

  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(
      PolicyParagraph(
        stripPolicyEmphasis(
          paragraph.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
        ),
      ),
    );
    paragraph.clear();
  }

  var inComment = false;
  for (final rawLine in source.split('\n')) {
    var line = rawLine;
    if (inComment) {
      final end = line.indexOf('-->');
      if (end < 0) continue;
      inComment = false;
      line = line.substring(end + 3);
    }
    // Strip inline comments; one without a closing marker hides the lines
    // that follow it too.
    while (true) {
      final start = line.indexOf('<!--');
      if (start < 0) break;
      final end = line.indexOf('-->', start + 4);
      if (end < 0) {
        line = line.substring(0, start);
        inComment = true;
        break;
      }
      line = line.substring(0, start) + line.substring(end + 3);
    }
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      flush();
      continue;
    }
    final heading = _heading.firstMatch(trimmed);
    if (heading != null) {
      flush();
      blocks.add(
        PolicyHeading(
          stripPolicyEmphasis(heading.group(2)!),
          heading.group(1)!.length,
        ),
      );
      continue;
    }
    if (trimmed.startsWith('- ')) {
      flush();
      blocks.add(PolicyBullet(stripPolicyEmphasis(trimmed.substring(2))));
      continue;
    }
    paragraph.add(trimmed);
  }
  flush();
  return blocks;
}
