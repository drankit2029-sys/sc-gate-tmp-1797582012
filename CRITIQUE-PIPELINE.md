# Critique pipeline — blind multi-agent code/UI/user loops (DRAFT)

Status: **DRAFT for owner co-design** (owner requested 2026-12-10, before M3).
Nothing in this pipeline has been launched yet. All subagent spawns use
`opencode/subq-savant-1.4-free` (owner policy, 2026-12-10).

## Purpose

Iteratively critique Study Companion v2 until **every independent scorer
rates > 9.5/10** in their domain — code quality, platform policy compliance,
permission handling, monetization compliance, UI/UX design, UI/UX motion
quality, and real-user usability — with fixes implemented between rounds by
separate implementation agents, and fix-correctness verified by separate
agents again. No agent scores its own work. No scorer knows which round it
is, what was previously criticized, or what was "fixed".

## Non-negotiable anti-bias protocol (the core of this design)

1. **Blind scorers.** Each round, scorer agents are FRESH sessions (never
   follow-ups carrying history). Each receives only:
   - a clean exported snapshot of the tree at that round's commit
     (no `.git` history, no fix logs, no prior scores, no round number),
   - a frozen, identical prompt template per domain (worded once, reused
     verbatim every round; file order shuffled),
   - the domain rubric with 1–10 calibration anchors.
   Scorers must cite file:line evidence for every score. A score > 9
   requires explicit exceptional-justification evidence; unsubstantiated
   generosity is itself a rubric failure the orchestrator flags.
2. **Brutal-honesty calibration anchors (frozen):**
   1–3 broken/unusable · 4–5 works, serious defects · 6–7 competent,
   visible flaws · 8 solid, minor flaws only · 9 excellent, polish-level
   nits only · 9.6–10 exceptional, no defensible deduction found.
   (Pass requires > 9.5, i.e. effectively the 9.6–10 band from every scorer.)
3. **Separate fix-verifiers.** Different agents from the scorers receive
   ONLY the fix list + the new snapshot and verify each fix
   present/correct/regression-free. Verifiers do not score; scorers do
   not see fix lists. Verification ≠ scoring, by construction.
4. **Implementers don't score.** One implementation agent per loop area
   receives all reports for that area and implements. It never sees
   scores beyond the defect list.
5. **Pass rule (owner-set):** ALL independent scorers in ALL active loops
   must give > 9.5. Proposed escalation cap (owner decision D3): after
   N rounds, remaining sub-9.5 items escalate to the owner as an explicit
   list — loops never silently declare pass, and never lower the bar.

## Loop A — Code critique (starts immediately on M0–M2 code)

Blind scorer panel, each scoring 1–10 in-domain with file:line evidence:

