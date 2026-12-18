/// Pure helpers shared by the Vault list and editor: the cause taxonomy and
/// tag (de)serialisation.
///
/// Kept separate from the widgets so the rules can be tested without pumping
/// a screen. Search/cause filtering lives in SQL now
/// (`CardRepository.watchVaultCards`), so it is not duplicated here.
library;

import '../../../core/vault/cause_taxonomy.dart';

export '../../../core/vault/tags_codec.dart' show decodeTags, encodeTags;

/// Cause codes used by the Vault taxonomy (FEATURE_SET §3-A1), in display
/// order - one definition shared with quick-log and attempt history.
const List<String> vaultCauseCodes = CauseCodes.displayOrder;

/// Human labels for [vaultCauseCodes].
const Map<String, String> vaultCauseLabels = CauseCodes.labels;
