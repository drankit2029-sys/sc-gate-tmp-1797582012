# 12 — Stage-4 ROUND-2 RE-CHECK critic: 11-synthesis-r3.md

**Role:** Independent Stage-4 round-2 re-check critic (did not write 11, 10, or the revision).
**Date:** 2026-12-10 (live re-fetches this session; see §3 method).
**Inputs read:** `11-synthesis-r3.md` (full, 1037 lines), `10-critic-recheck-r2.md` (full),
`07-validation-audit.md` (full), `06-critic-review.md` as needed, `PIPELINE.md`, `PLAN.md`,
`research/03-student-pain-points.md` Appendix B. Rubric applied as written in
PIPELINE.md:108-116 (pass = weighted avg ≥4 **and** every line ≥3). No new pass-bars invented.

## Verdict: FAIL

**Rubric weighted score: 3.75 / 5 — FAIL on weighted average** (every line ≥3 is met;
avg < 4 gate is not). Up from 3.55/5 in `10-critic-recheck-r2.md` (r2 FAIL) and
2.6/5 in `06-critic-review.md` (r1 FAIL). Progress is real (Feasibility 3→4) but
Market fit stays at the floor.
Per-fix tally: **5 PASS / 5 PARTIAL / 0 FAIL** (R2-4, R2-5, R2-7, S1, S2 PASS;
R2-1, R2-2, R2-3, R2-6, FIX-12 PARTIAL — §1).
Round-3 required fixes: **5** (§5), all actionable in one revision round.

| Line (PIPELINE.md:108-116) | Weight | Score /5 | Weighted |
|---|---|---|---|
| Evidence quality | 30% | **4** | 1.20 |
| Market fit | 25% | **3** | 0.75 |
| Feasibility | 20% | **4** | 0.80 |
| Differentiation | 15% | **4** | 0.60 |
| Constraint fit | 10% | **4** | 0.40 |
| **Weighted total** | 100% | — | **3.75 — FAIL (need avg ≥4 and every line ≥3)** |

What R3 gets right (the round-2 fixes are mostly real scope/spec changes, not prose):
Tier-1 calendar table with counted-scope derivations and M5 split into M5a/M5b with
entry criteria (§4); M3.5 now pilots capture **and** import-file **and** import-reality
with a pre-committed quick-log-only downgrade (§4-M3.5, §2-A2); Tier-2 earliest windows
as gate+build arithmetic with a day-90/day-180 fail-contingency (§4 intro, §5-O1);
M2 web scaffolding de-pulled to Tier-2 gate T2-W0 (§4-M2); Row 5 four verbatim CBSE URLs
(§1 Row 5); Drift ladder live names (§1d); volatile figures date-stamped (R2-5);
decision-ready O1/O2/O7 defaults with shown arithmetic (§5); FSRS stall-rule fallback
added (§1a); validation strikes S1/S2 + downgrades M1–M4 applied (§3, §1 Row 3, §1a,
§0/§1c). §0 wedge and §3 monetization line intact in substance as mandated.
Held below PASS by second-order defects *inside the new numbers* (§1, §4): pilot gates
pooled across unequal fixtures with a conflated fallback, an "elapsed months" headline
that excludes waits its own text excludes, a Tier-2 iOS sum that does not add up,
recruitment channel deferred to a runbook, and runner costs still a mechanism (quote
gate) rather than the dated prices R2-3 demanded.

---

## 1. Per-fix verification (R2-1..R2-7 + FIX-12 closure + S1/S2)

