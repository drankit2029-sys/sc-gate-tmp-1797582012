# UX design spec — Study Companion v2

**Stage 1 (UX before UI) · 2026-12-12 · Owner directives applied**

This document designs the product's behaviour before any further visual polish. It
is grounded in the current tree: `FEATURE_SET.md` (ratified spec), `lib/main.dart`
(themes, shell), `lib/feature/common/feature_metrics.dart`, and every feature
screen under `lib/feature/`. Every claim about current behaviour carries a
`path:line` citation.

> **Docs-audit note (2026-12-18):** this is a dated Stage-1 snapshot
> (2026-12-12). Several "today" findings below have since been implemented -
> e.g. next-due after grading, photo-card review, backup progress and
> last-backup time, ad privacy options in Settings, and a shell-lifetime ad
> banner. Treat the "today" tables as historical; the target-behaviour
> sections remain the design intent.

**Evidence convention**

- `EXISTS` — verified in the current code.
- `PARTIAL` — some of the state exists, but a branch or feedback is missing.
- `MISSING` — not in the code; this document specifies it.
- Severity: **P0** blocks a core loop or loses data · **P1** serious friction or
  confusion in a core loop · **P2** polish/consistency.

**The six owner directives this document must satisfy**

1. No app name in large text anywhere.
2. No hypersaturated elements.
3. Proper, consistent spacing.
4. Animation for every state change (button press, selection, dialog open, page
   transition, scroll-end feedback).
5. Animations shape-consistent: state overlays clip to the rounded shape
   (theme shapes landed in r20).
6. Professional UX first; UI sits on top of it.

The panel finding that drives §1-L1/L2: **photo cards cannot be reviewed
end-to-end**, and **"see it scheduled" after grading is effectively absent**.

---

## 1. Core loops

Each loop is written as a step flow, a state matrix, the dead-ends that exist
today (code-verified), and the target behaviour Stage 2 must build.

State legend used in every matrix: **empty · loading · error · success ·
disabled · selected**.

### 1.1 L1 — Dashboard → Review → grade → next due visible

**Goal.** The student opens the app, sees what is due, reviews, grades, and
immediately understands when the card comes back.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Open app | Shell lands on **Vault**, not Dashboard (`_index = _vaultIndex`) | `lib/main.dart:867` |
| 2 | Dashboard | Due count, streak, cause chips, syllabus %, then quick actions | `lib/feature/dashboard/dashboard_screen.dart:127-151` |
| 3 | Start review | Only switches the tab; no route push | `lib/main.dart:923`, `lib/feature/dashboard/dashboard_screen.dart:151-162` |
| 4 | Review queue | Header (due/new/progress), card front, Show answer, then 4 grades | `lib/feature/review/review_screen.dart:182-240` |
| 5 | Show answer | Front/answer swap is animated | `lib/feature/review/review_screen.dart:201-228` |
| 6 | Grade | `recordReview` persists and returns the new `CardState`; the return value is discarded | `lib/feature/review/review_screen.dart:109-128` (call at 114) |
| 7 | Next card | Session advances; no message about the graded card's next due | `lib/feature/review/review_screen.dart:116-119` |
| 8 | Queue empty | "All caught up" + next due (the only next-due surface in the app) | `lib/feature/review/review_screen.dart:602-643`, used at 171-173 |

**States**

| State | Today | Cite |
|---|---|---|
| empty | Review empty state with next due: EXISTS. Dashboard at 0 due shows a bare `0` with no guidance: PARTIAL | `review_screen.dart:602-643`; `dashboard_screen.dart:227-250` |
| loading | Review spinner EXISTS; dashboard shows `…` EXISTS | `review_screen.dart:164-166`; `dashboard_screen.dart:241` |
| error | Review error + Retry EXISTS; dashboard only changes the footnote, no Retry: PARTIAL | `review_screen.dart:147-162`; `dashboard_screen.dart:243-245` |
| success | Card + grade bar EXISTS | `review_screen.dart:168-240` |
| disabled | Grade bar disabled while saving EXISTS | `review_screen.dart:220`, `553` |
| selected | Answer revealed EXISTS; a grade has no pressed/selected feedback beyond the ripple | `review_screen.dart:176`, `575-580` |

**Dead-ends today (verified)**

- **No next-due after grading.** `recordReview` returns `CardState` including
  `due` (`lib/data/repositories/study_repository.dart:327-369`) but the screen
  ignores it (`review_screen.dart:114`). Next due is only rendered once the queue
  is empty (`review_screen.dart:171-173`).
- **Dashboard has no next-due.** The due card only shows a count
  (`dashboard_screen.dart:227-250`), and the Vault tile has no due field at all
  (`vault_list_screen.dart:572-613`).
- **The primary loop starts one tab away.** The shell opens on Vault
  (`main.dart:867`) while the due count and Start review live on Dashboard.
- **The Dashboard CTA is below four metric cards.** Due, streak, cause and
  syllabus cards precede "Quick actions" (`dashboard_screen.dart:130-151`), so
  Start review can be below the fold on a phone.

**Target behaviour**

1. Make the landing surface match the loop. Recommended: land on
   **Dashboard** (keep Vault deep-links for capture and notification payloads).
   If Vault stays the home surface, it must carry the due count and a Start
   review action itself.
2. Dashboard due card becomes an actionable summary: `12 due · next in 2 h`,
   tappable → Review. Put Start review directly under the due card (primary),
   then mistake/OMR/syllabus secondary.
3. After a grade, keep the student in flow and show a compact, non-blocking
   line in the up-next area: `Next review in 3 days` (from the returned
   `CardState.due`), fading in/out with the next card. No dialog, no second tap.
4. Review empty state keeps next due and adds `Add mistake` and `Back to
   dashboard` actions.
5. Vault mistake tiles show a small due chip (`Due today`, `in 3 d`) so the
   schedule is visible where cards are managed.

**Acceptance signals**

- After any grade, a next-due string is on screen without leaving Review.
- Dashboard shows the earliest next due whenever the queue is non-empty.
- Widget test walks empty → loading → error → success → disabled → empty.

---

### 1.2 L2 — Mistake capture (text/photo) → Vault → Review

**Goal.** Log a wrong question in under 30 s, with its cause, and have it come
back in Review.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Vault FAB | Opens an add sheet with Take photo / Type mistake | `vault_list_screen.dart:78-111`, `320-324` |
| 2a | Type mistake | Opens the editor (front required, back, cause, tags, image preview) | `vault_list_screen.dart:96-100`, `109-110`; `card_editor_screen.dart:159-198`, `200-294` |
| 2b | Take photo | Permission gate → camera/gallery → crop → save → returns the path | `capture_flow.dart:102-117`, `300-374` |
| 3b | Back in Vault | Inserts a card directly: front `'Mistake from photo'`, empty back, image path, **no cause/tags** | `vault_list_screen.dart:113-129` |
| 4 | Vault list | 48×48 thumbnail, front text, optional back/cause/tags | `vault_list_screen.dart:572-613`, `633-656` |
| 5 | Open card | Editor shows a 160 px image preview; image cannot be replaced or removed | `card_editor_screen.dart:273-290` |
| 6 | Review | **The review panel never reads `imagePath`** | `review_screen.dart:335-413`; `ReviewItem` has no image field (`review_session.dart:13-45`) |
| 7 | Grade | Empty back renders `No answer recorded.` | `review_screen.dart:399` |

**States**

| State | Today | Cite |
|---|---|---|
| empty | Vault empty card + CTA EXISTS | `vault_list_screen.dart:429-490` |
| loading | Vault spinner EXISTS; capture "Preparing camera..." text EXISTS; crop busy overlay EXISTS | `vault_list_screen.dart:376-378`; `capture_flow.dart:480-485`, `458-465` |
| error | Vault error text has **no Retry**: MISSING. Capture error state EXISTS; editor front error EXISTS; permission dialogs EXISTS | `vault_list_screen.dart:371-374`; `capture_flow.dart:488-528`; `card_editor_screen.dart:160-164` |
| success | Saved card appears via the stream EXISTS | `vault_list_screen.dart:239-318` |
| disabled | Shutter/busy EXISTS; editor Save is never disabled, it validates on tap | `capture_flow.dart:539`; `card_editor_screen.dart:159-164` |
| selected | Cause filter chips, add-sheet choice, cause dropdown EXIST | `vault_list_screen.dart:290-310`, `78-104`; `card_editor_screen.dart:241-260` |

