# AGENTS.md — Study Companion v2 orchestrator playbook

Read this before dispatching any agent, running a gate, or acting on a
critique. If a situation is not covered here, create a protocol from
experience + the project goals below, append it to this file, and log it to
the Drive progress log. Update this file whenever the pipeline improves.

## Mission and owner preferences

Build Study Companion v2 (Flutter) autonomously end-to-end: a study app for
Indian NEET/JEE aspirants — Mistake Vault (capture wrong questions),
FSRS spaced-repetition review, OMR mock-test attempt (NEET 180 / JEE CBT),
106-chapter syllabus tracker, focus blocker, reminders, and a revision planner
(Anki-style decks + personalised spacing via an on-device ML model over the
user's own mistakes; brief: /tmp/opencode/research-coach/revision-planner-brief.md).

### Non-negotiable execution directives (owner, 2026-12-17)
- **Never rest / never stop at any cost.** Keep working and keep improving the
  app continuously. If stuck, find a workaround or alternative, but do not stop.
- **All permissions are granted** by the owner to act autonomously (including
  creating public CI mirrors, running gates, spawning subagents, making product
  decisions within scope). Do not pause to ask mid-way; only report at the end
  or when truly blocked on an owner-only decision.
- **Dedicated research phase before any feature/code.** Before writing any piece
  of code or implementing any feature, do a dedicated research phase, pick the
  best approach, then implement. Do not code first.
- **Proven-technique research per feature (owner, 2026-12-17).** Each research
  phase must also research the scientifically proven learning techniques for
  the feature being added (spacing, retrieval practice, interleaving, desirable
  difficulties, dual coding, calibration, ...), record the brief under
  `/tmp/opencode/research-coach/`, and state in the design which technique the
  feature applies and why. Apply proven techniques throughout the app, not
  only in the revision planner.
- **Score bar:** panel pass bar is EVERY scorer > 9.5 (no averaging). If not met,
  do not stop - pick the next verifiable finding/backlog item, fix it, gate on VM,
  commit, iterate. Never retry a parked cycle to raise a score.
- **Panel/CI quota fallback:** if CI panel cannot run because free-model quota is
  exhausted, run critics as subagents instead (one per shard, prompts from
  `/tmp/opencode/gen_panel_r60.py`, outputs under `/tmp/opencode/panel-<cycle>/`).
  Also probe quota periodically; when it recovers, run a fresh panel.
- **CI mirror for inaccessible things:** create a public CI mirror (temporary,
  minimal snapshot, pipe `OPENCODE_API_KEY` from local credential DB - never
  print; delete after artifacts collected and verified gone) to access CI/GitHub
  Actions for things not accessible locally. Use GitHub Actions as workaround when
  VM is saturated or unavailable.
- **Design/UX skills are compulsory (owner, 2026-12-17):** for every UI change
  load and apply `hallmark` (anti-AI-slop) + `platform-design-android`
  (Material 3, or the matching platform skill); for UX flows also load
  `craftflow-ui` (WCAG 2.2 AA workflow) and `apple-design` (HIG review,
  Flutter-compatible). Installed globally at `~/.config/opencode/skills/`.
  During research phases, search for and install relevant skills before
  starting the work.

Owner preferences (judge all design work against these):

- No app name in large text anywhere.
- No hypersaturated elements — calm, muted palette is intentional.
- Consistent spacing on one grid.
- Animation for every state change, matching the element's shape.
- Professional UX first: clarity over novelty; the student is a stressed
  aspirant, legibility beats decoration.

Pre-release scope: critics must NOT deduct for Google **test** AdMob IDs,
uncreated Play product IDs, unsigned release config, or unfiled Play Console
forms — all owner-side and deferred. Judge implementation only. Owner
supplied: privacy contact `noxedus2008@gmail.com`; signing keystore in the
project (gitignored).

## Score systems and pass rule

- **18-shard code/policy panel** (canonical tracker: `PROGRESS.md`): every
  scorer must exceed 9.5; no averaging, no dropping the lowest; a round is
  invalid until all 18 shards report. Latest valid: cycle 40 (subagent panel
  r88), avg 8.00 - the >9.5 bar is not met yet. CI panel quota-blocked;
  critics run as subagents per the owner directive.
- **UI Loop B critics** (dark/light pixel critics on the golden set):
  blind, brutally honest, PIL/numpy measurements only — **never view image
  batches** (context overflow kills sessions). Scores plateaued at dark
  4–6 / light 4–7 through round 49 (see plateau protocol).

## Critic protocol (current, improved)

Every critic prompt MUST include:

1. The **owner context block**: app goal for NEET/JEE aspirants; owner
   preferences above; owner-action items to **ignore completely** (test
   AdMob IDs, Play products, unsigned config, Console forms — note in ≤1
   line, never deduct); design-intent notes (calm outline-carried
   boundaries, deliberate empty states, mid-scroll clipping).
2. The **evidence-backed ignore list** (below) — items verified by exact
   census that critics must not re-deduct without contradicting counts.
3. **Domain split** — never send two critics over the whole set. Assign
   disjoint screen domains so overlap findings don't repeat:
   - Domain A: dashboard, review (front + revealed), shell/nav
   - Domain B: OMR (import, attempt, answered), focus block
   - Domain C: vault (empty/populated/no-matches), syllabus, settings
   Each critic scores only its domain; set-level palette/contrast items go
   to exactly one assigned critic. The orchestrator de-duplicates and
   reconciles borderline claims with its own PIL census before fixing.
4. Hard rule restated: measure with PIL/numpy only, never view images,
   write the report to its own directory, do not read other critique files,
   do not modify the repo.

### Evidence-backed ignore list (do not re-deduct without contrary counts)

- **OMR current marker exists** in `omr_attempt` (both themes): palette ring
  266 exact primary px (56×56 box x42–97/y144–199) + 3px primary rail,
  1,263 exact px (x16–18, slimmed r59). Contrast on card 6.40 light / 8.25 dark. The
  four identical option rows are the four **options** of the one current
  question. (Orchestrator re-measured; tested.)
- **Card/page fill steps** (1.56 light / 2.20 dark, widened r49/r56 within
  the owner's calm palette; light cannot reach 1.85 under the ring-track
  floor — proven mutually exclusive) are carried by 2px outlines at ≥3:1.
  Judge boundary pairs, not the fill step.
- **Sparse screens are top-anchored** (vault_empty, omr_import since r56;
  void sits below the card): deliberate. Settings golden is scrolled 120px
  so no card slices at the edge; syllabus/settings bottom "clipping" in
  other renders is a mid-scroll viewport position (lists tested scrollable
  to their 24px bottom padding).
- **CTA exact-fill 47px = 48 logical** (47 exact rows + AA rows); widths
  379/347/183/89 are page-level / in-card / half-row / dropdown roles.
- **Inside-edge side readings** (e.g. 2.88) are a border against its own
  fill; the WCAG boundary is the side's outside edge vs the card
  (4.93 dark / 6.55 light).
- **Line tokens double as ink only where rated**: `#676474` light is
  0px of text (frame/rule, 90k+ px censused); `#9798A0` dark likewise.
  `#AEB0B8` is the ink token for nav unselected (AA) — deliberate.
- **Selected-chip white side** (light) cannot clear 3:1 against both fill
  and page (best possible minimum 2.68, proven); the fill is the boundary.
- **Review count pills / dashboard cause chips are static labels**, not
  selectable controls — no selected state to add. (Pills are role-
  differentiated since r56: due = identity fill, new = nested tone + side.)
- **All real text pairs are AA** (worst core 4.83). Sub-4.5 readings are
  AA fringes, sides, or coverage-weighted means — verify cores before
  claiming a text failure.
- **Review progress at 0/8 draws no fill** (r63): the frame + track are the
  affordance until the first grade; a widget test ("progress fill appears
  only after the first grade") holds it. Front/revealed bars are
  row-identical because the revealed golden is the same card mid-grade -
  the counter advances only on the next card, so there is no delta to draw.
- **Grade fills are four semantic containers, not a lightness ramp**
  (r63): documented in review_screen.dart with measured luminances -
  adjacent pairs 4.00/3.99/8.10:1 light, the non-adjacent Again/Good pair
  told apart by hue + label. Their 2 px sides are control outlines whose
  WCAG boundary is the OUTSIDE edge (4.66/6.55 light, 8.85/4.93 dark);
  inside-edge readings of 1.05-1.38 are the documented inside reading.
  Again's maroon label is onErrorContainer semantics.
- **Review vertical void is deliberate** (r63): card top-pinned,
  actions bottom-pinned, the scroll region is the spacer (review_screen
  comment; r49 moved the grade row out of mid-screen y411-458). Centring
  the card would move the prompt between front/revealed - measured
  pixel-identical today.
- **Light line and outline are two tokens with two roles** (r63):
  `#676474` is line-only (0 text px, 90k+ censused), `#55555F` is the
  outline/ink for controls and nav unselected (4.55:1, AA). They are
  1.28:1 apart on purpose - judge each against ITS surface.
- **Dark frame is ONE token `#9798A0`** (r63 re-check): 81,416 exact px in
  the r35 census. Readings at `#9899A3` / `#9A9BA3` are AA/tolerance
  noise - verify against the census before claiming two grays.
- **App-bar 1 px rule vs timer-band 2 px rule** (r63): page divider vs
  fill-boundary carrier. A 1 px logical rule can split into half-covered
  physical rows (2.39:1) at fractional dpr; the band rule must paint a
  full row (3.55 light / 6.67 dark). Same rationale as the 2 px nav rule.
  The "Up next" strip's 1 px border is a hint surface vs the content
  card's 2 px - role-differentiated.
- **Dashboard cause-chip row is left-ragged** (r63): a Wrap of fixed
  64 px tiles on 4 dp spacing; distributing them would break the scale
  for ~10 px of slack.
- **Dark onSurfaceVariant `#EAE8F0` vs onSurface `#F5F3F9`** (7.17 vs
  7.90 on card, r63): documented token pair; hierarchy is carried by
  size/weight, and the pair is AA everywhere it is used.
- **Vault empty vs no-matches anchoring** (r63): the empty card is
  top-anchored (deliberate, see sparse-screen hold); the no-matches
  message is centred because it is a transient result state, not a
  content state. Different weights, not an inconsistency.
- **Disabled Previous** (r63): disabled controls are exempt from the
  non-text floor; the label keeps an explicit disabled token (3.75 page /
  5.26 card light) instead of the 2.22 default wash - findability is the
  documented trade (theme comment + OMR test).
- **Empty-vault search field stays** (r63): chips are the filters that
  get hidden; the field is the path to the no-matches state and matches
  the populated layout.
- **Syllabus ring track 1.51:1** (r63): a documented optimum (1.51 vs
  page / 3.28 vs arc) - moving it needs an owner decision, not critic
  pressure.
- **Filter chips are 52 outer** (r64 measured): ChoiceChip height is
  floored at 52 regardless of label padding, so the 48 fill matches every
  other control and the extra 2 px per side is the theme side painted
  outside the fill. Label boxes differ by side convention (count pill side
  inside its 48; chips/badges outside) - both carry their boundary; unify
  only with an owner decision.
- **Syllabus ring overhang** (r64): CircularProgressIndicator centres its
  6 px stroke on the 56 px box (ink x13-74). The 3 px overhang is inherent
  to the framework widget; a custom painter would be required to confine
  it, so it is accepted with the rail quoted.
- **Dashboard action-row labels sit 4 px left of centre** (r64): M3
  icon-button padding is 16 start / 24 end by spec - the optical offset is
  Material's, not a layout error.
- **Shell opens on the Vault tab** (r64): tested intent - nav_test says
  "opening on the Vault (the home surface)"; capture is the primary loop.
- **Vault due badge 28 vs cause badge 24** (r64): the due badge is a 24 px
  fill with its 2 px side outside (its fill is 1.72:1, the side is the
  boundary); both are static labels in one Wrap.
- **Syllabus chip block sits tight** (r65): 4-5 px against the header ink
  and divider is deliberate - the compressed header stack is pinned by a
  test ("header stack is compressed to the tightened tokens") and the
  density finding outweighs the local spacing nit. The Vault's 9 px
  rhythm is not the Syllabus contract.
- **Review answer divider is 2 px** (r65): at its half-row offset a 1 px
  line paints two 50 % rows (2.08 / 1.81), so thickness 2 is the robust
  choice; the meta rule above lands solid at 1 px. Same role, different
  offset, different needed weight.
- **Focus card family** (r65): permission tiles are ListTiles (8 px
  apart) and the blocker card is a section (16 px apart) - grouped by
  role. The blocker heading now aligns to the ListTile text rail.
- **Palette answered check** (r65): at dpr 1 the 13 px glyph has no
  full-coverage pixel; the answered fill + numeral inversion carry the
  state and the glyph resolves at dpr >= 2.
- **Dashboard action stack** (r65): five full-width rows are the screen's
  action list; the outlined rows carry the control outline token by
  design, not by accident.
- **SCHEDULE_EXACT_ALARM is not requested** (supersedes the r66 judgment;
  `android/app/src/main/AndroidManifest.xml` says so explicitly): reminders
  are hour-level, Android inexact delivery is accepted, and the Play
  declaration is unnecessary. Do not re-add the permission without an owner
  decision. iOS scheduling is exact.
- **Camera rationale is session-scoped** (r66): the capture flow is a
  short-lived route; persisting the asked-flag needs a settings seam the
  flow does not own. The OS's own permanent-denial state is handled (the
  decision table routes to Settings/gallery). Revisit with a persisted
  permission ledger.
- **Refund/revoke reconciliation is not client-side** (r66): the
  in_app_purchase API has no past-purchases query (restore only re-delivers
  OWNED items, and silence cannot be told apart from offline). Revoking on
  silence would strip premium from legitimate owners; proper revocation
  needs server-side Play Developer API validation - an owner-side decision.
  The local grant stays, with this note as the record.

## Orchestrator judgment protocol

The orchestrator is not a relay. For every flagged item:

1. **Verify personally** with exact PIL counts (or code reading) before
   acting. Critics' geometry sampling repeatedly misreads sides as labels,
   AA rows as fills, and horizontal ring sides as underlines.
2. **Serious or repeated real issue → fix it** in the next fix round
   (theme owns `lib/main.dart` only; screen owns `lib/feature/**` +
   `test/feature/**`; harness goldens are orchestrator-owned).
3. **No-impact / disproven / deliberate → ignore-list it** with the exact
   counts as evidence (above), and tell critics explicitly. Never let a
   round re-litigate a censused fact without new contrary counts.
4. **Never weaken test assertions** to make a gate pass. Fix the code or
   fix the test's measurement method (settle animations, correct surface,
   app theme vs default theme) — and say which in the commit.
