/// Persistence for the one-time-unlock entitlement.
///
/// This file deliberately owns a single column: [Entitlement.oneTimeUnlockOwned].
/// [Entitlement.premiumEnabled] stays `false` in v1.0 (FEATURE_SET §6/§9-O2)
/// and is never written here. No receipt, token or purchase payload is stored:
/// the store is the receipt of record, and restore re-queries it.
library;

import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// Writes the ownership flag on the singleton entitlement row (`id = 1`).
class EntitlementWriter {
  EntitlementWriter(this._db);

  final AppDatabase _db;

  /// Marks the one-time unlock as owned.
  ///
  /// Only [Entitlement.oneTimeUnlockOwned] is updated; `premiumEnabled`,
  /// grandfather fields and `updatedAt` are left untouched on purpose so this
  /// writer cannot drift into another agent's entitlement policy. Throws when
  /// the singleton row has not been created yet.
  Future<void> markOneTimeUnlockOwned() async {
    final statement = _db.update(_db.entitlement)..where((t) => t.id.equals(1));
    final rows = await statement.write(
      EntitlementCompanion(oneTimeUnlockOwned: const Value(true)),
    );
    if (rows == 0) {
      throw StateError(
        'entitlement singleton missing: call '
        'EntitlementRepository.ensureSingleton first',
      );
    }
  }

  /// Clears ownership after the store definitively reports no purchase.
  Future<void> clearOneTimeUnlockOwned() async {
    final statement = _db.update(_db.entitlement)..where((t) => t.id.equals(1));
    await statement.write(
      const EntitlementCompanion(oneTimeUnlockOwned: Value(false)),
    );
  }

  /// Whether this install already owns the one-time unlock.
  Future<bool> isOneTimeUnlockOwned() async {
    final row = await (_db.select(
      _db.entitlement,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    return row?.oneTimeUnlockOwned ?? false;
  }
}