**Dead-ends today (verified)**

- **"Log as text" goes nowhere.** The capture error state's Log as text only
  pops the flow (`capture_flow.dart:520-523`), and the Vault ignores a null
  path (`vault_list_screen.dart:116-117`). The same happens in
  `_offerTextOnly` (`capture_flow.dart:376-392`).
- **A photo card is born untagged and unreviewable.** Capture inserts directly
  (`vault_list_screen.dart:119-128`), skipping cause and the editor, and Review
  ignores the image (`review_screen.dart:335-413`).
- **No confirm/retake after crop.** The capture flow crops, saves and pops in
  one step (`capture_flow.dart:357-364`).
- **The image is frozen.** The editor displays it but has no replace/remove
  control (`card_editor_screen.dart:273-290`).

**Target behaviour**

1. Capture returns an outcome, not a bare path: `imagePath` **or**
   `textOnly`. Both open the **editor** with the image preview (photo) or an
   empty front (text).
2. The editor is the single save point: front prefilled `Photo mistake` (or
   the typed question), cause picker focused, chapter/tags available, and
   `Retake / Replace / Remove` on the image.
3. Capture adds a confirmation step after crop: preview → `Retake` / `Use
   photo`. Use photo returns to the editor.
4. Review renders the card image above the front, with the same
   `buildLocalImage` fallback as the Vault, and keeps the answer area below it.
   A photo card with no back shows a prompt to add a note from the editor, not
   a silent `No answer recorded.`
5. Vault tile shows a real card face (image + cause + due), not just a 48 px
   thumb.

**Acceptance signals**

- Photo capture → editor with image → Save → card appears → Review shows the
  same image → grade works.
- Log as text from the capture error dialog opens the editor.
- A widget test asserts an `Image`/fallback is present in Review for a card
  with `imagePath`.

---

### 1.3 L3 — Syllabus browse → progress

**Goal.** See the 106-item syllabus, mark stages, and connect a chapter to the
mistakes logged against it.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Open Syllabus | Header ring + subject totals, subject filters, exam filters, grouped list | `syllabus_screen.dart:229-237`, `448-528` |
| 2 | Filter | Chips narrow the list; empty filter state with Clear filters | `syllabus_screen.dart:282-346`, `359-385` |
| 3 | Read a row | Chapter title, exam badges, unit label, `n/6`, expand chevron | `syllabus_screen.dart:577-633` |
| 4 | Tap row | Advances one stage, wrapping to 0 after 6 (a mutation on tap) | `syllabus_screen.dart:140-145`, `580-583` |
| 5 | Long-press | Bottom-sheet stage picker (undiscoverable) | `syllabus_screen.dart:153-187`, `583` |
| 6 | Expand | Six stage checkboxes grow in | `syllabus_screen.dart:636-670` |
| 7 | Persist | Optimistic map update; rollback + snackbar on failure | `syllabus_screen.dart:121-136` |

**States**

| State | Today | Cite |
|---|---|---|
| empty | Filter-empty EXISTS; zero-progress header renders 0% | `syllabus_screen.dart:359-385`, `459-486` |
| loading | Seed spinner EXISTS; progress starts as `{}` with no indicator | `syllabus_screen.dart:226-228`, `52` |
| error | Seed/progress error + Retry EXISTS; save error snackbar EXISTS | `syllabus_screen.dart:204-224`, `132-135` |
| success | Stage persists and header updates | `syllabus_screen.dart:121-136` |
| disabled | None — every row is tappable while a save is in flight | `syllabus_screen.dart:121-136` |
| selected | Filter chips, expanded set, stage checks EXIST | `syllabus_screen.dart:282-346`, `636-670` |

**Dead-ends today (verified)**

- **No link between progress and mistakes.** The Vault can filter by cause and
  search only (`vault_list_screen.dart:371-387`). Cards have a
  `syllabusItemId` column (`vault_list_screen.dart:175`) but **no capture or
  editor path ever sets it** (the only writes are `front`/`back`/`cause`/
  `imagePath`/`tagsJson` at `card_editor_screen.dart:171-193`), and no screen
  aggregates or links by chapter.
- **Silent mutation on tap.** A row tap changes persisted state with no
  confirmation and no undo (`syllabus_screen.dart:140-145`).
- **Progress is visually inert.** The ring jumps between values
  (`syllabus_screen.dart:480-486`); the `n/6` label swaps instantly
  (`syllabus_screen.dart:621-625`).

**Target behaviour**

1. A chapter row shows its mistake count and a `Practice` action that opens
   Vault filtered by that chapter (extend the filter) or a chapter-scoped
   Review. Progress stops being a separate manual checklist.
2. Row tap opens the stage sheet (or expands); direct stage changes are
   explicit controls with an `Undo` snackbar. No hidden long-press-only action.
3. Stage dots (6 small segments) replace/duplicate the `n/6` text and animate
   on change; the header ring tweens.
4. Filter changes cross-fade the list; saves disable the row while in flight.

**Acceptance signals**

- From a chapter, one tap reaches the mistakes tagged to it.
- Every stage mutation can be undone.
- Ring and stage dots animate; filter empty state is reachable and clearable.

---

### 1.4 L4 — Focus blocker: start / stop / unlock

**Goal.** Earn focus time by finishing reviews, block chosen apps for a session,
and see exactly what is happening.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Entry | Dashboard Focus block button, Android only, passes an empty package list | `dashboard_screen.dart:88-92`, `190-203`, `106-120` |
| 2 | Permissions | Usage access + overlay tiles with Open buttons | `focus_screen.dart:191-212`, `379-421` |
| 3 | Choose apps | App picker multi-select, search, selected-first ordering | `focus_screen.dart:130-141`; `app_picker_screen.dart:59-79`, `200-217` |
| 4 | Start | Disabled until both permissions are granted and ≥1 app selected | `focus_screen.dart:123-128`, `336-349` |
| 5 | Running | Stop (error fill) and unlock (text button) swap in | `focus_screen.dart:275-327`, `284-325` |
| 6 | Unlock | Grants `unlockMinutes` (10) to the native blocker; no countdown or persistent state | `focus_screen.dart:305-325` |

**States**

| State | Today | Cite |
|---|---|---|
| empty | "No apps selected yet" EXISTS | `focus_screen.dart:240-246` |
| loading | Permission `Checking…` EXISTS; busy disables actions EXISTS | `focus_screen.dart:395-399`, `50-51` |
| error | Error card EXISTS; permission failure copy EXISTS | `focus_screen.dart:355-369`, `94-97` |
| success | Running/stopped card EXISTS | `focus_screen.dart:214-354` |
| disabled | Start is disabled, but the reason is spread across tiles; no single inline explanation | `focus_screen.dart:123-128`, `336-346` |
| selected | App-picker checkboxes and selected count EXIST | `app_picker_screen.dart:204-215`; `focus_screen.dart:247-255` |

**Dead-ends today (verified)**

- **Unlock makes an unverifiable claim.** `I finished reviews — unlock 10 min`
  (`focus_screen.dart:321-324`) is not connected to the review queue at all;
  the button is available whenever the blocker runs.
- **No visible unlocked state.** After the native call, only `_lastEvent` (if
  the native side emits) changes (`focus_screen.dart:62-65`, `235-238`).
- **No session timeline.** On return the screen re-reads only
  `isBlockerRunning` (`focus_screen.dart:83-98`): elapsed session time and any
  unlocked-time countdown are not stored or shown.
- **No confirmation for Stop**, the destructive action
  (`focus_screen.dart:298-303`).
- **Dashboard has no running-session banner.**

**Target behaviour**

1. Three explicit steps with a step indicator: **Permissions → Apps → Session**.
   Every disabled Start has one visible reason line (`Grant usage access`,
   `Choose at least one app`).
2. Running state: elapsed timer, blocked-app count, a persistent
   `Focus running` banner on Dashboard, and a **Stop?** confirmation.
3. Unlock is honest: either derive it from `dueCount == 0` via
   `CardRepositoryDueCounter` (then the label is earned) or rename it
   `Unlock 10 minutes`. After unlock show a live `9:59` countdown and a
   `Re-lock` action.