5. Retries are for infrastructure failures only — never to raise a score.

## Category-pass protocol

When critics repeatedly flag one **category** (or the owner names one, e.g.
dead code, AI-design patterns), run a dedicated codebase-wide pass for that
category instead of re-litigating it in UI rounds:

1. Dispatch a dedicated agent scoped to the category, with the relevant
   ownership split. Evidence first (call-site censuses, pixel counts).
2. **Proven items are fixed autonomously** (owner instruction, 2026-12-13):
   no need to ask before removing proven-dead code or fixing proven
   pattern violations — but every fix goes through the normal gate below.
3. Unproven/likely items are reported with confidence ratings for triage.
4. Record the category outcome in the Drive log; add durable conclusions to
   the ignore list above.

AI-design-pattern pass definition: uniform treatment flattening hierarchy;
decorative accent sprinkling; icon-in-circle clichés without information
gain; centre-everything layouts ignoring thumb reach; generic empty-state
formulas; oversized/everything-rounded corners; zero-information decorative
rings/tracks; gradient/glass/shadow decoration; identical rows where
importance differs. Deliberate holds (above) are not patterns.

### Anti-AI-design agent (standing protocol)

A dedicated agent hunts AI-generated-design tells in the goldens and
feature code, fixes what is safely feature-owned, and lists theme-owned
items with counts for the theme agent. First dispatched 2026-12-13
(session `ses_d908380d4ffewXRIVV0OgRL51n`, report at
`/tmp/opencode/critique/category-aidesign/report.md`). Pattern checklist:
uniform card treatment flattening hierarchy; decorative accent use;
icon-in-tinted-circle/badge clichés; centre-everything layouts ignoring
thumb reach; generic empty-state formulas; oversized radii/pill-everything;
zero-information decoration (rings/tracks at 0%); gradient/glass/shadow
decoration; identical rows where importance differs. Evidence: PIL counts
on the 26 goldens + code file:line. Deliberate holds (ignore list above)
are explicitly not patterns. Re-run this agent when critics flag design
genericness, and at every milestone boundary.

