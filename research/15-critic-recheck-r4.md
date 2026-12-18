# 15 — Stage-4 ROUND-3 RE-CHECK critic: 14-synthesis-r4.md

**Role:** Independent Stage-4 round-3 re-check critic (did not write 14, 13, or the revision).
**Date:** 2026-12-10 (live re-fetches this session; see §3 method).
**Inputs read:** `14-synthesis-r4.md` (full, 1262 lines), `12-critic-recheck-r3.md` (full —
the R3-1..R3-5 round-3 fixes and partials being verified), `13-validation-delta-r3.md`
(full — N1/N2/N3 + N4), `07-validation-audit.md` as needed (via 12/13 traces),
`PIPELINE.md:108-116` rubric (pass = weighted avg ≥4 **and** every line ≥3).
No new pass-bars invented.

## Verdict: PASS

**Rubric weighted score: 4.00 / 5 — PASS** (weighted avg ≥4.0 met exactly;
every line ≥3 met). Up from 3.75/5 in `12` (round-2 re-check, FAIL),
3.55/5 in `10` (round-1 re-check, FAIL) and 2.6/5 in `06` (round-1 critic, FAIL).
Per-fix tally: **8 PASS / 0 PARTIAL / 0 FAIL** (R3-1..R3-5, N1, N2, N3 — §1).
ROUND-4 required fixes: **none** (§5 lists only non-blocking Stage-5 clarifications).

| Line (PIPELINE.md:108-116) | Weight | Score /5 | Weighted |
|---|---|---|---|
| Evidence quality | 30% | **4** | 1.20 |
| Market fit | 25% | **4** | 1.00 |
| Feasibility | 20% | **4** | 0.80 |
| Differentiation | 15% | **4** | 0.60 |
| Constraint fit | 10% | **4** | 0.40 |
| **Weighted total** | 100% | — | **4.00 — PASS (avg ≥4, every line ≥3)** |

What R4 gets right (the round-3 fixes are real specification changes, not prose):
per-track pilot gates with no pooled operative threshold remaining and a
row-scaled, participant-actual-row-count T3 fallback (§4-M3.5); named recruitment
channels with triggers, a date-boxed window, a minimum-outreach/logging floor and
a slip-not-lower contingency, availability honestly unclaimed (§4-M3.5);
an honest two-number calendar — 25–37 focused weeks **and** 26–45 elapsed weeks
with Play-wait and retest additions shown line-by-line (§4 elapsed table);
Tier-2 windows corrected and completed for **both** gate passes including the
previously missing macOS-desktop window (§4 intro table); runner costs completed
as a dated quote-gate over three named, live-verified providers with **zero
invented prices** and an owner-set ₹ envelope (§4 runner gate, §5-O1);
appendix FIX-2/FIX-3 rows re-pointed to their Tier-2 homes (T2-W0 / Tier-2 web
gate — R3-5). Validation downgrades N1 (iOS 5–7→5–6), N2 (n=6 retest scaling) and
N3 (YouTube justification) are applied everywhere operative. The wedge (§0) and
monetization line (§3) are intact in substance, as mandated.

---

## 1. Per-fix verification (R3-1..R3-5 + N1/N2/N3)

