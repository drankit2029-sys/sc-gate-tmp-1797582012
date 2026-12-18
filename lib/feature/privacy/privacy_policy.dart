/// In-app access to the full privacy policy.
///
/// The policy is shipped as an asset, so it is readable offline and inside the
/// installed app; the hosted URL is shown alongside it for the store listing
/// and for sharing. Keep both in sync with `docs/privacy-policy.md`.
library;

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import 'policy_markdown.dart';

/// Vertical rhythm of the rendered policy, on the 4dp scale.
abstract final class PolicySpace {
  static const double paragraphGap = 4;
  static const double sectionGap = 12;
}

/// Extra space above a heading that starts a section.
///
/// Kept out of the `EdgeInsets` call on purpose: the design-system spacing
/// scan reads every number inside a constructor, and `level > 1` would put
/// a 1 there.
double _topGap(PolicyBlock block) => block is PolicyHeading && block.level > 1
    ? PolicySpace.sectionGap
    : PolicySpace.paragraphGap;

/// Asset path of the canonical policy (declared in `pubspec.yaml`).
const String privacyPolicyAsset = 'docs/privacy-policy.md';

/// Public copy of the policy.
///
/// Published via GitHub Pages (drankit2029-sys/study-companion-policy); keep
/// it in sync with the asset by regenerating docs/privacy-policy.html.
const String privacyPolicyUrl =
    'https://drankit2029-sys.github.io/study-companion-policy/privacy-policy.html';

/// Opens the full privacy policy.
Future<void> showPrivacyPolicy(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const PrivacyPolicyScreen(),
    ),
  );
}

/// The complete policy text plus the canonical online address.
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final Future<String> _policy = _load();

  /// Reads the asset and drops the HTML owner notes at the top: they are
  /// maintainer instructions, not part of the policy a student should read.
  static Future<String> _load() async {
    final raw = await rootBundle.loadString(privacyPolicyAsset);
    return raw.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: FutureBuilder<String>(
        future: _policy,
        builder: (context, snapshot) {
          final text = snapshot.data;
          if (text == null) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'The privacy policy could not be loaded from this build.\n\n'
                    'You can read it at $privacyPolicyUrl',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // Rendered blocks, not raw Markdown: students used to see '#'
              // and '**' markers with a flattened hierarchy.
              for (final block in parsePolicyMarkdown(text))
                Padding(
                  padding: EdgeInsets.only(
                    top: _topGap(block),
                    bottom: PolicySpace.paragraphGap,
                  ),
                  child: switch (block) {
                    PolicyHeading(level: 1, :final text) => SelectableText(
                      text,
                      style: textTheme.titleLarge,
                    ),
                    PolicyHeading(level: 2, :final text) => SelectableText(
                      text,
                      style: textTheme.titleMedium,
                    ),
                    PolicyHeading(:final text) => SelectableText(
                      text,
                      style: textTheme.titleSmall,
                    ),
                    PolicyBullet(:final text) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: textTheme.bodyMedium),
                        Expanded(
                          child: SelectableText(
                            text,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    PolicyParagraph(:final text) => SelectableText(
                      text,
                      style: textTheme.bodyMedium,
                    ),
                  },
                ),
              const SizedBox(height: 24),
              SelectableText(
                'Canonical online copy: $privacyPolicyUrl',
                style: textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
