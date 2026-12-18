/// Web storage honesty state (FEATURE_SET §5.2, Tier-2 gate T2-W0).
///
/// Pure Dart: no `dart:io`, no `dart:js_interop`. The web opener fills this in
/// from Drift's `WasmDatabaseResult` plus the browser's `StorageManager`
/// answers, and the UI reads it to decide whether to show the export prompt.
/// Keeping it platform-free also makes the trigger rule testable on the VM.
library;

/// Answer to `navigator.storage.persisted()` / `persist()`.
///
/// [supported] is false when the browser has no `StorageManager` API at all
/// (then [persisted] is null and the §5.2 trigger must not fire on it).
/// [persisted] is the final answer *after* a `persist()` request when one was
/// needed: false means the browser declined durable storage.
class StoragePersistenceResult {
  const StoragePersistenceResult({
    required this.supported,
    this.persisted,
    this.timedOut = false,
  });

  /// No StorageManager API in this browser.
  const StoragePersistenceResult.unsupported()
    : this(supported: false, persisted: null);

  /// StorageManager exists and [persisted] is its final answer.
  const StoragePersistenceResult.granted()
    : this(supported: true, persisted: true);

  /// StorageManager exists, `persist()` was asked and was declined.
  const StoragePersistenceResult.denied()
    : this(supported: true, persisted: false);

  /// StorageManager exists but did not answer within the startup budget.
  ///
  /// This is *not* a grant: the export prompt must fire exactly as it would
  /// for a denial, because the browser may evict the data at any time.
  const StoragePersistenceResult.timedOut()
    : this(supported: true, persisted: null, timedOut: true);

  final bool supported;
  final bool? persisted;

  /// Whether the `persisted()`/`persist()` request ran out of time.
  final bool timedOut;
}

/// How this build stores the database and whether that storage is durable.
///
/// The Drift backend ladder (best first) is `opfsShared` → `opfsLocks` →
/// `sharedIndexedDb` → `unsafeIndexedDb` → `inMemory`
/// (https://drift.simonbinder.eu/platforms/web). Only the last two are unsafe,
/// and `inMemory` stores nothing at all.
class WebStorageStatus {
  const WebStorageStatus({
    required this.isWeb,
    this.backendName,
    this.persisted,
    this.persistenceSupported = false,
    this.persistenceTimedOut = false,
    this.missingFeatures = const <String>[],
  });

  /// Native build: a real SQLite file, no browser eviction rules apply.
  const WebStorageStatus.native() : this(isWeb: false);

  /// Builds the web state from the values Drift and the browser returned.
  factory WebStorageStatus.fromWebOpen({
    required String backendName,
    required StoragePersistenceResult persistence,
    Iterable<String> missingFeatures = const <String>[],
  }) {
    return WebStorageStatus(
      isWeb: true,
      backendName: backendName,
      persisted: persistence.persisted,
      persistenceSupported: persistence.supported,
      persistenceTimedOut: persistence.timedOut,
      missingFeatures: List<String>.unmodifiable(missingFeatures),
    );
  }

  /// Drift storage names that can lose data: no cross-tab safety or no
  /// storage at all.
  static const Set<String> unsafeBackends = <String>{
    'unsafeIndexedDb',
    'inMemory',
  };

  final bool isWeb;

  /// `WasmStorageImplementation.name`, null on native.
  final String? backendName;

  /// Final `persisted()` answer, null when not asked or not supported.
  final bool? persisted;

  /// Whether the browser exposed `StorageManager` and was asked.
  final bool persistenceSupported;

  /// Whether the `persist()` request timed out instead of answering.
  ///
  /// A timeout is treated as "not durable" for the prompt: the browser made
  /// no promise, so the student must be warned exactly as for a denial.
  final bool persistenceTimedOut;

  /// `MissingBrowserFeature.name` values reported by Drift.
  final List<String> missingFeatures;

  bool get usesUnsafeBackend =>
      backendName != null && unsafeBackends.contains(backendName);

  /// Banner trigger: anything not durable warns. The old trigger missed the
  /// browser that exposes no `StorageManager` at all - `isDurable` was false
  /// while no prompt fired, so data could vanish silently (round 26 panel).
  bool get needsExportPrompt => isWeb && !isDurable;

  /// True only when the data is both on a safe backend and persisted.
  bool get isDurable => !isWeb || (!usesUnsafeBackend && persisted == true);

  String get backendLabel => backendName ?? (isWeb ? 'unknown' : 'native');

  String get persistenceLabel {
    if (!persistenceSupported) return 'not available';
    return switch (persisted) {
      true => 'granted',
      false => 'denied',
      null => 'unknown',
    };
  }

  /// Headline for the launch banner. The in-memory wording is fixed by the
  /// T2-W0 brief: never imply persistence that does not exist.
  String get bannerTitle {
    if (backendName == 'inMemory') {
      return 'Web preview — data is not saved in this browser';
    }
    if (usesUnsafeBackend) return 'Web preview — storage is best effort';
    return 'Your web data may be cleared';
  }

  /// Honest detail, including the Safari seven-day rule when relevant.
  ///
  /// The web build has no backup export/import (`backup_web.dart` reports it
  /// as unsupported), so the copy must never tell the student to export from
  /// here: it names the platform that can actually make a backup.
  String get bannerBody {
    if (backendName == 'inMemory') {
      return 'This browser does not support any of Drift\'s storage backends, '
          'so the database lives in memory only and is lost when you close '
          'the tab. Backup export is unavailable in the web preview, so data entered '
          'here cannot be moved off this browser: use a phone or desktop '
          'build for your real study data.';
    }
    if (usesUnsafeBackend) {
      return 'Drift selected "$backendLabel", which cannot protect your data '
          'if the app is open in more than one tab. It may be overwritten or '
          'lost. Backup export is unavailable in the web preview, so data entered '
          'here cannot be moved off this browser: use a phone or desktop '
          'build for your real study data.';
    }
    if (persistenceTimedOut) {
      return 'The browser did not answer the durable-storage request, so it '
          'may still clear this data. Safari can delete site data after seven '
          'days without interaction, and clearing site data always removes '
          'it. Backup export is unavailable in the web preview, so data '
          'entered here cannot be moved off this browser: use a phone or '
          'desktop build for your real study data.';
    }
    return 'The browser did not grant durable storage (persisted: '
        '$persistenceLabel). Safari can delete site data after seven days '
        'without interaction, and clearing site data always removes it. '
        'Backup export is unavailable in the web preview, so data entered '
        'here cannot be moved off this browser: use a phone or desktop '
        'build for your real study data.';
  }
}
