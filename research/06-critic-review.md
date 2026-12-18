# 06 — Stage-3 adversarial critic review: 08-synthesis-draft.md

**Role:** Independent Stage-3 critic. I did not write the synthesis.
**Date:** 2026-12-10 (live re-fetches this session; see §2 method).
**Inputs read in full:** `08-synthesis-draft.md`, `PIPELINE.md`, `PLAN.md`,
`research/01-competitor-market.md`, `02-exam-syllabus-reality.md`,
`03-student-pain-points.md`, `04-platform-feasibility.md`,
`05-pricing-monetization.md`.

## Verdict: FAIL

**Rubric weighted score: 2.6 / 5. FAIL on both PIPELINE.md gates**
(avg < 4 **and** two lines < 3: Market fit, Differentiation).

| Line (PIPELINE.md:108-116) | Weight | Score /5 | Weighted |
|---|---|---|---|
| Evidence quality | 30% | **3** | 0.9 |
| Market fit | 25% | **2** | 0.5 |
| Feasibility | 20% | **3** | 0.6 |
| Differentiation | 15% | **2** | 0.3 |
| Constraint fit | 10% | **3** | 0.3 |
| **Weighted total** | 100% | — | **2.6 — FAIL (need avg ≥4 and every line ≥3)** |

Counts: **required fixes = 13** (§7). Every fix is a text/scope correction
actionable in one synthesis revision round — no new build, no new research
commission required to close them, except where a fix explicitly demands a
named owner decision instead of synthesis inventing an answer.

What the draft gets right (so the fixes are not misread as a rewrite order):
deleting "174" and the "6 stages as exam fact" claim (02§0/§3.3); FSRS-5 →
FSRS-6 scheduler-only direction (04§7/§10.1, live-verified §2 below); dual-mode
OMR/CBT as a *concept* with a config flag (02§6.3); splitting blocker/widgets
by platform instead of promising uniformity (04§3/§5); cutting bundled formula
content (01§6 graveyard); the never-premium list for the student's own data
(05§5, 03§6.7); and disciplined THIN-labelling. The draft fails not because it
is uncited — it is well cited — but because it **still ships THIN-demand
features as the MVP core, descopes the one evidenced wedge (cross-mock import)
while claiming it, makes four-platform release the v1.0 train for a solo
team with an unsolved distribution burden, and leaves approval-gated platform
promises worded more uniformly than 04 allows.**

---

## 1. Rubric scoring — justification per line

### 1.1 Evidence quality — 3/5 (30%)