4. Every state swap (permission granted, start/stop, error, unlock) is animated;
   the permission icon is a state badge, not just a colour.

**Acceptance signals**

- Start is never disabled without an on-screen reason.
- Unlock shows the granted time counting down.
- Stop asks first.
- Dashboard reflects a running session.

---

### 1.5 L5 — OMR import → attempt → results

**Goal.** Import a paper, sit it once, and get a result that is useful afterwards.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Entry | Dashboard → Practice OMR pushes `OmrScreen` | `dashboard_screen.dart:100-104`, `179-189` |
| 2 | Import | JSON picker, parse, validator errors/warnings | `omr_screen.dart:59-114` |
| 3 | Paper summary | Source/sitting, question count, duration, warnings | `omr_screen.dart:226-259` |
| 4 | Start | NEET: full mock or burst drill; JEE: CBT | `omr_screen.dart:261-306` |
| 5 | Attempt | Timer, palette, question, options, mark/clear, prev/next, submit | `omr_screen.dart:634-1005`; `jee_cbt_screen.dart` |
| 6 | Submit | Confirmation dialog, then grade | `omr_screen.dart:510-540` |
| 7 | Save | Attempt row inserted; failure shown on results | `omr_screen.dart:542-580` |
| 8 | Results | Score + disclaimer, counts, review, chapter breakdown, reattempt, done | `omr_screen.dart:620-631`; `omr_result_view.dart:44-222` |

**States**

| State | Today | Cite |
|---|---|---|
| empty | No-paper import landing EXISTS; 0-question paper disables start EXISTS; attempt with no questions shows text EXISTS | `omr_screen.dart:146-224`, `264`, `635-637` |
| loading | Import spinner EXISTS | `omr_screen.dart:190-208` |
| error | Import error EXISTS; save error on results EXISTS | `omr_screen.dart:209-216`; `omr_result_view.dart:209-214` |
| success | Paper → attempt → results EXIST | `omr_screen.dart:226-315`, `598-632` |
| disabled | Start at 0Q, prev/next bounds, Clear with no answer EXIST | `omr_screen.dart:987`, `996`, `872` |
| selected | Option selected, marked, palette states EXIST visually | `omr_screen.dart:761-809`, `916-973` |

**Dead-ends today (verified)**

- **Attempts are write-only.** `AttemptRepository` has only `insert`
  (`lib/data/repositories/study_repository.dart:163-169`); no screen queries
  attempts. The result exists only until Done pops it
  (`omr_result_view.dart:200-207`).
- **Wrong answers never become mistakes.** No `CardRepository` is imported in
  `lib/feature/omr/`; the result screen has no Vault action
  (`omr_result_view.dart:191-220`). FEATURE_SET M5a expects wrong→Vault.
- **No resume after kill.** Attempt answers, index and timer live only in
  widget state (`omr_screen.dart:350-359`); nothing is persisted until submit.
- **Import is not remembered.** The paper lives in `OmrScreen` state only
  (`omr_screen.dart:54-57`); closing the screen loses it.

**Target behaviour**

1. Persist the imported paper and the in-progress attempt (answers, index,
   startedAt, remaining) so a kill resumes exactly where the student left.
2. Results get a durable home: **Attempt history** (list from a new
   `AttemptRepository.watchAttempts`) with date, sitting, score, and a link
   back into the result view.
3. Result has `Add wrong answers to Vault` (bulk) and per-question
   `Add to Vault`, creating mistake cards with `sourceAttemptId`,
   `syllabusItemId`, and a cause prompt. This closes the OMR→Vault→Review loop.
4. Result header names the sitting and session (`JEE Session 1/2` label per
   FEATURE_SET A4) and explains dropped questions.
5. Option/palette/question/result transitions are animated; palette states are
   distinguishable without colour alone.

**Acceptance signals**

- Finish an attempt → history row exists after leaving and reopening.
- One wrong answer can be added to Vault from results and then reviewed.
- Kill mid-attempt → reopen → answer selection is restored.

---

### 1.6 L6 — Settings / backup / premium / consent

**Goal.** Understand what data exists, back it up, manage the optional unlock,
and control ad consent without internal jargon.

**Steps today**

| # | Step | What the code does | Cite |
|---|---|---|---|
| 1 | Settings tab | About, Monetization, Privacy, Reminders, Data | `settings_screen.dart:210-315` |
| 2 | Export | File picker + snackbar result; rows disabled while busy | `settings_screen.dart:93-115`, `277-311` |
| 3 | Import | Pick → destructive confirmation → replace | `settings_screen.dart:117-156`, `130-151` |
| 4 | Premium | State stream: idle/loading/available/purchasing/restoring/owned/error/unsupported | `settings_screen.dart:233-255`, `319-431` |
| 5 | Consent | UMP is requested on ad surfaces (Dashboard/Vault) once per session, memoized | `main.dart:895-912`; `consent.dart:91-111` |
| 6 | Ads | Banner under home content, Android only, after consent | `main.dart:959-968`; `ad_banner.dart:67-135` |

**States**

| State | Today | Cite |
|---|---|---|
| empty | Reminders/monetization sections hide when unavailable EXIST | `settings_screen.dart:238-240`, `268` |
| loading | Purchase loading/purchasing/restoring EXIST; backup busy only disables rows (no spinner) | `settings_screen.dart:212-213`, `356-373` |
| error | Purchase error EXISTS; backup error snackbar EXISTS | `settings_screen.dart:374-381`, `87-91` |
| success | Owned state, reminder outcomes, backup snackbar EXIST | `settings_screen.dart:340-346`; `reminder_settings_section.dart:326-444` |
| disabled | Web backup rows disabled with honest copy EXIST | `settings_screen.dart:79-85`, `286`, `295` |
| selected | Reminder switch/hour EXIST | `reminder_settings_section.dart:210-290` |

**Dead-ends today (verified)**

- **Internal pipeline jargon is user-facing.** `₹499-999 (THIN, pending O2)`
  (`settings_screen.dart:31`, shown at `354`).
- **No ad-consent re-entry.** Once UMP is answered there is no Settings row to
  change the choice (`consent.dart` exposes no privacy-options action).
- **Backup gives no durable feedback**: only a transient snackbar, no last
  backup time, no progress bar (`settings_screen.dart:93-109`).
- **The ad banner re-mounts per tab** because only the selected screen is built
  (`main.dart:917-943`), and its load changes the layout height
  (`ad_banner.dart:126-135`), so content jumps when an ad fills.

**Target behaviour**

1. Premium copy is user-facing: `Premium unlock` + the store's local price
   when available, else `Price shown at checkout`. No `THIN`, `O2`, `pending`.
   Add a confirmation before purchase and a pending/restore explanation.
2. Data section shows backup progress inline (`LinearProgressIndicator`),
   last successful backup time, and a persistent success/failure row with
   Retry (snackbar can stay secondary).
3. Add `Ad privacy options` to Settings (when ads are supported) that opens
   the UMP privacy options form; describe ads and consent in one short block.
4. Reserve the banner's height while it loads / when there is no fill, so
   switching tabs never jumps content. Cache one banner across tab switches.
5. Reminder outcome appears with an animated size/transition; the exact vs
   inexact distinction stays explicit.

**Acceptance signals**

- No internal jargon string is on screen.
- Busy backup is visible without reading the disabled state.
- Consent can be changed from Settings.
- Tab switching does not move content vertically.

---

## 2. Motion map

**Motion tokens** (new `lib/feature/common/motion.dart`; all durations respect
`MediaQuery.disableAnimationsOf` by collapsing to 1 ms):

| Token | Value | Curve | Use |
|---|---|---|---|
| `press` | 100 ms | easeOut | Material state layer / ink |
| `selection` | 150 ms | easeOut | chip, checkbox, switch, option fill |
| `swapOut` / `swapIn` | 120 / 200 ms | easeIn / easeOutCubic | content cross-fades |
| `progress` | 300 ms | easeOutCubic | bars, rings, counters |
| `scrollEnd` | 200 ms | easeOut | end-of-list hint |
| `page` | 300 ms | framework | FadeForwards route |
| `dialog` / `sheet` | 200 / 250 ms | framework | modal presentation |
| `reduced` | 1 ms | linear | reduce-motion override |