| Fix | Verdict | Evidence in 11 (section) — quoted/summarised |
|---|---|---|
| **R2-1 Calendar-size Tier 1 / split M5** | **PARTIAL** | Delivered: §4 calendar table (T0-anchored focused-week ranges, counted-scope derivations, cumulative windows); M5 split **M5a NEET / M5b JEE** with entry criteria (§4 calendar para; §4-M5a/M5b; §1c; Row 4). Sums verified this session: milestone ranges sum sequentially to **25–37** and match the cumulative column exactly; 25÷4.33≈5.8→6, 37÷4.33≈8.5→9. Not closed: (i) M3.5 derivation claims "1 wk recruiting overlaps M3 tail" but cumulative adds the full 2 wks sequentially — overlap asserted, never subtracted (conservative +1 wk inconsistency); (ii) headline "**25–37 focused solo weeks ≈ 6–9 elapsed months**" (§4) conflates focused with elapsed while the table excludes the Play-review wait (M7a derivation: "0–6 wk planning allowance… excluded") and pilot-retest/stall contingencies are unsized; (iii) pilot fixture creation (valid 180Q + 75Q schema files with syllabus ids for T2) is uncounted scope. Letter met; honest-elapsed spirit not. → R3-3. |
| **R2-2 Pilot the import path** | **PARTIAL** | Delivered: §4-M3.5 tasks **T2 import-file** (ready-made full-paper fixture, timed), **T3 import-reality** (participant's own latest real key "in whatever form they actually hold it"), **T4 quick-log**; pre-committed downgrade to **quick-log-only MVP aggregates** (§2-A2 supply para, §4-M3.5 consequences, §4-M5b note, §0). Not closed: T2 PASS pools NEET-180Q and JEE-75Q fixtures into one median (≤5 min) and one completion count (≥10/12) — with 6+6 split, a fast JEE half can carry a failing NEET half across the pooled median boundary; T3 fallback "(fallback…) median T3-via-quick-log ≤10 min" conflates T3 (real key, participant's own row count — plausibly 20-32 chapter rows) with T4's provided **15-row** sheet whose 40 s/row derivation (15×40 s = 10 min ✓ arithmetic) does not transfer to full-paper rows (20 rows×40 s = 13.3 min >10). The downgrade's teeth depend on this gate. → R3-1. |
| **R2-3 Tier-2 dating credible / fail-contingency** | **PARTIAL** | Delivered: §4 intro gate arithmetic (web gate+3–4, Linux +1–2, Windows +4–5, iOS submission-ready +5–7 wks; launch-relative web ≈+16–17, Windows ≈+17–18, iOS ≈+18–20 on gate≈90 d≈13 wks ✓); runner slots dated (M1 trial T0+4–7 wks; full macOS/Windows = week 1 of entry); fail-contingency (fail@90 freeze → re-review day 180 → second fail kills Tier-2 for v2, Android-only accepted, written override path); §5-O1 acknowledgement text ("'all devices' now means 'all devices, after the gate'"). Not closed: (i) iOS components sum to 1+3–4+1 = **5–6 wks**, stated total is 5–7 (upper bound +1 wk unexplained; launch-relative should be +18–19); (ii) macOS-desktop window missing from §4 intro list (present only as "+1–2 incremental" in Tier-2 table); (iii) pass-at-second-review (day-180) Tier-2 windows unstated (all windows assume first-review pass); (iv) R2-3 demanded runner **costs** — §4 gives a quote-gate mechanism ("owner attaches written quote… no price invented"), i.e. costs deferred, not supplied. Mechanism is honest; the demanded numbers are absent. → R3-4. |
| **R2-4 De-pull M2 web scaffolding** | **PASS** | §4-M2 explicit: Drift detection + `persist()`/`persisted()` + export-trigger wiring **moved to Tier-2 web entry gate T2-W0** (1 wk, counted inside web gate+3–4 window); M2 retains documentation/honesty only; §1d gates retimed to T2-W0; Tier-2 table carries T2-W0 as entry step. Body is consistent (one stale appendix row, §5 R3-5). |
| **R2-5 Validation-proof formatting** | **PASS** | Row 5: four CBSE URLs expanded verbatim (live-verified §3 SC-R3-3). §1d ladder corrected to `opfsShared`→`opfsLocks`→`sharedIndexedDb`→`unsafeIndexedDb`→`inMemory` (live-verified §3 SC-R3-4). Volatile stamps "accessed Dec 2026; volatile" on Play buckets, Testbook promo, pub.dev counts (§0/§1 Rows 1/3/4, §1a, §3; live counts unchanged today §3 SC-R3-7). **MistakeVault "1+" re-verified**: fetched Play markup this session shows "1+ Downloads" (§3 SC-R3-2) — claim retained only date-stamped, as required. |
| **R2-6 Specify M3.5 pilot method** | **PARTIAL** | Delivered: cohort (§0 verbatim), n=12 (6 NEET + 6 JEE, derivation shown), facilitator + external screen-recording timing, 4-task script, numeric thresholds for capture/import/quick-log, FSRS-prominence fallback numeric trigger (= Capture FAIL rule), M4 consequences and retest rules (§4-M3.5). Not closed: recruitment **channel** is a protocol ("owner-controlled channels only… runbook names the actual channel… before M3.5 starts") — no channel is actually named and no fallback exists if owner contacts cannot yield n=12; pooled-track thresholds inherit R2-2's flaw; 75th-percentile ≤45 s carries no derivation beyond the blanket "orchestrator-set" label. Spec-for-a-spec on the one input (people) the pilot cannot run without. → R3-1/R3-2. |
| **R2-7 Decision-ready O1/O2/O7 defaults** | **PASS** | §5-O7: discovery gate **≥500 installs ∧ ≥20,000 impressions ∧ ≥2.5% in 90 d** (20,000×2.5%=500 ✓, labelled orchestrator-set, scale context 01 Exec.2 ≤100–5,000); reliability budgets ratify-as-is. §5-O2: subsidy shape **2–4 d/yr annual cycle + 4×1 d quarterly = 6–8 focused days/yr** ✓ arithmetic shown, ₹ = days × owner rate (no labour rate exists in evidence — formula is the honest maximum); day-90 enable-purchase forced choice as alternative. §5-O1: acknowledgement text + fail-contingency defaults. Owner now ratifies numbers instead of filling blanks. |
| **FIX-12 closure** | **PARTIAL** (substantially closed) | R3 Fix Log claims closure. Verified closed: Tier-1 calendar ranges (§4), M5 split, Tier-2 earliest windows, dated runner slots, day-90/180 contingency, O1/O2/O7 numbers. Still open, carried from R2-1/R2-3 partials: no runner ₹ figures (quote gate only), elapsed-months headline excludes its own listed waits, iOS window sum slip. Dating spirit met; costing/elapsed residuals remain explicit — hence PARTIAL, not PASS. |
| **S1 PW price strike (07)** | **PASS** | §3 price para: PW leg "struck as UNVERIFIED… **no PW price is quoted as an anchor anywhere**"; ₹499–₹999 rests on Testbook + AnkiMobile legs only, labelled THIN; §5-O5 carries same. Grep of 11: PW/"999" occurrences only in strike context or the THIN range itself. Live re-check §3 SC-R3-7 confirms fetched pw.live/neet renders no ₹ batch prices (999 strings are add-on strikePrices). |
| **S2 FGS demo-video citation (07)** | **PASS** | §1 Row 3, §1d M7a exit, §4-M7a now cite answers **13392821 + 13315670** for the FGS declaration/demo-video requirement; answer 16558241 appears only in negation ("struck… NOT cited for FGS; it governs the rejected AccessibilityService route"). Live §3 SC-R3-6: 13392821 is the FGS-requirements page; 13315670 resolves (redirect to Device-and-Network-Abuse page) containing the FGS-types-plus-demo-video declaration text; 16558241's demo-video line is AccessibilityService-only. Underlying requirement stands; citation fixed. |
| Validation M1–M4 (07 wording) | **PASS** (all four) | M1 crop: "no perspective-quad warp; default `CropStyle.rectangle`" (§1 Row 1, §4-M3, Tier-2 table). M2 Anki-preset: framed **ecosystem-inferred**, manual states no version (§1a). M3 Play fee: "no separate 'India table' heading; 'all remaining markets … 15% first $1M'" (§3). M4 homepage scope: "homepage-level evidence… site-wide crawl not performed" (§0 Conflict 3, §1c, §5-R3; live §3 SC-R3-8: no 2027 bulletin in fetched homepage markup). |

