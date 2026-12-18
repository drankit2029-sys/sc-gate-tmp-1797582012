# 04 — Platform feasibility (Flutter: Android / iOS / Windows / macOS / Linux / web)

Study Companion v2, research subagent 4. **Status: COMPLETE (unpaused
2026-12-10).** All sources fetched live Dec 2026 (pub.dev pages show
publish dates in Oct–Dec 2026; Apple docs fetched as
`developer.apple.com/tutorials/data/documentation/*.json` renditions, which
carry ©2026). Rule: every ✅/⚠️/❌ verdict carries at least one source URL.
Anything not verifiable from a fetched source is marked **UNVERIFIED**
explicitly rather than guessed.

Verdict meanings: ✅ native plugin/API exists and works on that platform ·
⚠️ partial, limited, experimental, or costly conditions apply · ❌ impossible
(no API/plugin) on that platform.

---

## 0. Condensed capability matrix

| # | Capability | Android | iOS | Windows | macOS | Linux | Web |
|---|---|---|---|---|---|---|---|
| 1 | Local relational DB (Drift/SQLite) | ✅ drift/sqlite3 (pub.dev/drift, pub.dev/sqlite3) | ✅ same | ✅ same | ✅ same | ✅ same | ⚠️ runtime-picked storage backend, COOP/COEP & multi-tab caveats (drift.simonbinder.eu/platforms/web) |
| 2a | Camera capture (live) | ✅ camera (pub.dev/camera) | ✅ camera | ❌ no desktop impl in camera/image_picker (pub.dev/camera, pub.dev/image_picker) | ❌ same | ❌ same | ⚠️ camera_web via getUserMedia, HTTPS + missing features (pub.dev/camera_web) |
| 2b | Pick image from gallery/files | ✅ image_picker | ✅ image_picker | ⚠️ file_selector wrapper only (pub.dev/image_picker) | ⚠️ same | ⚠️ same | ✅ image_picker_for_web |
| 2c | Crop (rectangular) | ✅ image_cropper (pub.dev/image_cropper) | ✅ image_cropper | ❌ not listed (pub.dev/image_cropper) | ❌ | ❌ | ✅ image_cropper (Cropper.js) |
| 2d | Document scan + edge-detect/perspective | ⚠️ ML Kit scanner is **Android-only in practice** despite iOS listed (pub.dev/google_mlkit_document_scanner); cunning_document_scanner auto-crop ML Kit/Vision (pub.dev/cunning_document_scanner) | ⚠️ cunning via Vision/VNDocumentCamera (pub.dev/cunning_document_scanner); mlkit iOS claim contradicts its own README | ❌ no scanner plugin fetched for desktop | ❌ | ❌ | ❌ ML Kit "Web or any other platform is not supported" (pub.dev/google_mlkit_document_scanner README) |
| 2e | Pure-Dart image processing | ✅ image pkg all platforms (pub.dev/image) | ✅ | ✅ | ✅ | ✅ | ✅ (main-isolate perf caveat) |
| 3a | Usage stats (per-app time) | ✅ UsageStatsManager + PACKAGE_USAGE_STATS user-granted in Settings (developer.android.com/reference/android/app/usage/UsageStatsManager, pub.dev/app_usage) | ⚠️ raw usage NOT given to app process; needs DeviceActivityReportExtension (developer.apple.com/documentation/deviceactivity, pub.dev/screen_time_kit) | ⚠️ foreground-window polling only, native Win32 (learn.microsoft.com GetForegroundWindow) | ⚠️ NSWorkspace.frontmostApplication (developer.apple.com/documentation/appkit/nsworkspace/frontmostapplication) | ⚠️ compositor-dependent; Wayland blocks bring-to-front (docs.ankiweb.net/manual/platform/linux/wayland) — X11 path UNVERIFIED | ❌ browser sandbox cannot see other apps (no API; see §3.5) |
| 3b | Hard app blocking | ⚠️ no OS block API; overlay/FGS workaround, Play-declared (developer.android.com fg-service-types, support.google.com 16558241) | ⚠️ real shields via ManagedSettings, but entitlement-gated by Apple approval (developer.apple.com/documentation/familycontrols) | ⚠️ overlay/topmost only; cannot force foreground (learn.microsoft.com SetForegroundWindow remarks) | ⚠️ activate/obscure only while app runs (NSWorkspace) | ⚠️ same class of limitation | ❌ |
| 4a | Local notifications (show now) | ✅ flutter_local_notifications (pub.dev/flutter_local_notifications) | ✅ same (64 pending cap) | ✅ toast (MSIX caveats) | ✅ same | ⚠️ display only; capability depends on notification server | ⚠️ foreground tab only effectively; permission needs user gesture |
| 4b | Scheduled local notifications | ⚠️ exact alarms gated Android 14+; OEM battery killers (pub.dev/flutter_local_notifications, support.google.com 16558241 exact-alarm section) | ✅ UNUserNotifications scheduling (but 64-cap) | ❌ no repeating; only shown-when-fired toasts (plugin README) | ✅ (deprecated legacy APIs unimplemented) | ❌ "no scheduler API" (plugin README) | ❌ "browsers do not support scheduled or repeating notifications" (plugin README) |
| 4c | Background periodic work | ✅ workmanager (WorkManager) | ⚠️ BGTaskScheduler, system-timed (developer.apple.com/documentation/backgroundtasks, pub.dev/workmanager) | ❌ workmanager has no Windows platform (pub.dev/workmanager) | ⚠️ NSBackgroundActivityScheduler, not after quit (pub.dev/workmanager) | ⚠️ experimental systemd units (pub.dev/workmanager) | ⚠️ experimental Periodic Background Sync, Chromium+PWA only (pub.dev/workmanager) |
| 4d | Push (server→device) | ✅ (FCM; out of scope: no-server app) | ✅ APNs (server needed) | ⚠️ toast needs packaged identity for some ops | ✅ APNs | ⚠️ DBus activatable needed | ⚠️ Push API needs active service worker + push service = a server (developer.mozilla.org Push_API) — impossible for no-server offline app |
| 5 | Home-screen widgets | ✅ home_widget + native Glance/AppWidget (pub.dev/home_widget, developer.android.com Glance 1.2.0) | ✅ home_widget + native WidgetKit/SwiftUI extension (pub.dev/home_widget, developer.apple.com/documentation/widgetkit) | ❌ home_widget not listed; no Flutter widget plugin fetched (pub.dev/home_widget) | ⚠️ WidgetKit exists on macOS 11+ natively (developer.apple.com/documentation/widgetkit platforms list) but home_widget doesn't expose it | ❌ not listed | ❌ installed PWA = launcher icon/shortcut, not a home-screen widget (developer.mozilla.org Making_PWAs_installable) |
| 6a | File pick (import) | ✅ file_picker (pub.dev/file_picker) | ✅ | ✅ | ✅ | ✅ | ✅ (no directory pick) |
| 6b | File save (export/backup) | ✅ SAF create-document (developer.android.com SAF guide) | ✅ file_picker saveFile | ✅ | ✅ | ✅ | ⚠️ downloads to Downloads folder or browser save dialog only (pub.dev/file_picker) |
| 6c | Durable folder access w/o re-picking | ✅ SAF persistable URI permission survives reboot (developer.android.com SAF guide) | ⚠️ security-scoped bookmarks needed — UNVERIFIED in this pass (no Apple doc fetched) | ✅ plain paths | ⚠️ sandbox entitlement user-selected read-only (pub.dev/image_picker macOS note) | ✅ plain paths | ❌ sandbox |
| 7 | FSRS scheduling (pure algorithm) | ✅ Dart impls exist, all platforms incl. web (pub.dev/fsrs, pub.dev/dart_srs) | ✅ | ✅ | ✅ | ✅ | ✅ fsrs/dart_srs; ⚠️ fsrs_dart FFI-Rust has NO web (pub.dev/fsrs_dart) |
| 8 | Offline-first PWA/installable | n/a (native APK) | ⚠️ Add-to-Home-Screen via Safari Share only ≤/≥16.4 rules (MDN installable guide) | ⚠️ installable if manifest+SW; Firefox desktop cannot install PWAs (MDN) | ⚠️ Safari Add-to-Dock macOS 14+ (MDN) | ⚠️ Chromium only (MDN) | ⚠️ see §8: service worker + manifest, but storage eviction risk remains |