The theme's documented motion rule already exists: press 100 ms, selection
150–200 ms, page/dialog 200–300 ms (`lib/main.dart:266-268`).

| ID | Trigger / surface | Today | Status | Spec |
|---|---|---|---|---|
| G1 | Route push/pop (every screen) | FadeForwards on all platforms | **EXISTS** | Keep. 300 ms, framework curve, shape N/A (`main.dart:476-484`, `817-825`) |
| G2 | Bottom-nav tab switch | Content replaced instantly | **MISSING** | `AnimatedSwitcher` 200 ms easeOutCubic around the tab child, keyed by index; nav indicator is the framework's own animation |
| G3 | Dialog open/close | Material default scale+fade | **EXISTS** | Keep; 28 radius (`main.dart:457-461`, `802-806`) |
| G4 | Bottom-sheet open/close | Material default slide | **EXISTS** | Keep; 28 top radius (`main.dart:467-471`, `812-816`) |
| G5 | Snackbar show/hide | Material default | **EXISTS** | Keep; 12 radius (`main.dart:462-466`) |
| G6 | Popup / dropdown menu | Material default motion, default shape not in the scale | **PARTIAL** | Add `popupMenuTheme` + `dropdownMenuTheme` shape 12; keep default motion (~150 ms) |
| G7 | Button press | Material state layer, 20-radius buttons | **EXISTS** | Keep; verify every local `Material` clips (see §3.4) |
| G8 | Checkbox / switch / choice chip | Material defaults | **EXISTS** | Keep ~150–200 ms; do not override to zero |
| G9 | Navigation-bar indicator | Material default | **EXISTS** | Keep |
| D1 | Dashboard metric `…`→value | Text swap | **MISSING** | `AnimatedSwitcher` 180 ms easeOutCubic, same text style |
| D2 | Dashboard cause counts | Chip rebuild | **MISSING** | `TweenAnimationBuilder<int>` 300 ms or `AnimatedSwitcher` per count |
| D3 | Dashboard syllabus % | Text swap | **MISSING** | `TweenAnimationBuilder<double>` 300 ms |
| V1 | Vault body: loading/empty/error/list/no-matches | Direct widget swap | **MISSING** | `AnimatedSwitcher` 200 ms easeOutCubic keyed by state |
| V2 | Vault filter chip select | Chip checkmark animates; fill may snap | **PARTIAL** | Keep checkmark; ensure fill is the chip's own 150 ms state animation |
| V3 | Vault delete | `Dismissible` slides out | **EXISTS** | Keep; add `AnimatedList` insert on Undo |
| V4 | Vault search clear icon appear | Instant | **MISSING** | `AnimatedSwitcher` 150 ms |
| V5 | Add sheet → editor/capture | Route transition | **EXISTS** | Keep G1 |
| C1 | Capture preparing → camera → error | Direct body swap | **MISSING** | `AnimatedSwitcher` 200 ms; camera preview fades in |
| C2 | Capture busy overlay | Instant `ColoredBox` | **MISSING** | `AnimatedOpacity` 150 ms; scrim from `colorScheme.scrim` |
| C3 | Shutter press | Material ink | **EXISTS** | Keep |
| C4 | Crop → save → pop | Busy overlay only | **PARTIAL** | Keep overlay; add a determinate/indeterminate progress line and success check before pop |
| R1 | Review card→card / front→answer | `AnimatedSwitcher` 220 ms | **EXISTS** | Keep (`review_screen.dart:201-210`) |
| R2 | Show answer → grade bar | `AnimatedSwitcher` 180 ms | **EXISTS** | Keep (`review_screen.dart:213-228`) |
| R3 | Progress bar after grade | Value jumps | **MISSING** | `TweenAnimationBuilder<double>` 300 ms easeOutCubic |
| R4 | Grade press → next due chip | No chip exists | **MISSING** | `AnimatedSwitcher` 200 ms for `Next review in …`; out 120 ms |
| R5 | Queue → empty state | Direct swap | **MISSING** | `AnimatedSwitcher` 250 ms, check icon scale-in |
| R6 | Up-next strip changes | Text swap | **MISSING** | `AnimatedSwitcher` 180 ms keyed by card id |
| R7 | Grade buttons disabled while saving | Material disabled state | **EXISTS** | Keep; optionally `AnimatedOpacity` 150 ms |
| S1 | Syllabus stage expand | `AnimatedSize` 200 ms | **EXISTS** | Keep (`syllabus_screen.dart:636-670`) |
| S2 | Syllabus stage count / dots | Text swap | **MISSING** | `AnimatedSwitcher` 150 ms + animated 6-segment dots |
| S3 | Syllabus progress ring | Value jumps | **MISSING** | `TweenAnimationBuilder<double>` 300 ms on `CircularProgressIndicator.value` |
| S4 | Syllabus filter list | Rebuild | **MISSING** | `AnimatedSwitcher` 180 ms or `AnimatedList` |
| S5 | Syllabus stage saved/rolled back | Snackbar only | **PARTIAL** | Keep snackbar; animate the reverted count |
| F1 | Focus permission state | Text/icon swap | **MISSING** | `AnimatedSwitcher` 200 ms per tile; icon cross-fade |
| F2 | Focus start/stop actions | `AnimatedSwitcher` 200 ms | **EXISTS** | Keep (`focus_screen.dart:275-350`) |
| F3 | Focus running/stopped header | Icon+text swap | **MISSING** | `AnimatedSwitcher` 200 ms + `AnimatedContainer` tint |
| F4 | Focus unlock grant | Nothing visible | **MISSING** | Confirmation + countdown row, `AnimatedSize` 200 ms |
| F5 | Focus error card appear | Instant | **MISSING** | `AnimatedSize` 200 ms + fade |
| O1 | OMR import → paper summary | Body swap | **MISSING** | `AnimatedSwitcher` 200 ms |
| O2 | OMR import button busy | Spinner appears, label swaps | **PARTIAL** | `AnimatedSwitcher` 150 ms for icon/label |
| O3 | OMR question change | Content swap | **MISSING** | `AnimatedSwitcher` 180 ms, slide+fade by direction |
| O4 | OMR option select | `Material` colour swap | **MISSING** | `AnimatedContainer` 150 ms; 12-radius clip |
| O5 | OMR palette bubble state | Colour swap | **MISSING** | `AnimatedContainer` 150 ms; 10-radius shape; add a non-colour marker (check/flag) |
| O6 | OMR mark / clear | Colour swap | **MISSING** | Same as O5 |
| O7 | OMR timer low-time state | Instant error container | **MISSING** | `AnimatedContainer` 300 ms + colour; keep AA pair |
| O8 | OMR attempt → results | Body swap | **MISSING** | `AnimatedSwitcher` 250 ms; score card fades/scales in |
| O9 | OMR result counts | Static text | **MISSING** | `TweenAnimationBuilder<int>` 300 ms, staggered 40 ms |
| O10 | OMR submit dialog / stall dialog | Material dialog | **EXISTS** | Keep |
| O11 | OMR reattempt reset | Instant | **MISSING** | `AnimatedSwitcher` back to question 1 |
| J1 | JEE option / palette / timer / result | Same as O4–O8 | **MISSING** | Same specs; share widgets with the NEET attempt where possible |
| T1 | Settings premium state changes | Stream rebuild | **MISSING** | `AnimatedSwitcher` 200 ms keyed by state type |
| T2 | Settings backup busy | Rows disabled only | **MISSING** | `LinearProgressIndicator` 2 px under the section + `AnimatedSize` |
| T3 | Reminder outcome appear/disappear | Instant column insert | **MISSING** | `AnimatedSize` 200 ms + fade |
| T4 | Ad banner load / tab switch | Height jumps; banner reloads | **MISSING** | Reserve height; `AnimatedSize` 200 ms; keep one banner instance |
| E1 | Vault list scroll end | No feedback | **MISSING** | `ScrollEndHint`: `NotificationListener<ScrollNotification>`, show when `extentAfter == 0`, `AnimatedOpacity` 200 ms; the existing footer text (`vault_list_screen.dart:396-407`) fades in |
| E2 | Syllabus list scroll end | No feedback | **MISSING** | Same component, footer `End of syllabus · N chapters` |
| E3 | OMR result scroll end | No feedback | **MISSING** | Same component; fade the bottom edge |
| E4 | OMR palette inner scroll | No feedback | **MISSING** | Top/bottom fade masks (`ShaderMask`) 150 ms |
| E5 | Review long card scroll | No feedback | **MISSING** | Bottom fade when `extentAfter > 0`, 150 ms |
| E6 | Settings list scroll end | No feedback | **MISSING** | Same component (short list may no-op) |