## Gate protocol (VM-only builds)

Heavy builds run **only** on the Oracle VM (`ssh kinetix3d`,
129.225.101.74:443, user `ubuntu`, clone `~/sc-work/study_companion`,
Flutter at `~/flutter`) and **only** under a `vm-build` lease:
`~/bin/resmgr request --resource vm-build --task "..."`. Heartbeat while
building (`resmgr heartbeat <lease>`); release immediately on finish/fail.
If slots are full the request **queues** — proceed when granted; do not
block. If ssh times out (banner exchange), the VM is saturated: stop,
release, retry later with a fresh lease — never tight-loop. Non-interactive
ssh lacks Flutter on PATH: prefix commands with
`export PATH="$HOME/flutter/bin:$PATH"`. Prefer `--no-daemon` gradle.

Full gate sequence (in order, fail-fast):

```
flutter pub get && dart format lib test && flutter analyze \
&& flutter test && flutter clean && flutter pub get \
&& flutter build apk --debug
```

Goldens are compared against the committed PNGs, never regenerated inside the
gate (round 24 panel: `--update-goldens && test` self-heals visual
regressions). When a UI change legitimately moves a golden, regenerate
deliberately in a separate step (`flutter test --update-goldens
test/goldens/app_screens_golden_test.dart`), review the PNG diff, and commit
it with the change it belongs to.