**Tally: 5 PASS (R2-4, R2-5, R2-7, S1, S2) / 5 PARTIAL (R2-1, R2-2, R2-3, R2-6, FIX-12) / 0 FAIL.**
No fix is a prose patch over unchanged scope. Every PARTIAL is a defect inside
numbers R3 itself introduced this round — which is why this re-check is FAIL
on the weighted average despite zero FAIL verdicts: the fixes exist, their
new specifications are not yet internally sound.

---

## 2. Rubric scoring — justification per line (fresh, on R3)

### 2.1 Evidence quality — 4/5 (30%)

Up from 4 only in solidity, held below 5. The three items that held R2 at 4
(10§1.1) are cured: Row 5 URLs verbatim (live §3), validation landed and applied
(S1/S2/M1–M4, §1), volatile figures date-stamped with MistakeVault "1+"
independently re-verified this session. New numbers reports do not contain are
labelled orchestrator-set gates/planning estimates with derivations shown in
place (§4 intro numbering discipline) — no market statistic invented; runner
prices refused rather than fabricated. Held below 5 by: ExamSide quarantine
provenance still inferred/blog-dataset (labelled, arithmetic verified in 07 —
honest, but inferred); internal slips in R3's own new arithmetic (iOS window,
overlap/elapsed wording, §1) — estimate-internal, not sourced-claim failures;
one Appendix-B wedge post not independently re-fetchable this session (§3).
Official spine (CBSE/NTA/MDN/Drift/pub.dev/Apple/Play) verifies live.