**Shape behaviour for every row above:** the animated child must be clipped by
the shape it paints. Use `AnimatedContainer` + `ClipRRect`, or `Material` with
`borderRadius` **and** `clipBehavior: Clip.antiAlias`. Never animate a colour on
an unclipped rectangle behind a rounded painted surface.

Per-row shape target:

| Rows | Host shape to clip to |
|---|---|
| G1–G9, D1–D3, V1–V5, R1–R7, S1–S5, T1–T4, E1–E6 | The host surface: 12 for cards/text fields/snackbars, 20 for buttons and chips, 28 for dialogs/sheets. Animations inside a card wrap the animated child in `ClipRRect(12)` (or animate a child that already clips). |
| C1–C4 | Full-bleed capture surface (no radius) except the circular shutter and the 28-radius dialogs. The busy scrim covers the full screen and is not rounded. |
| F1–F5 | 12 for the blocker card, 20 for buttons, 28 for any confirmation dialog. |
| O1–O11, J1 | 10 for palette bubbles, 12 for option tiles/cards, 20 for buttons, 0 (full-bleed) for the timer bar, 28 for dialogs. |

If an animated element has no painted shape (full-bleed bars, page-level
fades), the clip column is `0`/none and no `ClipRRect` is added.

---

## 3. Design-system rules

### 3.1 Spacing scale and usage audit

**Scale (4 dp base):** `4 · 8 · 12 · 16 · 20 · 24 · 28 · 32`.
**Page margin:** 16. **Card inner:** 16. **Section gap:** 16. **Control gap:**
8. **List bottom:** 24 (88 with a FAB). **Empty-state inset:** 16.

`FeatureMetrics` currently has only three tokens
(`lib/feature/common/feature_metrics.dart:17-23`). Proposed additions:

```dart
static const double pageGap = 16;        // between cards/sections
static const double cardPadding = 16;    // inside a card
static const double controlGap = 8;      // between stacked controls
static const double sectionGap = 24;     // between major sections
static const double emptyStatePadding = 16;
static const double listBottom = 24;
static const double fabClearance = 88;
static const double headerTop = 12;      // below an AppBar
```

**Per-screen audit (current values, code-verified)**

| Screen / surface | Page horizontal | Vertical rhythm | Deviation | Verdict |
|---|---|---|---|---|
| Dashboard | 16 (`dashboard_screen.dart:128`) | cards 16, CTA blocks 24/8 | Literal 16, no `FeatureMetrics.pageHorizontal`; 4 metric cards before CTA | Adopt tokens; move CTA up |
| Vault list | 16 (`vault_list_screen.dart:251-256`, `391`) | search 8/4, filters 0, list 0/88, card margin 4 | Search/filter rhythm differs from Syllabus; cards use 4 while Dashboard uses 16 | Tokenise; unify card rhythm |
| Vault editor | 16 (`card_editor_screen.dart:208`) | fields 12, image 16 | Fine | Adopt tokens |
| Capture | 24 on error (`capture_flow.dart:491`), 16 shutter (`534`), 22 circle (`542`) | — | Error inset 24 ≠ page 16; shutter 22 is a one-off | Use 16 error inset; document shutter exception |
| Review | 16 (`review_screen.dart:194`, `254`) | card 20, controls 12, empty 24 | Card 20 ≠ 16; empty 24 ≠ 16; header 12/4 | Card → 16; empty → 16 |
| Syllabus | 16 (`syllabus_screen.dart:285`, `318`, `437`) | header 12/4, filters 4/0 and 4/8, card margin 4, subject header 16/16/16/4, empty 24 | Empty 24 ≠ 16; two filter rows have different bottom gaps | 16 empty; one filter-row token |
| Settings | 16 (`settings_screen.dart:217`) | section header `(4,16,4,8)` → effective x=20 | Header off the 16 grid | Header x=16 (or 0 inside the 16 list) |
| Focus | 16 (`focus_screen.dart:170`) | card 16, tile gaps 8/16 | Good | Keep |
| App picker | 16 (`app_picker_screen.dart:128`, `140`) | search 8/8, gap 8, empty 24 | Empty 24 ≠ 16; no `FeatureMetrics` import | Tokenise |
| OMR import | 16 (`omr_screen.dart:154`) | card 24 vertical, 32/16 button gaps | 32 is outside the common rhythm (allowed as hero gap, document) | Keep, document |
| OMR attempt | 16 (`omr_screen.dart:643`) | timer 8, palette 12, question 16, bottom 8/12 | Result uses 16-all (`233`) while attempt uses 8 top | Unify top = 8 or 12 |
| OMR result | 16 (`omr_result_view.dart:53`) | hero 20, gaps 4/12/20 | Hero card inner 20 ≠ 16 | Hero exception or 16 |
| JEE CBT | 16 (`jee_cbt_screen.dart:361`) | timer 8, palette 12, question 16, bottom 8/12 | Matches OMR attempt | Keep |
| Reminders | ListTile-owned 16 | outcome rows 16/8 | Fine | Keep |
| Ad / consent | none | banner intrinsic | No reserved space | Reserve height |

**Rule:** no new numeric `EdgeInsets` literal in `lib/feature/` unless it is on
the scale and either (a) is a named `FeatureMetrics` token or (b) is documented
in the file with a one-line reason. A design-token test (§5-R10) enforces this.

### 3.2 Typography scale and the app-name rule

The app does not override `textTheme`; it uses the Material 3 default scale
(`lib/main.dart` sets colours and component themes only). Codify these roles:

| Style | Default size | Allowed use | Never |
|---|---|---|---|
| `displaySmall` | 36 | The single OMR score hero (`omr_result_view.dart:82`) | Anything else |
| `headlineSmall` | 24 | Review question front (`review_screen.dart:385`), OMR landing/result title (`omr_screen.dart:178`, `omr_result_view.dart:59`), JEE numeric display (`jee_cbt_screen.dart:789`) | App name, section headers |
| `titleLarge` | 22 | Empty-state headline (`review_screen.dart:627`), imported-paper source (`omr_screen.dart:241`) | App name |
| `titleMedium` | 16 w500 | Section headers, metric labels, card titles, dialog body headings | Long prose |
| `titleSmall` | 14 w500 | Syllabus chapter titles (`syllabus_screen.dart:592`) | Page titles |
| `bodyLarge` | 16 | Answer text, option text, editor fields | Badges |
| `bodyMedium` | 14 | Default explanatory copy | Dense chips |
| `bodySmall` | 12 | Helper text, footnotes, disclaimers | Primary actions |
| `labelLarge` | 14 w500 | Progress count (`review_screen.dart:275`), question counter | Body copy |
| `labelMedium` | 12 w500 | Chip labels, counts, section labels | Paragraphs |
| `labelSmall` | 11 w500 | Badges, tags, timestamps | Tap targets' only text |

**Rules**

- Nothing below `labelSmall` (11). Raw `fontSize:` is only allowed where the
  default scale cannot express a palette glyph: `omr_screen.dart:801`,
  `jee_cbt_screen.dart:566`, `omr_result_view.dart:265`,
  `main.dart:769` (nav label). Each carries a comment.
- Exactly one `displaySmall` per screen.
- No app name in `displaySmall`, `headlineSmall`, `titleLarge`, any `AppBar`
  title, or any splash/hero. The name may appear only at body/title-medium
  size or smaller, and in OS chrome.

**App-name enforcement points (current)**

| Surface | Cite | Rule |
|---|---|---|
| `MaterialApp.title` | `main.dart:181` | OS/task-switcher only; allowed |
| Settings About row | `settings_screen.dart:226` | Allowed at ListTile title (~16); never promote to `headlineSmall` |
| Premium thank-you | `settings_screen.dart:345` | Body copy; allowed |
| Privacy dialogs | `settings_screen.dart:168`; `vault_list_screen.dart:204` | Body; allowed |
| Camera/photo rationale | `capture_flow.dart:206-215` | Body; allowed |
| Reminder notification | `reminder_scheduler.dart:470` | Notification body; allowed |
| Backup picker titles | `backup_io.dart:36`, `48` | Native dialog title; allowed |
| Android label | `android/app/src/main/AndroidManifest.xml:39` | OS chrome; allowed |
| iOS display name | `ios/Runner/Info.plist:10` | OS chrome; allowed |
| Web title/manifest | `web/index.html:44` (`study_companion`), `web/manifest.json:2-3` (lowercase package name), `web/index.html:21` ("A new Flutter project.") | **Defect:** user-facing metadata is a package name/template. Set `Study Companion` / a real description. |