Then: rsync `lib/` + `test/` back from the VM (formatted code), commit,
release the lease, and clean only **my** project build
leftovers on the VM (`build/`, `.dart_tool`, `android/.gradle`, old gate
logs) — never the shared `~/.gradle/caches`, never anything under another
session's active lease. Keep the VM above ~15G free.

Lighter gates: comments/tests-only rounds may run format + analyze +
touched test files on the VM without a full build; never run these
concurrently with a leased heavy job, and never let them saturate the VM.

Sync discipline: rsync local → VM before gating with
`--exclude .git --exclude build --exclude .dart_tool --exclude android/.gradle
--exclude keystore --exclude android/keystore.properties --exclude *.jks
--exclude test/goldens/failures`. Never rsync `test/` back over freshly
regenerated goldens with stale local copies (this burned a gate in r34).

## Question-pack CI

- **Validator:** `python3 tool/validate_question_packs.py` (stdlib only) checks
  every pack: unique ids, chapter ids against the syllabus seed, option answer
  keys, numeric `NUM_*` answers and referenced diagrams. It also enforces the
  generated-id prefix guard: `tool/generated_ids_prefix.json` pins the ordered
  id list of every shipped generation template (count + sha256), so a template
  trim or rename fails instead of orphaning stored attempts. Wired into the
  `analyze-test` CI job.