---

## 1. Local relational DB offline-first — Drift/SQLite

### Native (Android, iOS, Windows, macOS, Linux)

- ✅ **drift 2.35.4** (published 2026-11-08): platforms Android, iOS, Linux,
  macOS, web, Windows; relational store on SQLite with streams, migrations,
  isolates. https://pub.dev/packages/drift
- ✅ **sqlite3 3.9.3** (published 2026-12-06): all six platforms; prebuilt
  binaries per arch (Android armv7a/aarch64/x86/x64; iOS arm64 + sim
  arm64/x64; macOS arm64/x64; Linux armv7/aarch64/x64/x86/riscv64gc; Windows
  aarch64/x64/x86). Bundled via Dart hooks on native — no OS sqlite needed.
  https://pub.dev/packages/sqlite3

### Web backend reality

Source: https://drift.simonbinder.eu/platforms/web (the `/web/` URL redirects
here; both fetched).

- ⚠️ Needs shipped artifacts: `sqlite3.wasm` (served
  `Content-Type: application/wasm`) + `drift_worker.dart.js`.
- Storage picked at runtime, best→worst: `opfsShared` →
  `opfsLocks` (**requires COOP/COEP headers**: `Cross-Origin-Opener-Policy:
  same-origin`, `Cross-Origin-Embedder-Policy: require-corp|credentialless`)
  → `sharedIndexedDb` → `unsafeIndexedDb` (**docs: "not safe for multiple
  tabs"**) → `inMemory` (**no persistence**).
- Browser matrix in docs: Firefox full both ways; Chrome full w/ headers,
  "Good (slightly slower)" without; **Chrome on Android "Limited (not with
  multiple tabs)" w/o headers → data races/persistence issues** (no shared
  workers); Safari good-but-slower either way (dated test versions, re-test).
  Firefox private browsing → IndexedDB/in-memory only.
- **WAL unsupported on web**; WAL DBs can't be imported via
  `initializeDatabase`.
- Detection API exists: `WasmDatabase.open` returns `chosenImplementation` +
  `missingFeatures` — app should warn/degrade when it lands on
  unsafe/in-memory.

### Web persistence & eviction (the real web risk)

Sources: https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria
and https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist

- ⚠️ Browser storage (IndexedDB, OPFS, Cache) is **best-effort by default**:
  evictable under storage pressure (LRU across origins), when browser-wide
  caps are exceeded, and **Safari proactively deletes script-written data
  after 7 days without user interaction** (click/tap). Eviction is
  all-or-nothing per origin (all storage types together).
- `navigator.storage.persist()` opts into persistent storage (only user
  deletion evicts) — but the browser "may or may not honor the request":
  Firefox prompts the user; Safari/Chromium auto-decide from interaction
  history. **Not grantable unconditionally by the app**, and unavailable in
  workers (persist() not exposed there).