| Agent | Domain | Checks (examples, rubric frozen in its prompt) |
|---|---|---|
| Code critic ×2 (independent) | Correctness/architecture | Logic bugs, FSRS/seed/import correctness vs spec, Drift schema/query safety, null/state handling, dead code, test quality (do tests actually assert behaviour?), error paths |
| Android policy agent | Google Play policy | `specialUse` FGS declaration + demo video, `PACKAGE_USAGE_STATS`/`QUERY_ALL_PACKAGES` exposure, target-API treadmill, permissions declarations, data-safety form truthfulness vs actual SDKs in pubspec, 16 KB page alignment, ads/billing declarations if present |
| iOS policy agent | Apple App Review | FamilyControls entitlement path (no code yet — checks claims/copy don't promise unapproved capabilities), privacy manifest/nutrition labels vs SDKs, permission purpose strings planned, ATT if tracking SDKs present |
| Permissions agent | Device-feature permission UX (runtime) | For EVERY permission the app requests (camera, notifications, photos/files, usage access, overlay, exact alarm, battery): asked at point of need (not cold start), rationale before OS dialog, **denial accepted gracefully** (feature degrades, no re-ask loops, no dead-end screens, settings deep-link offered, partial-grant states handled e.g. camera denied but gallery ok, notifications denied → in-app badges), Android 13+ notification runtime flow, Android 14+ media partial-access, iOS purpose strings match usage, web browser permission prompts (getUserMedia) denial states. Denial-path walkthroughs are executed, not just read |
| Monetization agent | Money compliance | **See Decision D1.** Scope on Android+web per owner: Google AdMob + Google Billing integration correctness (consent/UMP, ad placement vs study-loop interruption rules, billing entitlement/restore without accounts, purchase-state corruption, Play families/ads declarations); iOS monetization on standby (no StoreKit now — agent checks only that no iOS billing/ads claims leak in) |

Implementation agent(s) then fix Loop A findings; fix-verifiers verify;
fresh blind panel re-scores. Repeat to > 9.5 all.

**Owner override 2026-12-10 (D1 resolved):** ratified §6 amended —
Google AdMob + Google Billing in scope on Android/web, iOS standby.
Monetization agent verifies against the amended §6: SDK presence and
correct integration, ad placement never interrupting attempt/review/
capture flows, consent handling, Play ads/IAP declarations matching
shipped SDKs, one-time unlock entitlement + restore with no account,
free-core-never-paywall-own-data intact.

## Loop B — UI/UX design critique (activates when real UI exists, M3+)

Why staged: today's `lib/main.dart` is still the Flutter counter template —
critiquing it would score the template, not the product. Loop B starts at
the first real screen (M3 Vault).
Blind design critics ×2 receive: rendered screenshots (phone portrait +
small-phone widths, light/dark), the theme/widget code, no feature
explanations. Score information hierarchy, consistency, typographic
scale, spacing rhythm, touch targets, empty/error/loading states,
accessibility (contrast, semantics, 48dp targets), category-appropriate
feel for a tired student at night. > 9.5 all required.

## Loop C — UI/UX motion & interaction test (whole-video, no mechanical gates)

Explicitly **banned criteria** (owner-directed): no pixel-presence
thresholds ("bottom half has pixels ⇒ pass"), no animation-scale-0
frame-picking, no first/middle/last frame sampling as a pass rule.

Protocol instead:
- Real app on emulator (VM, `resmgr` lease) or phone VD via `resmgr`;
  animation scales at **1.0 (device default, never zeroed)**.
- Full **screen-recorded videos** of scripted journeys: cold start,
  tab/page switching, modal/bottom-sheet open+close, dialog flows,
  theme change (light↔dark, incl. mid-transition), list scroll +
  item dismissal, keyboard open/close, snackbar/toast appearance,
  button press→navigation, loading→content transitions.
- Blind motion critic agents receive the videos (dense frame sequences /
  contact sheets at fine temporal sampling + playback-rate notes) and give
  honest qualitative analysis: easing continuity, jank/hitches, overshoot,
  element coherence across transitions (shared-element continuity vs
  pop-in), modal physics, theme-change smoothness, perceived responsiveness.
  Every animation the app ships — even the smallest — is in scope; the
  critic lists animations it could NOT verify as deductions, not passes.
- Output: defect list per journey/animation with timestamps → implementer
  → re-record → fresh blind critic. > 9.5 all required.

## Loop D — User-role field testing (no-instruction agents)

Autonomous agents receive ONLY a persona + a goal in character, never
feature instructions or UI explanations. Examples (final list owner-tunable):
- NEET dropper, 6 months to exam, hostel, low-end Android, phone is her
  study device — goal: "prepare for tonight's mock analysis"
- Class-11 JEE student, first week — goal: "start tracking what I keep getting wrong"
- Coaching teacher/mentor — goal: "see what my students keep getting wrong across tests"
- Parent (observer persona) — goal: "understand if the phone-blocking is real"

Execution: agent drives the real app (emulator/phone VD via `resmgr`,
`adb input` + screenshots/uiautomator-as-eyes, or the served web build),
thinks aloud in a transcript, must complete its goal unaided, and reports:
where it got stuck, what it tapped wrongly, what it never found, what
delighted it, verbatim confusions. Transcripts go to triage → design/code
fixes → Loop B/C re-test. Persona agents never receive the feature spec.

## Parallel execution (GitHub Actions worker matrix, added 2026-12-10)

Infra: temporary public repo `drankit2029-sys/study-companion-ci-temp`
(owner-authorised; delete after the loop), workflow `Workers`
(`workflow_dispatch` only), matrix up to **20 simultaneous jobs**, each on
its own GitHub-hosted runner. Worker model: `opencode/muse-ember-1.1-free`
(owner-chosen; `opencode/subq-savant-1.4-free` acceptable where muse limits
bind). Repo secret `OPENCODE_API_KEY` must be added by the owner once.

**Parallelism must multiply scrutiny, never dilute it.** Rules:

1. Duplicate scorers per domain (e.g. 3 per domain = 18 shards) instead of
   one. Each duplicate gets the SAME frozen rubric and the same snapshot
   commit, but a different mandated lens line (e.g. data-loss, security,
   UX-friction) so coverage grows without the bar moving.
2. **Aggregation is strict**: a domain/loop passes only if EVERY scorer
   > 9.5. No median, no mean, no dropping the lowest. Median is reported
   for information only.
3. **Quorum = all shards.** Every dispatched shard must produce a valid
   `SCORE: n/10` report. A failed/crashed/empty shard makes the round
   INVALID (not "mostly passed"); its job log is evidence and it is re-run
   as a fresh session.
4. Retries are allowed ONLY for infrastructure failure (runner/network/CLI),
   never for a low score. A retried shard never sees its previous output.
5. Shards are isolated runners with no shared state or cross-talk; each
   prompt pins the exact snapshot commit SHA so no shard scores a
   different tree.
6. A shard agent that refuses, hedges without a score, or fabricates
   evidence is a FAIL for that shard, not a skip.
7. Model mix per round is recorded in the orchestrator log (same bar
   applies regardless of which worker model produced a score).

## Round protocol (all loops)

1. Freeze snapshot (clean export, no history) at a commit.
2. Fresh blind scorers (SubQ Savant Free, identical frozen prompts).
3. Collect scores + defect lists; publish nothing to scorers.
4. Implementation agent(s) fix per loop area.
5. Separate fix-verifiers check each claimed fix in the new snapshot.
6. New snapshot → back to 1 with FRESH scorers who cannot know it's a
   re-score. Until: every scorer > 9.5, or round cap → owner escalation
   list with per-agent scores and remaining defects (D3).

## Tooling (existing fleet assets, no new infra)

- Builds/tests: VM only (`kinetix3d` ssh, project clone ~/sc-work).
- Emulator/phone: `~/bin/resmgr` leases (VD-only phone rules, scales 1.0).
- Video: `adb shell screenrecord` (VD display) or scrcpy capture → frames.
- Web check path: existing `python3 -m http.server` on this laptop's
  Tailscale IP for web builds (proven in M0).

## Locked owner decisions (2026-12-10)

- **D1 Monetization:** OVERRIDE — AdMob + Google Billing on Android/web,
  iOS standby. `FEATURE_SET.md` §6 amended accordingly (free-core
  protections stand).
- **D2 Staging:** Loop A starts now on M0–M2 code; Loops B/C/D activate
  at M3's first real screen.
- **D3 Rounds:** NO CAP — loops repeat until every scorer > 9.5.
  (Unresolved items are reported to the owner each round in the
  orchestrator summary, but no round declares pass early.)