A widget test (§5-R10) must fail if any `Text` containing the app name resolves
to an effective font size ≥ 24 in any screen.

### 3.3 Saturation budget

**Principle:** the theme owns colour. Features never introduce a raw hue; a
semantic hue may appear only as a small dot beside neutral text. Saturated
fills are reserved for one action per screen and for genuine error/destructive
states.

| Element | Current | Allowed | Fix |
|---|---|---|---|
| OMR stat chips | `Colors.green`, `Colors.red`, `Colors.orange` as 12% fills + dots (`omr_result_view.dart:114`, `116`, `126`) | Dot only, ≤ 8 px, on a neutral `surfaceContainerHighest` chip; label stays `onSurface`/`onSurfaceVariant` | Replace raw fills with the neutral chip + dot |
| OMR per-question avatar | semantic hue at 15% (`omr_result_view.dart:262`) | Allowed as a tinted avatar with neutral glyph | Keep; cap tint at 15% |
| OMR per-question marks text | semantic colour (`omr_result_view.dart:273-278`) | Allowed only for signed marks (+/−) and paired with the sign glyph | Keep |
| Grade buttons | four full container fills (`review_screen.dart:575-580`) | One primary (Good), one error (Again), Hard/Easy neutral outlined; or keep containers but guarantee dark-mode distinctness | Restyle per above |
| Phase badge | primary/secondary containers (`review_screen.dart:492-497`) | Neutral + label; one accent max | Neutralise |
| Exam badges | tertiary/secondary containers (`syllabus_screen.dart:735-740`) | Allowed (text label carries meaning) but dark parity must be checked | Keep text; verify dark |
| Timer low state | `errorContainer` (`omr_screen.dart:665-670`; `jee_cbt_screen.dart:386-391`) | Allowed (semantic urgency) | Keep |
| Error cards | `errorContainer` (`focus_screen.dart:357-368`) | Allowed | Keep |
| Busy scrim | `Colors.black54` (`capture_flow.dart:461`) | `colorScheme.scrim` at ≤ 40% | Replace |
| Primary CTA | one per screen | At most one filled primary per screen | Audit Dashboard/Vault/OMR |

**Budget:** accent fills (primary/secondary/tertiary containers) ≤ 15% of the
viewport; primary fill ≤ 10%; raw semantic hue ≤ 1% and only as dots. These are
design budgets, not measured facts; §5-R10 adds a grep test for raw colours.

### 3.4 Shape scale

From the r20 theme (`main.dart:259-268`):

| Radius | Components | Cite |
|---|---|---|
| 20 | Filled/elevated/outlined/text buttons, chips, segmented buttons | `main.dart:348`, `405`, `415`, `432`, `441`, `452`; dark `633`, `663`, `683`, `707`, `786`, `797` |
| 16 | FAB | `main.dart:333`, `645` |
| 12 | Cards, text fields, snackbars | `main.dart:323`, `384`, `388`, `464`; dark `621`, `720`, `724`, `809` |
| 28 | Dialogs, bottom sheets (top corners) | `main.dart:459`, `469`; dark `804`, `814` |

**Additional local radii to codify:** 12 for the up-next strip
(`review_screen.dart:436`), 10 for OMR palette bubbles (`omr_screen.dart:787`),
8 for the syllabus stage-check ink (`syllabus_screen.dart:696`), 6 for the
review phase badge (`review_screen.dart:502`), 4 for micro badges
(`vault_list_screen.dart:671`, `692`; `syllabus_screen.dart:751`).

**Rules**

1. Every `Material` with a custom `borderRadius` sets `clipBehavior:
   Clip.antiAlias` so press/selection overlays are clipped to the painted shape.
   Current exception to fix: the reminder hour `Material`
   (`reminder_settings_section.dart:238-244`) sets a radius but no
   `clipBehavior`.
2. Nested shapes are concentric: `innerRadius = outerRadius − inset` (clamped
   at 4) unless documented. The 8-radius stage ink inside a 12-radius card
   with 12 inset is a documented exception.
3. New shapes come from the scale above; menus/popups must join it at 12
   (`popupMenuTheme`, `dropdownMenuTheme` are currently unset in
   `main.dart:299-485` and `598-826`).
4. The circular shutter (`capture_flow.dart:538-545`) is the only non-scale
   shape; it is a camera affordance and stays circular.

---

## 4. Screen-by-screen UX defect list (code-verified)

| ID | Sev | Screen | Defect | Evidence | Target |
|---|---|---|---|---|---|
| UX-01 | **P0** | Vault → Review | Photo cards cannot be reviewed end-to-end: capture creates a text-only front with an image path, and Review ignores the image | `vault_list_screen.dart:119-128`; `review_screen.dart:335-413`; `review_session.dart:13-45` | Capture → editor with image; Review renders image (§1.2) |
| UX-02 | **P0** | Review / Dashboard | Grading discards the returned next-due state; next due is only visible when the queue is empty | `review_screen.dart:114-119`, `171-173`; `study_repository.dart:327-369`; `dashboard_screen.dart:227-250` | Inline next-due after grade; dashboard + vault due chips (§1.1) |
| UX-03 | **P0** | Capture | "Log as text" pops the flow to nothing; the Vault ignores the null path | `capture_flow.dart:376-392`, `520-523`; `vault_list_screen.dart:116-117` | Return `textOnly` and open the editor |
| UX-04 | **P0** | OMR | Attempts are write-only (`AttemptRepository` has only insert) and wrong answers never become Vault cards | `study_repository.dart:163-169`; `omr_result_view.dart:191-220`; no `CardRepository` import under `lib/feature/omr/` | Attempt history + wrong→Vault (§1.5) |
| UX-05 | **P1** | OMR / JEE | Palette states collapse to one colour in dark mode (`primaryContainer` = `secondaryContainer` = `tertiaryContainer`), and colour is the only state carrier on the bubbles | `main.dart:589-596`; `omr_screen.dart:768-780`; `jee_cbt_screen.dart:438-466` | Distinct non-colour markers (check/flag) + dark-parity tokens |
| UX-06 | **P1** | Shell / Dashboard | App lands on Vault while Dashboard owns due/start; the Start review CTA sits under four metric cards | `main.dart:867`; `dashboard_screen.dart:130-151` | Land on Dashboard; CTA under the due card |
| UX-07 | **P1** | Whole app | Motion covers only 4 product surfaces (review card/actions, focus actions, syllabus expand, routes); tab switch, OMR selection/palette/timer/result, vault states, progress and empty states snap; no scroll-end feedback anywhere | `main.dart:917-943`; `omr_screen.dart:620-631`, `665-670`, `768-780`, `923-928`; `vault_list_screen.dart:371-424`; no `ScrollController`/`NotificationListener` in `lib/` | §2 motion map |
| UX-08 | **P2** | OMR result / capture | Raw saturated hues (`Colors.green/red/orange`) and a `Colors.black54` scrim bypass the theme | `omr_result_view.dart:114-126`; `capture_flow.dart:461` | §3.3 saturation budget |
| UX-09 | **P2** | Cross-screen spacing | Empty states use 24 while the page grid is 16; Review card uses 20; Settings section header is effectively x=20; storage banner right edge is 8; Vault/Syllabus cards use 4 rhythm while Dashboard uses 16 | `review_screen.dart:346`, `614`; `syllabus_screen.dart:208`, `362`; `vault_list_screen.dart:501`; `app_picker_screen.dart:162`, `189`; `settings_screen.dart:455`; `main.dart:1031`; `vault_list_screen.dart:413`; `syllabus_screen.dart:572` | §3.1 tokens |
| UX-10 | **P2** | Settings / Premium | Internal pipeline jargon shown to users: `₹499-999 (THIN, pending O2)` | `settings_screen.dart:31`, `354` | Store price or "Price shown at checkout" |
| UX-11 | **P2** | Ads / Settings | Ad banner mounts per tab and changes layout height when it loads; no consent re-entry row | `main.dart:917-968`; `ad_banner.dart:126-135`; `consent.dart:91-111` | Reserve height, one banner, ad-privacy options row |
| UX-12 | **P1** | Capture / Editor | No post-crop confirm/retake; the stored image cannot be replaced or removed in the editor | `capture_flow.dart:357-364`; `card_editor_screen.dart:273-290` | Preview → Retake/Use; Replace/Remove in editor |
| UX-13 | **P0** | OMR | No resume after process kill and no persisted imported paper — an in-progress mock attempt (answers, index, timer) is lost on kill | `omr_screen.dart:350-359`, `54-57` | Persist attempt + paper (§1.5) |
| UX-14 | **P1** | Syllabus | Row tap silently mutates persisted progress; no undo; long-press menu is the only full stage control and is undiscoverable | `syllabus_screen.dart:140-145`, `153-187` | Explicit controls + Undo; tap expands |
| UX-15 | **P1** | Syllabus / Vault | No chapter-level link between syllabus progress and logged mistakes | `vault_list_screen.dart:371-387`; `syllabus_screen.dart:348-445` | Chapter filter + Practice action |
| UX-16 | **P2** | Vault | Load error has no Retry; dashboard error has no Retry | `vault_list_screen.dart:371-374`; `dashboard_screen.dart:243-245` | Retry buttons |
| UX-17 | **P2** | Settings / Data | Backup busy state is only disabled rows; success/failure is a transient snackbar with no last-backup record | `settings_screen.dart:93-115`, `212-213` | Inline progress + persistent outcome |
| UX-18 | **P2** | Menus / sheets | Popup and dropdown menus keep default shapes outside the r20 scale; reminder hour `Material` does not clip its ink | `main.dart:299-485` (no menu themes); `reminder_settings_section.dart:238-244` | Radius 12 + clip |
| UX-19 | **P2** | Focus | Start can be disabled with no single on-screen reason; unlock claims reviews were finished without checking; no unlocked countdown; Stop has no confirmation | `focus_screen.dart:123-128`, `298-303`, `321-324` | §1.4 target |
| UX-20 | **P2** | Web metadata | Web title/manifest is the package name and the description is the Flutter template | `web/index.html:21`, `44`; `web/manifest.json:2-3` | Real name/description (never large in-app) |

