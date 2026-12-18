/// Persistence for the reminder settings section.
///
/// Values go through [SettingsRepository]'s JSON key/value API, so the keys
/// survive app restarts and backup/restore like every other setting:
/// - `reminder.enabled` (bool)
/// - `reminder.hour` (int, 0–23 local)
/// - `reminder.deniedBefore` (bool: the student already refused notifications)
library;

import 'dart:convert';

import '../../data/repositories/study_repository.dart';

/// Last persisted reminder preferences. Null fields mean "never stored".
class ReminderSettingsSnapshot {
  const ReminderSettingsSnapshot({this.enabled, this.hour, this.deniedBefore});

  final bool? enabled;
  final int? hour;
  final bool? deniedBefore;
}

/// Reads and writes the reminder preferences as JSON settings values.
class ReminderSettingsStore {
  const ReminderSettingsStore(this._settings);

  /// Persisted key for the enable toggle.
  static const String enabledKey = 'reminder.enabled';

  /// Persisted key for the reminder hour (0–23).
  static const String hourKey = 'reminder.hour';

  /// Persisted key for "the student already refused notifications".
  static const String deniedBeforeKey = 'reminder.deniedBefore';

  final SettingsRepository _settings;

  Future<ReminderSettingsSnapshot> load() async {
    return ReminderSettingsSnapshot(
      enabled: await _readBool(enabledKey),
      hour: await _readInt(hourKey),
      deniedBefore: await _readBool(deniedBeforeKey),
    );
  }

  Future<void> saveEnabled(bool value) => _write(enabledKey, value);

  Future<void> saveHour(int value) => _write(hourKey, value);

  Future<void> saveDeniedBefore(bool value) => _write(deniedBeforeKey, value);

  Future<bool?> _readBool(String key) async {
    final raw = await _settings.getJson(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is bool ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<int?> _readInt(String key) async {
    final raw = await _settings.getJson(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is num ? decoded.toInt() : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _write(String key, Object value) =>
      _settings.setJson(key, jsonEncode(value));
}
