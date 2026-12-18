# Study Companion v2 — replan (from scratch, Flutter, all devices)

Date: 2026-12-09
Status: PLAN — M0 scaffold next (Flutter SDK install on VM)
Predecessor: `study-companion-v1.0.0h8/` — **deleted 2026-12-09 per owner**
(local snapshot and the VM sync copy; no v1 code remains anywhere)

## Platform decision (owner, 2026-12-09)

**Migrate to Flutter; available on all devices.** One Dart/Flutter codebase
targeting Android, iOS, desktop (Windows/macOS/Linux), and web.

React Native was considered and rejected: its desktop/web support is
third-party bolt-ons, while Flutter ships every target from a single UI
codebase — the literal reading of "available on all devices".

Buildability caveats (fleet constraint, not product scope):

- **Buildable on the VM (Linux):** Android, web, Linux desktop.
- **Not buildable on Linux:** iOS/macOS (needs Xcode/macOS) and Windows desktop
  packaging (needs a Windows toolchain). Those targets are scaffolded now and
  compiled later via CI macOS/Windows runners when release time comes.
- The solve-to-unlock **blocker is platform-dependent by OS design**: full
  app-blocking is Android-only (UsageStats + overlay/FGS). iOS blocks only via
  the Screen Time framework under entitlement review; web cannot block other
  apps at all; desktop gets focus-session tooling, not a hard lock. The
  user-facing promise adapts per platform; the review-queue mechanic (finish
  due cards to earn focus time) is identical everywhere.

## Why rewrite instead of continuing v1.0.0h8 (historical record)

Evidence from the v1 tree before deletion (9,522 LOC Kotlin, 52 files):

- Everything pinned bleeding-edge at once: Gradle 9.6.0, AGP 9.5.1, Kotlin 2.3.21,
  Compose BOM 2026.09.00, compileSdk/targetSdk 37, CameraX 1.7.0, lifecycle 2.11.1.
- Persistence was an 850-line hand-written `SQLiteOpenHelper` replacing Room+KSP —
  a workaround for an ARM64 build host lacking `sqlite-jdbc` natives.
- Test coverage: 8 unit tests (`FsrsTest` only), no androidTest sources.
- No git repository, referenced spec absent, stale `local.properties`.

## Product definition carried over (unchanged unless owner says otherwise)

- Offline-first NEET/JEE study companion. No accounts, no servers, no ads,
  no billing, no analytics. All data stays on the user's device(s).
- Feature set (same as v1 spec): Mistake Vault (capture/crop/search), FSRS-5 review
  queue, solve-to-unlock blocker (mechanism per platform, above), Digital OMR
  (NEET 180Q / JEE 75Q / custom, +4/−1), syllabus checklist (174 NCERT chapters,
  6 stages), formula deck import (JSON/CSV), widget + reminders, backup/restore.
- Deferred (same as v1): camera OMR scanner, Strict Mode/DeviceAdmin, exam simulator,
  cloud sync, AI hints, billing/ads.

## Re-derive, don't port (v1 sources are deleted)

| Need | v2 approach |
|---|---|
| FSRS-5 scheduling | Reimplement from the public FSRS algorithm spec as pure Dart (no Flutter imports); validate with reference-vector tests |
| Syllabus seed (174 chapters) | Rebuild from public NCERT NEET/JEE chapter lists as a versioned JSON asset; count-checked by test |
| Data model / schema | Designed fresh: Drift (SQLite) for Android/iOS/desktop; Drift web backend (IndexedDB/WASM SQLite) for web |
| Backup format | Designed fresh in v2. v1-backup compatibility is dropped — v1 was never released |
| Image warp/cleanup | Deferred to the Vault milestone; pure-Dart where possible (`image` package) |

## Target architecture (Flutter defaults)

- **Core first, platform-agnostic:** `lib/core/` — FSRS, syllabus model+seed,
  OMR grading, review-queue rules, import/export formats. Pure Dart, no Flutter
  imports, unit-testable with `flutter test` (and `dart test` where applicable).