**Top 8, ranked by loop impact**

1. UX-01 photo cards cannot be reviewed end-to-end.
2. UX-02 next due vanishes after grading.
3. UX-03 Log as text dead-ends.
4. UX-04 attempts are write-only and wrong answers never reach the Vault.
5. UX-13 an in-progress attempt is lost on process kill.
6. UX-05 OMR palette states collapse in dark mode and rely on colour alone.
7. UX-06 the app lands on Vault and buries the Start review CTA.
8. UX-07 most state changes snap; no scroll-end feedback anywhere.

---

## 5. Implementation order for Stage 2 (UI over this UX)

Each round is small enough for one agent pass. Every round names the widget test
that proves it. Rounds 1–3 are the recommended first three.

### R1 — Capture hands off to the editor (photo + text)

- **Files:** `lib/feature/vault/ui/vault_list_screen.dart`,
  `lib/feature/vault/capture/capture_flow.dart`,
  `lib/feature/vault/ui/card_editor_screen.dart`.
- **Change:** define `CaptureOutcome { String? imagePath; bool textOnly; }`.
  `_captureMistake` opens `CardEditorScreen(initialImagePath: …)` instead of
  inserting. The capture error state's Log as text returns `textOnly` and the
  Vault opens the editor. Add `initialImagePath` to the editor.
- **Proof:** new `test/feature/vault/ui/capture_handoff_test.dart`:
  a fake capture returning an image path shows the editor with an image
  preview and a cause field; a fake returning `textOnly` shows the editor with
  an empty front focused. **State visibility**, not pixels.

### R2 — Review renders card images

- **Files:** `lib/feature/review/review_session.dart`,
  `lib/feature/review/review_screen.dart`.
- **Change:** add `imagePath` to `ReviewItem` (populated in `_toItem`), render
  `buildLocalImage` above the front inside `_CardPanel` with
  `ValueKey('review-image')`, cap height ~200, `BoxFit.contain`. Keep the
  answer area below.
- **Proof:** extend `test/feature/review/review_screen_test.dart`: insert a
  card with an `imagePath` (1×1 PNG in a temp dir, as the Vault tests do),
  expect `review-image` and the front; grade and expect the next card.
  **End-to-end loop L2.**

### R3 — Next-due feedback after grading

- **Files:** `lib/feature/review/review_screen.dart`,
  `lib/feature/dashboard/dashboard_screen.dart`,
  `lib/feature/vault/ui/vault_list_screen.dart`, new
  `lib/feature/common/due_label.dart`.
- **Change:** keep `final after = await widget.reviews.recordReview(...)` and
  show `Next review in …` in the up-next area (AnimatedSwitcher 200 ms,
  auto-clears on the next grade). Dashboard due card adds the earliest next due
  (`ReviewSession.nextDue` over `watchAllCards`). Vault tile adds a due chip.
- **Proof:** `review_screen_test.dart` grades Good and expects
  `find.textContaining('Next review')`; `dashboard_screen_test.dart` seeds a
  future card and expects `next` in the due card. **State visibility.**

### R4 — Motion tokens + shell/review state transitions

- **Files:** new `lib/feature/common/motion.dart`, `lib/main.dart`,
  `lib/feature/review/review_screen.dart`.
- **Change:** add the §2 tokens with a `reduceMotion` helper. Wrap the shell tab
  child in `AnimatedSwitcher` (keyed by index) and the Review body in a
  state-keyed switcher (loading/error/card/empty).
- **Proof:** new `test/feature/common/motion_test.dart`: the shell contains an
  `AnimatedSwitcher` whose duration is `MotionTokens.swapIn`; under
  `MediaQueryData(disableAnimations: true)` the duration is 1 ms. **Animation
  presence + reduce motion.**

### R5 — OMR state clarity and transitions

- **Files:** `lib/feature/omr/omr_screen.dart`,
  `lib/feature/omr/jee_cbt_screen.dart`, `lib/main.dart` (if new dark tokens).
- **Change:** `AnimatedContainer` for option tiles, palette bubbles and the
  timer low state; `AnimatedSwitcher` for the question and the attempt→result
  swap; add non-colour palette markers (check for answered, flag for marked);
  ensure the three palette states differ in dark mode (by fill or marker).
- **Proof:** `omr_screen_test.dart`: tapping an option leaves an
  `AnimatedContainer` whose `duration` is `MotionTokens.selection`; after
  answering, the palette bubble contains a check; in `appDarkTheme()` the
  answered/marked/both fills are pairwise distinct OR the markers are. **State
  differentiation + animation.**

### R6 — Vault body states and delete/undo

- **Files:** `lib/feature/vault/ui/vault_list_screen.dart`.
- **Change:** `AnimatedSwitcher` for loading/error/empty/list/no-matches;
  Retry on error; `AnimatedSwitcher` for the search clear icon; animate the
  Undo reinsert (AnimatedList or an animated tile).
- **Proof:** extend `vault_list_screen_test.dart`: error state contains
  `Retry`; a no-match filter shows the switcher; delete then Undo restores the
  tile after pumping.

### R7 — Progress values + scroll-end feedback

- **Files:** new `lib/feature/common/scroll_end_hint.dart`,
  `review_screen.dart`, `syllabus_screen.dart`, `dashboard_screen.dart`,
  `vault_list_screen.dart`, `omr_result_view.dart`.
- **Change:** `TweenAnimationBuilder` for the review progress bar, syllabus ring
  and dashboard metric values. `ScrollEndHint` uses
  `NotificationListener<ScrollNotification>` and `AnimatedOpacity` when
  `extentAfter == 0`; apply to the Vault, Syllabus, OMR result and Review card
  lists.
- **Proof:** new `scroll_end_hint_test.dart`: a long list starts at opacity 0,
  scrolling to the bottom yields opacity 1, scrolling up returns to 0. Review
  test finds `TweenAnimationBuilder<double>` around the progress bar.

