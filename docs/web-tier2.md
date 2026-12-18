# Tier-2 web entry gate T2-W0 (basics)

Date: 2026-12-11. Scope: make Study Companion v2 compile and run honestly on
web (FEATURE_SET §5.2), without pretending that browser storage is durable.

## Toolchain and versions

| Item | Version |
|---|---|
| Flutter | 3.50.2 (stable) |
| Dart | 3.14.3 |
| `drift` | 2.36.0 (`pubspec.lock`; constraint `^2.35.4`) |
| `sqlite3` | 3.9.3 (transitive) |

No `pubspec.yaml` change was needed: `drift/wasm.dart` ships with `drift`,
`dart:js_interop` is an SDK library, and `sqlite3` is already a transitive
dependency. `archive` is only used by the native backup path.

## Chosen executor

Native is unchanged: `NativeDatabase` over
`<app-support>/study_companion.sqlite`, opened by
`lib/data/db/db_opener_native.dart`.

Web uses Drift's documented `WasmDatabase` executor
(https://drift.simonbinder.eu/platforms/web):

```dart
final result = await WasmDatabase.open(
  databaseName: 'study_companion',
  sqlite3Uri: Uri.parse('sqlite3.wasm'),
  driftWorkerUri: Uri.parse('drift_worker.dart.js'),
);
```

`lib/data/db/db_opener.dart` selects the implementation with a conditional
export (`dart.library.io` → native, `dart.library.js_interop` → web). The
schema file `lib/data/db/app_database.dart` now imports no `dart:io` and no
`drift/native.dart`, so the same schema compiles everywhere.

### Required web assets (committed)

`web/sqlite3.wasm` (742 KB) and `web/drift_worker.dart.js` (351 KB) are the
`drift-2.36.0` release assets:

- https://github.com/simolus3/drift/releases/download/drift-2.36.0/sqlite3.wasm
- https://github.com/simolus3/drift/releases/download/drift-2.36.0/drift_worker.js

They must come from the release matching `pubspec.lock`'s drift version
(2.36.0). `flutter build web` copies them into `build/web/`.

Build with `flutter build web --no-web-resources-cdn`: by default the
bootstrap loads CanvasKit (and fallback fonts) from Google's gstatic CDN, so
every web session contacts Google before any consent - the privacy policy
promises the opposite. The flag makes the build reference the bundled copies
instead (verified: without it `build/web/flutter_bootstrap.js` resolves
`canvasKitBaseUrl` to `https://www.gstatic.com/flutter-canvaskit/...`). The
legacy `window.flutterConfiguration` override is ignored by the current
bootstrap generator, so the flag is the only supported route.

## Backend ladder

Drift probes the browser and picks the best available backend, in this order
(https://drift.simonbinder.eu/platforms/web):

`opfsShared` → `opfsLocks` → `sharedIndexedDb` → `unsafeIndexedDb` → `inMemory`

- `opfsShared`: OPFS in a shared worker (best).
- `opfsLocks`: OPFS without shared workers; requires cross-origin isolation.
- `sharedIndexedDb`: IndexedDB, synchronised through a shared worker.
- `unsafeIndexedDb`: IndexedDB without cross-tab protection.
- `inMemory`: no persistence at all.

`WasmDatabaseResult.chosenImplementation` is surfaced to the UI through
`WebStorageStatus.backendName`; `missingFeatures` lists the
`MissingBrowserFeature` names the banner also shows.

## `persist()` / `persisted()`

FEATURE_SET §5.2(a) and
https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist are
implemented in `lib/data/db/storage_persistence_web.dart` with
`dart:js_interop` (no new package):

1. read `navigator.storage.persisted()`;
2. if false, call `navigator.storage.persist()`;
3. read `persisted()` again and record the final answer.

Outcomes:

| Browser answer | `persistenceSupported` | `persisted` | Export prompt? |
|---|---|---|---|
| granted | true | true | only if backend is unsafe/in-memory |
| denied after request | true | false | yes |
| no `StorageManager` API | false | null | yes (durability unknown) |
| `persist()` never resolves (timeout) | true | null | yes (durability unknown) |

The whole request is bounded by a three-second timeout. A permission prompt
(or a headless browser) can leave `persist()` pending forever; startup must
not depend on it, so a timeout is reported as "unknown" and the backend-based
trigger still decides. A real browser that answers normally records the
grant/deny answer.

The answer is computed by `WebStorageStatus` in
`lib/data/db/web_storage_status.dart` and is unit-tested on the VM for every
ladder rung (no browser needed).

## Export-prompt trigger and UI behaviour

Rule (§5.2(c)): show the launch banner when the backend is `unsafeIndexedDb`
or `inMemory`, **or** when `persisted() == false` after a `persist()` request.

`lib/main.dart` shows `_StorageWarningBanner` above the shell content when
`WebStorageStatus.needsExportPrompt` is true. It:

- states the Drift backend and the persistence answer
  (`Storage: sharedIndexedDb · persistent: denied`);
- for `inMemory` shows exactly
  **“Web preview — data is not saved in this browser”**;
- explains the Safari seven-day rule when storage is not durable;
- offers “Storage settings” (opens Settings → Data). There is no “Dismiss”:
  the web preview has no backup export, so a non-durable warning must stay
  on screen (R1-5). A durable backend shows no banner at all.

Settings already disables the Data buttons on web and says backup is not
available there. `lib/data/backup/backup_web.dart` provides typed
`WebBackupUnsupported` messages for export/import if a caller invokes them, so
the web path can never crash on a file-system call.

## Hosting requirements

- Serve `sqlite3.wasm` as `Content-Type: application/wasm`.
- For `opfsLocks` (cross-origin isolation) send:
  - `Cross-Origin-Opener-Policy: same-origin`
  - `Cross-Origin-Embedder-Policy: require-corp` (or `credentialless`)
- Without those headers Drift falls back to a slower IndexedDB mode; the app
  still runs and the banner reports the chosen backend.
- `flutter run --web-header=Cross-Origin-Opener-Policy=same-origin --web-header=Cross-Origin-Embedder-Policy=require-corp`
  enables them in development.
- Safari may evict script-created site data after seven days without user
  interaction when cross-site tracking prevention is on
  (https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria).
  The banner and `persisted()` copy cover that; a real-browser exit test is
  still Tier-2.

## Gate results on this VM

```
flutter analyze                  → No issues found!
tool/build_web.sh                → ✓ Built build/web (no CDN)
flutter test test/web            → 15 tests passed
flutter test (full suite)        → 296 tests passed
```

The full suite is green, including the design goldens
(`test/goldens/app_screens_golden_test.dart`) once their PNGs exist in the
checkout. Generate them with
`flutter test --update-goldens test/goldens/app_screens_golden_test.dart` if a
fresh checkout does not have them.

## Runtime smoke (headless Firefox 159)

The release build was served with COOP/COEP and `application/wasm`, then
loaded in headless Firefox through geckodriver. Result: the app reached its
first frame and rendered the Vault shell (semantics tree read back:
“Mistake Vault … No mistakes logged yet … Dashboard/Vault/Review/Syllabus/
Settings”), with no console errors or unhandled rejections. Drift reported
`opfsShared` for this browser, and `persist()` stayed pending (hence the
three-second timeout above). This proves the app runs on web; it is not a
substitute for the Tier-2 exit test on Chrome/Safari, where `persisted()` and
eviction behaviour still need real answers.

## What remains Tier-2

- Real-browser proof beyond the headless Firefox smoke: Chrome and Safari,
  with and without COOP/COEP, and OPFS persistence across a reload.
- `persisted()` / eviction exit test on Safari, including the seven-day rule.
- One-tap **zip backup export** from the web banner (drift can export its raw
  database, but the app's zip format is file-bound today) and any web import.
- Web capture/crop UI and rendering of captured images from blob URLs
  (`Image.file` is replaced by an honest placeholder on web).

## Files in this slice

- `lib/data/db/app_database.dart` (schema stays shared; no `dart:io`)
- `lib/data/db/database_file*.dart` (native `File` vs web stub)
- `lib/data/db/db_opener*.dart` (`WasmDatabase.open` / native `NativeDatabase`)
- `lib/data/db/storage_persistence*.dart` (`persist()`/`persisted()`)
- `lib/data/db/web_storage_status.dart` (honesty state + trigger rule)
- `lib/data/db/local_image*.dart` (web placeholder for card images)
- `lib/data/db/capture_store*.dart` (web keeps the picker URL)
- `lib/data/backup/backup_actions_platform*.dart`, `backup_web.dart`
- `lib/main.dart` (platform bootstrap + storage banner)
- `lib/feature/vault/capture/capture_media.dart`
- `lib/feature/vault/ui/card_editor_screen.dart`
- `lib/feature/vault/ui/vault_list_screen.dart`
- `web/sqlite3.wasm`, `web/drift_worker.dart.js`
- `test/web/web_storage_status_test.dart`, `test/web/backup_web_test.dart`,
  `test/web/web_storage_banner_test.dart`