- **Data:** Drift/SQLite (`lib/data/`), repositories exposing Streams; backup via
  `file_picker` export/import zip (all platforms support it).
- **UI:** Material 3, Riverpod for state/DI (testable, no codegen requirement
  beyond the standard provider pattern), `go_router` if navigation outgrows
  a simple state-based switch (decide at M3, not before).
- **Platform plugins (only where the feature needs them):** `camera` +
  `image_picker` (Vault capture), `permission_handler`, `flutter_local_notifications`
  (reminders), `home_widget` (Android/iOS home-screen widget; desktop/web get
  in-app dashboards instead), Android platform channel for the blocker
  (UsageStatsManager) behind a Dart interface so other platforms stub it.
- Toolchain: Flutter **stable** pinned at M0 to whatever installs cleanly on the
  VM; versions recorded in this plan, not chased weekly.
- Builds/tests **only on the VM** (`kinetix3d-tunnel:~`), per fleet rules.
  Keystores/signing material never on the VM in plain form and never in git.

## Milestones (each ends at a verified gate)

- **M0 — Toolchain + scaffold.** Install pinned Flutter SDK on the VM; `flutter
  create` the app (`study_companion`, bundle id placeholder `com.studycompanion`);
  `lib/core/` skeleton with a trivial pure-Dart test green. Gate: `flutter test`
  + `flutter build apk --debug` + `flutter build web` green on VM.
- **M1 — Core: FSRS + syllabus.** FSRS-5 pure Dart + reference-vector tests;
  syllabus JSON seed import + count test (174). Gate: all core tests green.
- **M2 — Data layer.** Drift schema (cards, reviews, progress, OMR attempts,
  settings), repositories, backup zip round-trip test.
- **M3 — Vault.** Card CRUD, tags/search/filters; capture via `image_picker`/
  `camera`; WebP storage; crop/warp if pure-Dart path proves viable.
- **M4 — Review queue UI.** Due queue, ratings, retention setting.
- **M5 — Digital OMR.** Patterns, bubbling UI, timer/per-question time, +4/−1
  grading (exact-total unit tests), wrong answers → vault.
- **M6 — Syllabus + dashboard UI.** Chapter stages, progress views (all platforms).
- **M7 — Blocker + focus.** Android: UsageStats channel + unlock gate + Pomodoro.
  iOS/desktop/web: platform-appropriate focus mechanics (see decision caveat).
  Android device verification via `resmgr` phone lease.
- **M8 — Widget/reminders + release prep.** `home_widget` (mobile), notifications,
  signed Android release, web deploy artifact, desktop packaging via CI runners.

## Testing policy (the v1 lesson)

- Every logic module ships tests *with* the code: FSRS reference vectors,
  grading exact totals, seed counts, backup round-trips, repository tests with
  in-memory Drift. Widget/screenshot tests per screen added (golden tests).
- No threshold loosening to make gates pass; failures recorded and fixed.

## Open defaults for owner confirmation

1. Keep the full v1 feature set and the no-ads/no-accounts/offline constraints?
2. Ship order above (core → data → vault → review → OMR → blocker) acceptable,
   or should the blocker land earlier because it's the headline feature?
3. Bundle/app identifiers: keep `com.studycompanion` placeholder, finalize at
   first release (v1 was never released, so nothing to migrate)?

## Milestone mapping (pipeline output, 2026-12-10)

Appended at Stage 5 from the PASSed pipeline synthesis
(`research/14-synthesis-r4.md`, critic re-check #3 `research/15-critic-recheck-r4.md`
= 4.00/5 PASS). **Ratified by owner 2026-12-10 (ratify-as-is)** — `FEATURE_SET.md`
is the v2 spec; next milestone is M1. This section summarises the r4 milestone structure only;
earlier PLAN content above is unchanged. Full owner-facing spec:
**`FEATURE_SET.md`** (repo root) — verdicts, platform matrix, monetization,
M3.5 pilot gates, calendar, O1/O2/O7 defaults, provenance.