- Quotas are generous (Chrome ~60% of disk/origin; Firefox best-effort
  min(10% disk, 10 GiB group), persistent 50%; Safari ~60% browser apps /
  ~15% embedded WebViews macOS14/iOS17+) — quota size is **not** the web
  problem; eviction policy is.
- Private browsing: data usually deleted when the session ends.

**Design consequence:** web build must (a) call `persist()` and check
`persisted()`, (b) surface current backend (`chosenImplementation`), and
(c) push users to export backup regularly — web cannot honestly promise
"your vault is safe on this device forever" the way native file storage can.

## 2. Camera capture + image processing (crop/perspective)

### Capture

- ✅ **camera 0.12.2** (2026-10-27): Android SDK24+, iOS 13+, **web only — no
  Windows/macOS/Linux implementation**. https://pub.dev/packages/camera
- ⚠️ **camera_web 0.3.6** (2026-11-06): getUserMedia; **secure context
  (HTTPS/localhost) required**; flash/zoom depend on ImageCapture API support
  (throws `torchModeNotSupported`/`zoomLevelNotSupported` otherwise); no
  exposure/focus point, sensor orientation, format groups, or frame streaming
  ("missing implementation"); captured image is a blob URL — `Image.file`
  (dart:io) throws on web. https://pub.dev/packages/camera_web
- ⚠️ **image_picker 1.2.4** (2026-10-06): all six platforms for gallery, but
  desktop is a `file_selector` wrapper and **`ImageSource.camera` unsupported
  on desktop by default** — app must supply its own `cameraDelegate`
  (custom native capture UI). https://pub.dev/packages/image_picker
- **Desktop camera gap workarounds** (all custom native work, no endorsed
  plugin): WinRT MediaCapture via platform channel/FFI on Windows,
  AVFoundation capture on macOS, V4L2/GStreamer on Linux — this is new
  native code per OS, i.e. the camera plugin's desktop absence is a real
  milestone cost, not a flag flip. Evidence for the gap:
  https://pub.dev/packages/camera + https://pub.dev/packages/image_picker
  (delegate mechanism).

### Crop / perspective / document scan

- ✅ **image_cropper 14.0.0** (2026-11-20): **Android, iOS, web only** (no
  desktop). Rectangular crop+rotate via uCrop (Android), TOCropViewController
  (iOS), Cropper.js (web). Result lands in cache/temp — app must persist it.
  Perspective warp is **not** its headline feature.
  https://pub.dev/packages/image_cropper
- ⚠️ **google_mlkit_document_scanner 0.7.2** (2026-11-10): pub header lists
  Android+iOS, but its own README says the ML Kit scanner is **Beta,
  Android-only**, delivered via Play services (needs GMS; no camera
  permission for the app). Treat iOS listing as unproven.
  https://pub.dev/packages/google_mlkit_document_scanner
- ✅ (mobile only) **cunning_document_scanner 3.1.0** (2026-11-08):
  Android+iOS, auto edge-detection via ML Kit (Android; built-in fixed-rect
  fallback without Play services) and Apple Vision/`VNDocumentCameraViewController`
  (iOS), PDF export, gallery import with manual crop. No desktop/web.
  https://pub.dev/packages/cunning_document_scanner
- ✅ **image 4.13.1** (2026-11-14): pure Dart, all platforms incl. web;
  decode/encode (JPEG/PNG/GIF/WebP…), resize/crop/rotate/flip, filters, EXIF;
  Command API runs in isolate off-UI-thread (on web it runs main-thread).
  This is the only fetched processing path that works identically on
  desktop+web; perspective warp would be hand-rolled quad mapping on raw
  pixels (feasible, deterministic, testable). https://pub.dev/packages/image

**Vault capture verdict:** Android/iOS ✅ scan+crop today; web ⚠️ capture via
getUserMedia + rectangular crop, perspective = DIY; desktop ⚠️/❌ capture
needs custom native delegate, then pure-Dart `image` processing.

## 3. App blocking / usage stats

### 3.1 Android — detection ✅, hard blocking ⚠️ (workaround), Play-gated

Detection:
- ✅ `UsageStatsManager` requires `PACKAGE_USAGE_STATS`; declaring it is not
  enough — user must grant via Settings (`ACTION_USAGE_ACCESS_SETTINGS`).
  `queryUsageStats` aggregates by day/week/month/year intervals (there is
  also event-level `queryEvents` and newer QUERY_APP_USAGE-gated
  `queryAppUsageDuration`, past 30 days only).
  https://developer.android.com/reference/android/app/usage/UsageStatsManager
- ✅ `app_usage 4.1.0` (2026-03-17): Android-only wrapper;
  "stats are only precise down to a daily basis" per its README (Google's
  aggregation) — **insufficient alone for real-time blocking**.
  https://pub.dev/packages/app_usage
- ⚠️ Real-time foreground detection needs native Kotlin polling of
  UsageEvents (or an AccessibilityService). Accessibility use is now heavily
  policed: Play requires listing documentation, prominent disclosure +
  affirmative consent (unless a designated accessibility tool), a Play
  Console declaration + demo video, and bans using it to work around
  security/privacy controls. https://support.google.com/googleplay/android-developer/answer/16558241