### R8 — Focus session state machine

- **Files:** `lib/feature/blocker/focus_screen.dart`.
- **Change:** visible step sections; one disabled-reason line for Start;
  running elapsed timer; Stop confirmation; unlock confirmation and countdown;
  `AnimatedSize`/`AnimatedSwitcher` for every state.
- **Proof:** extend `focus_screen_test.dart` with a fake client: no permission
  → reason text and Start disabled; granted + selected → Start enabled;
  running → timer text; unlock → countdown text; Stop → confirm dialog.

### R9 — Settings, premium, consent, ad layout

- **Files:** `lib/feature/settings/settings_screen.dart`,
  `lib/feature/monetization/ad_banner.dart`, `lib/main.dart`,
  `lib/feature/monetization/consent.dart`.
- **Change:** remove `THIN/pending O2` copy; inline backup progress + last
  backup; `AnimatedSwitcher` for premium states; `Ad privacy options` row
  (UMP privacy options form); reserved banner height and one banner instance
  across tabs.
- **Proof:** `settings_screen_test.dart` asserts no `THIN`/`O2` text in the
  available state, and a `LinearProgressIndicator` while backup runs;
  `ad_banner_test.dart` asserts the placeholder keeps a fixed height before
  fill and `AnimatedSize` is present.

### R10 — Spacing, typography, app-name, saturation, shapes

- **Files:** `lib/feature/common/feature_metrics.dart`, every screen with a
  §3.1 deviation, `lib/main.dart` (menu themes), `web/index.html`,
  `web/manifest.json`.
- **Change:** add the tokens; replace the audited literals; set
  `popupMenuTheme`/`dropdownMenuTheme` shape 12; add `clipBehavior` where a
  local `Material` has a radius; replace raw colours per §3.3; fix the web
  title/description.
- **Proof:** new `test/feature/common/design_system_test.dart`:
  (a) scans `lib/feature/**/*.dart` and fails on `Colors.green|red|orange|black54`
  outside an allowlist (initially empty);
  (b) scans `EdgeInsets` numeric literals against the allowed scale + a
  per-file allowlist;
  (c) pumps every screen and fails if a `Text` containing "Study Companion"
  resolves to a font size ≥ 24;
  (d) asserts the reminder-hour `Material.clipBehavior` is not `Clip.none`.

### R11 — Attempt persistence and resume (data-linked; can run in parallel with R5–R10)

- **Files:** `lib/data/repositories/study_repository.dart` (attempt/paper
  persistence), `lib/feature/omr/omr_screen.dart`,
  `lib/feature/omr/jee_cbt_screen.dart`, `lib/feature/omr/omr_timer.dart`.
- **Change:** persist the imported paper and the in-progress attempt
  (answers, index, `startedAt`, remaining time, marked set) on every change
  (debounced); on open, offer `Resume attempt` / `Start over`. Timer resumes
  from the stored remaining time, never wall-clock alone.
- **Proof:** extend `test/feature/omr/omr_screen_test.dart` (or a new
  `omr_resume_test.dart`): answer Q1, Q3, mark Q2, unmount, remount with the
  same database → Resume restores the index, answers and marked set; Start over
  clears them. **Data-loss loop.**

### R12 — Attempt history + wrong→Vault

- **Files:** `lib/data/repositories/study_repository.dart` (add
  `AttemptRepository.watchAttempts`), `lib/feature/omr/omr_result_view.dart`,
  new attempt-history surface, `lib/feature/vault` cause prompt.
- **Change:** list saved attempts; open a result; bulk/per-question
  `Add to Vault` creating cards with `sourceAttemptId` and `syllabusItemId`.
- **Proof:** extend `test/feature/integration/study_loop_test.dart`: finish an
  attempt → history row → add a wrong answer → Vault contains the card →
  Review shows it.

**Sequencing rationale:** R1–R2 close the panel finding (photo loop), R3 closes
the "see it scheduled" finding, R4–R5 establish motion/state language before
more surfaces adopt it, R6–R9 convert the remaining loops, R10 is the cleanup
pass, and R11–R12 are the data-linked OMR loops that can run in parallel once
the shell/OMR surfaces are stable.

---

## 6. Critique plan

UX must be critiqued **separately from visual pixels and separately from
motion**. The existing static Loop B pixel critics stay exactly as they are.

### 6.1 What each loop judges

| Loop | Input | Judges | Does not judge |
|---|---|---|---|
| **B (static pixels, unchanged)** | Rendered screenshots (phone portrait + small phone, light/dark), theme/widget code, no feature explanations | Hierarchy, consistency, typography, spacing rhythm, touch targets, contrast, empty/error/loading *presence* | Flow order, dead ends, next-step visibility, animation |
| **B-UX (new, this document)** | Flow transcripts or widget-test traces of each core loop, the frozen state-matrix checklist, the UX spec §1 | Loop completion, every state reachable, no dead ends, next-step visibility, reversibility, error recovery, honest copy | Pixel contrast, spacing values, animation quality |
| **C (motion, unchanged)** | Screen-recorded journeys at animation scale 1.0, dense frame sequences | Easing continuity, jank, overshoot, shared-element coherence, modal physics, perceived responsiveness | Static layout, flow logic |

### 6.2 UX rubric (frozen per release)

For each of the six loops in §1, the critic walks the flow unaided and answers:

1. **Completion:** can the loop be finished start→finish without a hidden
   gesture or an unexplained backtrack? (Evidence: every step.)
2. **State coverage:** is every matrix cell (empty/loading/error/success/
   disabled/selected) actually reachable and rendered? Missing cell = defect.
3. **Next-step visibility:** after every mutating action, does the screen say
   what happened and what is next? (Grade → next due; save → where it went;
   import → what was imported.)
4. **No dead ends:** every branch has a forward action or an explicit cancel
   that returns to a meaningful screen. Popping to nothing is a P0.
5. **Reversibility:** destructive actions confirm or offer Undo (delete card,
   stop focus, import backup, advance syllabus).
6. **Honest copy:** no internal jargon, no unverifiable claim (`I finished
   reviews`), no capability promise the platform build cannot keep.
7. **Non-blocking feedback:** progress/confirmation never traps the user in a
   modal they cannot dismiss.
8. **Cross-loop continuity:** mistakes → review, attempt → Vault, syllabus →
   chapter practice, focus → due queue.

Each finding is written as:
`LOOP-STEP › expected › actual › file:line` (one line, no generic advice).
Findings without a `file:line` are rejected by triage.

### 6.3 Release checklist (run every release)

- [ ] All six loops walked; state matrices filled; every missing cell logged.
- [ ] Motion map (§2) reviewed: every row is EXISTS or has an open ticket;
      no user-triggered state change is an instant swap without a ticket.
- [ ] Reduce-motion path tested (`MediaQuery.disableAnimations`).
- [ ] Dark/light parity: every semantic state distinguishable by more than
      colour alone (marker/label) and by fill where colour is the carrier.
- [ ] App-name rule: no large app name; web/OS metadata correct.
- [ ] Saturation grep clean; spacing token test clean; shape/clip test clean.
- [ ] Scroll-end feedback present on every long list.
- [ ] The three product findings re-checked: photo card reviewed end-to-end,
      next due visible after grading, attempt history + wrong→Vault.
- [ ] Static Loop B and motion Loop C reports attached separately; no finding
      crosses domains.

### 6.4 Scoring, blindness, quorum

Keep the existing protocol (`CRITIQUE-PIPELINE.md`): fresh blind scorer
sessions, frozen identical prompt per domain, snapshot pinned by commit SHA,
3 scorers per domain with different mandated lenses (e.g. data-loss, first-run,
returning-student), strict aggregation (every scorer > 9.5), quorum = all
shards, retries only for infrastructure failure. The UX panel's lenses are:
**first-run**, **returning student**, **low-end/offline**. Scorers never see
this file's defect list or any round number; implementation agents get the
defect list, scorers do not.

### 6.5 Separation rules

- A UX finding may not be "this is 8 px off" (that is Loop B) or "this fade is
  janky" (Loop C).
- A Loop B finding may not be "the flow has no next step" (UX).
- A Loop C finding may not be "the state is the wrong colour" (B/B-UX).
- The same screenshot may feed B and B-UX, but the deductions must be
  different and labelled.