- **Tier-1 Android-first ship; Tier-2 gated:** Tier 1 v1.0 = Android release
  train. iOS/desktop/web are Tier-2 previews gated on the discovery gate
  (≥500 installs ∧ ≥20,000 impressions ∧ ≥2.5% in first 90 days, Console
  aggregates only). Codebase stays multi-target scaffolded from M0; release
  tiers differ. "All devices" = all devices, sequenced (owner decision O1
  in `FEATURE_SET.md` §9).
- **M0** toolchain+scaffold (1–2 focused wks) → **M1** FSRS-6 own-code pure
  Dart + syllabus seed **106 locked** (not 174; kind-typed §1b mapping) +
  FamilyControls readiness spike with dated macOS trial slot T0+4–7 wks
  (3–5) → **M2** data layer + import schemas/validators + zip round-trip +
  pilot fixtures inside range; web scaffolding **de-pulled to Tier-2 gate
  T2-W0** (3–4) → **M3** Vault Android incl. quick-log + resume-after-kill
  (3–4) → **M3.5 pilot** (2) → **M4** review queue/attempt-first (2–3) →
  **M5 split: M5a NEET 180Q bubbling (3–4) / M5b JEE 75Q CBT numeric (2–3)**
  with per-track M3.5 entry criteria (M5b also needs M5a gates green) →
  **M6** syllabus+dashboard+cross-mock aggregates (2–3) → **M7a** blocker
  attempt (in-app focus all builds; Android overlay/FGS exit = Play
  declaration + Xiaomi-class test, else in-app timer downgrade) (2–4) →
  **M8a** Android reminders + signed release + reliability budgets (2–3).
- **M3.5 pilot gate** (before M5 spend): n=12 (6 NEET + 6 JEE, per-track
  judged, no pooling; over-recruit 7/track); tasks T1 capture ×3, T2
  import-file (180Q/75Q fixtures), T3 import-reality legs A/B on real keys
  (leg B row-scaled on actual row counts, 40 s/row), T4 quick-log diagnostic;
  pre-committed per-track downgrades (quick-log-only wedge if leg A fails;
  FSRS-prominence fallback if capture fails in either track). Recruitment:
  named modmail-approved r/JEE + r/Neet_india + owner coaching contacts,
  10-day date-box, ≥15 invitations/track floor, named fallbacks,
  slip-not-lower contingency. Full thresholds: `FEATURE_SET.md` §7.
- **Tier-2 gates & windows (both gate passes):** pass-1 = day-90 gate pass
  (~launch+13 wks), pass-2 = day-180 (~launch+26 wks). Earliest
  preview/submission-ready — web gate+3–4 (launch+16–17 / +29–30),
  Linux +1–2 (+14–15 / +27–28), macOS desktop +2–3 standalone
  (+15–16 / +28–29), Windows +4–5 (+17–18 / +30–31), iOS submission-ready
  +5–6 (+18–19 / +31–32; Apple release = + review, no SLA). Fail at day 90
  ⇒ Tier-2 frozen; second fail ⇒ Tier-2 killed for v2 by default (written
  owner override only). CI runner slots gated on dated named-provider
  quotes (GitHub Actions/Codemagic/Bitrise) against the owner-set ₹
  envelope in `FEATURE_SET.md` §9-O1 — no runner prices in evidence.
- **Elapsed calendar (solo full-time): Tier-1 focused 25–37 weeks; elapsed
  26–45 weeks (≈6–10 months), mid-case 35.5 weeks** — focused + Play-wait
  +0–6 at M7a + one retest loop +1–2 (FSRS-stall/fixture weeks already
  inside focused ranges; no M3.5 overlap credit). Plan around 26–45, not
  the focused number. Beyond-45: recruitment slip, second retest,
  rejected-first-time Play declaration (named risks).
- **Monetization in brief:** free core forever (own mistakes/history/due
  queue/attempts/progress/backup never paywalled) + optional one-time
  unlock ₹499–999 THIN candidate for post-v1 non-core extras only, SKU
  disabled in v1.0 pending O2 trigger; PW price leg struck UNVERIFIED.
  Detail: `FEATURE_SET.md` §6/§9.