- ⚠️ App inventory: showing names/icons for arbitrary packages on Android
  11+ needs `QUERY_ALL_PACKAGES`, restricted to core interoperability
  purposes with a declaration; never for ads/analytics sale.
  https://support.google.com/googleplay/android-developer/answer/16558241
  (`screen_time_kit` README makes the same point:
  https://pub.dev/packages/screen_time_kit)

Blocking mechanics:
- ❌ **There is no Android OS API to block another app.** Closest legal
  mechanisms: overlay window (`SYSTEM_ALERT_WINDOW`, a special-access
  settings-intent permission via permission_handler 13.1.1, 2026-12-07:
  https://pub.dev/packages/permission_handler) drawn over the forbidden app,
  or full-screen-intent notifications. `screen_time_kit` states this plainly:
  Android "sees everything but can't block; limits are soft."
  https://pub.dev/packages/screen_time_kit
- ⚠️ Overlay+FGS interplay tightened: Android 15 — holding
  `SYSTEM_ALERT_WINDOW` no longer suffices to start an FGS from background;
  app must also have a **visible** `TYPE_APPLICATION_OVERLAY` window first.
  https://developer.android.com/about/versions/15/behavior-changes-15

Foreground service (the blocker service's home):
- ✅/⚠️ Android 14+: every FGS must declare a type
  (`specialUse` exists for uncovered cases) + matching type-specific
  permission; missing type → `MissingForegroundServiceTypeException`;
  unmet runtime prerequisites → `SecurityException`/crash.
  `<property android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE>` free-text
  justification is reviewed in Play Console.
  https://developer.android.com/about/versions/14/changes/fgs-types-required and
  https://developer.android.com/develop/background-work/services/fg-service-types
- ⚠️ Play declaration for **every** FGS type targeting Android 14+:
  description, user-impact text, **demo video showing the user triggering
  the feature**, chosen use case. Policy criteria: core functionality,
  user-initiated or user-perceptible, stoppable by user, runs only as long
  as necessary.
  https://support.google.com/googleplay/android-developer/answer/13392821 and
  https://support.google.com/googleplay/android-developer/answer/13315670
- ⚠️ Android 15: `dataSync` (and new `mediaProcessing`) FGS capped at
  **6 hours per 24h** shared across the app's services (reset when user
  foregrounds app); `BOOT_COMPLETED` receivers **cannot** launch dataSync/
  camera/mediaPlayback/phoneCall/mediaProjection/microphone FGS.
  (`specialUse` has no such stated cap in fetched docs — but Play reviewers
  judge justification; do not assume a loophole.)
  https://developer.android.com/about/versions/15/behavior-changes-15
- ⚠️ Android 16 behavior page (fetched in full) lists **no new FGS-type
  rules** — the 14/15 regime carries forward; health-permission renames are
  the notable 16 change. https://developer.android.com/about/versions/16/behavior-changes-16
- ✅/⚠️ `flutter_foreground_task 11.0.3` (2026-09-07): Android+iOS;
  Android side implements the above (types, boot auto-run where allowed,
  exact-alarm/battery-optimization helpers with policy warnings). iOS side
  is a ~30s-every-15min background refresh, destroyed on force-close — not
  an FGS equivalent. https://pub.dev/packages/flutter_foreground_task

`PACKAGE_USAGE_STATS` Play declaration — ground truth after fetching the
full current policy texts:
- The fetched "Permissions and APIs that Access Sensitive Information"
  pages (current + 2027 preview) contain **no dedicated
  PACKAGE_USAGE_STATS section** (verified: full-text search of fetched
  pages returned no match; sections present cover photos, all-files, SMS/
  call-log, location, package visibility, accessibility, install-packages,
  body sensors, exact alarms, full-screen intent, VPN…).
  https://support.google.com/googleplay/android-developer/answer/16558241 ,
  https://support.google.com/googleplay/android-developer/answer/16909972
- What does apply: it's a **special-access permission** — user grants it in
  Settings, Play expects sensitive-permission discipline (core-functionality
  necessity, in-context explanation, honor denial, User Data policy), and
  the related `QUERY_ALL_PACKAGES` (if used for names/icons) has an
  explicit declaration requirement. Practical risk sits with
  `QUERY_ALL_PACKAGES` + FGS `specialUse` + exact-alarm declarations, not a
  standalone usage-stats form found in current policy text.
  https://support.google.com/googleplay/android-developer/answer/16558241
- Exact alarms: `USE_EXACT_ALARM` only for alarm/timer/calendar core apps
  (subject to review, disallowed otherwise); everyone else must use
  user-granted `SCHEDULE_EXACT_ALARM`. A study-reminder app is **not** in
  the auto-granted class. Same page, Exact Alarm Permission section.

### 3.2 iOS — real blocking, entitlement-gated; usage data hidden

- ⚠️ Frameworks exist: **FamilyControls** (authorization),
  **DeviceActivity** (schedule/threshold monitoring via app extension),
  **ManagedSettings** (apply shields/limits with user permission),
  **ManagedSettingsUI** (shield UI). DeviceActivity works through a
  `DeviceActivityMonitor` **app extension**; reports via
  `DeviceActivityReportExtension` — raw usage is deliberately not handed to
  the main app process. Tokens are opaque (picker-selected apps/categories/
  domains), not bundle IDs.
  https://developer.apple.com/documentation/deviceactivity ,
  https://developer.apple.com/documentation/managedsettings ,
  https://developer.apple.com/documentation/familycontrols (all via the
  `.json` documentation renditions fetched Dec 2026)
- ⚠️ **Entitlement-gated (distribution):** must add Family Controls
  capability (`com.apple.developer.family-controls`); **before App Store
  submission the Account Holder must request the distribution entitlement**
  at developer.apple.com/contact/request/family-controls-distribution (or
  Capability Requests tab); "Apple reviews your app, and if it's approved,
  adds the entitlement." Same request covers Screen Time API extensions
  (Device Activity Monitor/Report, Shield Action/Configuration).
  https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement
- ⚠️ Authorization UX: for a child, parent/guardian in the same Family
  Sharing group approves; for an individual, device owner approves with
  biometric authentication. Authorized apps also gain anti-circumvention
  properties (child can't delete the controlling app / sign out of iCloud).
  https://developer.apple.com/documentation/familycontrols
- Flutter reality: the **only** pub.dev hit for deviceactivity/screen-time
  search is `screen_time_kit 0.1.0` (2026-07-02, 26 downloads, 0 likes,
  unverified publisher) — by its own README: iOS `getAppUsage()` throws
  `PlatformNotSupportedException` until the developer hand-adds a
  DeviceActivityReportExtension target + App Group in Xcode; blocking
  targets picker-issued tokens; distribution needs Apple's entitlement
  (`EntitlementMissingException` otherwise). https://pub.dev/packages/screen_time_kit
  **Plan for native Swift extension targets regardless of plugin choice;**
  treat screen_time_kit as, at best, a thin convenience over code you must
  still write and review yourself.

### 3.3 Desktop — detection possible, hard lock not really

- ⚠️ **Windows:** `GetForegroundWindow` gives the active window (poll-able
  for "blocked app focused" detection) — https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getforegroundwindow .
  But `SetForegroundWindow` is system-restricted ("An application cannot
  force a window to the foreground while the user is working with another
  window" — it just flashes the taskbar button) — so you cannot reliably
  steal focus back; a topmost overlay window is the same unruly mechanism
  as Android without the OS shield. https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setforegroundwindow
- ⚠️ **macOS:** `NSWorkspace.frontmostApplication` (key-value observing
  compliant) + `runningApplications` enable detection and app-activation
  prompts; no API to prevent switching to a blocked app. Sandbox/App Store
  entitlements further constrain always-on helpers (not fetched; standard
  macOS sandbox rules apply — UNVERIFIED detail).
  https://developer.apple.com/documentation/appkit/nsworkspace/frontmostapplication
- ⚠️ **Linux:** compositor-dependent. Documented Wayland constraint: apps
  cannot bring windows to the front under Wayland (Anki's own platform
  notes) — https://docs.ankiweb.net/manual/platform/linux/wayland.md .
  X11 active-window tracking would be native XLib/EWMH work; **that specific
  path is UNVERIFIED in this pass** (EWMH spec fetch failed) — do not promise
  Linux blocking beyond "focus-session timer while our app is focused"
  until a spike verifies X11 and Wayland (KWin/GNOME) behaviour.

### 3.4 (in 3.1–3.3) What "solve-to-unlock" can honestly mean per platform

Android ⚠️ overlay+FGS+usage-events (Play-declared, user-granted special
permissions, killable by OEM battery managers) · iOS ⚠️ genuine OS shields
iff Apple approves the entitlement + user authorizes + picker-selected
tokens (shield UI is a native extension; "solve cards to unlock" must be
bridged via App Group state read by ShieldAction extension — custom Swift) ·
Desktop ⚠️ focus timer + nudge/overlay while app runs · Web ❌ nothing.

### 3.5 Web impossibility

❌ A web page has no API to enumerate other apps/processes or their usage —
browser sandbox is per-origin by design (storage guide describes per-origin
isolation: https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria ),
and no fetched plugin claims otherwise (flutter_local_notifications web and
workmanager web both stop at the tab/PWA boundary:
https://pub.dev/packages/flutter_local_notifications ,
https://pub.dev/packages/workmanager ). Blocking other apps from a browser
tab is impossible, full stop.

## 4. Notifications & reminders

Source for plugin matrix: https://pub.dev/packages/flutter_local_notifications
(v23.0.4, 2026-11-23, all six platforms listed; min Flutter 3.44).

- ✅ Android/iOS/macOS show + schedule; **iOS keeps only last 64 pending**
  notifications.
- ⚠️ Android scheduled: OEM battery savers (Xiaomi/Huawei named) silently
  break background firing; Samsung caps AlarmManager alarms at 500; exact
  timing needs `SCHEDULE_EXACT_ALARM` (user-granted settings trip) —
  `USE_EXACT_ALARM` is Play-restricted to alarm/calendar cores (§3.1).
- ⚠️ Linux: display works (freedesktop spec; capabilities vary by server);
  **scheduled/pending unsupported — no scheduler API**; terminated-app
  response needs DBus-activatable app.
- ⚠️ Windows: toasts work (WinRT); **no repeating notifications**;
  `cancel`/`getActiveNotifications` no-op unless packaged (MSIX identity).
- ❌ Web scheduling: **browsers don't support scheduled/repeating
  notifications**; permission request must follow a user interaction or the
  browser may auto-deny/abuse-flag; actions only Chrome/Edge (not Firefox/
  Safari). Local "reminders" on web therefore only fire while the page/
  service-worker context is alive — in practice, while the tab is open.
- ⚠️ **workmanager 0.10.10** (2026-09-07): Android WorkManager ✅; iOS
  BGTaskScheduler ⚠️ (system-timed, minutes-scale tasks per Apple:
  https://developer.apple.com/documentation/backgroundtasks ); macOS
  `NSBackgroundActivityScheduler` (not after quit); **web experimental**
  (Periodic Background Sync, Chromium + installed PWA, no exact scheduling);
  **Linux experimental** (systemd user units, launches headless
  `--background-task`); **no Windows platform listed**.
  https://pub.dev/packages/workmanager
- ❌/⚠️ **Web push for a no-server app:** Push API requires an active
  service worker subscribed via a push service endpoint — messages come
  *from a server*; there is no local-only timed push. For offline-first
  no-accounts/no-servers, web push is structurally out.
  https://developer.mozilla.org/en-US/docs/Web/API/Push_API

**Reminder design consequence:** schedule notifications at review-creation
time on mobile (respect 64-cap on iOS by rolling window), treat Android
exact alarms as a settings-trip UX, and on web/desktop-Linux do not promise
timed reminders — in-app due badges + widgets (where they exist) carry it.

## 5. Home-screen widgets — Glance vs WidgetKit vs home_widget

- ✅ **home_widget 0.10.0** (2026-09-17): **Android + iOS only**; explicitly
  does **not** write widgets in Flutter — native widget code required per
  platform; plugin = data bridge (`saveWidgetData`) + `updateWidget` +
  optional Flutter-rendered widget snapshots/interactive callbacks.
  https://pub.dev/packages/home_widget
- ✅ Android native side options: classic `AppWidgetProvider`+RemoteViews,
  or **Glance** (Jetpack Compose-style API for remote surfaces). Glance
  stable **1.2.0 (2026-08-26)**, 1.3.0-alpha02 current; Glance updates run
  through a WorkManager-based session (`provideGlance`) — convenient for
  reading the app's DB. System floor: `updatePeriodMillis` updates are
  delivered **no more often than every 30 minutes** (explicit reloads via
  plugin bypass that floor subject to host limits).
  https://developer.android.com/jetpack/androidx/releases/glance ,
  https://developer.android.com/reference/android/appwidget/AppWidgetProviderInfo
- ✅ iOS native side: **WidgetKit + SwiftUI widget extension** (timeline-
  based updates; system schedules refreshes energy-efficiently; APNs push
  can force updates — irrelevant offline). Requires separate extension
  target + App Group for shared data with the Flutter app; home_widget
  handles the bridge. https://developer.apple.com/documentation/widgetkit
- ⚠️ macOS nuance: WidgetKit's platform list **includes macOS (11.0+)** —
  native macOS widgets (desktop/Notification Center) are possible with
  custom Swift work, but home_widget does not expose macOS. Windows/Linux:
  ❌ no home-screen widget concept in fetched Flutter evidence.
- ❌ Web: PWA install gives a launcher icon (Android WebAPK) or home-screen
  shortcut — **not** a live widget with app data.
  https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Making_PWAs_installable

**Cost truth:** a widget is not "add plugin" — it is two native widget UIs
(Kotlin/Glance + Swift/SwiftUI) + App Group/bridge plumbing, kept in sync
with Dart state. Budget it as a native milestone, mobile-only.

## 6. File backup/import + background execution limits

Backup/import:
- ✅ **file_picker 13.6.1** (2026-12-09): all six platforms;
  `pickFile(s)`/`saveFile()` everywhere; directory pick ❌ web; Android
  directory pick returns SAF `content://` tree URI; web `saveFile` =
  Downloads-folder download or `showSaveFileDialog` (returned URI has no
  scheme, can't be read back); Android picker under memory pressure needs
  `retrieveLostData()` recovery. https://pub.dev/packages/file_picker
- ✅ Android SAF durability: URI permission lasts until reboot unless the
  app takes the persistable grant (`takePersistableUriPermission`), which
  then survives restarts (until the doc moves/is deleted). No system
  permission needed for SAF-picked files.
  https://developer.android.com/training/data-storage/shared/documents-files
- ⚠️ macOS sandbox: file access needs user-selected read-only entitlement
  (pattern shown in image_picker macOS setup:
  https://pub.dev/packages/image_picker ). Durable security-scoped
  bookmarks on iOS/macOS: **UNVERIFIED this pass** — treat "remember chosen
  folder forever" as a spike item on Apple platforms. Windows/Linux plain
  paths ✅ after picking.
- Play constraint if backup needed broad storage: `MANAGE_EXTERNAL_STORAGE`
  requires declaration + proof SAF insufficient — use SAF/pickers, never
  all-files. https://support.google.com/googleplay/android-developer/answer/16558241

Background execution (blocker-relevant):
- Android: §3.1 (FGS types/declaration, 6h dataSync, boot restrictions,
  overlay-visible rule, exact-alarm gating, standby buckets defer jobs/
  alarms — UsageStatsManager page). Plus OEM killers beyond AOSP rules
  (plugin README, §4).
- iOS: ✅ framework exists but ❌ continuous: BGTaskScheduler tasks are
  system-scheduled "minutes" jobs (BGAppRefresh/BGProcessing), not a daemon;
  flutter_foreground_task's iOS mode = ~30s per ~15min and dies on
  force-close. https://developer.apple.com/documentation/backgroundtasks ,
  https://pub.dev/packages/flutter_foreground_task
- macOS: workmanager tasks run while app is running/backgrounded, **not
  after quit** (NSBackgroundActivityScheduler). https://pub.dev/packages/workmanager
- Windows: no workmanager platform; a blocker helper would be a separate
  always-on desktop process (own installer/service story) — out of plugin
  scope. Linux: experimental systemd-unit execution only.

## 7. FSRS — current state (2025/26), and Dart port verdict

### Algorithm versions

Single canonical source fetched in full:
https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm
(edited 2026-12-06, 61 revisions) plus reference repos below.

- **FSRS-7 is the newest documented version** (wiki top section): 34
  parameters, dual stability (`S_long`, `S_short`), difficulty-dependent
  retrievability **and** fractional intervals; intervals solved
  **iteratively** (no analytic inverse as in ≤6). Defaults listed from
  `fsrs_v7.py` init_w.
- **FSRS-6** (previous, widely deployed): 21 parameters; trainable decay
  `w20`; same-day stability formula with `S^-w19` saturation term. This is
  the version Anki presets/dart-fsrs 2.x/py-fsrs current defaults use.
- **FSRS-5**: 19 parameters (PLAN.md's target) — superseded; Anki still
  *reads* 17/19-param presets (awesome-list app entries note preserving
  FSRS-4.5/5 parameter sets "the way Anki reads them"), but new work should
  not start here.
- Ecosystem transition evidence: `ts-fsrs` advertises scheduler v3–v7,
  `fsrs-rs` supports v6+v7 "selected from parameter count" with identical
  results via card-prefixes, several apps already on FSRS-7 via ts-fsrs,
  most apps still FSRS-6 defaults. **Anki itself:** FSRS is opt-in since
  23.10 (https://docs.ankiweb.net/faqs/what-spaced-repetition-algorithm.md );
  a round-trip test against **Anki 26.9.3** with 21-param FSRS-6 presets is
  documented in awesome-fsrs (https://github.com/open-spaced-repetition/awesome-fsrs ).
  Whether Anki 26.x *ships* FSRS-7 scheduling by default was **not**
  directly verified in Anki's manual this pass — treat FSRS-7 as
  library-available, Anki-default-unverified.

### Reference implementations & ecosystem size (fetched counts)

- Rust **fsrs-rs** (official engine): 475 stars / 50 forks; scheduler +
  optimizer, BSD-3; bindings listed for C/Python/Node/**Dart**/PHP.
  FSRS-6 and FSRS-7 selected by parameter count. https://github.com/open-spaced-repetition/fsrs-rs
- Python **py-fsrs**: 546 stars / 68 forks, MIT; scheduler + optional
  optimizer (extra install); defaults = wiki FSRS-6 21 weights; UTC-only;
  notes its optimizer may differ slightly from Anki's Rust one.
  https://github.com/open-spaced-repetition/py-fsrs
- **awesome-fsrs**: 794 stars / 97 forks; implementations in ~15 languages
  (Python, Rust, TS, Go, Java, Scala, C, Node, **Dart**, Swift, Clojure,
  Ruby, Kotlin, Elixir, OCaml, Lisp, Haskell) and dozens of shipping apps
  (Anki, Logseq, Obsidian plugins, RemNote(4.5), Mochi, …).
  https://github.com/open-spaced-repetition/awesome-fsrs
- Anki user-base numbers: **unknown/not fetched** — do not cite a figure.

### Dart options (verified pub.dev pages)

| Package | Ver | Published | Downloads | Notes |
|---|---|---|---|---|
| **fsrs** (open-spaced-repetition/dart-fsrs, MIT) | 2.0.1 | 2025-06-20 (~17 mo stale) | 17.5k | Official org port of py-fsrs; **scheduler only, no optimizer**; pure Dart, all 6 platforms; ⚠️ its README default 21 weights differ from py-fsrs/wiki FSRS-6 defaults — validate against reference vectors before trusting |
| **fsrs_dart** (3rd-party, verified publisher) | 0.3.0 | 2026-11-26 | 306 | FFI to Rust fsrs-rs; FSRS-7+6, **includes optimizer**; ⚠️ **no web platform**; prebuilt binaries or Rust toolchain; brand-new, low adoption |
| **dart_srs** (3rd-party) | 1.0.1 | 2026-05-24 | 125 | Pure-Dart FSRS-6 engine + adapters/session/log; storage-agnostic; unverified publisher, tiny adoption |
| **srs_scheduler** | 0.1.0 | 2026-12-06 | 42 | FSRS+SM-2 simulator; days old — ignore for v2 |

Sources: https://pub.dev/packages/fsrs , https://pub.dev/packages/fsrs_dart ,
https://pub.dev/packages/dart_srs , https://pub.dev/packages?q=fsrs

### Is a Dart port straightforward?

**Scheduler: yes.** FSRS-6 scheduling is closed-form arithmetic over
`(D, S, elapsed, rating, desired_retention)` — exp/pow/pow-clamp; no platform
APIs, no float discrepancies between Dart targets that matter at day-scale
intervals (fuzz rounding excepted — seed it deterministically, as
StudyDaily does per awesome-fsrs). Precedents: pure-Dart FSRS-5 and Dart
ports of ts-fsrs shipping in apps (awesome-fsrs entries: Mayinab pure-Dart
FSRS-5; LingoDew hand-ported Dart ts-fsrs copy "checked against golden
vectors"; Fluentish Dart port cross-validated to 1e-6).

**Optimizer: no — and you don't need it.** Training weights is gradient
optimization over review logs (fsrs-rs: tensor-free scalar/SIMD kernels +
analytic gradients; py-fsrs optimizer is a separate heavy install). An
offline phone app should ship default weights + retention control (Anki
manual: users shouldn't tweak weights manually; adjust desired retention).
Optimization can be a later, optional, off-device feature.

**FSRS-7 port: harder.** Dual-stability state, iterative interval solving,
fractional intervals — doable pure-Dart but a bigger correctness surface.
**Recommendation (challenge to PLAN.md's "FSRS-5"):** implement **FSRS-6
scheduler-only in pure Dart** (own code in `lib/core/`, validated against
py-fsrs reference vectors), ignore FSRS-5 except as import-compat for
17/19-param presets if Anki import ever lands, and track FSRS-7 until
(a) Anki ships it as default and (b) a maintained Dart implementation
with web support exists. Do not adopt fsrs_dart FFI for v1 (no web, new,
Rust toolchain risk); evaluate official `fsrs` 2.0.1 only after vector
validation explains its differing default weights.

## 8. Flutter web/desktop maturity notes (offline-first lens)

- ✅ Flutter desktop (Windows/macOS/Linux) is a first-class build target
  (`flutter build windows|macos|linux`); plugins must support the platform
  explicitly — desktop plugin coverage is per-plugin, not guaranteed.
  https://docs.flutter.dev/platform-integration/desktop (Flutter 3.50 docs,
  page updated 2026-11-23)
- ⚠️ Web release builds: JS default, `--wasm` available with JS fallback;
  `flutter_service_worker.js` + `precache_manifest.json` support custom
  PWAs/Workbox; content-hashing (`--web-content-hash`, Flutter 3.50+)
  changes caching assumptions (hashed assets immutable 1y; bootstrap/
  manifest/service-worker must be `no-cache`). COOP/COEP also unlock
  multi-threaded Wasm rendering — same headers Drift web wants (one server
  config serves both). https://docs.flutter.dev/deployment/web
- ⚠️ PWA installability is browser-patchy: Chromium (desktop/Android
  WebAPK with GMS; Samsung Internet) promotes install; **Firefox desktop
  cannot install PWAs**; iOS ≤16.3 Safari-only, ≥16.4 via Share menu in
  several browsers, and `beforeinstallprompt` unsupported on iOS; macOS
  Safari 17+ "Add to Dock" works with/without manifest. HTTPS/localhost
  mandatory. Service worker is the offline mechanism (not merely install
  cosmetics). https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Making_PWAs_installable
- ⚠️ Offline-first on web therefore = service-worker app shell (Flutter
  default) + Drift web backend (§1) + eviction mitigations (§1: persist(),
  backup prompts). One more web-specific trap from §4: no scheduled local
  notifications while tab closed.
- Desktop packaging (MSIX notifications identity, macOS sandbox
  entitlements, Linux packaging) is per-OS release work, unchanged from
  PLAN.md's CI-runner note. https://docs.flutter.dev/platform-integration/desktop

## 9. Plugin freshness ledger (all fetched Dec 2026)

Actively maintained (published ≤ ~3 mo ago): drift 2.35.4 (2026-11-08),
sqlite3 3.9.3 (2026-12-06), camera 0.12.2 (2026-10-27), camera_web 0.3.6
(2026-11-06), image_picker 1.2.4 (2026-10-06), image_cropper 14.0.0
(2026-11-20), cunning_document_scanner 3.1.0 (2026-11-08),
google_mlkit_document_scanner 0.7.2 (2026-11-10), image 4.13.1 (2026-11-14),
flutter_local_notifications 23.0.4 (2026-11-23), home_widget 0.10.0
(2026-09-17), file_picker 13.6.1 (2026-12-09), permission_handler 13.1.1
(2026-12-07), workmanager 0.10.10 (2026-09-07), flutter_foreground_task
11.0.3 (2026-09-07), fsrs_dart 0.3.0 (2026-11-26).

Watch-list (stale/thin — verify before adopting):
- `app_usage` 4.1.0 — 2026-03-17, 2.18k downloads; daily-granularity only.
- `fsrs` (official Dart) 2.0.1 — 2025-06-20, 17.5k downloads; default-weight
  discrepancy vs wiki/py-fsrs (§7); unverified uploader badge on pub.dev.
- `screen_time_kit` 0.1.0 — 2026-07-02, **26 downloads, 0 likes**, unverified
  publisher; iOS usage needs hand-built extension anyway (§3.2).
- `dart_srs` 1.0.1 — 2026-05-24, 125 downloads, unverified publisher.

URLs: each row's pub.dev page cited in its section above; search index
https://pub.dev/packages?q=fsrs for FSRS rows.

## 10. Constraints challenged (evidence-based, for synthesis)

1. **"FSRS-5" (PLAN.md) → target FSRS-6 scheduler.** FSRS-5 is superseded;
   21-param FSRS-6 is what current Anki presets, py-fsrs, ts-fsrs apps, and
   dart-fsrs use. Keep 17/19-param *reading* compat only if importing Anki
   presets later. FSRS-7: watch, don't build v2 on it yet (§7).
2. **Uniform solve-to-unlock promise → per-platform mechanics** (already in
   PLAN.md caveat; now evidenced): Android overlay+FGS (Play-declared),
   iOS shields iff Apple entitlement approved (lead time + review risk —
   apply early, in parallel with M1, not at M7), desktop focus-nudge, web
   none. The *review-queue mechanic* is identical; enforcement is not.
3. **"Drift web = same DB on web" → conditional.** Backend persistence
   quality varies by browser/headers; Safari 7-day eviction can delete the
   web vault. Web needs persist()+backend detection+backup nudges, and
   marketing must not promise native-grade permanence on web (§1).
4. **"camera/image_picker everywhere" → desktop capture is custom native
   work** (cameraDelegate/WinRT/AVFoundation/V4L2). Scope Vault desktop
   capture as file-import-first; live desktop capture only if a spike
   proves cheap (§2).
5. **Widgets/notifications are not cross-platform freebies:** widgets =
   two native UIs (mobile only); timed reminders don't exist on web/Linux
   and are Play-gated for exactness on Android (§4–§5).

## 11. UNVERIFIED / open spikes (explicit unknowns)

- iOS/macOS durable folder bookmarks (security-scoped) — no Apple doc
  fetched; spike in Xcode.
- Linux X11 active-window tracking + Wayland compositor variance
  (GNOME/KWin) — EWMH fetch failed; spike required before any Linux
  blocker claim.
- Whether Anki's current release defaults to FSRS-7 (vs 6) — manual fetched
  does not state a version number for the built-in FSRS (§7).
- `google_mlkit_document_scanner` iOS support — pub header vs README
  conflict (§2); test on device or trust README.
- Why official dart-fsrs 2.0.1 defaults differ from wiki FSRS-6 — needs
  vector diffing if that package is ever adopted (§7).
- macOS sandbox specifics for always-on helpers (§3.3).

*End of report 04. Sources accessed Dec 2026. No supported-platform claim
above rests on memory alone; each ✅/⚠️/❌ is tied to its fetched URL.*