| Fix | Verdict | Evidence in 14 (section) — quoted/summarised |
|---|---|---|
| **R3-1 Per-track pilot gates + T3 leg-A/B redefinition** | **PASS** | §4-M3.5 sample bullet: "judged per track (NEET n=6 and JEE n=6 separately — no pooled median, no pooled count, R3-1); proportional equivalents preserved: ≥10/12 = 83.3% → ≥5/6 per track; ≥8/12 = 66.7% → ≥4/6 per track", with mechanical median/p75 definitions (median of 6 = mean of 3rd+4th sorted; median of 18 = mean of 9th+10th; p75 of 18 = 14th smallest, ⌈0.75×18⌉=14 — recomputed this session ✓). Thresholds (§4-M3.5): Capture PASS per track = track median-of-18 ≤30 s ∧ p75 ≤45 s ∧ ≥5/6 complete all 3 unassisted; Import-file PASS per track = ≥5/6 ∧ track median ≤5 min ("a fast 75Q median can no longer carry a failing 180Q median"); Import-reality per track in two legs — Leg A ≥4/6 machine-readable under the mechanical form definition (importable file/JSON/CSV/spreadsheet = yes; photo/print/PDF per-question key = no, "would require full manual transcription"; tally-only = not machine-readable, fallback-eligible; nothing usable recorded); Leg B = median over the track's fallback participants of (T3-via-quick-log time ÷ Aᵢ) ≤1.0 where Aᵢ = Rᵢ×40 s, Rᵢ = the participant's **actual** real-mock row count recorded by the facilitator at T3, 40 s/row = 600÷15 from T4 (recomputed: 600/15=40 ✓; 20 rows×40 s = 800 s = 13.3 min, the R3 proxy-sheet conflation explicitly deleted, §4-M3.5). No-source participants enter leg B as a failing ratio >1, counted not excluded. Pre-committed consequences are per track (§2-A2 supply para, §4-M3.5: leg-A fail → quick-log-only downgrade **for that track**; leg A fail + leg B pass → viability rescued, paper-import claim still downgraded; both fail → escalate before that track's M5 spend; capture FAIL in either track fires the FSRS-prominence fallback globally for the stated one-home-screen reason, pooling explicitly barred from rescuing it). p75 derivation stated in place and in §5-O7(iii): 45 s = 1.5×30 s, "explicit owner-risk-appetite label (orchestrator-set), not a sourced statistic". Grep this session: every ≥10/12 / ≥8/12 / pooled-median string remaining is in negation, proportional-derivation, or correction-meta context (lines 888, 1002, 1034, 1041, 1195, 1203) — **no pooled operative threshold remains** (no "median of 36", no "≥10/12 complete"). Section also propagated consistently to §0 wedge para, §2-A2, §4 reliability bullet ("median of 18 captures per track, never pooled"), §4-M5b entry, §5-R11/O7. Two edge wordings noted as non-blocking Stage-5 clarifications (§5): the no-tally sentinel magnitude for leg B, and the "(or T4 FAIL …)" parenthetical scope — neither reinstates pooling or the 15-row proxy. |
| **R3-2 Named recruitment channel** | **PASS** | §4-M3.5 recruitment bullet names the channels, with fallback sequence and triggers, in place (not deferred to a runbook): **Primary (launch together, day 0, per-track quotas): (a)** modmail-approved recruitment posts in r/JEE (JEE track) and r/Neet_india (NEET track) — "mod permission is sought by modmail *before* posting (no permission → no post, fallback below fires)"; **(b)** the owner's coaching-class/study-group contacts (kept "as a parallel primary so the cohort is not solely Reddit self-selection"). No paid ads, no open store listing (R3 protocol retained). Rationale traced: r/JEE 163 retrieved posts, r/Neet_india 100 posts / 42,677 subscribers **per 03 App. B** (verified against `03` line 230 this session: "r/Neet_india (42,677 subscribers; fetched this round)" ✓; r/NEET global-employment excluded per 03 App. B ✓). **Date-box:** 10-calendar-day recruitment window opening at M3.5 start (days 1–5 primary + screening against the §0 cohort verbatim); **minimum outreach/record floor:** ≥15 screening invitations issued per track before a channel may be declared exhausted (labelled orchestrator-set planning floor; sourced response rate "THIN/unknown" — honestly unclaimed), facilitator logs per track per channel (date, invitations, screened-in, confirmed, completed; participant channel recorded, log committed with the results sheet). **Triggers:** modmail refused/unanswered within 2 working days, **or** by day 5 either track <7 confirmed (6 needed + 1 reserve — consistent with the over-recruit-to-7-per-track sample rule), fallback opens: **(c)** modmail-approved post in r/JEENEETards (617,560 subscribers per 03 App. B `/api/subreddits/search` — verified against `03` line 230 this session ✓ — "discovered, **not fetched** in 03, so availability unclaimed") and **(d)** coaching-community noticeboards / online aspirant groups the owner already belongs to, days 6–15 (window extends 5 calendar days). **Contingency:** if n=12 still cannot be recruited by day 15, "the pilot slips — thresholds are not lowered, tracks are not pooled to fake n=12, n is not reduced; M3.5 slips week-for-week in elapsed time … under an owner decision recorded in the M3.5 gate note". Availability is honestly unclaimed throughout: channels specified, permissions/response rates not asserted. (Fallback trigger-day wording — "opens immediately" vs the days-6–15 box — is a Stage-5 runbook clarification, §5; it does not leave any trigger without an action.) |
| **R3-3 Honest elapsed calendar** | **PASS** | §4 calendar table retained at **25–37 focused solo weeks** with the sequential sum shown in place (lows 1+3+3+3+2+2+3+2+2+2+2 = 25; highs 2+5+4+4+2+3+4+3+3+4+3 = 37) — **recomputed this session row-by-row: cumulative column exact (1–2 … 25–37)** ✓. The R3 overlap claim is deleted (not subtracted): §4-M3.5/table derivation "no overlap credit taken" and elapsed-table row "M3.5 recruiting overlap credit 0 (claim deleted) … Solo effort cannot parallelise" — the branch `12`§5.3 allowed. Pilot fixtures counted inside ranges as demanded: M2 derivation "**pilot fixtures counted inside this range: valid NEET-180Q and JEE-75Q schema files with §1b `syllabus_item_id`s**, created as the validators' full-paper test data (R3-3 — no weeks added beyond the range)"; M3.5 derivation "**fixture finalisation counted inside this range**". **Elapsed table (§4) recomputed this session:** focused 25–37 + Play declaration/listing review wait at M7a **+0–6** (the allowance R3's derivation named and excluded, now added) + one pilot-retest loop **+1–2** (orchestrator-set, basis stated: fresh n=6 single-track sessions ≈ half the main pilot's session load + screening lag; format-redesign rework recorded separately) + FSRS stall contingency **+0** (already inside M1's 3–5 — double-count correctly avoided) + fixtures **+0** (counted above) = **26–45 wks** (lows 25+0+1=26 ✓; highs 37+6+2=45 ✓) → **≈6–10 elapsed months** (26÷4.33≈6.0; 45÷4.33≈10.4, labelled ≈ — recomputed ✓); no-retest memo 25–43 wks (25÷4.33≈5.8→6; 43÷4.33≈9.9→10 ✓). Headline discipline corrected: "This is a *focused-effort* number, **not** an elapsed-calendar promise (R4 correction: R3's '≈6–9 elapsed months' headline conflated the two)" and "**The owner should plan around 26–45 elapsed weeks (≈6–10 months), not the 25–37 focused number**". **Low-end honesty vs the prior critic's ~30–44 wk estimate (`12`§4): PASS.** R4 states in place: "The low end (26) is an arithmetic floor — it requires a zero-week Play wait and a minimum-size retest simultaneously; the critic's '~30–44 wks' (`12`§4) sits inside this range and implicitly assumes several Play-wait weeks at its low end." Verified: 30 = 25 focused-low + 1 retest-low + 4 Play-wait weeks ("several" ✓), 44 reconstructs at the high end (37+6+1 / 37+5+2) ✓, and 30–44 ⊂ 26–45 ✓. The floor conditions are disclosed rather than buried, and the no-retest memo (25–43) is shown so the conditional nature of the 26-low (it includes a retest) is auditable. Beyond-range extensions (second retest loop, rejected-first-time Play declaration) are stated as extending beyond 45 in the same paragraph — disclosed, not absorbed (cross-ref wording to §5-R6 is a §5 note, not a silent gap). |
| **R3-4 Tier-2 arithmetic + runner costs** | **PASS** | **Windows:** §4 intro table now carries every platform for **both** gate passes (gate-pass-1 ≈ launch+90 d ≈ 13 wks, 90÷7=12.86 ✓; gate-pass-2 ≈ launch+180 d ≈ 26 wks, 180÷7=25.71 ✓) — recomputed this session and consistent in every cell: Web T2-W0 1 + build/tests 2–3 = gate+3–4 → launch+16–17 / +29–30 ✓; Desktop-Linux gate+1–2 → +14–15 / +27–28 ✓; **Desktop-macOS gate+2–3 standalone (runner setup 1, explicitly "shared with iOS entry wk 1, counted once", + packaging/sandbox-entitlement preview 1–2 per 04§8) → launch+15–16 / +28–29, with +1–2 incremental after the iOS scaffold** ✓ (window present in intro, Tier-2 table line 1093, and §5-O1 — the R3 omission is closed everywhere); Desktop-Windows setup 1 + MSIX/packaging/preview 3–4 = gate+4–5 → +17–18 / +30–31 ✓; **iOS submission-ready gate+5–6** (1+3–4+1 = 5–6, correction stated in place) → launch+18–19 / +31–32 ✓. Grep this session for stale operative windows: **no operative "gate+5–7", "launch+18–20" or "5–7 wks" remains** — the strings survive only in correction/meta mentions (header line 14, validation box line 84, the in-cell correction at line 709, N1 row line 1194, R3-4 row line 1206). Tier-2 table (lines 1091–1093) and §5-O1 (line 1131: pass-1 web +16–17, Linux +14–15, macOS +15–16, Windows +17–18, iOS +18–19; pass-2 = pass-1 +90 d) restate the same numbers — consistent everywhere. Apple release remains "submission-ready + Apple review, **no SLA — no release date promised**". (The macOS "(sequential: iOS-ready +1–2)" parenthetical in the intro cell is Stage-5 wording to tidy — the operative standalone numbers it sits beside are the correct, consistently-restated ones; §5.) **Runner costs:** §4 runner gate names the providers to price — **GitHub Actions** (https://github.com/pricing · https://docs.github.com/en/billing/concepts/product-billing/github-actions), **Codemagic** (https://codemagic.io/pricing/), **Bitrise** (https://bitrise.io/pricing) — with dated mechanism: (i) M1 trial — dated written quote from ≥1 named provider attached to the spike note **before the trial slot opens** (slot T0+4–7 wks, §1d/§4-M1; no quote → slot does not start); (ii) Tier-2 entry — at **entry week 1**, fresh dated quotes from ≥2 named providers per runner type, entry does not start until quotes are on file (M1 quotes explicitly not reused); (iii) **₹ envelope per runner-month set by the owner at Stage 5 (§5-O1)**, labelled owner-set, no figure stated; cheapest compliant quote over envelope → entry slips until a written raise or cheaper quote. **Zero invented prices verified by grep this session:** the only ₹/$ figures in 14 are the §3/O5 student-price anchors (₹499–₹999 THIN range on Testbook/AnkiMobile legs, ₹85–₹90 IAPs, Embibe ₹799/mo — all carried from 07/05 traces) and the Play "15% first $1M" fee threshold (lines 657, 1192) — **no runner price, per-minute rate, or envelope figure appears anywhere**. Existence of all three provider pages live-verified this session (§3 SC-R4-1..3, all HTTP 200). The envelope *figure* remains an owner Stage-5 blank-by-design (labelled as such in §5 defaults, lines 1147–1150, and the closing note) — scored under Constraint (§2.5), held at 4 not 5 for exactly that residual. |
| **R3-5 Appendix traceability sweep** | **PASS** | Appendix FIX-2 row (line 1159) now points the real-browser exit test at the **Tier-2 web gate** ("real-browser exit test lives there, not in M3 — R3-5 traceability fix"; "no Tier-1 M3 web test exists"); FIX-3 row (line 1160) points the persistence gates at **Tier-2 web entry gate T2-W0** ("gates live there since R2-4 de-pulled them from M2; R3-5 stale-pointer fix"). FIX-5/FIX-12/R2-1/R2-2/R2-3/R2-6 rows restated to R4 state (per-track gates, elapsed table, both-pass windows, quote-gate) with body § anchors; N1–N4 rows (lines 1194–1197) and the R3-1..R3-5 table (lines 1201–1207) each carry body § + report §/URL traces (`12`§ / `13`§ / 01–05 §§). Body greps this session found no operative stale pointer re-importing Tier-2 web work into Tier 1: §1d gates are headed "Tier-2 web entry gate T2-W0 … moved out of M2 by R2-4" (lines 507–508), §4-M2 states the de-pull explicitly (lines 855–862), and the §4-M3 bullet's web/desktop mentions carry "(Tier 2)" deferral labels in place (lines 868–869). No orphan appendix claim found in this pass beyond the §5 minor cross-ref note (elapsed-table "recorded risks (§5-R6)" for second-retest scope). |
| **N1 iOS Tier-2 upper bound (`13`§7)** | **PASS** | Components 1+(3–4)+1 restated as **5–6 wks** with the sum shown (1+3+1=5, 1+4+1=6) at §4 intro (line 709), Tier-2 table iOS row (line 1091: "gate+5–6 … launch-relative pass-1 +18–19 wks, pass-2 +31–32 wks"), §5-O1 (line 1131), FIX-12/R2-3 rows (lines 1169, 1178) and the N1 row itself (line 1194). Launch-relative pass-1 13+5–6 = 18–19 ✓, pass-2 26+5–6 = 31–32 ✓ (recomputed). R3's "5–7 / 18–20" survives only as the corrected-from string. |
| **N2 Pilot retest scaling (`13`§7)** | **PASS** | §4-M3.5 retests restated proportionally and per track: "a retest re-runs **the failed track only, with n=6 fresh participants in that track** … judged on **identical per-track thresholds** (≥5/6 completers, same track median/p75 time bounds — 'same thresholds' now means same per-track rules, never the pooled ≥10/12 absolute)". The literal R3 wording ("n=6 subset, same thresholds" against ≥10/12 absolute counts — unsatisfiable for 6 people) is named and deleted in place. Import-reality leg A explicitly has no participant retest (supply fact, not performance variable; format change = new A2 path + mini-pilot). Recruiting for retests is tied to the §4 elapsed table's 1–2 wk retest-loop allowance and the named channels. |
| **N3 YouTube-count justification (`13`§7)** | **PASS** | Removal kept, reason reworded as demanded: Row 1 (line 180) — "**view count removed: not relied upon** (counts were method-dependent — fetchable via raw-JSON `viewCount` in 07 #2, not absolutely unfetchable; no claim rests on them, validation N3/`13`§4)"; Row 3 (line 182) — same treatment citing 07 #23; appendix N3 row (line 1196) and spot-check para (lines 1228–1233) restate it uniformly. No view count is quoted as a demand claim anywhere operative (the raw-JSON values 26,012 / 231,570 appear only in the meta justification of the removal itself). |

**Tally: 8 PASS (R3-1, R3-2, R3-3, R3-4, R3-5, N1, N2, N3) / 0 PARTIAL / 0 FAIL.**
No fix is a prose patch over unchanged scope: the pooled pilot gates, the
elapsed-months headline, the iOS window sum, the unnamed recruitment channel,
the mechanism-only runner costing and the stale appendix pointers are all
replaced by corrected specifications whose arithmetic was recomputed this
session. The §5 Stage-5 clarifications below are wording-level and change no
operative number, gate outcome in the main cases, or score.

---

## 2. Rubric scoring — justification per line (fresh, on R4)

### 2.1 Evidence quality — 4/5 (30%)

Held at 4, solidity up. The round-2 holds from `12`§2.1 are cured: the internal
arithmetic slips in R3's own new numbers (iOS +1 wk, M3.5 overlap, elapsed
headline) are corrected and were recomputed clean this session (§1 R3-3/R3-4,
§3 SC-R4-5); the wedge-post wording that was UNFETCHABLE to the round-2 critic
was fetched live in `13` (D11/D12, §2-A2 quotes both posts capped at
existence/wording); N3's justification now matches 07 #2/#23 exactly. New
external claims this round (three runner pricing pages, Flutter desktop docs)
were live-verified this session (§3: all HTTP 200, SUPPORTS). No market
statistic or runner price was invented to fill a blank — orchestrator-set
gates/estimates are labelled in place with derivations (§4 intro numbering
discipline, retained). Held below 5 by: ExamSide quarantine provenance still
inferred/blog-dataset (labelled, arithmetic verified in 07 — honest, but
inferred; bounded to the exclusion-only quarantine list, seed normative source
is CBSE); THIN items (standalone scale, FSRS-UG demand, PW/Testbook price
transfer) remain thin — honestly labelled, which is good evidence *handling*
but not strong evidence; and the minor internal wording ambiguities noted in
§5 (leg-B no-tally sentinel, macOS sequential parenthetical, fallback trigger-day
phrasing) — estimate-internal, not sourced-claim failures. No CONTRADICTS and
no UNFETCHABLE among this session's live checks.

### 2.2 Market fit — 4/5 (25%)

Up from 3 (the floor). `12`§2.2 set the bar for 4 explicitly: pilot evidence **or**
a stronger demand-transfer argument — specifically, "a falsifiable, per-track
pilot spec plus the Appendix-B transfer would earn 4". R4 delivers both halves:
(1) the pilot is now falsifiable per track with no pooling rescue (capture,
import-file, import-reality legs A/B, quick-log — §4-M3.5), pre-committed
per-track downgrades including quick-log-only aggregates, and a named-channel
recruitment protocol with a slip-not-lower contingency, so the supply bet
(machine-readable keys) will actually be tested before that track's M5 spend;
(2) Appendix B theme-2 wording (manual-analysis burden + explicit tool request,
§2-A2, scores 1, existence/wording capped) transfers the analysis job in
students' own words, and theme-1 forgetting supports the re-attempt job without
being upgraded to FSRS-UG prevalence (§5-R11 states exactly that). Top evidenced
pains keep shipped-design answers (cross-mock import + analysis, reliability
gate, burst drill, same-device distraction caution as per-app choice). Held
below 5 because the *standalone* demand and FSRS-UG demand remain THIN by R4's
own labels (§0 Conflicts 1–2, §5-R11): the job is evidenced inside coaching
apps, paper copies and low-score forum wording; prevalence is nowhere claimed
and nowhere yet proven. The pilot spec earns the 4; pilot *results* would be
needed for anything higher — R4 does not pretend otherwise.

### 2.3 Feasibility — 4/5 (20%)

Held at 4, now solidly. Against the PIPELINE fail test as written — dependence
on nonexistent platform capabilities — R4 depends on none: Tier-1 is Android
only (camera/crop/DB/notifications all specified for Android), desktop crop and
web capture are Tier-2 with specified paths or explicit deferrals, the blocker
is an Android attempt with a Play-declaration + Xiaomi-test exit and an in-app
timer downgrade, iOS shields are entitlement-gated Tier-2 with ≥3 hand-built
extension targets budgeted. The round-2 feasibility holds (`12`§2.3: elapsed
headline vs excluded waits, iOS sum slip, unsized retest contingencies) are
cured: elapsed is now the honest two-number table (26–45 wks, §1 R3-3), the iOS
window sums correctly for both gate passes, and the retest loop is sized (+1–2
wks, single-track basis stated). Counted-scope derivations verified (M1 10 FSRS
behaviours, M2 6 schema tables + fixtures now inside the range, M5a/M5b split
with per-track entry criteria). Held below 5 by residuals scored here rather
than hidden: the 26–45 wk elapsed range is conditional (recruitment inside the
date-box, one retest loop, first-pass Play declaration — beyond-range paths are
disclosed in text but not inside the range); the macOS sequential parenthetical
wording (§1 R3-4); and the runner ₹ envelope figure still to be set by the owner
at Stage 5. The mid-case 35.5-wk figure is defensible as a labelled planning
midpoint (§4 residual attack). Sized, sequenced, and solo-runnable — no
impossibility is hidden (overlap claim deleted precisely so solo effort is not
parallelised on paper).

### 2.4 Differentiation — 4/5 (15%)

Held at 4, strengthened. The wedge ships in design (§0 + §2-A2 three-path import
+ official-pattern grading + syllabus-seeded aggregates), is now piloted at its
weakest assumption per track with pre-committed per-track downgrades, and the
downgrade can fire for one track only — differentiation is falsifiable rather
than asserted, and a JEE-leg failure can no longer be masked by NEET success or
vice versa. Appendix B theme-2 wording describes the wedge's analysis layer in
students' own words. Held below 5 as in both prior rounds: import formats are
open schemas (copyable by a better-resourced incumbent), and if leg A fails for
a track the wedge thins to quick-log-only aggregates whose distinctness R4
itself states is thinner — the synthesis prices its own downgrade honestly
rather than claiming the wedge unconditionally.

### 2.5 Constraint fit — 4/5 (10%)

Held at 4, solidity up. The comfort constraints (no-ads/no-account) are priced
and gated, not assumed free: Android-first Tier-1 with the discovery gate
(≥500 installs ∧ ≥20,000 impressions ∧ ≥2.5% in 90 d, arithmetic consistent,
labelled orchestrator-set) before any Tier-2 spend; day-90/day-180
fail-contingency with Tier-2 killed for v2 at second fail by default; subsidy
day-shape (6–8 focused days/yr) or a day-90 enable-purchase forced choice
(§5-O2); runner quote-gate with named providers, dated slots, ≥2 quotes per
runner type at entry, and a no-silent-over-envelope rule (§4). Android-first is
an explicit owner decision (§5-O1 option (a) vs written option (b)), not a
silent de-scope (§4). Held below 5 by: the runner ₹ envelope is still an
owner-set figure with **no default number** at Stage 5 (labelled blank,
lines 1147–1150/1255–1256 — honest, but the one number R3-4's alternative branch
asked to see as a ratify-or-adjust default); owner ratification of all defaults
is still the pending Stage-5 act by pipeline design; and the discovery/pilot
thresholds remain risk-appetite defaults (labelled as such — honest, but
defaults nonetheless).

---

## 3. Citation spot-check (Stage-4 round 3: live re-fetch of NEW/changed claims)

**Method (2026-12-10, this session):** direct `curl -sL` (Chrome UA) fetches of
the pages R4 claims were fetched this round, plus the new Flutter-desktop URL
introduced in R4's R3-4 appendix row; HTML stripped to text and keyword-checked
against the specific claims; internal arithmetic (elapsed table, Tier-2 windows,
pilot proportions, cumulative calendar) recomputed independently in python;
r4 grepped for stale operative strings and for any ₹/$ runner figure; the two
new recruitment subscriber counts traced to `03` App. B lines this session.
6 checks against what **14** claims. Verdicts SUPPORTS / OVERSTATES /
CONTRADICTS / UNFETCHABLE.

| # | 14 claim (section) | Source fetched live / checked | Verdict | What the source actually says |
|---|---|---|---|---|
| SC-R4-1 | Header + §4 runner gate + R3-4 row: Codemagic pricing page "fetched HTTP 200 this round (existence only)" — https://codemagic.io/pricing/ | This session: HTTP **200**, 74,011 B, title "Pricing \| Codemagic"; extracted text shows macOS (Mac mini M2/M4, Mac Studio), Linux X2/X4 **and Windows** minute-based pricing tiers | **SUPPORTS** | Page resolves verbatim as claimed, and does price both runner types the gate needs (macOS + Windows) via Codemagic alone. R4 quotes no Codemagic price (grep-verified, §1 R3-4) — "existence only" handling is exact. |
| SC-R4-2 | Same locations: Bitrise pricing page "fetched HTTP 200 this round (existence only)" — https://bitrise.io/pricing | This session: HTTP **200**, 703,812 B, title "Plans & Pricing"; extracted text shows fully-managed **macOS or Linux** infrastructure with per-minute machine pricing (M2 Pro / M4 Pro classes) | **SUPPORTS** (existence, as claimed) | Page resolves verbatim as claimed. Note honestly: extracted text shows **no Windows offering** — but R4 never claims Bitrise prices Windows runners; the gate requires ≥2 quotes *per runner type*, satisfiable for Windows by GitHub Actions + Codemagic (SC-R4-1/3) and for macOS by all three. No overstatement in 14 as written; the quote-stage discovery that Bitrise is macOS/Linux-only is exactly what the ≥2-quote mechanism is for. |
| SC-R4-3 | Header + §4 runner gate: GitHub pricing page fetched HTTP 200 — https://github.com/pricing · billing concepts https://docs.github.com/en/billing/concepts/product-billing/github-actions | This session: both HTTP **200** (941,891 B, "GitHub plans and pricing"; 240,563 B, "GitHub Actions billing"); billing page text covers per-minute Actions runner billing incl. macOS/Windows classes | **SUPPORTS** | Both URLs resolve verbatim as claimed; GitHub Actions is a real second Windows-runner quote source alongside Codemagic, so the ≥2-quotes-per-type gate is satisfiable with the three named providers. No GitHub price is quoted in 14 — consistent with the no-invented-prices rule. |
| SC-R4-4 | R3-4 appendix row (line 1206): macOS-desktop window completeness traced "per 04§8 https://docs.flutter.dev/platform-integration/desktop" | This session: HTTP **200**, 202,061 B, title "Desktop support for Flutter"; page covers Windows/macOS/Linux desktop targets | **SUPPORTS** (existence) | URL resolves and the Flutter desktop platform (incl. macOS) is real as cited. The packaging/sandbox-entitlement substance rests on 04§8 (04 lines 559–560: "Desktop packaging (MSIX notifications identity, macOS sandbox entitlements, Linux packaging) is per-OS release work") — R4's §4 cell cites 04§8 for the 1–2 wk component and the Flutter URL only joins it in the appendix trace row. Light/existence claim, correctly weighted in 14 (the 1–2 wks is labelled an orchestrator-set estimate in the §4 intro). |
| SC-R4-5 | §4 elapsed table + Tier-2 intro table + calendar: focused 25–37; elapsed 26–45 (Play +0–6, retest +1–2); mid-case 35.5; Tier-2 both-pass windows; pilot proportions (≥5/6, ≥4/6, 40 s/row, p75 14th of 18) | Independent recomputation (python, this session): milestone ranges sum 25/37 with cumulative column exact at all 11 rows; 25+0+1=26, 37+6+2=45; 26÷4.33≈6.0, 45÷4.33≈10.4, memo 25–43 (5.8→6, 9.9→10); mid (25+37)/2=31, 31+3+1.5=35.5 (≈8.2 mo); gate 90÷7≈12.86→13, 180÷7≈25.71→26; per-platform pass-1/pass-2 launch windows all recompute (web 16–17/29–30, Linux 14–15/27–28, macOS 15–16/28–29, Windows 17–18/30–31, iOS 18–19/31–32); 10/12=5/6=83.3%, 8/12=4/6=66.7%, 600÷15=40 s, 20×40 s=13.3 min, ⌈0.75×18⌉=14 | **SUPPORTS** | Every operative planning number in R4's new tables recomputes exactly. (The macOS sequential-after-iOS-scaffold reading is the one wording ambiguity — operative standalone numbers are correct everywhere; §5.) |
| SC-R4-6 | §4-M3.5 recruitment rationale: r/Neet_india 42,677 subscribers; r/JEENEETards 617,560 subscribers "per 03 App. B `/api/subreddits/search` — discovered, not fetched … availability unclaimed" | Traced this session to `03-student-pain-points.md` line 230 (App. B): "r/Neet_india (42,677 subscribers; fetched this round)" and "r/JEENEETards (617,560 subscribers per `/api/subreddits/search?subreddit_prefix=JEE`, HTTP 200)" described there as "discovered, not fetched (bounded scope)"; corpus line 238: 493 unique posts (r/JEE 163, r/Neet_india 100) | **SUPPORTS** | Both counts and the discovered-not-fetched status are transcribed exactly from 03 App. B, including the honest availability caveat R4 carries forward. No new fetch is claimed for JEENEETards in 14 — and none is needed, since availability (mod permission) is explicitly not claimed. |

**No CONTRADICTS, no OVERSTATES, no UNFETCHABLE.** The three "fetched HTTP 200
this round" claims in R4's header are all true this session (SC-R4-1..3), with the
Bitrise-Windows absence correctly *not* claimed by R4. The external-spine
discipline of rounds 1–2 (wording-capped Reddit, date-stamped volatiles, struck
PW price, corrected FGS citations) is retained without regression in the sections
re-checked here.

---

## 4. Residual attacks

**Does anything in R4 still overstate?**
No operative overstatement found. The candidate spots all resolve in R4's favour
on inspection: the 26-wk elapsed low is labelled an arithmetic floor requiring a
zero-week Play wait (§4, quoted §1 R3-3); the mid-case is labelled planning
arithmetic, with the owner told to plan around the range, not the midpoint;
leg-B/T4 wording is conservative in direction (see §5 notes); Bitrise is never
claimed to sell Windows runners (SC-R4-2); JEENEETards availability is explicitly
unclaimed (SC-R4-6); runner prices are refused rather than rounded from the live
pages (SC-R4-1..3 — the pages *do* show per-minute prices this session, and R4
quotes none, which is the demanded behaviour, not a gap). THIN labels on
standalone demand, FSRS-UG demand and the ₹499–₹999 range are retained verbatim
in substance.

**Does R4 silently de-scope "all devices"?**
No. The re-tiering is headlined in §4's first paragraph, drafted as the §5-O1
owner acknowledgement ("'all devices' (PLAN) now means 'all devices, sequenced —
Android at Tier-1 launch; iOS/desktop/web only after the §5-O7 discovery gate and
per-platform entry gates'"), preserves written option (b) (four-platform v1.0
with calendar estimates), and prices the fail path (Tier-2 frozen at day-90 fail,
killed for v2 at day-180 fail unless written override with a ship-anyway date).
PLAN's own "compiled later via CI … when release time comes" (PLAN:21-22, via
`12`§4) already deferred non-Android compilation; R4 keeps the codebase half
(multi-target scaffold from M0) and makes the release half explicit with dated,
both-pass windows. The standing caveat from `12`§4 applies unchanged and is an
owner-gate risk R4 surfaces rather than conceals: the acknowledgement is drafted,
not yet ratified — ratifying Stage-5 defaults unexamined could let "all devices"
decay into Android-only under the word "successful". That is precisely what the
O1 written-override mechanism exists to prevent; it is Stage-5's act to perform.

