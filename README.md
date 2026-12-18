# Study Companion

A local-first study app for Indian competitive-exam preparation (NEET and
JEE). It keeps a **Mistake Vault** of the questions you get wrong, schedules
them with FSRS-6 spaced repetition, imports paper/CBT results, tracks syllabus
progress and logs quick tallies.

Everything is stored on your device: no account, no developer server, no analytics.

## Status

v2 pre-release build. The Mistake Vault is complete (list, capture with
crop on Android/iOS, edit, delete), FSRS-6 review scheduling drives the
review screen, OMR and JEE CBT papers import and grade into saved attempts,
syllabus progress and quick-log tallies are tracked, reminders are scheduled
locally on Android/iOS (desktop and web show in-app badges), and the zip
backup exports and imports on native builds (not web). The optional one-time
unlock exists on Android only and is disabled in v1.0 builds unless enabled
at build time (`kPremiumEnabled`).

## Requirements

- Flutter (stable channel, Dart 3.14+)
- Supported targets: Android, iOS, web and desktop (Linux, macOS, Windows).
  Android builds need an Android SDK, iOS builds need Xcode on macOS, and the
  web build needs no extra SDK.

## Build and run

```sh
flutter pub get
flutter run                     # debug on a connected device/emulator
flutter build apk --debug
```

Release signing is opt-in: add `android/keystore.properties` with
`storeFile`, `storePassword`, `keyAlias` and `keyPassword` to build a signed
release APK. Without it the release build is unsigned (the debug key is never
used for release).

## Test

```sh
flutter analyze
flutter test
```

Widget and data-layer tests run against an in-memory SQLite database, so they
need no device or emulator.

## Where your data lives

The SQLite database lives in the app's private support directory and mistake
images in its documents directory (both app-private). Backups are
user-initiated zip exports on native builds (the web build has none).
Uninstalling the app (or clearing its data) deletes everything; export a
backup first. See
[docs/privacy-policy.md](docs/privacy-policy.md) for the full policy.

Ads and the optional one-time purchase are Android only: AdMob ads load on
Android home surfaces and billing is gated to Android (off unless the build
enables it). The web build has neither, and iOS shows no ads and offers no
purchases in this release. The AdMob and billing SDKs are linked,
but ads load only on Android home surfaces and billing is gated to Android
(and off unless the build enables it).

## Project layout

- `lib/main.dart` – app entry point, shell and startup wiring
- `lib/feature/` – the screens (Dashboard, Vault, Review, OMR, Practice,
  Syllabus, Report, Settings, Blocker)
- `lib/data/` – Drift schema, repositories, backup service
- `lib/core/` – pure Dart: FSRS-6 scheduler, import validators, syllabus seed
- `test/` – unit, data-layer and widget tests
- `docs/` – design spikes and the privacy policy
- `FEATURE_SET.md` / `PLAN.md` – product spec and milestone plan

## Running the checks locally

From the repo root:

```sh
# question packs and content tooling (pure Python, stdlib only)
python3 tool/validate_question_packs.py   # packs: ids, chapters, answers, diagrams,
                                         # and the generated-id prefix guard
python3 tool/merge_authored_fragments_selftest.py  # fragment-merge self-test (CI)
python3 tool/audit_question_coverage.py   # per-chapter/type coverage report (not a gate)
python3 tool/generate_questions.py --all --out /tmp/generated.json  # deterministic shards
bash tool/ci_questions_generate.sh        # dry run: 100 shards, merge + validate
bash tool/ci_questions_validate.sh        # dry run: questions-only CI bundle

# web + Android manifest checks
tool/build_web.sh                        # web build without the CanvasKit CDN
python3 tool/check_merged_manifest.py     # merged Android manifest; run after a build
```

`check_merged_manifest.py` exits 2 when there is no merged manifest yet, so run
`flutter build apk --debug` first. The two `ci_questions_*` scripts are local
dry runs by default; with `--run` they create a temporary public questions-only
GitHub repo, watch the Actions run, and delete the repo afterwards.