### 2.2 Market fit — 3/5 (25%)

Held at the floor. Credit: top evidenced pains now have shipped-design answers —
cross-mock import + analysis (§2-A2, now piloted), reliability gate (§4), burst
drill (§2-A3), same-device distraction caution (§1d) — and Appendix B adds
direct student wording for the analysis job (theme 2: manual-analysis burden +
explicit tool requests; theme 1: forgetting). Held at 3 because the core
*standalone* demand remains THIN by R3's own labels (§0 Conflict 1/2, §5-R11):
the job is evidenced inside coaching apps, paper copies, and low-score forum
wording; the standalone product and FSRS-UG demand are not. R2's bar for 4 was
pilot evidence or a stronger demand-transfer argument (10§1.2). Appendix B
theme-2 wording (score-1 posts, existence/wording per 03's caveat, which R3
honours) strengthens transfer but does not carry prevalence; and the pilot that
must falsify the bet has gate-teeth defects (pooled 180Q/75Q median, T3/T4
fallback conflation, unnamed recruitment channel — §1 R2-2/R2-6). FSRS-6 is
still built at M1 before M3.5 validates anything (now labelled a scheduling
convenience with a numeric fallback — better, still built first). A falsifiable,
per-track pilot spec plus the Appendix-B transfer would earn 4; R3 delivers
80% of that spec. → R3-1/R3-2.

### 2.3 Feasibility — 4/5 (20%)

Up from 3. All three R2 hold reasons (10§1.3) are cured: calendar estimates now
exist with counted-scope derivations (§4 table: M1 10 FSRS behaviours, M2 6
schema tables — both counts verified against §1a/§4-M2 text); M5 split with
entry criteria; FSRS own-code stall rule with adopt-spike fallback (§1a).
Against the PIPELINE fail test as written — dependence on nonexistent platform
capabilities — R3 depends on none: desktop crop deferred, web capture specified
for Tier 2, blocker/reminders per-platform with downgrade exits, approval waits
labelled external. Held below 5 by the §1 R2-1/R2-3 residuals (elapsed headline
vs excluded waits, iOS sum slip, unsized retest contingencies): the plan is now
*sized*, but its headline elapsed claim is not yet the honest number.

### 2.4 Differentiation — 4/5 (15%)