**Does R4 hide a solo-dev impossibility?**
No. Tier-1 scope is Android-only with counted derivations per milestone
(verified sums, §3 SC-R4-5); M5 is split with per-track entry criteria so a
failing track blocks only its own engine; FSRS own-code has a pre-committed
stall-rule exit (vector-diff spike, §1a) rather than open-ended bleed; the
blocker has a downgrade exit; the pilot runs *before* M5 spend with per-track
kill/downgrade consequences; and the pilot itself is specified for a solo
facilitator ("one facilitator (owner or developer — solo-team reality)", timing
from screen recordings, no analytics SDK). The deletion of the M3.5 overlap
credit is the anti-impossibility tell: R4 refuses to parallelise one person's
recruiting effort and session facilitation on paper. Runner dependence is real
but gated (dated quotes before any slot opens; providers live-verified) and
confined to a ≤2-day M1 trial plus Tier-2 entry week 1 — nothing on the Tier-1
critical path depends on a runner existing. Part-time scaling is stated
(focused portion scales inversely; external waits do not). 26–45 elapsed weeks
full-time is a large but credible solo commitment for the enumerated scope; it
is not presented as part-time-compatible without the stated scaling.

**Is the mid-case 35.5-wk elapsed figure defensible?**
Yes — as a labelled planning midpoint under stated conditions, not as a promise.
Arithmetic recomputed: focused mid (25+37)/2 = 31 + Play-wait mid 3 (of 0–6) +
retest mid 1.5 (of 1–2) = **35.5 wks ≈ 8.2 months → "≈8 elapsed months"** ✓.
Conditions are visible in the same table: exactly one retest loop (conservative
versus the no-retest memo 25–43), a mid-range Play wait, first-pass declaration
acceptance, and recruitment completed inside the date-box (the slip contingency
is specified in §4-M3.5 but sits outside the 26–45 range by design — week-for-week
slip, owner-recorded). Midpoints of planning ranges are conventions, not
probabilistic expected values, and R4 does not dress 35.5 up as one: the
directive sentence is "**plan around 26–45 elapsed weeks (≈6–10 months)**, not
the 25–37 focused number", with 35.5 offered as "mid-case arithmetic for schedule
planning". Cross-check against the prior critic's independent ~30–44 wk realistic
span (`12`§4): 35.5 sits centrally inside it, and R4's low-end explanation (floor
requires zero Play wait; ~30 implicitly assumes ~4 wait weeks) reconstructs
exactly (§1 R3-3). Defensible for planning a solo schedule; the range, not the
midpoint, is the commitment — and R4 says so.