*For 3, not 4:* Citation traceability is the draft's strength — §1 table rows
carry report-§ + verbatim URL, conflicts are surfaced up front (§0), and
THIN is used honestly (standalone Vault, FSRS-UG, blocker prevalence, A3
topper bodies, iOS-India share, R1–R10). Live spot-check (§2) supports most
load-bearing claims. *Against 4:* at least three load-bearing overstatements
(ids in §2: MDN Safari simplification, "flipping requires only the bulletin"
for NEET-CBT, Testbook price-anchor relevance for a NEET tool against
01§2.2's own correction), one UNFETCHABLE demand number (YouTube view count),
and the zero-Reddit / headline-only-topper / inferred-ExamSide base (03 App.A,
02§5, 02§4.2) means the *product-demand* claims behind the MVP core are
THIN by the draft's own labels. Evidence is good enough to justify a
revised draft; it is not good enough to justify shipping the current MVP
sequencing as evidenced.

### 1.2 Market fit — 2/5 (25%) — FAIL LINE (<3)

Fails the PIPELINE test ("features nobody demonstrably wants; top evidenced
pain points unaddressed") on both prongs:

- **Nobody demonstrably wants the standalone forms.** Mistake Vault as a
  standalone product: Mistake Notebook **100+** / MistakeVault **1+** Play
  downloads (01§5, live-verified 100+ §2), vs the job proven only *inside*
  ALLEN (1Cr+, "Improvement Booklets built from your mistakes", live-verified).
  Draft Conflict 1 concedes this, then §4 still makes Vault the home-screen
  core loop with no validation gate before FSRS/OMR/blocker are built on it.
- **FSRS for UG aspirants:** draft Conflict 2 + 03§1.7 (YouTube Anki demand
  overwhelmingly NEET-PG/MBBS; UG system = paper mistake copy + timed mocks,
  also 02§5) — yet M1 (FSRS engine) precedes M3 (Vault capture) in §4, i.e.
  the THIN-demand engine is built before the evidenced job loop.
- **Top pains unaddressed or descoped in practice:** reliability/resume is
  the #1 churn driver in 03's sample (8–9/30 reviews; 03§4.1) but §4 has no
  perf/size/resume gate (Fix 9); burst-mode/question-selection training
  (03§6.4, Allen prescription) has no named drill in §4 (Fix 10); the
  cross-mock student-owned layer — the actual evidenced gap in 03§1.3/§3.6 —
  is accepted in §2-A2 then descoped to "counts from A1 data only" in its
  own scope column (Fix 8).

### 1.3 Feasibility — 3/5 (20%)

*Passes the floor because the draft does not depend on impossible
capabilities:* web/desktop hard blocking correctly ❌, iOS shields demoted
to fast-follow, desktop camera deferred, widgets deferred (04§3–§5).
*Held at 3 by residual uniform/approval-gated wording:* desktop crop UI
implied by "pure-Dart processing" when `image_cropper` is Android/iOS/web
only and `image` is a processing library, not a crop UI (Fix 2); web capture
blob→bytes path unstated (Fix 2); "identical everywhere" blocker mechanic
wording (Fix 4); iOS entitlement "file at M1" artefact undefined against
Apple's "reviews your app" (Fix 5); Rows 5–6 "platform-uniform" vs Drift-web
eviction (Fix 3); Row 7 vs M8 Windows-reminders inconsistency (Fix 4);
PLAN buildability (Linux VM builds only Android/web/Linux; iOS/macOS/Windows
need CI runners, PLAN.md:19-22) has no CI milestone in §4 (Fix 12).

### 1.4 Differentiation — 2/5 (15%) — FAIL LINE (<3)

The stated wedge — causally-classified, student-owned, cross-mock mistake
log on-device, syllabus-structured — is real *as written in §2-A1/A2*.
As *scoped for MVP* it collapses to the Mistake Notebook feature list
(live Play text: photo capture, error-type tags silly/concept/calculation/
time, spaced resurfacing, "mastered after 3 correct in a row") — a 100+-
download micro-entrant, not a wedge against ALLEN's booklet inside its silo.
FSRS alone is already cloned in-market (01§1.5: Repeto "uses proven spaced
repetition (FSRS)", StudyDaily "FSRS-6 … No account needed", iTunes IN
Dec 2026); blocker+timer is a commodity field (01§3.2 dozens of clones;
StudyLock earn-back itself 5K+). Draft §2-A2's cross-silo import is the
only evidenced differentiator vs both, and Fix 8/§2-A2 descope removes it
from v1.0. Differentiation therefore rests on taxonomy labels A/R/W/S/T —
a coaching blog's prescription (live-verified Allen text), copyable in a
week — plus privacy branding whose scaled precedents are one sec (10L+,
01§3.2) and nonprofit Khan, neither replicable solo (01§2.2, draft R8).

### 1.5 Constraint fit — 3/5 (10%)

The draft *does* challenge the constraints (PIPELINE.md:5-7; draft §3
reconciliation with 01 and 03 is the best section in the draft): no-ads
supported for a focus tool, no-account as friction-reduction with local
export as middle path, "no billing at all" rejected (03§5; 05§5 one-time
unlock). Held at 3 because: v1.0 ships purchase **disabled** (§3, M2), i.e.
fully-free-forever in practice until retention is proven, with no owner
subsidy/maintenance decision for the annual target-API treadmill
(05§4; live §2: Android 16/API 36 from 31 Aug 2026) as 05§5 demands;
the premium line is vague at exactly the boundary users churn over
("advanced analytics beyond basic counts", schedules as premium without
free-tier parity states — Fix 11); parent-mediated purchase and
shared-device reality (01§8b, 03§3.4) are forfeited without an owner
decision gate (Fix 13).

---

## 2. Citation spot-check (Stage-3: independent live re-fetch)

**Method (2026-12-10, this session):** direct `curl` from laptop (no VM tier
needed — every URL below returned content direct; Apple via its `.json`
documentation rendition because the HTML page is a JS shell). PDFs fetched
and text-extracted with `pdftotext` (`/tmp/opencode/critic/`). 10 checks;
verdicts are SUPPORTS / OVERSTATES / CONTRADICTS / UNFETCHABLE(code) against
what the *draft* claims, not against the intermediate report.

| # | Draft claim (section) | Source fetched live | Verdict | What the source actually says |
|---|---|---|---|---|
| 1 | NEET 180 compulsory / 720 / +4/−1/0, pen-&-paper 2025 (Row 4, §1c) | NTA NEET(UG)-2025 bulletin PDF (02 `[N25]` URL, HTTP 200, 7.3 MB) | **SUPPORTS** | §3.2: "180 compulsory questions … in 180 minutes", table Total 180/720, "+4 / −1 / 0", dropped/multi-correct rules (i)–(iii); §3.3: "single exam in PEN and PAPER mode". Exact. |
| 2 | JEE 75Q/300, Section B numeric via virtual keypad, +4/−1 **both** sections (Row 4, §1c) | NTA JEE(Main)-2027 bulletin PDF (02 `[J27]` URL, HTTP 200, 6.6 MB) | **SUPPORTS** | §2.4 table 60+15=75/300; "negative marking … in Section A and Section B"; integer via "on-screen virtual numeric keypad"; §2.4.2: Section B correct +4, incorrect −1, dropped +4 to all appeared. Exact — the anti-assumption in §1c is correct. |
| 3 | Seed = 106 (28+19+32+27), NEET 79 / JEE 74; "174" deleted (Row 5, §1b) | CBSE SrSec 2025–26 PDFs: Physics/Chemistry/Biology/Maths (HTTP 200 each) | **SUPPORTS** (count) | Physics XI Ch.1–14 + XII Ch.1–14 = 28; Chemistry XI Units 1–9 + XII Units 1–10 = 19; Biology XI Ch.1–19 + XII Ch.1–13 = 32 (all verbatim in extracted text); Maths course structure enumerates the XI/XII topic lists in 02 App.A (14+13=27). *Caveat (Fix 7):* draft label "subject-chapters" overstates uniform granularity — these are chapters (Phy/Bio), units (Chem), topics (Maths). |
| 4 | FSRS-6 = 21-param current default; FSRS-5 = 19 superseded; FSRS-7 = 34-param dual-stability iterative (Row 2, §1a) | awesome-fsrs wiki "The Algorithm" (HTTP 200) + py-fsrs repo | **SUPPORTS** | Wiki: FSRS-6 "uses 21 parameters", defaults `[0.212, 1.2931, …, 0.1542]` — identical to py-fsrs defaults fetched; FSRS-5 "uses 19 parameters"; FSRS-7 "uses 34 parameters", dual `S_long/S_short`, fractional intervals solved iteratively. Anki-default-for-7 still unstated (draft correctly does not claim it). |
| 5 | iOS shields iff Apple approves distribution entitlement; Account Holder must request **before** distribution; Apple reviews the app (Row 3, §1d, M1) | Apple FamilyControls entitlement article, `.json` rendition (HTTP 200) | **SUPPORTS** (claim) — **draft's M1 inference OVERSTATES** (see Fix 5) | Live text: "Before you distribute an app that uses Family Controls, your Apple Developer Account Holder must request permission… Apple reviews your app, and if it's approved, adds the entitlement." No SLA anywhere in the article. |
| 6 | "Safari deletes script-written data after 7 days' non-interaction"; eviction all-or-nothing per origin (Row 8, §1d) | MDN Storage quotas & eviction criteria (HTTP 200) | **OVERSTATES** | All-or-nothing: exact ("all of its data, not parts of it, is deleted at the same time"). Proactive Safari eviction is **conditional**: "when cross-site tracking prevention is turned on. If an origin has no user interaction, such as click or tap, **in the last seven days of browser use**, its data created from script will be deleted." Draft drops both conditions. |
| 7 | A/R/W/S/T taxonomy + recoverable-marks sum; burst mode (A1, A3) | ALLEN News Dec-2026 mock-score article (HTTP 200) | **SUPPORTS** | Verbatim: "label each one … A for Approach…, R for Retention (forgot a known formula), W for Weak Subject…, S for Silly Mistake…, T for Time Management"; "realistically recoverable marks under each letter"; separate Timed "Burst Mode" section: 10–12 unseen questions, strict 30-min timer, zero phone. |
| 8 | Play scale: Forest 5Cr+ + NEET/JEE copy; Mistake Notebook 100+; ALLEN 1Cr+ "Improvement Booklets built from your mistakes" (Rows 1/3, Conflict 1) | Play IN detail pages for `cc.forestapp`, `com.wallex.yanlisdefterim`, `digital.allen.study` (HTTP 200) | **SUPPORTS** | Forest: "5Cr+ Downloads", Contains ads + IAP, "Crack UPSC, JEE & NEET with the ultimate Pomodoro…". Mistake Notebook: "100+ Downloads", "No account needed – your questions and photos are never sent to us". ALLEN: "1Cr+ Downloads", "Improvement Booklets built from your mistakes". All exact as drafted. |
| 9 | NEET-2027: config ships both modes; "flipping requires only the bulletin" (§1c); no 2027 bulletin at access (Conflict 3, R3) | Aakash NEET-2027-CBT blog (02 `[AA-CBT]`, HTTP 200) | **OVERSTATES** | Blog concedes verbatim: "The detailed NEET 2027 exam pattern, including the final number of questions, duration, question structure and other exam-day instructions, **will be confirmed through the NTA's information for NEET UG 2027**. The current NTA website continues to list the NEET UG 2026 bulletin as the latest." A pattern with unknown Q-count/duration/structure cannot be "flipped" in by config alone if it must first be built. |
| 10 | YouTube mistake-copy demand "26,000 views" (Row 1, 03§1.3) | `youtube.com/watch?v=SLBF--zbBOo` via curl (HTTP 200) | **UNFETCHABLE(200 JS-shell)** for the count | Static HTML yields only the title/meta ("How to Make a Mistake Copy for NEET…") — no view count in fetched markup. Title supports the pain's existence; **26,000 is unverifiable by direct fetch this session** and must not be quoted in final copy as a fetched-live number without the 03 shell-parse provenance stated. Same caveat applies to the 231K blocker video count (Row 3). |

**Additional live fetches this session (all SUPPORT the draft's use of them;
recorded here so the table's 10 are not cherry-picked):** `fsrs_dart`
pub.dev — platforms Android/iOS/Linux/macOS/Windows (**no web**), FFI to
Rust fsrs-rs, FSRS-7+6, version 0.3.0; its "306 downloads" is pub.dev's
*past-30-days* metric (title attribute), not lifetime — draft §1a should say
so. Official `fsrs` 2.0.1 pub.dev — all platforms incl. web, 21-param
defaults `[0.2172, 1.1771, …]` differing from wiki/py-fsrs (draft §1a
correctly flags). `camera` (Android/iOS/web only), `image_picker` ("By
default, ImageSource.camera is not supported" on desktop), `image_cropper`
(Android/iOS/web only) — all support Fix 2. `home_widget` (Android/iOS
only, native code required), `flutter_local_notifications`,
`screen_time_kit` (26 downloads, 0 likes, unverified publisher;
`getAppUsage()` throws until a hand-built DeviceActivityReportExtension +
App Group exists) — support §1 Rows 3/7. Drift web docs (`chosenImplementation`,
COOP/COEP, `unsafeIndexedDb` not multi-tab safe, WAL unsupported) — support
Row 8. Android FGS-types page (`specialUse`, `MissingForegroundServiceTypeException`)
— supports Row 3. Play target-API page — "Starting August 31 2026: New apps
and app updates must target Android 16 (API level 36) or higher" — supports
05§4 treadmill. Freedom pricing (redirects to `/premium`): Free $0 incl.
blocking + multi-device sync + unlimited devices; Premium $3.33/mo billed
yearly / $8.99/mo adds Scheduling, Recurring, Locked Mode, Unlimited
Sessions (2h+); Forever $199 → $99.50 — supports §3's premium-candidate
examples but see Fix 11 on free-tier parity. Testbook `/pass`: ₹799
(₹1,199 struck, −33%), valid 365 days, govt-exam-led catalogue — supports
the price *figure*, not its relevance as a NEET-tool anchor (Fix 11).
one-sec.app: "we don't sell or analyze your data… Essentials are free" —
supports draft §3 privacy-brand citation verbatim.

**No CONTRADICTS verdicts** — the official-source spine (NTA bulletins, CBSE
lists, Apple entitlement, FSRS wiki) is accurate. The failures are
overstatement-by-simplification (rows 6, 9) and inferences the sources do
not carry (rows 5→M1, 9→§1c), which is precisely what Stage 3 exists to cut.

---

## 3. Contradictions *within* Stage-1 evidence the draft glossed

The draft's §0 "Conflicts surfaced up front" is good-faith but incomplete.
Adjudication of each mandated contradiction, plus three more the draft
missed. "Glossed" = surfaced in prose, then ignored in §4 sequencing/scope.

**3.1 01 "accounts/sync/ads are the scaled norm" vs offline niche.**
01§7 verdict: no-account "forfeits cross-device sync — the single most-praised
mechanic in scaled apps"; export/import *must* substitute or users churn.
01 Exec.2 + §5/§6: every no-account/no-ads micro-entrant is ≤100–5,000
downloads. Draft §3 accepts this ("distribution burden explicitly not
claimed solved", R8) — then §4 still plans a four-platform v1.0 train.
Accepted-in-prose, ignored-in-scope. If distribution is the burden of proof
(01§7 net), the evidenced ship order is *discovery test first, platform
spread second*. Fix 12.

**3.2 02 contested NEET-2027 CBT.** Draft Conflict 3 retains both versions —
correct — but §1c then resolves it by assertion ("flipping requires only
the bulletin", spot-check row 9: OVERSTATES). 02§6.3's actual design
rule is "both modes must exist; mode-of-record is a config flag" — i.e.
*build* NEET-CBT (palette, mark-for-review, timer) as a real mode, not
"JEE mode exists, therefore NEET-CBT exists". JEE CBT (75Q, numeric Section B,
mouse keypad) shares almost nothing with a hypothetical 180Q NEET CBT whose
pattern Aakash itself says is unconfirmed. Fix 1.

**3.3 04 iOS entitlement lead time.** Draft surfaces it well (§1d, R6) and
moves filing to M1-parallel. Gloss: "parallel admin task" presumes filing
is paperwork. Live Apple text (row 5): Apple **reviews your app**. At M1
the draft app is a pure-Dart core with no FamilyControls extensions, no
App Group, no CI macOS build (PLAN: iOS unbuildable on the Linux VM) —
there is no artefact matching the entitlement's purpose to review.
Early filing may therefore be invalid/premature, not lead-time-absorbing.
The honest M1 task is a *readiness spike* (what artefact, which extension
targets, which runner builds them), with filing dated by that spike's
output. Fix 5.

**3.4 05 monetization verdict vs 03 user voice.** Draft §3's reconciliation
is mostly sound, but two glosses remain. (a) 03§5/§2: Forest & Quizlet
sustain 5Cr+ *with* ads; ads anger is only 3–4 of 30 sampled reviews vs
paywall-after-habit 8 and reliability 8–9 (03§2.2 tally). Draft elevates
no-ads from "supported" to product-ground rejection (defensible for a
focus tool — ads inside attempts are the evidenced trigger) but never
prices the foregone funding: v1.0 purchase-disabled + no ads + target-API
treadmill (API 36, 31 Aug 2026) = unfunded maintenance, which 05§5 says is
honest *only* as an explicitly subsidised project. Draft never names the
subsidy decision. (b) 05§5 "enable purchase after retention proven" vs
03§4.2 (paywall-after-habit = bait-and-switch churn): draft promises
"v1.0 users are never retro-paywalled" (§3) with no mechanism — if an
extra ships free in v1.0 and premium in v1.1 fast-follow, the promise
breaks by construction. Needs a grandfather rule, not a promise. Fix 11.

**3.5 (missed by draft) 01§8b "a v1 without a question corpus (or import
path) is a shell" vs §2/§4 cutting all content.** Draft rejects PYQ banks
(copyright/cost — correct for solo) and formula content (01§6 — correct),
then ships M5 dual-mode OMR with **no question source at all** (§4 M5 lists
patterns/timer/grading, never where questions/keys come from). A timed-mock
engine with no papers is the shell 01 warns about. Fix 8.

**3.6 (missed) 04 FSRS-7-is-now-the-wiki-headline vs §1a FSRS-6 lock-in.**
04§7 (Dec 2026 access) already found FSRS-7 newest-documented with
Anki-default unverified; live wiki now leads with FSRS-7 (34-param, joint
optimisation, fractional intervals) and live `fsrs_dart` ships FSRS-7+6.
PLAN's FSRS-5 was superseded the same way. Draft §1a preserves only
17/19-param *reading* — no 34-param reading path, no per-card version field
in M2 schema. Risk of building on the version being superseded *during*
v1 development is stated nowhere. Fix 6.

**3.7 (missed) 03§4.1 reliability is churn-#1 vs draft treating offline as
assumption.** Helpful-weighted, the sample's top complaint is core-loop
breakage (Aakash black-screen 5,108 helpful; 8–9/30 reviews), not missing
features. 03§3.2: ~509M active 4G-only devices (derived subtraction,
labelled), design/test for 4GB-class. Draft §4 gates are builds + unit
tests only — no size/perf/resume/low-end gate, so the #1 evidenced churn
driver has no shipped defence beyond the word "offline-first". Fix 9.

---

## 4. Platform impossibilities / approval-gated promises still worded uniformly

| Draft wording (location) | 04 reality (live-rechecked where §2) | Required honesty |
|---|---|---|
| Desktop Vault: "import-first … pure-Dart `image` processing" (§1d); M3 capture list (Row 1) | `camera` Android/iOS/web only; `image_picker` desktop = file_selector wrapper, `ImageSource.camera` unsupported by default; `image_cropper` Android/iOS/web only; `image` pkg processes pixels but ships no crop-selection UI (04§2) | Desktop MVP = import/view/tag. Crop on desktop is a *new UI build*, not a plugin flag. Either scope a pure-Dart crop UI milestone or defer desktop crop explicitly (Fix 2). |
| Web Vault: "getUserMedia capture ⚠️ + rectangular crop, HTTPS required" (Row 1, M3) | `camera_web`: blob-URL result, `Image.file` (dart:io) throws on web, no exposure/focus/frame-streaming (04§2) | M3 must name the blob→bytes→storage path and a real-browser capture test as exit criteria; `flutter build web` green (M0 gate) proves none of it (Fix 2). |
| Blocker mechanic "identical everywhere" (Row 3, M7a) | Enforcement is not identical anywhere: Android overlay+FGS workaround, iOS entitlement-gated shields with picker tokens (not bundle IDs), desktop nudge-while-running, web nothing (04§3) | Per-platform enforcement table + banned-claims list for store copy (Fix 4). "Identical" may describe only the in-app timer ≥ due-cards logic. |
| Reminders Row 7 "Windows toasts, no repeating" vs M8 "desktop/web = in-app badges only" | Windows: toasts work, no repeating, `cancel`/`getActiveNotifications` no-op unless packaged (MSIX identity) (04§4); Linux: display-only, no scheduler; web: no scheduled notifications (04§4) | Reconcile: either Windows one-time scheduled toasts ship (costing MSIX packaging in M8) or badges-only and Row 7 corrected. Android exact alarms: `USE_EXACT_ALARM` is alarm/calendar-core-only; a study app takes the `SCHEDULE_EXACT_ALARM` settings trip (04§3.1) — M8 "scheduled notifications on Android" must state delivered timing for non-granting users (Fix 4). |
| Rows 5–6 "Platform-uniform" (syllabus seed, formula import) | Uniformity ends at Drift-web: backend picked at runtime (OPFS→IndexedDB→in-memory), COOP/COEP needed for full support, `unsafeIndexedDb` unsafe multi-tab, Safari proactive eviction (04§1, live §2 rows 6 + Drift docs) | Seed *data* is uniform; *progress/import persistence* on web is ⚠️. Rows must carry the web caveat or web users lose checklist progress silently (Fix 3). |
| iOS hard shields as fast-follow deliverable (Row 3, §4 table) | ≥3 hand-built extension targets (DeviceActivityMonitor/Report, ShieldAction/Configuration) + App Group; `screen_time_kit` (26 downloads, live) is a thin wrapper over code the developer must still write; distribution needs Apple's approved entitlement (04§3.2) | Fast-follow entry must enumerate extension targets + picker-token UX (user picks apps/categories in Apple's picker; app never sees bundle IDs — cannot pre-block "Instagram") + macOS CI build. Currently §4 fast-follow row says only "FamilyControls extensions" (Fix 5). |
| M8 single milestone: signed Android + web deploy (COOP/COEP+SW) + desktop CI packaging | PLAN: iOS/macOS/Windows unbuildable on Linux VM, CI runners "when release time comes" (PLAN:19-22); 04§8 per-OS packaging (MSIX identity, macOS sandbox entitlements, Linux formats) | M8 as written is three release trains wearing one milestone number, with no runner setup, signing, or QA dates. Tier the release (Fix 12). |

No draft claim promises web/desktop *hard blocking* — credit where due.
The uniform-promise residue is in crop, persistence, reminders, and
"identical" mechanics wording, plus approval-gated items (Play
`specialUse` + demo video, Apple entitlement) presented as scheduleable
admin tasks rather than external reviews with unknown timelines and
rejection paths (04§3.1/§3.2, draft R6 concedes timeline-unknown but §4
still schedules around them as if known).

---

## 5. Solo-team scope: can one person ship this MVP cut across Android+iOS+desktop+web?

**No — not as one v1.0 release train.** Draft §4 intro claims
"sized for a solo/small team" (§4:153) but contains zero calendar
estimates, zero LOC, and §2 scope sizes defined circularly ("M ≈ 1
milestone", §2:103) across nine milestones M0–M8 plus A1–A6 additions,
dual-mode OMR, blocker split, entitlement flag, and web-honesty UI.
The three biggest scope risks, with report numbers/dates:

**Risk 1 — Approval-gated native blocker across two OSes + unbuildable
targets (highest schedule risk).** iOS: hand-built Swift extensions
(≥3 targets + App Group, 04§3.2) over a 26-download/0-like plugin
(live-verified); Apple reviews the app before granting the distribution
entitlement, **no SLA stated** (live Apple JSON). Android: FGS
`specialUse` declaration + demo video + justification reviewed in Play
Console (04§3.1); Android 15's 6h/24h cap applies to dataSync/
mediaProcessing types (specialUse uncapped in docs but reviewer-judged);
exact alarms gated; OEM battery killers (Xiaomi/Huawei named, 04§4)
silently break firing. Buildability: PLAN.md:19-22 — VM (Linux) builds
Android/web/Linux only; iOS/macOS/**Windows packaging** need macOS/
Windows CI runners that appear nowhere as a milestone, date, or cost.
One person must therefore acquire/run two CI platforms, write Kotlin
(UsageEvents polling channel — `app_usage` daily granularity alone is
"insufficient for real-time blocking", 04§3.1) *and* Swift extensions,
and wait on two external reviewers with unknown timelines. Draft moves
iOS ships to fast-follow (good) but leaves the Android blocker as the
M7a MVP gate and the M1 filing as if it absorbs Apple's timeline (it
does not, §3.3). **Numbers:** 26 downloads; 3+ extension targets;
2 external reviews; 0 days of stated SLA; API-36 target deadline
31 Aug 2026 (live) ticking throughout.

**Risk 2 — Four-platform surface in one train (highest total-work risk).**
04's matrix (§0) spans, for v1.0: DB web backends ×5 tiers with
COOP/COEP + multi-tab caveats (04§1); camera ❌ desktop (3 custom native
delegates deferred, correctly) but crop UI ❌ desktop and ⚠️ web
blob-path unstated (§4 above); notifications: iOS 64-pending cap
(rolling-window rescheduler unscoped in M8), Android exact-alarm settings
trip, Windows no-repeating/MSIX, Linux no-scheduler, web none (04§4);
background work: WorkManager has **no Windows platform**, Linux systemd
experimental, web Periodic Sync experimental/Chromium-PWA-only (04§4);
widgets deferred (correctly — two native UIs, 04§5). PLAN M0 gate proves
only debug-APK + web builds on the VM. M8 then packs signed Android
release + web deploy + desktop CI packaging (3 OSes) into the final
milestone. For one person this is not a milestone, it is three release
trains + a QA matrix (Android OEMs × iOS × Win/macOS/Linux × browsers)
with no dates. **Numbers:** 6 platform targets (Android/iOS/Windows/
macOS/Linux/web) × (camera+crop+DB+notifications+files+blocker) matrix
in 04§0; 0 calendar estimates in draft §4.

**Risk 3 — Dual-mode OMR/CBT in M5 with no question source (highest
product-completeness risk).** M5 as scoped (§4:160) = NEET bubbling
180Q **and** JEE CBT 75Q (60 MCQ + 15 mouse-keypad numeric, live §2
row 2) **and** custom patterns **and** timer/per-question time **and**
dropped-question grading (both exams, live-verified) **and**
wrong→Vault cause prompt **and** post-attempt guessed-correct review
(A3) — two attempt engines plus review UX in one milestone, where PLAN's
original M5 was one OMR mode. Underneath: no corpus/import milestone
(§3.5), so the engines grade papers the app cannot supply. On top:
NEET-2027 mode is unnotified with pattern (Q-count/duration/structure)
explicitly TBC (live Aakash, §2 row 9) — a compulsory-CBT bulletin
landing mid-development converts "fast-follow palette parity" into
unscoped rework of the larger (180Q) engine. **Numbers:** 180 + 75
questions per full paper; 15 numeric-entry items with −1 (the skill
bubbling-only simulators don't rehearse, 02§2.2); 2 official sittings'
worth of NEET-2026 divergence already documented (195-min window,
02§6.2 → A4).

*Mitigations already in draft (credit):* iOS shields/widgets/perspective
warp/desktop camera correctly off the v1.0 critical path; import-not-
content for formulas; FSRS scheduler-only (no optimizer). These cut the
worst of 04§10 — but they do not tier Android/iOS/desktop/web release,
date the CI runners, or supply OMR questions. Fix 12 demands the tiering.

---

## 6. Missing evidenced needs (in 01–05, ignored or glossed by the draft)

1. **Burst-mode & question-selection training** — 03§6.4 ("timed bursts,
   2-minute bail-out prompts, bubbling-care checks"); Allen live text:
   10–12 unseen Qs / 30 min / zero phone, bail after 2–3 min stall.
   Draft A3/M5 deliver generic timer + per-Q time, no drill. → Fix 10.
2. **External-mock import as a workflow** — 03§1.3 (cross-mock student-
   owned log is "the evidenced gap"), 03§3.6 (companion operates *inside*
   incumbent systems; "import-by-photo/CSV/manual-quick-log matters"),
   01§8b (no corpus-or-import = shell). Draft A2 claims it, scopes it
   away. → Fix 8.
3. **Reliability defence: low-end perf, size, resume-after-kill** —
   03§4.1 churn-#1; 03§3.2 4GB-class testing implication + 509M
   4G-only derived figure; 03§4.6 <30s capture inference. Draft: no gate.
   → Fix 9.
4. **Shared-device reality** — 03§3.4: women = 58% of *rural* shared-device
   users (IAMAI-Kantar; aspirant % explicitly not claimed); 01§8a.4:
   parents' phones/shared devices. Draft never addresses: Vault photos +
   due-mistake home screen + blocker + notification text on a *shared/
   parent* device; consent for blocking on a parent's phone. → Fix 13.
5. **Bilingual-lite** — 03§3.5 design read: bilingual glossaries (English
   term + Indic explanation) fit better than full regional content.
   Draft §2 rejects the *programme* (correct) and ships nothing, not even
   a scoped fast-follow glossary for taxonomy/chapter titles. → Fix 13.
6. **No-account recovery beyond backup files** — 03§4.3/§4.5: entitlement/
   login loss churn (Forest 279 helpful); self-serve recovery must work
   "flawlessly" or support-vacuum churn follows. Draft covers data
   export; entitlement restore-on-reinstall/new-device and reset UX have
   no milestone (§3 asserts "survives reinstall per store receipt"). → Fix 11.
7. **JEE percentile comparability warning** — 02§4.1 (merit by percentile
   NTA scores, raw-only "misleads"), 02§6.4 ("at least raw-vs-cohort
   framing"). Draft §2 rejects percentile prediction (correct offline)
   but ships raw-only M5 results with the session label buried in A4
   metadata, no user-facing disclaimer. → Fix 13.

Explicit non-findings the draft correctly does *not* build on (credit):
Reddit themes (zero retrieved, 03 App.A), aspirant screen-time hours,
RAM/storage distribution, ₹/GB, India eCPM, iOS-India share (05§5).

---

## 7. REQUIRED FIXES (13) — each actionable in one synthesis revision round

Format per fix: **Wrong / Evidence / Exact correction demanded** (section
to edit + the replacement text/scope decision the revision must contain).

### Fix 1 — NEET-CBT "flip" overstatement (§1c, M5, R3)
**Wrong:** "config ships with both modes present; flipping requires only
the bulletin" (§1c) and "basic CBT exists via JEE mode" imply NEET-CBT is
already built. **Evidence:** Aakash live (§2 row 9): final Q-count,
duration, structure "will be confirmed through the NTA's information for
NEET UG 2027"; latest bulletin = 2026. JEE CBT ≠ NEET CBT (75Q numeric
mouse-keypad vs hypothetical 180Q palette, 02§2.2 vs §6.3).
**Correction:** Delete the flip sentence. State: NEET bubbling = mode of
record for 2025/26; JEE CBT mode does **not** constitute NEET-CBT;
NEET-2027-CBT is a *contingent post-bulletin milestone of unknown size*
(trigger: official 2027 bulletin), with bulletin-watch on the release
checklist (R3). M5 scope = NEET bubbling + JEE CBT only.

### Fix 2 — Desktop/web Vault capture & crop uniformity (§1 Row 1, §1d, M3)
**Wrong:** Desktop "import-first + pure-Dart processing" and web
"getUserMedia + rectangular crop" read as available capabilities. **Evidence:**
live pub.dev (§2 addendum): `camera`/`image_cropper` have no desktop
platform; `image_picker` desktop camera unsupported by default;
04§2 camera_web blob URL + `Image.file` throws on web; `image` pkg (04§2)
offers pixel ops, no crop-selection UI. **Correction:** Row 1 platform
cell rewritten: Desktop MVP = file/gallery import, view, tag, search —
**crop deferred (new pure-Dart crop-UI spike)**; Web MVP capture specifies
blob→Uint8List→storage path + HTTPS + real-browser exit test in M3 gate.
Remove any ✅ implying desktop crop exists.

### Fix 3 — Safari eviction wording + web persistence gate + "uniform" rows (§1 Rows 5/6/8, §1d, M2/M3)
**Wrong:** unconditional "Safari deletes … after 7 days" (draft Row 8/§1d);
copy-level warnings; Rows 5/6 claim platform-uniformity. **Evidence:**
MDN live (§2 row 6): proactive eviction only with tracking prevention on
+ no interaction in last 7 days *of browser use*, script-created data
only; all-or-nothing per origin exact. Drift web (04§1): runtime backend
(opfs→sharedIndexedDb→unsafeIndexedDb→inMemory), `persist()` refusable,
not exposed in workers. **Correction:** (a) Quote MDN conditions verbatim.
(b) Add M2/M3 gates: `persisted()` check + `chosenImplementation`
surfacing + defined export-prompt trigger (launch when backend is
unsafe/in-memory or persistence refused) — not "nudge regularly".
(c) Rows 5/6: "seed/import format uniform; persistence ⚠️ on web (Fix 3a)".

### Fix 4 — Blocker & reminders: kill "identical", reconcile Rows 7/M7a/M8 (§1 Rows 3/7, §1d, M7a, M8)
**Wrong:** "identical everywhere" mechanic (Row 3, M7a); Windows reminders
contradict between Row 7 (toasts) and M8 (badges only); Android blocker
scheduled as build task, not external review. **Evidence:** 04§3.4
per-platform enforcement table; 04§3.1 Play FGS/`specialUse`+demo-video
review, `SCHEDULE_EXACT_ALARM` settings trip for non-alarm-core apps,
OEM killers (04§4); 04§4 Windows no-repeating/MSIX, Linux no scheduler,
web none; iOS 64-cap. **Correction:** Replace Row 3/M7a wording with a
per-platform enforcement table (Android overlay+FGS *attempt*, iOS
shields fast-follow, desktop nudge-while-running, web timer-only) +
banned store-copy phrases ("blocks other apps" forbidden on web/desktop).
Reconcile reminders in one table: Windows = scheduled one-time toasts
shipping in M8 *with* MSIX packaging costed, **or** badges-only with
Row 7 corrected — pick one. M7a exit criteria must include Play
declaration submitted + on-device test on a Xiaomi-class OEM device, or
blocker downgrades to in-app timer for v1.0. State Android reminder
timing for users who never grant exact-alarm access.

### Fix 5 — iOS entitlement: "file at M1" → readiness spike (§1 Row 3, §1d, M1, R6)
**Wrong:** Filing at M1 is presented as absorbing unknown lead time.
**Evidence:** Live Apple (§2 row 5): Account Holder requests *before
distribution*; "Apple reviews your app" — no artefact, no SLA.
04§3.2: review covers the app + Screen Time extensions (Device Activity
Monitor/Report, Shield Action/Configuration); `screen_time_kit` =
26 downloads/0 likes (live), hand-built extension + App Group required
regardless. PLAN:19-22: iOS buildable only via macOS CI (Linux VM cannot).
**Correction:** M1 task renamed "FamilyControls readiness spike" with
exit artefacts: (i) documented answer to *what Apple reviews* (app
binary? extensions? capability form?), (ii) minimal extension scaffold
building on a macOS CI runner (runner setup becomes a dated M1-adjacent
task), (iii) filing date derived from (i)+(ii) — or explicit statement
that filing is deferred to scaffold-complete (M7b) with delay risk
accepted. Delete any implication early filing solves timeline.

### Fix 6 — FSRS-6: adopt-vs-own decision + FSRS-7 migration path (§1a, M1, M2)
**Wrong:** "implement own code, no package without vector-diff explanation"
is a preference, not a decision; no FSRS-7 reading path. **Evidence:**
04§7 + live (§2 row 4/addendum): official Dart `fsrs` 2.0.1 is pure Dart,
all platforms incl. web, 21 params, but defaults differ from wiki/py-fsrs
`[0.212,…]` (live-verified identical wiki↔py-fsrs); `fsrs_dart` 0.3.0 FFI,
no web, 306 = *30-day* downloads; wiki now leads with FSRS-7 (34-param).
**Correction:** Either (a) adopt official `fsrs` with a vector-diff test
explaining the weight discrepancy as the M1 gate, or (b) keep own-code
and enumerate the scheduler surface (learning/relearning steps, fuzz,
same-day rules, max interval, retention clamp, day-boundary handling)
+ name the vector source. Either way: M2 schema stores algorithm version
per card/preset and §1a adds 34-param *reading* compat, with an explicit
obsolescence trigger ("if Anki ships FSRS-7 default, migrate per 04§11").

### Fix 7 — Syllabus seed: lock 106-vs-107, fix granularity, close the quarantine list (§1b, M1)
**Wrong:** Seed spec is not implementable as written: mixed granularity
called uniform "chapters"; 106 chosen but flippable by owner at Stage 5
after the M1 count gate; quarantine list ends "etc.". **Evidence:**
live CBSE (§2 row 3): Phy chapters / Chem units / Bio chapters / Maths
topics; 02§3.1 mapping reality (NEET 50 units, JEE 54 units, Bio Unit 5 =
6 chapters, Paper-2 Maths repeats to de-duplicate); 02§3.2 practical-Chem
discrepancy (Unit 20 vs CBSE practicals-only). **Correction:** (a) Lock
106 *or* 107 in the draft (if 107: define practical-Chem progress/card
content + NEET-80/JEE-75 subsets in the count test; if 106: schema rule
"tag-only, no progress surface"). (b) Publish the chapter→unit mapping
as an enumerated table (incl. Maths 27 topics → 14 JEE units many-to-one).
(c) Quarantine = closed enumerated list sourced to 02 App.A/§3.3
(ExamSide-tagged legacy, labelled inferred/blog-dataset per R5), with
02 Appendix A lists declared normative-by-reference with version/date.
"Etc." deleted.

### Fix 8 — Question source & cross-mock import: align claim with scope (§2-A2, §1c, M2/M5/M6) [merged]
**Wrong:** A2 promises coaching-mock log (manual/photo/CSV) then scopes
MVP-lite to "counts from A1 data only"; M5 ships attempt engines with no
question/paper source (01§8b shell warning, §3.5). **Evidence:** 03§1.3
gap statement; 03§3.6 import-by-photo/CSV/quick-log; 01§8b corpus-or-import;
§4 M5 contains no corpus/import milestone. **Correction — pick one and
rewrite all three places consistently:** either (i) MVP adds M2 paper/
attempt import format (CSV/JSON schema: stem, options, key, syllabus
chapter, sitting label) + manual key-entry flow with stated entry cost,
and M5 grading consumes it; or (ii) A2/M5 are relabelled honestly:
M5 = grading engine for user-supplied papers/keys (from coaching/books),
A2-MVP-lite = in-app counts only, and the cross-mock layer + paper import
move to fast-follow with the evidenced gap explicitly unaddressed in
v1.0. Also: add JEE dropped-question rule explicitly to §1c JEE bullet
(live §2 row 2), and evidence-or-cut "custom patterns" (M5).

### Fix 9 — Reliability gate for churn-#1 (§4 new gate in M3/M8; §5 risk)
**Wrong:** Offline-first asserted, never gated; #1 churn driver undefended.
**Evidence:** 03§2.2 tally (8–9/30 reliability; Aakash 5,108 helpful),
03§4.1 rank-1, 03§3.2 (509M 4G-only derived; 4GB-class test implication),
03§4.6 (<30s capture, labelled inference). **Correction:** Add exit gates:
app-size/perf budget stated numerically in §4; 4GB-class device test;
attempt resume after process kill (OMR/CBT + Vault capture); timed
<30s-capture test (labelled inference per 03). Gate failure = milestone
not done, same status as existing zip/exact-total gates.

### Fix 10 — Burst-mode drill (§2-A3, M5)
**Wrong:** 03§6.4 pain #4 (silly errors + time panic) reduced to generic
timer. **Evidence:** Allen live (§2 row 7): burst = 10–12 unseen, 30 min,
zero phone, no mid-checks; bail after 2–3 min stall; 03§1.4 (category
evidenced, 30–40-mark magnitude = publisher rhetoric — keep that label).
**Correction:** Add to A3/M5 scope: named burst drill (short timed set,
post-set review incl. guessed-correct — already in A3) with bail-out
prompt, scoped S alongside M5 timer work — or explicitly defer to
fast-follow with reason. Do not present per-Q timer alone as addressing
03§6.4.

### Fix 11 — Monetization: premium line, grandfathering, price THIN, subsidy (§3, M2)
**Wrong:** Premium boundary vague ("advanced analytics beyond basic
counts"); schedules premium without free-tier parity; grandfathering
promised without mechanism; ₹499–₹999 anchor presented as derived fact;
purchase-disabled v1.0 with no maintenance funding decision. **Evidence:**
05§3/§5 (Quizlet 952-helpful paywall, Forest Pro 279-helpful entitlement
loss, one-time = permanent liability); 03§4.2/§5 (paywall-after-habit);
live Freedom (Free incl. blocking+sync; Premium adds scheduling/locked/
2h+ sessions → schedules-premium *matches* Freedom only if free in-session
blocking is stated); live Testbook ₹799/yr is govt-exam-led (01§2.2
correction — not NEET-tool WTP evidence); PW ₹999+ = taught batches
(05§1a); live target-API (API 36 from 31 Aug 2026; 05§4 treadmill).
**Correction:** (a) Exhaustive free-vs-premium table: free blocker =
in-session block on Android (no schedules/locked); "basic counts" defined
(evergreen per-chapter×cause aggregates = free; premium analytics =
new post-v1 trend features only — enumerate). (b) Grandfather rule:
any feature free in v1.0 stays free for the v1.0 install cohort;
premium = net-new extras only; entitlement restore path per store
(reinstall/new-device receipt check) + web/desktop entitlement state
(purchase path or premium disabled there) specified in M2. (c) Mark
₹499–₹999 **THIN/untested for an Indian study tool** (no fetched source
shows Indian tool WTP at that point; AnkiMobile ₹2,499 is iOS/global)
with 05§5 flip-condition (e.g. conversion <1% → redraw line, don't
paywall core). (d) Owner decision recorded in §5: subsidised-maintenance
budget for the annual target-API cycle while purchase is disabled —
or a dated enable-purchase trigger. (e) Fix §1a-style metric hygiene:
any pub.dev download figures cited state "past-30-days".

### Fix 12 — Distribution gate + solo platform tiering + CI/calendar (§0 Conflict 5, §3, §4 intro/M8, R8)
**Wrong:** Distribution burden conceded in prose, ignored in plan;
four-platform v1.0 train with no dates/runners/QA matrix for one person.
**Evidence:** 01§7 net + Exec.2 (micro-entrants ≤5K; Mistake Notebook
100+ live; jeemate pair 100+ each 01§6 despite no-ads/guest/weightage
distinctness); 01§2.2 Khan = nonprofit-funded exception; PLAN:19-22
buildability; 04§0 matrix breadth (§5 Risk 2). **Correction:** Add an
explicit Stage-5 owner decision + §4 re-tiering, one of:
(a) **Android-first v1.0** (discovery gate: store impressions→installs
per R8/05§5 flip-condition #2) with iOS/desktop/web as preview/fast-
follow tiers, macOS/Windows CI runner setup as a dated milestone; or
(b) four-platform v1.0 accepted *in writing* by owner with calendar
estimates per milestone replacing/ supplementing §2's circular XS/S/M.
Additionally: label Forest-ASO-copy and file-share virality (§3) as
**unevidenced hypotheses** (Forest live copy sits on 5Cr+ downloads;
no conversion evidence transfers) and add the FSRS-before-Vault
sequencing bet to §5 with a kill/validation criterion (e.g. <30s
capture pilot, Fix 9) before M4 home-screen lock-in.

### Fix 13 — Shared-device, bilingual-lite, JEE-percentile decisions (§2 rejected table, §3, M5/M6, §5)
**Wrong:** Three evidenced needs silently dropped: shared-device use,
Indic/bilingual support, JEE shift comparability. **Evidence:** 03§3.4
(IAMAI-Kantar via 03: 58% of rural shared-device users are women —
aspirant % not retrieved, do not overclaim); 01§8a.4 parents'-phone
whitespace; 03§3.5 bilingual-glossary design read; 02§4.1 + §6.4
(percentile merit; raw-only misleads; "at least framing"). **Correction:**
(a) Shared-device: owner decision in §5 (accept risk vs fast-follow
spec: notification-text privacy, Vault visibility on shared home
screen, blocker consent on parent's device) — at minimum fast-follow
entry, not silence. (b) Bilingual glossary lite (taxonomy + chapter
titles: English term + Indic explanation) as scoped fast-follow item,
or explicit drop-by-owner recorded. (c) M5: user-facing raw≠percentile
disclaimer + session/shift label (A4) rendered in results UI, not only
stored as metadata.

---

## 8. What PASS would require (for the Stage-4 loop)

PASS needs weighted avg ≥4 with no line <3. On this evidence that means:
Fixes 1–13 applied *as scope decisions* (not prose patches over unchanged
§4 — §4 milestone contents, gates, and platform cells must change where
fixes say so); Market fit raised by restoring-or-honestly-deferring the
cross-mock/question import (Fix 8) and gating reliability (Fix 9);
Differentiation raised by the same Fix 8 decision (the wedge must either
ship or stop being claimed); Feasibility raised by tiered release + CI
runners + approval-gate exit criteria (Fixes 4/5/12). Re-check scope for
the re-critic pass: changed items (Rows 1/3/5/7/8, §1a–§1d, A2/A3, §3
premium table, §4 M1/M2/M3/M5/M7a/M8, R3/R6/R8) + regressions in §0
conflicts. Unresolved owner decisions (106-vs-107 if not locked in Fix 7,
subsidy in Fix 11, platform tier in Fix 12, shared-device in Fix 13) must
appear in the final deliverable as explicit decisions per PIPELINE.md:93-99
— never silently dropped.

*End of critic review. Spot-check fetches: direct curl, 2026-12-10;
NTA/CBSE PDFs text-extracted locally; Apple entitlement via `.json`
rendition; YouTube count UNFETCHABLE(200 JS-shell) as tabled.*