Unchanged from R2, slightly strengthened. The wedge ships in design (§0 + §2-A2
three-path import + official-pattern grading + syllabus-seeded aggregates) and
is now piloted at its weakest assumption (machine-readable keys, T3) with a
pre-committed downgrade — differentiation is falsifiable rather than asserted.
Appendix B theme 2 wording ("explaining why students make mistakes, identifying
patterns") describes the wedge's analysis layer in students' own words.
Held below 5 as in R2: import formats are open schemas (copyable); if
import-reality FAIL fires, the wedge downgrades to quick-log-only aggregates
whose distinctness vs a tag-list clone is thinner — R3 states this itself.

### 2.5 Constraint fit — 4/5 (10%)

Up in solidity, held below 5. R2's hold (pending-hardness: O1/O2/O7 blanks,
indefinite Tier-2 dating) is cured: decision-ready defaults with arithmetic
(§5-O1/O2/O7), Tier-2 windows + kill contingency (§4), subsidy day-shape.
Android-first is an explicit owner decision (O1 option (a) vs (b)), not a
silent de-scope (§4 residual attack). Held below 5 by: runner ₹ costs still
mechanism-only (quote gate, envelope owner-filled — R2-3 asked for costs);
owner ratification (Stage-5 act) still pending by pipeline design; discovery-gate
and pilot thresholds are risk-appetite defaults whose derivation is thin (labelled
as such — honest, but defaults nonetheless).

---

## 3. Citation spot-check (Stage-4 round 2: live re-fetch of NEW/changed claims)