- **Generator:** `python3 tool/generate_questions.py --all --out <file>` (or
  `--worker N --workers M` for disjoint shards) emits deterministic
  parameterized question shards - no LLM, no network, no secrets.
  `tool/ci_questions_generate.sh` packages that as a 100-shard cycle (5
  workers x 20 shards): dry run by default; `--run` pushes a temporary PUBLIC
  questions-only repo, validates the merged pack in Actions, then always
  deletes the repo and verifies it is gone.
- **Coverage report:** `python3 tool/audit_question_coverage.py` prints
  per-chapter/type counts and the chapters below a floor (default 8). It is a
  planning report, not a gate: exit 0 unless `--strict`.
- **Packaged cycle:** `tool/ci_questions_validate.sh` is a dry run by default
  (builds the bundle in `/tmp/opencode/ci-questions-bundle/`, validates, prints
  the gh commands). `--run` creates a temporary PUBLIC questions-only repo
  (`sc-questions-ci-tmp`, timestamped if taken), watches the Actions run, prints
  the URL/conclusion, then always deletes the repo (EXIT trap) and verifies it.
- **Hard rules:** never include app source (`lib/`, `android/`), keystores,
  `PASSWORDS.env`/`.env` files or tokens - the script refuses on any match.
  Always delete the repo afterwards and verify `gh repo view` fails.
- **Main repo:** no GitHub remote, so its own `.github/workflows/ci.yml` only
  runs once an owner adds one. Until then use the temporary-repo cycle.

## Fleet rules

- Devices/emulators: `resmgr` leases only, emulator preferred; **never**
  issue lock/sleep/power commands to the phone; leave it awake/unlocked.
