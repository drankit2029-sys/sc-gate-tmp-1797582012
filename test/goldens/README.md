# Static design goldens (Loop B only)

These renders exist **only** for the UI/UX *static design* critique loop
(Loop B): information hierarchy, spacing rhythm, colour, typography,
touch-target sizing and empty/loading states.

They are **never** used to pass or fail motion or transition quality. Loop C
has its own owner rule forbidding animation-scale tricks, and these static
frames cannot judge motion in either direction.

## What is captured

Harness: `app_screens_golden_test.dart`. Surface 411x891 logical px
(Pixel-like portrait), `devicePixelRatio` 1.0, light **and** dark theme.

| Screen | How it is built |
|---|---|
| Dashboard | `DashboardScreen` with real repositories, a fake `BlockerApi` and the rootBundle-loaded seed |
| Vault (populated) | `VaultListScreen` over the seeded database |
| Vault (empty) | `VaultListScreen` over a fresh empty in-memory database |
| Review | `ReviewScreen`, card front shown with the answer hidden |
| Syllabus | `SyllabusScreen` with the real 106-item seed loaded through `rootBundle` |
| Settings | `SettingsScreen` with fake purchase controller, fake backup actions **and the Reminders section** (real `ReminderScheduler` over fake notifier/permissions/counter) |
| OMR import landing | `OmrScreen` before a paper is picked |
| Focus block | `FocusScreen` with a fake blocker client and two blocked packages |

Everything in the list is captured. Nothing is skipped.

Screens are wrapped directly in a `MaterialApp` using the shipped
`appLightTheme()` / `appDarkTheme()` The app itself follows `ThemeMode.system`
(`main.dart`), but each golden is captured in one explicit brightness, and the
shell's bottom navigation is not part of these goldens.

## Determinism notes

- Database: `AppDatabase(NativeDatabase.memory())`, seeded per test with
  3 cards (one FSRS-due, one cause `R` with tags, one new), 1 review row,
  18 syllabus items at stage 6 + 1 at stage 3, `desiredRetention = 0.9`, and
  the entitlement singleton.
- Screens that call `DateTime.now()` internally (Dashboard due count/streak,
  Review queue, Vault ordering) get rows seeded relative to `now`: the due card
  is due yesterday, its review row is yesterday (streak = 1), new cards were
  created hours/days ago. `CardRepository`'s injectable clock is pinned to the
  same instant so the one-minute queue tick never advances during a test.
- Pumping uses a bounded `pumpAndSettle` (no indefinite progress indicator is
  on screen in any captured state), then the tree is disposed and pumped 1 ms
  so drift's stream-cleanup timer fires before the pending-timer invariant.
- Fonts: `flutter test` normally draws text with the synthetic test font. The
  harness best-effort loads Roboto/MaterialIcons from
  `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts` (falling back to a system
  sans font for text). If no font files are found the goldens still render, just
  with box glyphs. Regenerate and compare on the same machine.

## Generate / verify (VM)

```sh
# from the repository root
flutter test --update-goldens test/goldens/app_screens_golden_test.dart
```

First run writes `test/goldens/golden/*.png`; later runs compare:

```sh
flutter test test/goldens/app_screens_golden_test.dart
```