---

## 5. Verdict and Stage-5 clarifications (non-blocking)

**Verdict: PASS.** Weighted avg **4.00/5** (≥4.0 ✓), every line ≥3 ✓
(Evidence 4, Market 4, Feasibility 4, Differentiation 4, Constraint 4).
Per-fix tally **8 PASS / 0 PARTIAL / 0 FAIL** (R3-1..R3-5, N1, N2, N3).
**ROUND-4 required fixes: none.** No further Stage-4 round is needed to meet the
PIPELINE.md pass bar; the synthesis may proceed to Stage-5 owner ratification of
the §5 defaults (O1/O2/O7 numbers, runner ₹ envelope figure, tiering
acknowledgement) as designed.

The following are **non-blocking clarifications recommended for the Stage-5
runbook/ratification notes** — wording-level, changing no operative number,
gate outcome in the main cases, or score, and therefore **not** ROUND-4 fixes:

1. **Leg-B no-tally sentinel (§4-M3.5).** Define the "failing ratio >1" entry
   explicitly (e.g. "treated as +∞ for ordering — sorts after every timed
   ratio") so the leg-B median is mechanically unique even in the even-n edge
   case where a sentinel's magnitude could otherwise sit at the median position.
   Also confirm the "(or T4 FAIL …)" parenthetical in the both-fail consequence:
   as written it can be read as T4-fail-alone killing the wedge even when leg A
   passes; if the conservative escalation is intended, say so in one clause.
2. **macOS sequential parenthetical (§4 intro, line 707).** Reword
   "(sequential: iOS-ready +1–2)" so it cannot be read as launch+15–16 being
   iOS-submission-ready-plus-1–2 (pass-1 iOS-ready is launch+18–19); the intended
   reading is "+1–2 incremental after the week-1 iOS scaffold exists", with
   launch+15–16 the standalone window. Operative numbers are already consistent.
3. **Recruitment trigger-day alignment (§4-M3.5).** Align "fallback opens
   immediately in parallel" (2-working-day modmail trigger) with the days-6–15
   fallback box — e.g. state whether a day-2 refusal opens fallback posting on
   day 3 or at day 6. Trigger, channels and date-box are all specified; only the
   start-day phrasing needs the runbook's one-line ruling.
4. **Elapsed-table cross-references (§4).** Cross-ref the recruitment-slip
   contingency (§4-M3.5: week-for-week slip beyond the date-box) and the
   second-retest scope in the elapsed table / §5-R6 (the table's "recorded risks
   (§5-R6)" currently covers the Play-declaration path explicitly; add the
   recruitment-slip and second-retest paths by name). Both are already disclosed
   in body text — this is traceability tidiness only.

*End of round-3 re-check. Fetches: direct curl this session (Codemagic, Bitrise,
GitHub pricing + Actions billing docs, Flutter desktop docs — all HTTP 200);
03 App. B lines traced for subscriber counts; internal arithmetic (calendar
cumulative, elapsed additions, Tier-2 both-pass windows, pilot proportions)
recomputed independently; r4 grepped for stale operative windows, pooled
thresholds and any runner ₹/$ figure. No VM tier needed; direct reddit.com not
relied upon (archive records in 03/13 stand as cited).*