**Method (2026-12-10, this session):** direct `curl` from laptop (no VM tier
needed — all fetches below returned direct; direct reddit.com confirmed blocked
as PIPELINE.md records, so Reddit claims were checked via the Arctic Shift
archive API, the sanctioned route); CBSE PDFs fetched (sizes byte-identical to
07's records); Play/pub.dev/vendor pages via curl; internal arithmetic recomputed
in python. 9 checks against what **11** claims. Verdicts SUPPORTS / OVERSTATES /
CONTRADICTS / UNFETCHABLE.

| # | 11 claim (section) | Source fetched live | Verdict | What the source actually says |
|---|---|---|---|---|
| SC-R3-1 | §4 calendar: milestone ranges sum to **25–37 focused weeks ≈ 6–9 elapsed months**; cumulative column; M3.5 "1 wk recruiting overlaps M3 tail" | Internal recomputation (python): ranges 1–2, 3–5, 3–4, 3–4, 2, 2–3, 3–4, 2–3, 2–3, 2–4, 2–3 | **SUPPORTS** (sums) / **OVERSTATES** (elapsed label) | Sequential sums = 25–37, cumulative column exact; 25/4.33=5.8, 37/4.33=8.5 (headline rounding ✓). But the stated 1-wk M3.5 overlap is never subtracted (true focused total on R3's own overlap claim = 24–36), and the M7a Play-review allowance (0–6 wks, derivation text) sits outside the total — so "elapsed months" excludes elapsed waits. Scope counts honest (M1: §1a items (i)–(x)=10 ✓; M2 table list=6 ✓); durations at low end assume zero retest loops. |
| SC-R3-2 | §4 intro Tier-2 windows: web gate+3–4, Windows +4–5, iOS submission-ready gate+5–7 (launch+18–20); Apple review no SLA | Internal recomputation + Apple entitlement JSON endpoint (HTTP 200): "Apple reviews your app, and if it's approved, adds the entitlement…" Account-Holder-request-before-distribution text present, no SLA anywhere | **SUPPORTS** (web/Windows/Apple) / **OVERSTATES** (iOS upper bound, minor) | Web 1+2–3=3–4 ✓; Windows 1+3–4=4–5 ✓; gate 90 d=12.86 wks≈13 ✓ launch-relative arithmetic ✓. iOS components 1+(3–4)+1 = **5–6**, stated 5–7 (launch+18–19, not 18–20) — conservative-direction slip, unexplained +1. |
| SC-R3-3 | §1 Row 5: four verbatim CBSE SrSec 2025–26 URLs feed the locked 106 seed | All four URLs fetched HTTP 200; sizes 370,951 / 681,640 / 321,132 / 478,007 B — byte-identical to 07 #31–#34 records | **SUPPORTS** | URLs resolve verbatim as quoted; R2-5 expansion complete. (Counts themselves were live-verified in 07/10; not re-derived this session.) |
| SC-R3-4 | §1d: Drift `chosenImplementation` ladder `opfsShared`/`opfsLocks`/`sharedIndexedDb`/`unsafeIndexedDb`/`inMemory` | drift.simonbinder.eu/platforms/web (HTTP 200) full-text grep | **SUPPORTS** | All five live names present verbatim (opfsShared 1, opfsLocks 1, sharedIndexedDb 1, unsafeIndexedDb 2, inMemory 2); `chosenImplementation` surfaced in docs sample. R2 ladder-label fix correct. |
| SC-R3-5 | §0/Row 1: MistakeVault standalone scale "1+" (re-verified 2026-12-10, Play markup) | Play details page `com.mony.mistakevault` (HTTP 200, 1.09 MB) | **SUPPORTS** | Fetched markup contains "1+ Downloads" for MistakeVault this session. R3's re-verification claim is true; figure retained date-stamped as volatile, as required. |
| SC-R3-6 | §1 Row 3 / §1d / §4-M7a (S2): FGS declaration+demo-video via answers 13392821/13315670; 16558241 is AccessibilityService-only | All three support.google.com pages fetched HTTP 200, text-extracted | **SUPPORTS** | 16558241: demo-video line reads "…if using AccessibilityService API" (strike correct). 13392821: "Understanding foreground service and full-screen intent requirements". 13315670 redirects to the Device-and-Network-Abuse page, which states FGS types must be declared "in the manifest and Play Console, providing descriptions, user impact, and a demo video…" — replacement citation carries the requirement (redirect undocumented in R3, content-equivalent, non-load-bearing). |
| SC-R3-7 | §3 (S1/R2-5): PW price struck UNVERIFIED; Testbook ₹799/yr volatile anchor; pub.dev fsrs 17-month stale, fsrs_dart 306, screen_time_kit 26 (past-30-days, accessed Dec 2026) | pw.live/neet (HTTP 200): zero ₹ strings; "999" only in add-on `strikePrice` JSON. testbook.com/pass (200): ₹799 present. pub.dev fsrs/fsrs_dart/screen_time_kit (200 each) | **SUPPORTS** | PW renders no batch prices at cited URL (S1 handling correct — UNVERIFIED, not "false everywhere"). Testbook ₹799 figure live. `fsrs` "Published 17 months ago"; `fsrs_dart` 306 downloads, no-web platform list; `screen_time_kit` 26 downloads — figures unchanged today, correctly labelled volatile/past-30-days. |
| SC-R3-8 | §0/§1c/§5-R3 (M4): no NEET-2027 bulletin **on fetched homepage**; latest = 2026 | neet.nta.nic.in homepage (HTTP 200, 107,714 B — same size class as 10 SC-7) | **SUPPORTS** | Fetched markup contains 2026 bulletin references and **zero** occurrences of "2027". Homepage-scoped framing (M4) exact. |
| SC-R3-9 | §2-A2/§1a/§5-R13 (03 App. B): wedge demand posts (`1s7199j`, `1vpn4zk`); formula counter-signal thread score 242, top replies 93/32/29 | Arctic Shift archive API from laptop: comments tree for `t3_1yefh27` (HTTP 200); trees for `t3_1s7199j`/`t3_1vpn4zk`; title search for wedge post; direct reddit.com control | **SUPPORTS** (formula thread) / **UNFETCHABLE** (wedge post title/score, this session) | Formula thread verifies exactly: 42 comment objects, top scores **93/32/29** with practice-problem/derive wording matching 03 App. B. (R3/03 say "41 comments" in places vs 42 tree objects — immaterial.) Wedge posts: trees return filtered/automod nodes only (post existence in archive ✓); title search timed out (422 "slow down"), direct reddit blocked (network-policy page, as PIPELINE records) — their title/score wording rests on 03 App. B's record, uncorroborated this session. R3 caps both at existence/wording (§2-A2), so no prevalence claim fails. |

**No CONTRADICTS.** Two minor OVERSTATES, both in R3's *own new estimates*
(SC-R3-1 elapsed label, SC-R3-2 iOS upper bound), one partial UNFETCHABLE
(SC-R3-9 wedge-post wording). The external-source spine verifies as cleanly
as in round 1 — Evidence failures in R3 are internal-consistency failures
in its new planning numbers, scored under Market/Feasibility accordingly.

---

## 4. Residual attacks

**Android-first Tier-1 + dated Tier-2: honest reading or silent de-scope?**
Honest conditional sequencing — not silent. PLAN.md:10-15 records "available
on all devices" as a *codebase* directive ("One Dart/Flutter codebase
targeting… — the literal reading"), and PLAN:21-22 already defers iOS/Windows
compilation ("compiled later via CI… when release time comes"). R3 keeps the
codebase half (multi-target scaffold from M0, §4) and makes the release half
explicit: Android at Tier-1 launch, iOS/desktop/web only after the O7 discovery
gate + per-platform entry gates, with the acknowledgement sentence drafted for
owner ratification in §5-O1 and a written four-platform option (b) preserved.
A silent de-scope would bury the change; R3 headlines it in §4 intro, O1, and
the Fix Log, prices the fail-contingency (Tier-2 killed for v2 at second gate
fail), and gives the owner an override path. Caveat, scored under Constraint:
the acknowledgement is *drafted*, not yet *ratified* — if Stage 5 ratifies the
defaults unexamined, "all devices" can decay into Android-only indefinitely
under cover of the word "successful". That is an owner-gate risk the synthesis
correctly surfaces, not a synthesis concealment. Dating credibility defects
(iOS +1, day-180 windows, runner ₹) are §5 R3-4, not deception.

**Is 6–9 months solo credible for the listed scope, or still understated?**
As *focused-weeks planning ranges*, credible methodology; as the *elapsed-months
headline*, understated. The derivation counts are honest (10 FSRS behaviours,
6 schema tables, split engines) and ranges carry width plus an M1
re-baselining rule (>1 wk miss ⇒ re-baseline, §4). But 25 wk low end assumes
first-try success on every gate (FSRS vectors, pilot first run, Play
declaration, Xiaomi test), excludes the Play-review wait its own table lists
(0–6 wks), excludes pilot retests and the FSRS adopt-spike duration, double-counts
the claimed M3.5 overlap week, and omits pilot fixture creation. A realistic
full-time elapsed span including one review wait and one retest loop is closer
to ~30–44 wks (≈7–10 months). The number a solo owner plans a life around must
be that elapsed number, labelled as such (R3-3). Range-as-estimate: pass.
Headline-as-elapsed: understated.

**Does the wedge survive Appendix B, incl. the Anki-formula counter-signal?**
Yes — as scoped, and Appendix B on balance strengthens it. Theme 2 gives the
wedge's analysis layer direct student wording (manual-analysis burden named;
explicit request for a tool explaining *why* mistakes happen and spotting
patterns — §2-A2 cites both posts, capped at existence/wording, scores 1).
Theme 1 (forgetting) supports the re-attempt job, not FSRS-UG prevalence —
R3 says exactly that (§5-R11). Theme 3's same-device tension is absorbed as a
blocker design caution (§1d), prevalence still THIN. The formula counter-signal
(theme 6, independently verified live §3 SC-R3-9: top replies 93/32/29 endorse
practice problems / deriving why a formula is useful over cloze recall) hits a
claim R3 does not make: bundled formula content is cut, Row 6 is import-only
with no "memorise formulae" claim, FSRS is demoted to plumbing, and the review
flow is attempt-first (§2-A5) — the score-29 reply ("do each card as a practice
problem") is literally R3's A5 design. R3 records the caution (§1a), keeps the
distinct-format question open (§5-R13), and does not redesign unilaterally —
the correct synthesis response. What Appendix B does *not* evidence is the
wedge's supply assumption (machine-readable coaching keys) — no post speaks to
key availability — which is precisely what piloted T3 tests with a
pre-committed downgrade. Wedge survival is therefore honestly conditional:
supported by demand wording, unproven on supply, falsifiable at M3.5. The
unfetched r/JEENEETards gap (617k subs, §5-R1) bounds prevalence claims, which
R3 does not exceed.

---

## 5. ROUND-3 REQUIRED FIXES (5) — actionable in one revision round

1. **Fix M3.5 gate teeth (Market).** (§4-M3.5) Split T2/T3 pass/fail **per track**
   (NEET n=6 and JEE n=6 judged separately — separate medians/completions, no
   pooling across the 180Q/75Q fixtures). Redefine the T3 fallback: either drop
   "T3-via-quick-log ≤10 min" or state it against the participant's *actual*
   real-paper row count (recorded at T3) at the T4-derived per-row rate, so the
   fallback cannot pass via the provided 15-row proxy sheet. State the
   derivation (or explicit owner-risk-appetite label in O7) for the 75th ≤45 s
   capture bound. The import-reality downgrade must fire (or not) on unambiguous
   numbers a facilitator can apply without interpretation.
2. **Name the pilot recruitment channel (Market).** (§4-M3.5) Replace the
   runbook-deferral with named channel categories + fallback sequence (e.g.
   owner coaching/study-group contacts → noticeboard/online aspirant groups),
   a minimum outreach/record requirement, and the contingency if n=12 cannot be
   recruited (pilot slips / owner decision recorded) — "channel availability not
   claimed" may remain, but the channel itself must be specified this round.
3. **Make the calendar headline honest (Feasibility).** (§4 table + headline)
   Either subtract the claimed 1-wk M3.5 overlap (total 24–36 focused wks) or
   delete the overlap claim. Relabel the headline into two numbers: focused
   weeks, and **elapsed full-time including external waits** (add Play-review
   0–6 wk allowance + sized pilot-retest/FSRS-stall contingencies). Count pilot
   fixture creation (180Q + 75Q schema files) inside M2/M3.5 derivations.
4. **Complete Tier-2 arithmetic + runner costs (Feasibility/Constraint).** (§4 intro,
   Tier-2 table, §5-O1) Correct the iOS window to its component sum (gate+5–6,
   launch+18–19) or name the missing 1-wk component; add the macOS-desktop window
   to the intro list; state Tier-2 windows under a day-180 second-review pass
   (+90 d shift). Supply runner **costs** as R2-3 demanded: dated published list
   prices with URL + access date (labelled volatile), or the written quotes
   attached as a pre-T0 entry criterion with the O1 envelope stated as a
   ratify-or-adjust ₹ default — a mechanism alone no longer suffices.
5. **Editorial traceability sweep (Evidence).** (Appendix Fix Log) Update the
   stale FIX-2/FIX-3 rows still pointing at "§4-M2 gates"/M3 web exit tests to
   their Tier-2 homes (T2-W0, Tier-2 web gate), so no appendix line contradicts
   the R2-4 de-pull. One-pass text fix; prevents a future reader re-importing
   Tier-2 web work into Tier 1 via the log.

*End of round-2 re-check. Fetches: direct curl + Arctic Shift archive API
2026-12-10; CBSE PDFs fetched; internal arithmetic recomputed; direct
reddit.com blocked (expected, archive route used); no VM tier needed.
Round-3 scope for the next re-critic: §4-M3.5 thresholds/recruitment (§5.1–2),
§4 calendar headline + Tier-2 windows/costs (§5.3–4), appendix sweep (§5.5),
+ regressions in §0/§2-A2/§3.*