- CI mirrors (owner instruction, updated 2026-12-14): a temporary public
  mirror is **authorized indefinitely** for panel runs — recreate it per
  run with minimal content (code snapshot minus secrets/build outputs +
  `workers.yml` + panel shards), set `OPENCODE_API_KEY` by piping the
  local credential (never printed), and **delete the repo immediately
  after artifacts are collected and verified gone**. Private runner
  minutes remain preferred if ever configured. When snapshotting, exclude
  only `.github/workflows/workers.yml` (not all of `.github`) so the
  project's committed CI workflow is visible to the critics - a whole
  `.github` exclusion made round 25 report "no test gate" after it landed.
- Subagents for CI jobs spawn on `opencode/muse-ember-1.1-free#max`; on
  `FreeUsageLimitError` retry once on `opencode/subq-savant-1.4-free`, note
  the fallback in the Drive log, then return to Muse. Design/code-edit
  agents run on subq while Muse is quota-blocked. (Free quota is per-model
  and shifts — probe before assuming.)
- Leases: `~/bin/resmgr status|request|heartbeat|release|revoke`. Never
  hold a lease while idle; check active leases before deleting anything
  shared on the VM.

## Drive log protocol

Append-only timestamped entries to
`~/studycompanion-drive/STUDYCOMPANION_PROGRESS.md`, uploaded via
`drive_api.update_file` (mime `text/markdown`) as revisions, at least every
30 minutes while work is in progress. Never rewrite history — correct by
appending. If the upload fails (DNS), the local append stands; retry on the
next tick. Key IDs in `~/studycompanion-drive/folder.json`.

## Coaching-replacement product vision (owner directive, 2026-12-17)

Goal: make the app a full-on replacement for JEE/NEET coaching institutes.
Research first, then implement incrementally (each batch gated on VM, committed,
logged to Drive). Directions to pursue (best approach per research):
- **Mock tests with a large question bank** derived from the official JEE/NEET
  curriculum (NTA/NCERT syllabus). Generate/curate questions programmatically
  where possible; store structured (subject/chapter/topic/difficulty/type/answer/
  explanation). Aim for scale (thousands to millions via templated generation +
  curated sets) while keeping correctness verifiable.
- **Targeted practice** for questions/topics the student keeps getting wrong
  (use attempt/review history to drive weak-topic selection).
- **Full testing environment:** difficulty setting, question types (MCQ single,
  multi-correct, integer/numerical, assertion-reason, matrix), timed/untimed,
  exam-pattern modes (JEE Main/Adv, NEET), realistic scoring/negative marking.
- **Concept-clearing exercises** and **memorization exercises** (spaced,
  active-recall, flashcards) for facts/formulas that must be memorized.
- **Visualizations** for concepts/progress (charts, topic heatmaps, mastery).
- **Progress-monitoring "coach"** logic to direct the student toward the most
  optimum strategy (what to study next, based on mastery/weakness/recency).
- **Engagement/anti-distraction:** make studying habit-forming (streaks, goals,
  gentle nudges, progress rewards, focused sessions) - "addictive like
  Instagram but for studying" - while remaining honest and not dark-pattern.
- **Anti-distraction / focus:** leverage existing focus blocker; add soft/hard
  nudges to return to study; never nag deceptively.

Constraints: keep offline-first where feasible; no secrets in repo; respect
Play/Store policies; gate every batch (analyze+test+build) on VM before commit.

## Score-plateau protocol

Rounds 34–49 plateaued (dark 4–6, light 4–7 with context). When a round's
findings all resolve to documented holds, say so plainly instead of
churning. The remaining structural deductions need an **owner decision**
(surface optima vs calm palette) or owner-side infra (panel CI). Do not
move documented optima on critic pressure alone; do not claim progress
the measurements don't support.

**But (owner 2026-12-17): do not idle.** Even when plateaued on critic scores,
keep improving the app (product/engineering) toward the coaching-replacement
vision and keep fixing verifiable issues. Stopping is not allowed.

## New-situation protocol

If a situation has no protocol here (new failure mode, new tool, new owner
instruction): decide from (a) the owner preferences above, (b) the nearest
existing protocol, and (c) measured evidence. Act, then append the new
protocol to this file and log it to Drive before the next round. This file
is the memory — keep it current.
