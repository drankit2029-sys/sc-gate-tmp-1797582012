/// The settings-key prefix for editor drafts.
///
/// Owned in core because three layers use it: the vault editor writes and
/// clears drafts, the startup capture sweep reads their image handles, and
/// the backup sanitizer strips or refuses them. Each used to spell the
/// literal itself.
library;

const String draftSettingPrefix = 'draft.';
