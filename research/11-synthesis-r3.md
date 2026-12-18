# 11 — Synthesis R3 (Stage 4, round 2): Study Companion v2 feature set — corrected

**Status: REVISED synthesis for Stage-4 round-2 re-check. Supersedes `09-synthesis-r2.md`
in full** (not a patch). Applies the 7 ROUND-2 REQUIRED FIXES from
`10-critic-recheck-r2.md` §5 (R2-1..R2-7) as scope/calendar/gate decisions and
closes the FIX-12 PARTIAL verdict (10§2). All 13 round-1 fixes from
`06-critic-review.md` §7 remain in force as corrected in R2 except where a
round-2 fix explicitly moves scope (M2 web scaffolding → Tier-2 entry gate,
R2-4; M5 split → M5a/M5b, R2-1). The wedge (§0) and monetization line (§3)
are unchanged in substance.
Inputs (all in `research/`, accessed Dec 2026): `01-competitor-market.md`,
`02-exam-syllabus-reality.md`, `03-student-pain-points.md` (**now incl.
Appendix B — Reddit via Arctic Shift archive, 493 unique posts analysed;
direct-reddit zero-claims banner superseded only for archive-sourced content**),
`04-platform-feasibility.md`, `05-pricing-monetization.md`,
`06-critic-review.md` (critic live re-fetches, 2026-12-10), `10-critic-recheck-r2.md`
(re-check live re-fetches, 2026-12-10), `07-validation-audit.md` (Stage-3.5
validation, 77/77 checks — strikes S1/S2 + downgrades M1–M4 applied here),
`PLAN.md`, `PIPELINE.md`.
Fresh fetch this round: MistakeVault Play page re-fetched 2026-12-10 (R2-5;
"1+ Downloads" verified in fetched markup this session — see §1 Row 1 note).

**Evidence rule:** every verdict traces to a Stage-1 report section + a source URL
copied verbatim from that report (or from the critic's live spot-check record in
06§2 / 10§3 where marked). No new uncited factual claims. Synthesis-set targets
(budgets, gate thresholds, designs) are labelled *synthesis judgement*, never
presented as sourced facts. Thin-evidence items are marked **THIN**. Conflicts
are stated, not silently resolved.

**Numbering discipline for R2-1/R2-3/R2-6/R2-7 (read first):** where a fix
demands a number the reports do not contain (calendar weeks, pilot sample,
discovery-gate installs, subsidy days, runner prices), this revision states
the number explicitly as an **orchestrator-set gate / planning estimate —
synthesis judgement, not a sourced market statistic** — with its derivation
shown, for owner ratification-or-adjustment at Stage 5 (§5-O1/O2/O7 carry
decision-ready defaults, per R2-7). No market statistic has been invented to
fill a blank. Runner prices appear nowhere in 01–05/06/10, so no runner price
is quoted: §4 instead sets a dated quote gate (no Tier-2 entry milestone
starts until the owner attaches a written quote against a Stage-5 envelope).

> **⚠ Validation layer — now LANDED (07-validation-audit.md, 77/77 checks:
> 75 VERIFIED, 2 MISMATCH, 0 DEAD/UNFETCHABLE).** Strikes S1/S2 and wording
> downgrades M1–M4 from 07 are **applied in this revision** (§3 price = S1;
> §1 Row 3/§1d/M7a FGS citations = S2; validation-M1 crop wording §1/§4;
> validation-M2 Anki-preset framing §1a; validation-M3 Play-fee heading §3;
> validation-M4 homepage scope §0/§1c — see Fix Log appendix, validation
> section). Disposition of the four re-check suspects (10§4):
> (1) Row 5 abbreviated CBSE URLs → **expanded to four verbatim URLs** (§1 Row 5,
> R2-5). (2) Volatile figures without access dates → **date-stamped "accessed
> Dec 2026; volatile"** wherever quoted (Play buckets, pub.dev counts, Testbook
> promo — R2-5), **except the PW promo price, which validation S1 struck as
> UNVERIFIED rather than date-stamping** (§3); expect a "stale-by-recheck"
> downgrade anyway — none of these figures is load-bearing. (3) Drift ladder
> shorthand "opfs→…" → **corrected to live names** `opfsShared`/`opfsLocks`/
> `sharedIndexedDb`/`unsafeIndexedDb`/`inMemory` (10§3 SC-3; §1d, R2-5).
> (4) ExamSide-sourced quarantine provenance (§1b, §5-R5) → remains labelled
> inferred/blog-dataset; if validation further downgrades it, the quarantine
> list shrinks — the locked 106 seed is unaffected (normative source is CBSE,
> 02 App.A; quarantine is exclusion-only, §1b).
> **Additional suspect flagged by this revision:** the MistakeVault "1+"
> bucket (§0/Row 1) — carried from 01§5 without a live verify in round 1;
> **re-fetched 2026-12-10 in this round** (Play markup shows "1+ Downloads")
> and retained only with that date-stamp (R2-5; independently VERIFIED by
> 07 check A1). Remaining live suspect: ExamSide quarantine provenance (§1b)
> — already labelled inferred/blog; 07 re-summed the ExamSide totals exactly
> (07 #65/#66) without upgrading their provenance, so §5-R5's label stands.

---

## 0. The wedge, named precisely (Market fit / Differentiation repair)

**Who exactly:** NEET/JEE-UG aspirants (Classes 11–12 and droppers) already enrolled
in a coaching/test-series ecosystem (ALLEN, Aakash, PW, Vedantu, VMC, Resonance…)
who sit that coaching's mocks on paper/in-app, are taught to keep a paper mistake
copy, and lose continuity every time they change batch/coaching or source
(03§3.6; ALLEN/Aakash prescription in 03§1.3, 02§5).

**The job (one sentence):** after any mock — wherever it was sat — log each wrong
or shaky question once (photo or quick-log, <30s target), classify *why* it was
lost, and get it re-attempted on a spaced schedule, with recoverable marks visible
by chapter × cause across *all* sources on the student's own device.

**Why incumbents structurally won't ship this:** the evidenced incumbent offer is
analysis *inside its own silo* — ALLEN's "Improvement Booklets built from your
mistakes" (1Cr+ downloads, 01§2.2/§5) serves ALLEN mocks; Aakash analytics serves
Aakash mocks (03§1.3 unmet-need statement, 01§8b). A portable, student-owned,
cross-coaching import log would let the student's history walk away from the silo;
06§1.4/§3.5 read this as a structural incentive, labelled here as synthesis
inference from the silo evidence, not a sourced motive claim.

**Why existing clones don't own it:** the standalone mistake apps (Mistake
Notebook 100+, MistakeVault 1+ — Play buckets accessed Dec 2026; volatile, 01§5) replicate a photo+tags+resurfacing list —
the fix-8 descope in draft 08 collapsed to exactly that list (06§1.4). They have
**no cross-mock paper/attempt import format, no official-pattern grading
(NEET bubbling / JEE numeric CBT with dropped-question rules), and no
syllabus-seeded chapter mapping** feeding one aggregate. This revision ships that
import workflow in MVP (§2-A2, §4-M2/M5a/M5b) instead of claiming it — **and
pilots the import path itself at M3.5, including whether real coaching/book
keys are machine-readable in practice** (R2-2, §4-M3.5); if they are not, the
wedge claim downgrades in advance to quick-log-only aggregates (§2-A2, §4-M3.5
fail rules), so the pilot can falsify the supply assumption before M5a/M5b spend.
FSRS entrants
(Repeto, StudyDaily FSRS-6, 01§1.5) and generic blocker/timer clones (01§3.2)
are explicitly **demoted to components, not wedge**: FSRS is scheduler plumbing
under the re-attempt queue (§1a); the blocker is an Android-gated attempt (§1d),
not the headline.

**Clone-like items cut/demoted in this revision:** bundled formula content (cut,
already), custom OMR patterns (cut from MVP, §1c), desktop crop UI (deferred,
§1d), Windows toasts (deferred, §1d), widgets (fast-follow), FSRS-as-headline
(demoted), four-platform v1.0 train (re-tiered Android-first, §4).

### Conflicts surfaced up front (updated)

1. **Mistake log:** proven *feature* inside coaching apps (ALLEN 1Cr+) vs unproven
   *standalone product* (Mistake Notebook 100+, MistakeVault 1+ — Play buckets
   accessed Dec 2026; volatile, §1 Row 1; 01§5). The job is evidenced (03§1.3);
   standalone demand stays **THIN** — now gated by the §4-M3.5 pilot (capture
   *and* import paths, numeric thresholds, pre-committed downgrade rules,
   R2-2/R2-6) with a kill criterion before home-screen lock-in (Fix 9/12).
2. **FSRS for UG aspirants:** scaled SR market (AnkiDroid 1Cr+, Quizlet 5Cr+) vs
   03§1.7 + 02§5: India SR evangelism is NEET-PG/MBBS-skewed; the UG evidenced
   system is paper mistake copy + timed mocks. FSRS-UG demand: **THIN**. Sequencing
   bet + kill criterion in §5-R11 (Fix 12); the FSRS-prominence fallback now
   carries numeric firing thresholds in §4-M3.5 (R2-6).
3. **NEET-2027 mode:** contested and **unnotified** — no 2027 bulletin at access
   (**homepage-level evidence** on neet.nta.nic.in at access; a site-wide crawl
   was not performed — validation M4, 07 #63);
   Aakash asserts compulsory CBT while conceding the pattern "will be confirmed
   through the NTA's information for NEET UG 2027" (02§6.3, App.B.1; critic live
   §2 row 9). NEET-CBT is a contingent post-bulletin milestone, not a config flip
   (Fix 1, §1c).
4. **Chapter weightage:** no official chapter-wise weightage exists (02§4.1) vs
   ExamSide/blog aggregates (02§4.2–4.3, inferred aggregation, §5-R5). No
   hard-coded weightage table in v1 (§2).
5. **Accounts/sync/ads vs no-account niche:** scaled norm is accounts/sync (01§7);
   every no-account micro-entrant is ≤100–5,000 downloads (01 Exec.2). This
   revision **prices that burden into the plan**: Android-first discovery gate
   before platform spread (Fix 12, §4). Distribution is not claimed solved.
6. **Shell risk (newly surfaced, Fix 8):** 01§8b — "a v1 without a question corpus
   (or import path) is a shell." Draft 08 shipped grading engines with no question
   source. Resolved by shipping the import path in MVP (§2-A2); M5a/M5b are honestly
   labelled an engine for user-supplied papers, never a content product.

---

## 1. Feature verdict table

"MVP" = Tier-1 v1.0 ship list (§4). Tier 2 = preview/fast-follow builds after the
§4 discovery gate (Fix 12). Every row carries report § + URL.

| # | Feature (PLAN) | Verdict | MVP / Tier | Revised milestone | Platform scoping (04 reality) | Evidence (report § + URL) |
|---|---|---|---|---|---|---|
| 1 | **Mistake Vault** (capture/crop/search) | **KEEP, CHANGE scope** — the import-fed, cause-classified log is the wedge (§0): capture (photo) + quick-log + paper import all land in the same Vault records; home screen = due mistakes **only if** the M3.5 pilot passes (§4) | MVP (Tier 1 Android core loop) | M3 (capture), M3.5 (pilot gate), M4 (re-attempt queue) | **Android ✅** camera+gallery+crop (default `CropStyle.rectangle`; no perspective-quad warp — validation M1). **iOS Tier 2** same plugins (macOS CI, §4). **Web Tier 2 ⚠️**: capture path is blob→Uint8List→storage (camera_web returns a blob URL; `Image.file`/dart:io throws on web) + HTTPS + real-browser exit test (Fix 2). **Desktop Tier 2: import/view/tag/search only — NO crop in MVP** (`camera`/`image_cropper` have no desktop platform; `image` pkg is pixel ops with no crop-selection UI — desktop crop = new pure-Dart crop-UI spike, deferred, Fix 2). No ✅ is claimed for desktop crop | Job: 03§1.3 (Allen A/R/W/S/T system https://news.allen.in/jee-2027-tips-to-improve-your-mock-test-score/ ; mistake-copy video *title* evidences the pain — **view count removed: UNFETCHABLE JS-shell per critic §2 row 10**, https://www.youtube.com/watch?v=SLBF--zbBOo ). Standalone scale **THIN**: 01§5 Mistake Notebook 100+ (Play bucket, accessed Dec 2026; **volatile** — re-fetch at re-check, R2-5) https://play.google.com/store/apps/details?id=com.wallex.yanlisdefterim&hl=en_IN ; MistakeVault 1+ (01§5 bucket; **re-verified 2026-12-10** in this revision's fresh fetch — Play markup "1+ Downloads"; still **volatile**) https://play.google.com/store/apps/details?id=com.mony.mistakevault&hl=en_IN ; ALLEN scaled analogue https://play.google.com/store/apps/details?id=digital.allen.study&hl=en_IN . Platforms: 04§2 https://pub.dev/packages/camera + https://pub.dev/packages/camera_web + https://pub.dev/packages/image_picker + https://pub.dev/packages/image_cropper + https://pub.dev/packages/image |
| 2 | **FSRS review queue** (PLAN: FSRS-5) | **CHANGE: FSRS-6, scheduler-only, pure Dart, own code (option b, §1a)** — enumerated scheduler surface + named vector source; algorithm version stored per card/preset; FSRS-7 *reading* compat only | MVP (component, not wedge — §0) | M1 (engine+vectors), M2 (version field), M4 (UI) | All platforms incl. web ✅ (pure Dart closed-form). `fsrs_dart` FFI has **no web** — rejected for v1 | 04§7 + critic live §2 row 4 (wiki↔py-fsrs defaults identical): https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm · https://github.com/open-spaced-repetition/py-fsrs · https://pub.dev/packages/fsrs · https://pub.dev/packages/fsrs_dart · https://docs.ankiweb.net/faqs/what-spaced-repetition-algorithm.md . Market: 01§1.2 https://apps.apple.com/us/app/ankimobile-flashcards/id373493387 . UG demand **THIN**: 03§1.7, 02§5 (03 App. B theme 1 forgetting recurring-in-sample supports the *job*, not FSRS-UG prevalence; formulae caution §1a/R13) |
| 3 | **Solve-to-unlock blocker** | **CHANGE + SPLIT, "identical" deleted** — only the in-app rule (finish due cards → earn focus time) is common; enforcement is per-platform (table §1d). Hard blocking = Android MVP *attempt* gated by Play review + Xiaomi-class device test, else downgrade to in-app timer (Fix 4 exit criteria). Prevalence **THIN** | MVP-lite: in-app focus session (all builds) + Android overlay-blocker attempt. iOS shields Tier 2 | M7a (MVP attempt). **Readiness spike at M1** (§1d), filing dated by spike — not "file at M1" (Fix 5) | Android ⚠️ overlay+FGS, Play-declared. iOS ⚠️ entitlement-gated shields, picker tokens. Desktop ⚠️ nudge-while-running only. Web ❌ (Fix 4 table §1d) | 04§3 https://developer.android.com/reference/android/app/usage/UsageStatsManager + FGS type+`specialUse` justification https://developer.android.com/about/versions/14/changes/fgs-types-required + FGS Play declaration incl. demo video (04§3.1) https://support.google.com/googleplay/android-developer/answer/13392821 + https://support.google.com/googleplay/android-developer/answer/13315670 (**validation S2: answer 16558241 struck as FGS evidence — it covers AccessibilityService declaration+demo-video, not FGS; the FGS requirement itself stands via these sources**) + https://developer.apple.com/documentation/familycontrols + https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement + https://pub.dev/packages/screen_time_kit (26 downloads past-30-days, 0 likes per critic live §2; metric accessed Dec 2026, **volatile**, R2-5) ; desktop https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setforegroundwindow ; web ❌ https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria . Demand pattern only: 03§1.6 (**view count removed**, UNFETCHABLE per critic §2 row 10; title qualitative only https://www.youtube.com/watch?v=9KKlylagdmo ) ; **03 Appendix B theme 3 (archive-sourced, strongest r/JEE pattern-in-sample; prevalence still not quantified — existence/wording only)**: YouTube-shorts distraction https://www.reddit.com/r/JEE/comments/1u6epve/ · same-device study/distraction tension https://www.reddit.com/r/JEE/comments/1t2nuop/ ; 01§3 Forest https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN , StudyLock 5K+ https://play.google.com/store/apps/details?id=com.sophossoft.studylock&hl=en_IN |
| 4 | **Digital OMR** (NEET 180Q / JEE 75Q, +4/−1) | **CHANGE: dual-mode, scope = NEET bubbling + JEE CBT only, fed by imported papers** (Fix 1/8), **split M5a (NEET) / M5b (JEE) with entry criteria** (R2-1, §4). NEET-CBT is NOT built and NOT a flip; it is a contingent post-bulletin milestone (§1c). **Custom patterns CUT from MVP** (only the two notified patterns, instantiated from imported papers). Dropped-question rules explicit for **both** exams | MVP, Tier 1 (grading engine over user-supplied papers/keys — no bundled corpus, §2-A2) | M2 (import format), M5a (NEET engine), M5b (JEE engine) | Uniform in-app UI (no OS dependency) on Android Tier 1; same code Tier 2. Full NEET-CBT palette = config-gated contingent milestone after an official bulletin defines Q-count/duration/structure | 02§1 NEET 180/720/+4−1/0 pen-&-paper 2025+2026 https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2025/02/2025020754.pdf + https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/02/202602231394640855.pdf ; 02§2 JEE 75Q/300, Section B integer via virtual keypad, **+4/−1 both sections incl. dropped-rule +4 to all appeared** https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2024/10/2024102824.pdf + https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/202610241890224107.pdf ; 02§6.3 contested 2027 (Conflict 3). Student-OMR market thin: 01§4 OMR Master 5K+ , teacher EvalBee 5L+ (Play buckets accessed Dec 2026; **volatile**, R2-5) https://play.google.com/store/apps/details?id=in.rankguard.mcqmarker&hl=en_IN , https://play.google.com/store/apps/details?id=com.ekodroid.omrevaluator&hl=en_IN |
| 5 | **Syllabus checklist** (PLAN: 174 chapters, 6 stages) | **CHANGE: seed LOCKED at 106** (not owner-flippable at Stage 5 — Fix 7), versioned, granularity-typed; **"174" and "6 stages as exam fact" deleted** (stage labels app-internal only, §5-O6) | MVP | M1 (seed+count test), M6 (UI) | Seed *data* uniform (versioned JSON asset). **Persistence ⚠️ on web Tier 2** (Fix 3): checklist progress inherits Drift-web eviction risk (§1d trigger applies) | 02§0/§3.2 count (Phy 28 + Chem 19 + Bio 32 + Maths 27 = 106; NEET 79, JEE 74) from CBSE PDFs (four full verbatim URLs, R2-5; 02§8 `[CBSE-PHY]`/`[CBSE-CHEM]`/`[CBSE-BIO]`/`[CBSE-MATH]`) https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Physics_SrSec_2025-26.pdf + https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Chemistry_SrSec_2025-26.pdf + https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Biology_SrSec_2025-26.pdf + https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Maths_SrSec_2025-26.pdf ; mapping §1b. "6 stages: no basis" 02§0 |
| 6 | **Formula decks** (JSON/CSV import) | **CHANGE: import mechanism only, bundled content CUT from v1.0** (unchanged from 08 — critic endorsed) | MVP: import only. Content packs later, **THIN** | M2 (import format — shares the §2-A2 format family), M3/M4 surface | Import *format* uniform; **persistence ⚠️ on web Tier 2** (Fix 3, same caveat as Row 5) | Graveyard 01§6 jeemate pair 100+ each (Play buckets accessed Dec 2026; volatile) (no-ads/guest/weightage distinctness still did not scale); job free inside coaching apps 01§6. Import: 04§6 https://pub.dev/packages/file_picker . **Counter-signal (§1a caution, 03 App. B theme 6):** flashcards-alone contested for formulae in the largest retrieved r/Anki thread (score 242) https://www.reddit.com/r/Anki/comments/1yefh27/ — import mechanism only stays, no "memorise formulae" claim |
| 7 | **Widget + reminders** | **CHANGE (split, reconciled — Fix 4):** reminders MVP = **Android scheduled + iOS scheduled (Tier 2) + desktop/web in-app badges only**. The Windows-toast option is **not** shipped in v1 tiers (MSIX packaging deferred with desktop Tier 2); Row 7 and §4 now say the same thing. Widgets deferred fast-follow | MVP: reminders/badges. Fast-follow: Android Glance widget | M8a reminders (Tier 1 Android); widgets fast-follow | Reminders table §1d (Android exact-alarm honesty; iOS 64-cap rolling window; Windows/Linux/Web badges-only in v1 tiers). Widgets: Android+iOS only, two native UIs | 04§4 https://pub.dev/packages/flutter_local_notifications + https://pub.dev/packages/workmanager + web-impossible https://developer.mozilla.org/en-US/docs/Web/API/Push_API ; 04§5 https://pub.dev/packages/home_widget + https://developer.android.com/jetpack/androidx/releases/glance + https://developer.apple.com/documentation/widgetkit . Widget-specific demand: **not evidenced** in 03 — deferral is scope-driven, labelled |
| 8 | **Backup / restore** | **KEEP, CHANGE honesty on web** — zip is the no-account sync substitute (01§7) and entitlement-loss defence (Fix 11 restore paths added) | MVP | M2 (zip round-trip + entitlement-restore fields), M3/M8 (UX + web warnings) | Native: SAF/file_picker durable. **Web ⚠️:** export = Downloads-folder download, no read-back URI; storage best-effort under the **conditional** MDN rule quoted in §1d (Fix 3) — trigger-based export prompt, not copy-only | 01§7 via https://apps.ankiweb.net/ ; 03§4.3 Forest Pro login loss 279 helpful (https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN) ; 04§1 https://drift.simonbinder.eu/platforms/web + https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria + https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist ; 04§6 https://pub.dev/packages/file_picker + https://developer.android.com/training/data-storage/shared/documents-files |

### 1a. FSRS decision (mandatory) — own-code (option b), FSRS-7 reading path (Fix 6)

- **Decision: implement FSRS-6 scheduler-only in pure Dart (`lib/core/`, own code).**
  Official Dart `fsrs` 2.0.1 adoption is rejected for v1 *with the reason stated*:
  its README default 21 weights differ from the wiki/py-fsrs FSRS-6 defaults
  (critic live §2 row 4 + addendum: wiki `[0.212, …]` identical to py-fsrs), and
  the discrepancy is unexplained in 04§7 — adopting it would require the vector-diff
  explanation Fix 6(a) demands anyway, for a ~17-month-stale package (04§7,
  https://pub.dev/packages/fsrs). Own code is the cheaper honest path *provided*
  the full scheduler surface below is vector-tested **and the stall rule below
  does not fire**. `fsrs_dart` 0.3.0 (FFI Rust,
  **no web**; 306 downloads = pub.dev **past-30-days** metric per critic live §2;
  accessed Dec 2026, **volatile**, R2-5)
  rejected for v1 (04§7, https://pub.dev/packages/fsrs_dart). No optimizer in v1.
- **Enumerated scheduler surface (each behaviour defined from the named vector
  source and covered by a test before M1 gate passes):** (i) initial stability per
  grade (Again/Hard/Good/Easy); (ii) difficulty update; (iii) stability increase
  per grade on review; (iv) same-day/short-term stability rule (FSRS-6 `S^-w19`
  saturation term, 04§7); (v) retrievability from `(elapsed, stability)` and
  interval inversion at desired retention; (vi) learning/relearning *state*
  handling (new vs review vs relearning elapsed bands); (vii) deterministic fuzz/
  rounding (seeded, 04§7 notes fuzz rounding is the one float-sensitive point —
  "seed it deterministically"); (viii) max-interval cap; (ix) desired-retention
  clamp to a valid range; (x) day-boundary handling (elapsed-days computation,
  UTC per py-fsrs note in 04§7). Values come from the vectors, not invented here.
- **Vector source (named):** awesome-fsrs wiki "The Algorithm" FSRS-6 section +
  py-fsrs defaults (identical per critic live check) —
  https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm ·
  https://github.com/open-spaced-repetition/py-fsrs . Explanatory cross-check:
  Anki manual https://docs.ankiweb.net/faqs/what-spaced-repetition-algorithm.md .
  **Validation M2 framing:** the Anki manual page itself states no FSRS version
  number (07 #13) — any "current Anki presets use FSRS-6" framing is
  **ecosystem-inferred** (07 A11 Anki-26.9.3 round-trip evidence + py-fsrs
  defaults), hedged exactly as the FSRS-7-default hedge below; the manual is
  cited only for FSRS-vs-default contrast + desired-retention control.
- **Schema + obsolescence (Fix 6):** M2 stores `algorithm_version` +
  parameter-count per card-preset. v1 *schedules* only 21-param FSRS-6. **34-param
  FSRS-7 reading compat:** a 34-param preset can be parsed, stored, and displayed
  (parameter set preserved intact) but is **not scheduled** in v1 — scheduling one
  shows "FSRS-7 scheduling not in this build" rather than silently applying
  FSRS-6 maths. 17/19-param reading likewise preserved (04§7: Anki still reads
  them). **Obsolescence trigger:** if Anki ships FSRS-7 as default (04§11 spike,
  currently unverified) or a maintained pure-Dart FSRS-7 with web support appears,
  migrate scheduling per 04§11 — do not hard-code 21-param assumptions outside
  `lib/core/`. FSRS-7 (34-param, dual stability, iterative solving) is the wiki
  headline now (04§7, critic live §2 row 4); building v1 *on* it is still rejected
  (larger correctness surface, Anki-default unverified) — watch, with the reading
  path above as the hedge.
- **Stall rule / fallback (orchestrator-set gate, added this round — 10§1.3
  feasibility hedge):** own-code is gated *only* by vectors, so the exit is
  pre-committed: if behaviours (i)–(x) are not vector-green by the M1 exit
  gate **plus a one-week contingency** (orchestrator-set planning allowance,
  §4 calendar table), own-code expansion **stops** and a timeboxed vector-diff
  spike on the official `fsrs` package (the Fix 6 option-(a) explanation an
  adoption would have required anyway) decides adopt-vs-continue-with-known-
  deviations, recorded in the M1 gate note. No silent schedule bleed into
  M2/M3; the M1 calendar range (§4) already carries the contingency week.
- **Formulae-via-flashcards caution (03 Appendix B counter-signal; design
  caution/open question, no redesign in this revision):** the largest retrieved
  r/Anki formula-memorisation thread (score 242, 41 comments,
  https://www.reddit.com/r/Anki/comments/1yefh27/ ) ends with flashcards-alone
  contested for formulae — top replies endorse doing practice problems /
  deriving why a formula is useful over cloze recall (score 93/32/29 in-thread).
  This is a *global Anki audience, pattern-within-one-thread* signal, not
  India-specific prevalence (03 App. B theme 6). Consequence recorded, scope
  unchanged: FSRS cards in v1 must support worked-question-style prompts
  (attempt-first, §2-A5 — already the review flow), and formula-deck import
  (Row 6) must not be marketed as "memorise formulae by flashcards alone".
  Whether formulae need a distinct worked-example/recall format is an open
  question (§5-R13), **not** redesigned unilaterally here.
- Download-metric hygiene (Fix 11e + R2-5): every pub.dev download figure in
  this revision states "past-30-days" **and** "accessed Dec 2026; volatile"
  (fsrs_dart 306; screen_time_kit 26).

### 1b. Syllabus seed specification (mandatory) — LOCKED 106, typed, mapped, quarantined (Fix 7)

- **Locked: 106 active seeded items.** (Owner-flip language from draft 08 deleted;
  the count test at M1 is written against 106 and does not move.)
  Physics **28 chapters** + Chemistry **19 units-as-items** + Biology **32 chapters**
  + Maths **27 topics** = 106 (02§3.2/App.A; critic live §2 row 3 supports the
  count, with the granularity caveat this revision fixes by typing). Subsets:
  NEET 79 (28+19+32), JEE 74 (28+19+27). Each item carries a `kind` field
  (`chapter` Phy/Bio, `unit-item` Chem, `topic` Maths) — the word "chapters" is
  never used uniformly again. **"174" deleted** (02§3.3: 79+74=153 double-counted;
  legacy ExamSide 95+95=190 incl. out-of-syllabus; [BLOG] 80–97 range,
  https://www.aakash.ac.in/blog/neet-syllabus-2027/ ).
- **Normative-by-reference declaration:** 02 Appendix A item lists (CBSE
  Senior-Secondary 2025–26 enumeration, accessed Dec 2026) are normative for seed
  titles and order (all four verbatim URLs in Row 5, R2-5). Exam-unit titles below are from the NMC NEET
  syllabus PDF (https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/01/202601081066816297.pdf )
  and JEE(Main)-2027 syllabus PDF (https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/20261024683680768.pdf ),
  both re-fetched and `pdftotext`-extracted in this revision round (02§8 inventory
  URLs). Physics/Chemistry unit titles+bodies are the same in both exam syllabi
  (02§3.1, side-by-side verified there and in this round's extraction).
  **Per-row traceability (R2-5):** every row in the four tables below traces to
  those same two PDFs for exam-unit titles/bodies and to Row 5's four verbatim
  CBSE URLs for seeded item titles/order — the tables are collectively cited
  here rather than re-URLing every row (10§4c), with no row sourced elsewhere.
- **106-vs-107 lock + schema rule:** Chemistry "Principles Related to Practical
  Chemistry" (exam Unit 20, 02§3.1; CBSE Practicals-only, 02§3.2) is **tag-only**:
  stored as `tag:practical-chemistry` on Chemistry items, **no progress surface,
  no card content, no count-test entry**. Same tag-only rule for the other
  chapters-less exam units surfaced by the mapping (Physics U20 Experimental
  Skills; Chemistry U10 p-Block and U13 Purification as *secondary* tags — see
  tables). If a future seed version promotes any tag-only unit to a seeded item,
  that is a versioned seed bump with count-test change, recorded in the seed
  changelog — not a silent edit.
- **Deleted-chapter quarantine — CLOSED enumerated list (no "etc."):** the
  following legacy items are excluded from the active seed and held only in a
  separate versioned `legacy-quarantine` list, never seeded, never shown as
  current syllabus: **Gaseous State; Solid State; Surface Chemistry; s-Block
  (standalone chapter); Hydrogen; Transport in Plants; Mineral Nutrition;
  Digestion and Absorption; Environmental Issues.** Source: ExamSide-tagged
  "Out of syllabus"/"Syllabus reduced" entries (02§3.3, [EX-NEET]/[EX-JEE] —
  **labelled inferred/blog-dataset per §5-R5**: https://questions.examside.com/past-years/medical/neet ,
  https://questions.examside.com/past-years/jee-main ). Adjacent exclusion with its
  own source: **Mathematical Induction** (CBSE formative-only; "Out of syllabus"
  for JEE in [EX-JEE], 02 App.A note) — excluded from the Maths seed, listed in
  quarantine with that provenance. Additions to quarantine require a seed-version
  bump citing the source list; blogs that still list quarantined chapters as
  current (e.g. Aakash "Solutions and Solid State", 02§4.3) must not be copied.

**Chapter→unit mapping tables (enumerated; seed at item granularity, roll up to
exam units for display — 02§3.1 warning).** Primary unit = the unit the item's
progress rolls into; secondary tags listed where the exam unit body spans items.

*Physics — 28 chapters → NEET/JEE Physics Units 1–20 (same titles both syllabi):*

| Exam unit | Seeded items (CBSE XI/XII) |
|---|---|
| U1 Physics and Measurement | XI-1 Units and Measurements |
| U2 Kinematics | XI-2 Motion in a Straight Line · XI-3 Motion in a Plane |
| U3 Laws of Motion | XI-4 Laws of Motion |
| U4 Work, Energy and Power | XI-5 Work, Energy and Power |
| U5 Rotational Motion | XI-6 System of Particles and Rotational Motion |
| U6 Gravitation | XI-7 Gravitation |
| U7 Properties of Solids and Liquids | XI-8 Mechanical Properties of Solids · XI-9 Mechanical Properties of Fluids · XI-10 Thermal Properties of Matter (heat/expansion part; secondary tag U8 thermal equilibrium) |
| U8 Thermodynamics | XI-11 Thermodynamics |
| U9 Kinetic Theory of Gases | XI-12 Kinetic Theory |
| U10 Oscillations and Waves | XI-13 Oscillations · XI-14 Waves |
| U11 Electrostatics | XII-1 Electric Charges and Fields · XII-2 Electrostatic Potential and Capacitance |
| U12 Current Electricity | XII-3 Current Electricity |
| U13 Magnetic Effects of Current and Magnetism | XII-4 Moving Charges and Magnetism · XII-5 Magnetism and Matter |
| U14 Electromagnetic Induction and Alternating Currents | XII-6 Electromagnetic Induction · XII-7 Alternating Current |
| U15 Electromagnetic Waves | XII-8 Electromagnetic Waves |
| U16 Optics | XII-9 Ray Optics and Optical Instruments · XII-10 Wave Optics |
| U17 Dual Nature of Matter and Radiation | XII-11 Dual Nature of Radiation and Matter |
| U18 Atoms and Nuclei | XII-12 Atoms · XII-13 Nuclei |
| U19 Electronic Devices | XII-14 Semiconductor Electronics: Materials, Devices and Simple Circuits |
| U20 Experimental Skills | *no seeded chapter — tag-only unit, no progress surface* |

*Chemistry — 19 unit-items → NEET/JEE Chemistry Units 1–20:*

| Exam unit | Seeded items (CBSE XI units 1–9, XII units 1–10) |
|---|---|
| U1 Some Basic Concepts in Chemistry | XI-1 Some Basic Concepts of Chemistry |
| U2 Atomic Structure | XI-2 Structure of Atom |
| U3 Chemical Bonding and Molecular Structure | XI-4 Chemical Bonding and Molecular Structure |
| U4 Chemical Thermodynamics | XI-5 Chemical Thermodynamics |
| U5 Solutions | XII-1 Solutions |
| U6 Equilibrium | XI-6 Equilibrium |
| U7 Redox Reactions and Electrochemistry | XI-7 Redox Reactions · XII-2 Electrochemistry |
| U8 Chemical Kinetics | XII-3 Chemical Kinetics |
| U9 Classification of Elements and Periodicity in Properties | XI-3 Classification of Elements and Periodicity in Properties (secondary tag U10) |
| U10 p-Block Elements | *no seeded item — secondary tag on XI-3, no progress surface* |
| U11 d- and f-Block Elements | XII-4 d and f Block Elements |
| U12 Coordination Compounds | XII-5 Coordination Compounds |
| U13 Purification and Characterisation of Organic Compounds | *no seeded item — secondary tag on XI-8, no progress surface* |
| U14 Some Basic Principles of Organic Chemistry | XI-8 Organic Chemistry – Some Basic Principles and Techniques (secondary tag U13) |
| U15 Hydrocarbons | XI-9 Hydrocarbons (exam PDF misprints "UNITS 15", 02§3.1) |
| U16 Organic Compounds Containing Halogens | XII-6 Haloalkanes and Haloarenes |
| U17 Organic Compounds Containing Oxygen | XII-7 Alcohols, Phenols and Ethers · XII-8 Aldehydes, Ketones and Carboxylic Acids |
| U18 Organic Compounds Containing Nitrogen | XII-9 Amines |
| U19 Biomolecules | XII-10 Biomolecules |
| U20 Principles Related to Practical Chemistry | *tag-only (lock above) — no seeded item, no progress surface* |

*Biology — 32 chapters → NEET Biology Units 1–10 (NEET only). One Botany/Zoology
tag per chapter; not two disjoint lists (02§3.3):*

| Exam unit | Seeded items (CBSE XI Ch.1–19, XII Ch.1–13) |
|---|---|
| U1 Diversity in Living World | XI-1 The Living World · XI-2 Biological Classification · XI-3 Plant Kingdom · XI-4 Animal Kingdom |
| U2 Structural Organisation in Animals and Plants | XI-5 Morphology of Flowering Plants · XI-6 Anatomy of Flowering Plants · XI-7 Structural Organisation in Animals |
| U3 Cell Structure and Function | XI-8 Cell-The Unit of Life · XI-9 Biomolecules · XI-10 Cell Cycle and Cell Division |
| U4 Plant Physiology | XI-11 Photosynthesis in Higher Plants · XI-12 Respiration in Plants · XI-13 Plant-Growth and Development |
| U5 Human Physiology | XI-14 Breathing and Exchange of Gases · XI-15 Body Fluids and Circulation · XI-16 Excretory Products and their Elimination · XI-17 Locomotion and Movement · XI-18 Neural Control and Coordination · XI-19 Chemical Coordination and Integration (the six-chapter bundle of 02§3.1) |
| U6 Reproduction | XII-1 Sexual Reproduction in Flowering Plants · XII-2 Human Reproduction · XII-3 Reproductive Health |
| U7 Genetics and Evolution | XII-4 Principles of Inheritance and Variation · XII-5 Molecular Basis of Inheritance · XII-6 Evolution |
| U8 Biology and Human Welfare | XII-7 Human Health and Diseases · XII-8 Microbes in Human Welfare |
| U9 Biotechnology and Its Applications | XII-9 Biotechnology-Principles and Processes · XII-10 Biotechnology and its Applications |
| U10 Ecology and Environment | XII-11 Organisms and Populations · XII-12 Ecosystem · XII-13 Biodiversity and its Conservation |

*Mathematics — 27 topics → JEE Maths Units 1–14 (many-to-one; JEE only).
Paper-2A/2B repeats of the same 14 units are de-duplicated (02§3.1):*

| Exam unit | Seeded topics (CBSE XI 14 topics, XII 13 topics) |
|---|---|
| U1 Sets, Relations and Functions | XI Sets · XI Relations and Functions · XII Relations and Functions |
| U2 Complex Numbers and Quadratic Equations | XI Complex Numbers and Quadratic Equations |
| U3 Matrices and Determinants | XII Matrices · XII Determinants |
| U4 Permutations and Combinations | XI Permutations and Combinations |
| U5 Binomial Theorem and its Simple Applications | XI Binomial Theorem |
| U6 Sequence and Series | XI Sequence and Series |
| U7 Limit, Continuity and Differentiability | XI Limits and Derivatives · XII Continuity and Differentiability · XII Applications of Derivatives |
| U8 Integral Calculus | XII Integrals · XII Application of the Integrals |
| U9 Differential Equations | XII Differential Equations |
| U10 Co-ordinate Geometry | XI Straight Lines · XI Conic Sections (02§3.1 bundle example) |
| U11 Three Dimensional Geometry | XI Introduction to Three-dimensional Geometry · XII Three-dimensional Geometry |
| U12 Vector Algebra | XII Vectors |
| U13 Statistics and Probability | XI Statistics · XI Probability · XII Probability |
| U14 Trigonometry | XI Trigonometric Functions · XII Inverse Trigonometric Functions |
| *(no JEE unit)* | XI Linear Inequalities · XII Linear Programming — **seeded topics with no Paper-1 exam unit** (absent from the JEE syllabus PDF unit list, this round's extraction): progress shown at topic level, excluded from JEE unit rollup; not deleted from the 106 |

Count check: 28 + 19 + 32 + 27 = **106**; mapped-to-unit Maths topics 25 + 2
no-unit topics = 27. ✓

### 1c. OMR dual-mode specification (mandatory, rewritten — Fix 1/8)

Two attempt engines behind one shared timer/grading shell, two answer-entry
modes behind an **exam-config flag** (02§6.3 design rule) — **split for
sizing/scheduling as M5a (NEET bubbling) / M5b (JEE CBT numeric) in §4 (R2-1)**;
the shared shell (timer, resume, results) is built once in M5a and reused in
M5b. **Deleted:** draft 08's flip sentence and its
"JEE mode therefore NEET-CBT" implication. Replacement text:

- `neet-2025/2026: {mode: pen-paper-omr, q:180, marks:720, +4/−1/0, dropped-question rule}` — bubbling UI rehearses physical OMR fluency, still the mode of record (NTA 2025/26 bulletins, Row 4; scanned-OMR challenge cycle 02§1.2).
- `jee-main: {mode: cbt, q:75 (60 MCQ Section A + 15 numerical Section B), +4/−1/0 in BOTH sections, integer entry via on-screen virtual keypad, Section-B dropped rule: +4 to all appeared candidates}` (J27 §2.4.2 via 02§2.2; critic live §2 row 2). JEE-CBT **does not constitute NEET-CBT**: different Q-count, sections, entry mechanics, palette (02§2.2 vs §6.3).
- `neet-2027: {mode: unnotified}` — **NEET-2027-CBT is a contingent post-bulletin milestone of unknown size** (trigger: the official NEET-UG 2027 information bulletin defining Q-count, duration, and structure — Aakash's own concession, critic §2 row 9: the pattern "will be confirmed through the NTA's information for NEET UG 2027"; latest bulletin listed **on the fetched homepage** at access = 2026 (homepage-scope evidence, validation M4 — no site-wide crawl performed), https://neet.nta.nic.in/ ). Until that bulletin exists, no NEET-CBT palette is built, estimated, or claimed. Bulletin-watch is a release-checklist item (§5-R3). No NEET percentile prediction unless/until notified (02§6.3).
- **Question source (Fix 8):** both modes grade *user-supplied* papers only (§2-A2 import format + manual key entry). No bundled corpus, no scraped PYQs. A paper whose question count differs from the notified pattern for its config is **rejected at import in MVP** with a "pattern mismatch for config" message (custom patterns are cut — next bullet).
- **Custom patterns: CUT from MVP** (evidence-or-cut demand, Fix 8): no source evidences demand for arbitrary custom-pattern OMR in v1, and the engine cost is real (§5 scope). MVP patterns are exactly NEET-180 and JEE-75 from imported papers. Arbitrary-count practice sets = fast-follow candidate requiring its own evidence pass.
- Grading implements dropped/multi-correct rules explicitly for both exams (02§1.2 NEET; JEE §2.4.2) with exact-total unit tests (M5a gate for 180Q, M5b gate for 75Q). Results UI carries the raw≠percentile disclaimer + session/shift label (Fix 13c, §4-M5a/M5b).
- **OMR-demand honesty (03 Appendix B, no upgrade):** Reddit archive OMR evidence is **thin/anecdote only** (r/JEE `title=OMR` n=8 mostly noise; 03 App. B theme 4) — it does **not** upgrade OMR demand. M5a/M5b rest solely on the exam-pattern reality (02§1/§2) + the §2-A2 import wedge, exactly as scoped; no Reddit OMR claim is made.

### 1d. Blocker, reminders, web/desktop honesty (mandatory — Fix 2/3/4/5)

**Blocker enforcement table (replaces all "identical everywhere" wording):**

| Platform | Honest enforcement | Store-copy rule |
|---|---|---|
| Android (Tier 1) | ⚠️ **Attempt:** UsageStats events polling (native Kotlin channel; `app_usage` daily granularity alone is insufficient, 04§3.1) + `SYSTEM_ALERT_WINDOW` overlay + FGS (`specialUse` justification + demo video, Play-reviewed). Killable by OEM battery managers | May say "blocks apps you choose during a focus session (Android)" only after Play declaration is accepted |
| iOS (Tier 2) | ⚠️ Genuine shields (FamilyControls/DeviceActivity/ManagedSettings) **iff** Apple approves the distribution entitlement + user authorises + user picks apps/categories in Apple's picker (opaque tokens, never bundle IDs — the app cannot pre-block a named app, 04§3.2) + ≥3 hand-built Swift extension targets (DeviceActivityMonitor, DeviceActivityReport, ShieldAction/Configuration) + App Group | "Screen Time shields" only in the iOS build, only post-entitlement |
| Desktop (Tier 2) | ⚠️ Nudge-while-running: foreground detection + topmost reminder while our app runs. Cannot force foreground (Win), prevent switching (Mac), or act under Wayland (Linux UNVERIFIED, 04§3.3) | **Banned:** "blocks other apps" |
| Web (Tier 2) | ❌ Sandbox cannot see other apps (04§3.5). In-app timer only | **Banned:** "blocks other apps", "locks your phone", any blocking verb |

Banned-phrases list also applies to the in-app settings copy that feeds store
text. The *only* cross-platform-common element is the in-app rule (due cards →
earn focus minutes); enforcement wording above is the contract.
**Same-device tension (03 Appendix B, design caution — no scope change):**
the strongest r/JEE archive theme is YouTube/phone distraction *on the same
device used for study* — students explicitly want distraction content gone
while study content on the same app/device remains ("padhna bhee ussi se hai
na", https://www.reddit.com/r/JEE/comments/1t2nuop/ ; theme 3, 03 App. B).
Consequence recorded: the Android attempt must be **per-app/per-session
choice by the student** (as tabled), never blanket device-lock copy; the
in-app focus session remains the honest Tier-1 fallback. Prevalence is *not*
quantified by Reddit (existence/wording evidence only, 03 App. B) — Row 3
prevalence stays **THIN**.

**M7a exit criteria (Fix 4; validation S2 applied):** Play FGS/`specialUse`
declaration **submitted** with demo video (**per 04§3.1 sources
https://support.google.com/googleplay/android-developer/answer/13392821 +
https://support.google.com/googleplay/android-developer/answer/13315670 —
answer 16558241 is NOT cited for FGS; it governs the rejected
AccessibilityService route**), **and** on-device blocker test on a Xiaomi-class OEM device
(OEM battery-killer behaviour, 04§4) with usage-access + overlay grants walked
through. If either fails by M8a, the Android blocker **downgrades to the in-app
focus timer for v1.0** (store copy loses all blocking verbs) — scheduled as an
external-review risk, not a build task (04§3.1).

**iOS entitlement — readiness spike, not "file at M1" (Fix 5):** Apple reviews
the app before granting the distribution entitlement, with no SLA stated
(https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement ,
critic live §2 row 5). At M1 there is no reviewable artefact (no extensions, no
App Group, iOS unbuildable on the Linux VM — PLAN:19-22). M1 task renamed
**"FamilyControls readiness spike"** with exit artefacts: (i) documented answer
to *what Apple reviews* (app binary / extension targets / capability request —
from Apple docs + the request form, cited in the spike note); (ii) minimal
extension scaffold (DeviceActivityMonitor/Report + Shield targets + App Group)
**building on a macOS CI runner** — a **timeboxed trial slot dated inside the
M1 window (T0+4–7 wks, ≤2 focused days, §4 calendar; quote attached at
Stage 5 per §4 cost gate)** — this trial exists to date the Tier-2 build, not
to pull Tier-2 spend forward (full scaffold/extensions stay behind the
discovery gate); (iii) filing date *derived* from
(i)+(ii). If (ii) slips, filing is explicitly deferred to scaffold-complete
(M7b) with the delay risk accepted in §5-R6 — no sentence in this revision
implies early filing absorbs Apple's timeline. `screen_time_kit` (26 downloads
past-30-days, 0 likes, unverified publisher — critic live §2) is at best a thin
wrapper; hand-built extensions are budgeted regardless (04§3.2).

**Reminders table (one reconciliation for Row 7 / M7a / M8 — Fix 4; decision:
badges-only on desktop/web in v1 tiers, Windows toasts deferred):**

| Platform | v1-tier reminder behaviour |
|---|---|
| Android (Tier 1) | Scheduled local notifications. Exact timing needs user-granted `SCHEDULE_EXACT_ALARM` settings trip (`USE_EXACT_ALARM` is alarm/calendar-core only — a study app doesn't qualify, 04§3.1). **Users who never grant it get inexact reminders**: the OS may batch/delay them (Doze/standby buckets, OEM killers — 04§4), so UI copy says "approximate reminder" and the in-app due badge is the source of truth. Samsung 500-alarm cap noted (04§4) |
| iOS (Tier 2) | Scheduled, respecting the **64-pending cap** via a rolling-window rescheduler (04§4; rescheduler scoped in Tier-2 iOS work, not hand-waved) |
| macOS (Tier 2) | Scheduled notifications exist in the plugin matrix (04§0/§4) — Tier-2 desktop decision at preview scoping; v1-tier desktop promise is badges-only, so no copy depends on it |
| Windows / Linux (Tier 2) | **In-app badges only in v1 tiers.** Windows one-time toasts *without* repeating + MSIX identity packaging (04§4) are deferred as a costed Tier-2 follow-up, not silently promised. Linux has no scheduler API (04§4) |
| Web (Tier 2) | In-app badges only — no scheduled web notifications exist (04§4); Push API needs a server (https://developer.mozilla.org/en-US/docs/Web/API/Push_API) |

**Desktop/web Vault (Fix 2):** Desktop MVP (Tier-2 preview) = file/gallery
import, view, tag, search. **Crop on desktop is deferred** — `image_cropper`
(Android/iOS/web only) and `camera` (no desktop) leave no crop UI; `image`
processes pixels but ships no selection UI (04§2, critic live addendum). A
pure-Dart crop-UI spike is the fast-follow entry, costed then. Web capture
(Tier 2) specifies the path: `camera_web` picture → bytes (`Uint8List`, never
`Image.file`) → Drift/storage → `Image.memory` display (04§2); HTTPS required;
**Tier-2 web exit test = real-browser capture on Chrome and Safari** (a green
`flutter build web` at M0 proves none of it).

**Web persistence (Fix 3):** MDN verbatim conditions (critic live §2 row 6,
superseding 04§1's simplification): proactive Safari eviction applies
"when cross-site tracking prevention is turned on. If an origin has no user
interaction, such as click or tap, **in the last seven days of browser use**,
its data created from script will be deleted" — **script-created data only**,
conditional on tracking prevention. All-or-nothing per origin is exact
(https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria ).
Gates (**Tier-2 web entry gate T2-W0, §4 — moved out of M2 by R2-4; the logic
below is unchanged, only its timing/scheduling moves**): (a) call `persist()`,
check `persisted()`
(https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist );
(b) surface Drift `chosenImplementation` (**live ladder names
`opfsShared`→`opfsLocks`→`sharedIndexedDb`→`unsafeIndexedDb`→`inMemory`**,
corrected R2-5 per 10§3 SC-3; 04§1, https://drift.simonbinder.eu/platforms/web );
(c) **defined export-prompt trigger:** banner + one-tap backup export fires on
launch when backend ∈ {unsafeIndexedDb, inMemory} **or** `persisted()==false`
after a `persist()` request — replacing draft 08's undefined "nudge regularly".
Rows 5/6 read "seed/import format uniform; persistence ⚠️ on web (this section)".

---

## 2. Evidence-demanded additions

### Accepted into v1.0 (Tier 1 unless marked)

| # | Addition | Why (evidence) | Scope size* |
|---|---|---|---|
| A1 | **Causally-classified error taxonomy on every wrong answer** — Allen A/R/W/S/T merged with Aakash's concept/formula-or-reaction/NCERT-fact/calculation/misread/time list; per-bucket recoverable-marks sum; capture target <30s (03§4.6 inference, labelled) | 02§5 Aakash taxonomy https://www.aakash.ac.in/blog/neet-previous-year-question-paper-analysis-trends-repeated-concepts-difficulty/ ; 03§1.3 Allen system https://news.allen.in/jee-2027-tips-to-improve-your-mock-test-score/ (critic live §2 row 7 verbatim) | **S** — enum + tag field + aggregate query; risk is UX friction (gated by M3.5 pilot) |
| A2 | **Cross-mock import workflow — SHIPPED IN MVP (Fix 8, option i), the wedge.** Three entry paths into one on-device record set: (1) **paper import** (JSON preferred, CSV accepted): `{paper_id, source_label, exam_config (neet-2025/26 / jee-main), sitting_label, duration_min, window_min?, questions[]: {stem_text?, options[4] or numeric, correct_key (A–D or integer), syllabus_item_id (§1b seed id), dropped_or_multi_correct flag}, marks:{+4/−1/0}}` — M5a/M5b grading consumes this; (2) **in-app manual key entry** for short sets/bursts (see entry-cost note); (3) **attempt quick-log** for mocks already sat elsewhere: `{source_label, sitting_label, exam_config, per-chapter rows: {syllabus_item_id, attempted, correct, wrong, cause_counts A/R/W/S/T}}` — no per-question transcription needed. Aggregates (chapter × cause × source, recoverable marks) span in-app + imported attempts and survive coaching/batch changes because they are local files | 03§1.3 gap ("cross-mock, student-owned log is the evidenced gap" — frequency of notebook abandonment **not evidenced, THIN**; stated, not hidden); 03§3.6 (companion inside incumbent systems; import-by-photo/CSV/quick-log matters, https://www.vidyamandir.com/ for ecosystem context); 01§8b ("no corpus-or-import = shell" — corpus rejected on copyright/cost, import path is the evidenced alternative). **Direct student-voice demand (03 Appendix B theme 2, archive-sourced):** explicit r/JEE request for mock-analysis tools that "eliminate the need for manual analysis by providing personalized, contextual insights over time—explaining why students make mistakes, identifying patterns" (score 1, https://www.reddit.com/r/JEE/comments/1s7199j/ ) + manual re-attempt/analysis burden named ("bohot ghante lg jaate hai almost pura din", score 1, https://www.reddit.com/r/JEE/comments/1vpn4zk/ ) — existence/wording evidence, scores 0–5, **not prevalence** (03 App. B caveat). **Entry cost (synthesis judgement, labelled):** CSV key transcription for a full 180Q paper is the expensive path (~180 key cells — students will mostly import keys their coaching/book already publishes as text/PDF-derived CSV, or use quick-log); manual in-app key entry is scoped to short sets (≤30Q bursts/drills) where tap-entry is proportionate. Full-paper manual key entry is shown in-app with the honest cost warning, not hidden. **Supply assumption + pre-committed downgrade (R2-2):** students obtaining machine-readable coaching/book keys is an *assumption*, piloted directly at M3.5 (§4 task T3: each participant's real latest key in whatever form they actually hold it). **If keys prove unavailable in practice** (import-reality FAIL, §4-M3.5 thresholds), the wedge claim downgrades in advance to **quick-log-only MVP aggregates** (per-chapter×cause tallies from path 3; paper import stays available but is not the marketed wedge path, and M5a/M5b grade only in-app-entered ≤30Q sets + quick-log data until machine-readable supply is evidenced) | **M** — format + validators in M2, quick-log UI in M3, grading consumption in M5a/M5b, import pilot in M3.5. Offset by cuts (§0): custom patterns cut, desktop crop deferred, platform tiers (§4) |
| A3 | **Timed-mock loop + named burst drill (Fix 10)** — full-paper timer, per-question time, post-attempt review (incl. guessed-correct flag, re-attempt without seeing solution); **burst drill**: preset short timed set (10–12 unseen imported questions, 30 min, zero-phone copy, no mid-checks) with a **2–3 min stall bail-out prompt**, then post-set review. Per-Q timer alone is explicitly *not* claimed to address 03§6.4 | Allen burst prescription verbatim (critic live §2 row 7) https://news.allen.in/jee-2027-tips-to-improve-your-mock-test-score/ ; 03§6.4/§1.4 (category evidenced; **30–40-mark magnitude = publisher rhetoric**, label kept); 03§1.2–1.4 (≥40% fresh problems, hint-first); 02§5 timed mocks + post-test self-analysis (**headline-level only — THIN**, https://news.google.com/rss/search?q=NEET+topper+strategy+mock+test+revision+NCERT+interview&hl=en-IN&gl=IN&ceid=IN:en ) | **S** on top of M5a timer work (preset + bail prompt + review reuse) |
| A4 | **Re-held-exam / duplicate-sitting timer model** (unchanged, now rendered in UI per Fix 13c) — attempt metadata distinguishes 195-min window incl. formalities from 180-min answering; duplicate sittings on the same syllabus version stored separately, never pooled; JEE Session-1 vs Session-2 first-class label, **shown on the results screen**, not only stored | 02§6.2 NEET-2026 re-exam 21 Jun 2026, window 2:00–5:15 PM https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/06/202606121235115637.pdf + https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/05/20260515960654684.pdf ; 02§6.4 JEE two sessions https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/202610241890224107.pdf | **S** — data-model fields M2 + labels/timer M5a/M5b |
| A5 | **Attempt-first review flow** — hidden answer + hint-before-solution + blank-page prompt before rating; fresh-question prompts over re-reading | 03§1.2/§6.1/§6.3; 02§5 Aakash re-attempt prescription; MistakeVault hidden-answer analogue 01§5 | **S** — M4 interaction |
| A6 | **Dropped-question grading rule, both exams** (JEE bullet made explicit per Fix 8) | 02§1.2 NEET; J27 §2.4.2 JEE (Row 4 URLs) | **XS** — grading branch + exact-total test |

\* Scope: XS <1 week, S ≤1 milestone-part, M ≈1 milestone, L >1 milestone / new
native surface. *Synthesis judgement, labelled as such* — **relative sizes only;
where they conflict with §4's per-milestone calendar ranges (R2-1, added this
round), §4 governs.** A2's "M" explicitly spans M2+M3+M3.5(pilot)+M5a/M5b
consumption (10§4ii) — the calendar table, not this letter, is the sizing.

### Rejected / deferred as scope-poison (with reasons)

| Rejected addition | Reason (evidence) |
|---|---|
| Educator content, live/recorded batches, AI doubt-solving, parent app | 01§8b incumbent core; needs continuous content + cloud/accounts (01§2, 05§2); 05§5 server-cost features change the monetization verdict. Companion sits *beside* classes (captures from them, §0) |
| PYQ/question bank at scale; bundled papers; shared-deck network | 01§8b (ALLEN 1L+ PYQ claim — marketing; Quizlet/Anki network moats). Copyright/cost. v1 ships import paths only (A2) — user-supplied papers/keys, licence-clean by construction |
| Teacher/institute camera-OMR grading | 01§4/§8a.6 EvalBee 5L+ B2B end; "B2B pivot away from the student-companion brief". 04§2 ML Kit scanner Android-only in practice |
| Cloud sync, accounts, leaderboards/battles | Scaled norm (01§7) but server cost + entitlement load (05§4–§5). Deferred until/unless a server feature is deliberately funded |
| Percentile/rank prediction | NEET: unnotified, speculative (02§6.3) — rejected. JEE: real normalisation (02§4.1) but cohort data unavailable offline; **raw-score + disclaimer framing ships instead** (Fix 13c, §4-M5a/M5b). Full prediction rejected |
| Hard-coded chapter-weightage tables | 02§4.1 no official chapter weightage; CBSE board weights must not be imported; blogs lag rationalisation (02§4.3). Emphasis derives from the student's own imported data (A2) |
| FSRS optimizer on-device; FSRS-7 scheduling in v1; `fsrs`/`fsrs_dart` adoption | 04§7 (§1a decision + reading-compat hedge) |
| Desktop live camera; **desktop crop UI in MVP** | 04§2 three custom native delegates (camera) + no crop plugin desktop (§1d). Import-first Tier 2; crop-UI spike fast-follow |
| Generic Pomodoro/timer as headline; Strict Mode / AccessibilityService blocking | 01§3.2 commodity field (dozens of clones; StudyLock earn-back 5K+); 04§3.1 Accessibility heavily Play-policed. Blocker survives only as the gated Android attempt (§1d) |
| Full regional-medium content programme | 03§3.5 supports bilingual glossary over full regional content. **Glossary-lite is fast-follow, not silence** (Fix 13b, §4 table) |
| Exam-day restriction simulation | 02§6.5 "implication is narrow" |

---

## 3. Monetization recommendation (rewritten — Fix 11)

**Recommendation (05§5 spine, boundary now exhaustive): free core forever +
optional one-time unlock for net-new extras only. No subscription in v1. No ads.
No accounts/analytics.** Purchase SKU ships **disabled** in v1.0 architecture
(entitlement flag + grandfather fields built M2) and is enabled only on the
dated owner trigger in §5-O2 — with the grandfather *mechanism* below replacing
draft 08's bare promise.

### Exhaustive free-vs-premium table (the line users churn over, drawn before launch)

**Free forever (never premium — locking the student's own data repeats the
Quizlet/ALLEN churn pattern, 03§5/§6.7, 05§3):**

- Vault: capture/import/view/tag/search/delete own mistakes; cause taxonomy
  (A1); chapter/source tags; hidden-answer re-attempt.
- Paper/attempt import (A2 all three paths) + manual key entry for own papers.
- FSRS due queue and reviews of own cards (FSRS-6 defaults + desired-retention
  control; own imported decks).
- OMR/CBT attempts on own papers: grading incl. dropped rules, timer/per-Q time,
  burst drill, post-attempt review incl. guessed-correct.
- Syllabus progress on the own 106 seed; last-attempted/next-due surfacing.
- **"Basic counts" defined:** evergreen aggregates computed from the student's
  own logged data — per-chapter counts, per-cause (A/R/W/S/T) counts,
  recoverable-marks sum per cause, per-source counts. Free, forever, all of it.
- Backup export/import of own data (zip). In-app due badges on every platform.
- Scheduled mobile reminders as platform allows (§1d table).
- **Android in-session focus block** (solve due cards → earn focus time while
  the session runs) — free, matching the evidenced free-tier parity norm:
  Freedom's free tier includes blocking + sync, with Premium adding
  scheduling/locked/2h+ sessions (01§3.2, 05§1b, https://freedom.to/pricing ;
  critic live §2 addendum; prices accessed Dec 2026, volatile, R2-5).
  Schedules-premium is only honest *because* this free in-session block is
  stated here.

**Premium candidates (one-time unlock; net-new extras introduced after v1.0 only):**

- Cosmetic themes/icon packs.
- Focus **schedules** and **Locked Mode** analogues (beyond the free in-session
  block above) — the Freedom-premium shape (05§1b).
- **Advanced analytics = post-v1 trend features only**, enumerated: multi-month
  trend charts over own history, cross-sitting comparisons over time,
  cohort/percentile-style framing if ever built (02§4.1 framing problem, §5).
  Anything that is merely a count/aggregate over v1 data stays in the free set
  above — the boundary is "new feature", not "new computation over old data".
- Curated content packs, only if ever licensed (currently cut, §2).
- Widgets, *if* the fast-follow scoping (§4) marks them premium — that decision
  is recorded *before* the widget ships; default recommendation is free
  (retention surface). Not promised either way in v1 copy.

**Grandfather mechanism (Fix 11b — mechanism, not promise):** any feature that
ships free in v1.0 **stays free permanently for the v1.0 install cohort**
(first-install date recorded locally + store first-install date where the store
provides it; cohort flag in the M2 entitlement schema). The premium SKU gates
only features introduced in versions *after* v1.0. **Entitlement restore:**
Play — purchase query/restore via store receipt on reinstall/new device, no
server, no account (05§5 shape); iOS Tier 2 — StoreKit restore, same rule.
**Web/desktop tiers:** no store billing in v1 tiers and alternative/web billing
compliance is not worth it at indie volume (05§4,
https://support.google.com/googleplay/android-developer/answer/13306652 ) —
premium is **disabled there (everything free)** until a store path is specified
in a later milestone. One-time promises are permanent liabilities (Forest Pro
migration complaint, 279 helpful, 05§3) — the cohort flag is how v2 honours its
own. Publish the waiver path ("mail us", one-sec precedent, 05§3/§5,
https://one-sec.app/ ).

**Price: ₹499–₹999 is THIN/untested for an Indian study tool (Fix 11c;
validation strike S1 applied).**
Draft 08 presented it as derived; it is not. **S1 (07): the PW price leg is
struck as UNVERIFIED** — fetched pw.live pages contain no batch prices
(07 check #61: curl + webfetch renders list batches by name with no prices;
the "PW ₹999+" citation at the fetched URL is removed and **no PW price is
quoted as an anchor anywhere in this revision**). The range therefore rests
**only on verified anchors**, and still does not transfer cleanly: Testbook
₹799/**yr**, valid 365 days (promo price, accessed Dec 2026; **volatile** —
re-fetch at enable-time, R2-5; https://testbook.com/pass ; 07 #60 VERIFIED) is a
**government-exam-led** pass — 01§2.2's own correction says it is *not*
NEET-tool WTP evidence; AnkiMobile ₹2,499 one-time
(https://apps.apple.com/in/app/ankimobile-flashcards/id373493387 ; 07 #62
VERIFIED) is iOS/global. (The *conceptual* point that PW batches sell
teaching, not software, stands on 05§1a/§2 analysis — it is no longer attached
to any PW price figure.) No fetched source shows Indian students paying a
one-time tool price in this band; the only tool-category price points
evidenced are ₹85–₹90 entry IAPs (05§1c). The ₹499–₹999 range survives only
as a **THIN, untested candidate anchor** (Testbook + AnkiMobile legs only) to
be validated at the §5-O2 enable-trigger. **Flip condition (05§5 verbatim
shape):** if D30 retention is high but one-time conversion <1%, the premium
line is mis-drawn — redraw the line, **never paywall the core**.

**Funding honesty (Fix 11d):** v1.0 purchase-disabled + no ads + the annual
target-API treadmill (Android 16/API 36 from 31 Aug 2026,
https://developer.android.com/google/play/requirements/target-sdk ; 05§4) =
unfunded maintenance unless the owner decides otherwise. 05§5: fully-free is
honest *only* as an explicitly subsidised project. This revision therefore
records the decision as **§5-O2** (subsidised-maintenance budget with a named
cadence, *or* a dated enable-purchase trigger) instead of leaving v1.0
fully-free by default. Store fees don't bind the choice (15% either store at
indie scale — **validation M3: the current Play fee page has no separate
"India table" heading; India sits in "all remaining markets … 15% for the
first $1M"**, conclusion unchanged (07 #56):
https://support.google.com/googleplay/android-developer/answer/112622 ,
https://developer.apple.com/app-store/small-business-program/ ; 05§4).

**Rejected models:** subscription (Embibe ₹799/mo revolt + Quizlet fury, 05§3);
ads (in-attempt interruption is the evidenced trigger, 03§5; ad SDKs break
offline/no-analytics, 05§5; no India eCPM found — revenue case unevidenced and
not budgeted); paid-upfront (every Indian comparator free-to-install, 05§1;
India iOS share **unknown, THIN**, 05§5).

**Distribution honesty (unchanged burden, now gated — §4/§5-R8):** 01§7/Exec.2 —
no-account micro-entrants ≤100–5,000 downloads; "the burden of proof is
distribution, not features." Draft 08's Forest-ASO-copy and file-share-virality
ideas are now labelled **unevidenced hypotheses** (Fix 12): Forest's NEET/JEE
Play copy (https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN )
sits on 5Cr+ downloads — no conversion evidence transfers to a 100-download
entrant, and the jeemate pair's distinct choices still landed at 100+ each
(01§6). File-shareability of decks/backups remains a design property, claimed
as nothing more. The mitigation that *is* evidenced is shipping Android-first
and passing a discovery gate before spending on platform spread (§4).

---

## 4. MVP ship list — Android-first Tier 1, gated Tier 2 (rewritten — Fix 9/12/13)

**Tiering decision (Fix 12 option a — recommended here, owner-ratified at
Stage 5 as §5-O1):** **Tier 1 v1.0 = Android release train.** iOS, desktop, and
web are Tier-2 preview/fast-follow builds gated on the discovery gate below.
The Flutter codebase stays multi-target scaffolded from M0; *release* tiers
differ. This replaces draft 08's four-platform single train (critic §5 Risk 2:
6 targets × camera/crop/DB/notifications/files/blocker, 0 calendar estimates).
**Discovery gate (R2-3/R2-7 — numbers now decision-ready defaults, §5-O7):**
Tier-2 spend unlocks only after the public Android listing's first 90 days
(application of ratify-or-adjust defaults in §5-O7: ≥500 installs **and**
≥20,000 impressions **and** ≥2.5% impressions→installs — arithmetically
consistent, 20,000 × 2.5% = 500; all three are **orchestrator-set gates, not
market benchmarks** — no conversion benchmark exists in 01–05), reviewed from
Play Console aggregates only (no analytics SDK, no-account constraint intact).
**Tier-2 earliest windows (R2-3, gate-window + build-time arithmetic;
planning estimates, orchestrator-set):** gate-pass ≈ Tier-1 launch + 90 days
(≈13 weeks). Earliest *preview/submission-ready* dates thereafter — web:
gate +3–4 weeks (T2-W0 scaffolding 1 wk + build/real-browser tests 2–3 wks);
desktop-Linux: gate +1–2 wks (VM-buildable per PLAN); desktop-Windows:
gate +4–5 wks (runner setup 1 wk + MSIX/packaging/preview 3–4 wks); iOS:
gate +5–7 wks to **submission-ready** (full macOS runner setup 1 wk +
extensions/App Group/picker 3–4 wks + signing/build 1 wk), with **release**
gated on Apple review (no SLA stated, 06§2 row 5 — no release date promised).
In launch-relative terms: web ≈ launch+16–17 wks, Windows ≈ launch+17–18 wks,
iOS submission-ready ≈ launch+18–20 wks. **Fail-contingency (default,
pre-committed):** if the gate fails at day 90, Tier-2 spend stays frozen and
the gate is re-reviewed at day 180 (second rolling 90-day window); a second
fail **kills Tier-2 platforms for v2 by default** — Android-only indefinitely
is an accepted, successful Tier-1 outcome, not a failed launch. The owner may
override only in writing at §5-O1 (e.g. naming a ship-anyway date); no
ship-anyway date exists by default.
**CI runner calendar slots + cost gate (FIX-12 closure, R2-3):** macOS trial
slot inside the M1 window (T0+4–7 wks, ≤2 focused days, spike scaffold only —
§1d); full macOS slot = week 1 of the Tier-2 iOS entry gate; Windows slot =
week 1 of the Tier-2 desktop entry gate. **Costs: no runner price exists in
01–05/06/10 and none is invented here** — entry criterion for each slot is an
owner-obtained written quote attached at Stage 5 against an owner-set budget
envelope (§5-O1); the slot does not start until the quote is on file. The
*calendar slots* above are the dated commitment; the ₹ figure is the owner's
quote, by design.

**Reliability gate (Fix 9 — churn-#1 defence, same status as zip/exact-total
gates; gate failure = milestone not done).** Evidence: 03§2.2 tally (8–9/30
reliability complaints; Aakash black-screen 5,108 helpful), 03§4.1 rank-1,
03§3.2 (~509M active 4G-only devices, derived subtraction labelled; 4GB-class
test implication). Numeric budgets below are *synthesis-set targets for owner
ratification*, not sourced facts:

- Release AAB per-ABI download size ≤ **25 MB** measured at M8a.
- Cold start to due-queue interactive ≤ **3 s** on a physical 4GB-RAM-class
  Android device (PLAN `resmgr` lease; emulator numbers don't count).
- Vault capture **<30 s timed test** (03§4.6 inference, labelled): median of 10
  timed captures (photo + chapter + cause tag) ≤30 s — this *is* the M3.5 pilot
  metric (below).
- **Resume after process kill:** mid-OMR/CBT attempt (selections, current Q,
  elapsed timer) and mid-Vault-capture draft both restore after OS kill +
  relaunch (force-stop test at M3/M5a/M5b gates).
- **Airplane-mode loop:** Vault → review → OMR grading completes fully offline.

**Tier-1 calendar sizing (R2-1 — closes FIX-12's dating spirit).** Anchor:
**T0 = Stage-5 ratification / M0 start** (week 0; no absolute date is asserted
because the start date is the owner's). Ranges are **orchestrator-set planning
estimates for one solo developer's focused weeks** (*synthesis judgement, not
sourced facts*), derived by counting each milestone's enumerated behaviours/
gates (right column) — to be recalibrated against M1 actuals at the M1 exit
gate. External waits (Play declaration/listing review) are **excluded** from
focused weeks and listed separately. Part-time working scales the calendar
inversely (half the focused days/week ≈ double the elapsed weeks).

| Milestone | Focused solo weeks | Cumulative from T0 | Derivation (counted scope) |
|---|---|---|---|
| M0 Toolchain+scaffold | 1–2 | 1–2 | PLAN M0 gate only (test+debug APK+web build) |
| M1 FSRS-6 + seed 106 + spike | 3–5 | 4–7 | §1a behaviours (i)–(x) = 10 vector groups; seed count test (106; 79/74 subsets) + 4 mapping tables as data; spike docs + ≤2-day macOS trial slot. Includes §1a stall-rule contingency week |
| M2 Data layer (web de-pulled, R2-4) | 3–4 | 7–11 | 6 schema tables (cards/reviews/progress/attempts/settings/entitlement) + 2 import schemas+validators + zip round-trip gate |
| M3 Vault (Android) | 3–4 | 10–15 | CRUD/search + capture/crop + quick-log UI (A2 path 3) + resume-after-kill |
| M3.5 Pilot gate | 2 | 12–17 | §4-M3.5 spec below (recruit/run/analyse; 1 wk recruiting overlaps M3 tail) |
| M4 Review UI | 2–3 | 14–20 | Due queue + ratings/retention + attempt-first (A5) |
| **M5a NEET bubbling** | 3–4 | 17–24 | 180Q engine: bubbling UI, timer/per-Q time, dropped rule, exact-total tests, resume, burst drill (A3), wrong→Vault prompt |
| **M5b JEE CBT numeric** | 2–3 | 19–27 | 75Q engine reusing M5a shell: 60 MCQ + 15 virtual-keypad numeric, Sec-B dropped rule, own exact-total tests |
| M6 Syllabus+dashboard | 2–3 | 21–30 | 106-item UI + unit rollup + cross-mock aggregates (in-app+imported) |
| M7a Blocker attempt | 2–4 | 23–34 | In-app focus + Android overlay/FGS channel + Xiaomi-class test; **Play review wait excluded** (external, 0–6 wk planning allowance at this gate) |
| M8a Reminders + release | 2–3 | **25–37** | Android reminders + signed release at current target API + reliability-budget measurement |

**Tier-1 total: 25–37 focused solo weeks ≈ 6–9 elapsed months full-time**
(25÷4.33≈5.8 → 6; 37÷4.33≈8.5 → 9). **M5 split entry criteria (R2-1):** M5a
entry = M2 import format frozen + M3 quick-log shipped + M3.5 import-file
gate passed (§4-M3.5); M5b entry = M5a exact-total + resume gates green
(numeric keypad is the only genuinely new surface in M5b). If M1 actuals
beat/miss the M1 range by >1 week, all later ranges re-baseline at the M1
exit gate (recorded, not silently absorbed).

- **M0 — Toolchain + scaffold** (PLAN unchanged). Gate: `flutter test` + debug
  APK + web build green on VM. (Web build green proves nothing about web
  capture/persistence — §1d gates apply at Tier 2.)
- **M1 — Core: FSRS-6 + syllabus seed 106.** Own-code FSRS-6 (§1a enumerated
  surface, wiki+py-fsrs vectors). Versioned seed JSON: **106 locked**, kind-typed,
  §1b mapping + quarantine tables implemented as data; count test = 106
  (Phy 28 / Chem 19 / Bio 32 / Maths 27; NEET 79 / JEE 74 subsets). Attempt
  metadata design (sitting label, window vs answering minutes, A4) fixed here.
  **Parallel spike (replaces "file entitlement at M1"): FamilyControls readiness
  spike** with the three exit artefacts in §1d, including a **timeboxed macOS
  runner trial slot dated inside the M1 window (T0+4–7 wks, ≤2 focused days;
  quote gate §4 intro)** for the minimal extension scaffold — a dating
  artefact for Tier-2 planning, not a product build, and explicitly *not*
  Tier-2 spend pulled forward (the build itself stays behind the discovery
  gate). Gate: core tests green incl. seed counts and FSRS vectors (§1a stall
  rule applies); spike artefacts documented.
- **M2 — Data layer.** Drift schema: cards (+ `algorithm_version`, A1 cause enum),
  reviews, progress, OMR/CBT attempts (imported-paper refs, dropped-question
  flag A6, sitting/timer fields A4), settings, **entitlement flag + v1-cohort
  grandfather fields (§3)**. **Paper/attempt import formats (A2 schemas) with
  validators** — pattern-mismatch rejection per §1c. Repositories + in-memory
  tests. Backup zip round-trip (gate). Restore-path fields for Play receipt
  check (§3). **Web scaffolding DE-PULLED from Tier 1 (R2-4):** Drift backend
  detection + `persist()`/`persisted()` check + §1d export-trigger wiring move
  to the **Tier-2 web entry gate (T2-W0, §4 Tier-2 table)** — building them in
  M2 spent Tier-2 effort before the discovery gate that is supposed to gate
  it. What stays in M2 is the *honesty* (Rows 5/6/8 web caveats, §1d trigger
  logic documented) — documentation, not web code. M2's 3–4 wk range (§4
  calendar) is sized without web scaffolding; T2-W0's 1 wk is counted in the
  web Tier-2 window above.
- **M3 — Mistake Vault (Android Tier 1).** CRUD, tags/search/filters, cause enum
  (A1), chapter/source tags, hidden-answer + hint-first (A5), attempt quick-log
  entry (A2 path 3). Capture: Android camera+gallery+crop, default
  `CropStyle.rectangle`, no perspective-quad warp (`image_cropper`, validation
  M1);
  **desktop = import-only, no crop (Tier 2)**; **web blob→bytes path (Tier 2)**
  with real-browser exit test. Pure-Dart `image` processing; perspective warp
  not MVP. Resume-after-kill for capture drafts (reliability gate).
- **M3.5 — Pilot gate: capture AND import paths (Fix 12 kill criterion;
  specified this round per R2-2 + R2-6).** This pilot is also the
  FSRS-before-Vault sequencing bet's validation point (§5-R11): the M1 engine
  build is a scheduling convenience, not demand evidence.
  - **Cohort:** the §0 cohort verbatim — NEET/JEE-UG aspirants (Classes 11–12
    and droppers) already enrolled in a coaching/test-series ecosystem, sitting
    mocks, taught to keep a paper mistake copy. Excludes pilot-team members
    and anyone who has seen the app before.
  - **Sample (orchestrator-set gate): n=12 completing participants — 6
    NEET-track, 6 JEE-track** (both import fixtures must be exercised);
    over-recruit to 14 invited against dropouts. *Derivation:* the R2
    reliability metric was "median of 10 timed captures"; n=12 distinct people
    extends that median from repeated captures (possibly by the team) to the
    cohort itself, with the 6+6 split forced by the two exam patterns. n is
    a gate, not a sourced statistic.
  - **Recruitment channel (protocol requirement, recorded in the pilot
    runbook before M3.5 starts):** owner-controlled channels only (direct
    outreach through coaching-class/study-group contacts the owner already
    has; **no paid ads, no open store listing** — an open listing would
    confound the gate with self-selection at scale). The runbook names the
    actual channel, the fixture papers, tally sheets and consent for screen
    recording *before* the first session; no channel availability is claimed
    in this document.
  - **Who runs it:** one facilitator (owner or developer — solo-team reality)
    following the fixed script below, timing from screen-recording timestamps
    (the product ships no analytics; pilot timing is external). Results sheet
    is committed to the repo unedited, pass or fail.
  - **Task script (every participant, same order):** **T1 Capture ×3** —
    given a printed wrong question: photo capture + chapter tag + cause tag
    (A/R/W/S/T) + save; timed start→saved, recorded per capture (36 captures
    total). **T2 Import-file** — import a ready-made full-paper fixture file
    (NEET-track: 180Q; JEE-track: 75Q) supplied on the device; timed to
    imported-and-validated, validator warnings/errors counted. **T3
    Import-reality (the R2-2 supply test)** — participant brings their most
    recent real coaching/book mock key **in whatever form they actually hold
    it** (photo/PDF/print/spreadsheet); facilitator records form type and
    whether it is machine-readable without manual transcription of the full
    key; participant gets it into the app by any A2 path, timed. **T4
    Quick-log** — enter per-chapter tallies from a provided tally sheet
    (15 chapter rows); timed total and per-row.
  - **Pass/fail thresholds (orchestrator-set gates, ratify-or-adjust at §5-O7;
    capture ≤30 s itself is the labelled 03§4.6 inference from the reliability
    gate — all other numbers here are orchestrator-set, not sourced):**
    **Capture PASS** = median of all 36 T1 captures ≤30 s **and** 75th
    percentile ≤45 s **and** ≥10/12 participants complete all 3 captures
    unassisted. **Import-file PASS** = ≥10/12 complete T2 **and** median T2
    time ≤5 min. **Import-reality PASS** = ≥8/12 participants' real keys are
    machine-readable without full manual transcription, **or** (fallback
    within the same gate) median T3-via-quick-log time ≤10 min. **Quick-log
    PASS** = median T4 total ≤10 min for the 15-row sheet (≈40 s/row ceiling,
    arithmetic from the two gate numbers).
  - **Pre-committed consequences (fail = milestone not done, same status as
    the reliability gate):** *Capture FAIL* → M4 home screen defaults to
    syllabus/next-task surfacing, FSRS queue demotes behind the Vault list
    (the FSRS-prominence fallback fires exactly here — its numeric trigger is
    the Capture FAIL rule above), and taxonomy friction gets a redesign spike
    before any home-screen lock-in; a capture retest (n=6 subset, same
    thresholds) is required before the home-screen choice can change back.
    *Import-file FAIL* (<10/12 or median >5 min) → format/validator fix is an
    M2/M3 blocker retest (n=6 subset) — M5a entry is blocked until it passes.
    *Import-reality FAIL* → the §2-A2 downgrade fires automatically:
    **quick-log-only MVP aggregates** become the wedge MVP claim, paper import
    is de-marketed as the wedge path, and M5a/M5b grade only in-app-entered
    ≤30Q sets + quick-log data until machine-readable supply is evidenced.
    *Quick-log also FAIL* → the wedge claim itself fails; escalate to owner
    (§5-O1/O7 record) **before any M5a/M5b spend**.
- **M4 — Review queue UI.** Due queue (FSRS-6, §1a states/fuzz/caps as tested),
  ratings, desired-retention control (not weight tweaking), attempt-first flow
  (A5), <30 s capture shortcut. Home surface per M3.5 outcome.
- **M5a — NEET bubbling engine (split per R2-1; entry criteria in §4 calendar
  table).** NEET 180Q bubbling +4/−1/0 with dropped-question rule, over
  imported papers only; shared shell built here: timer + per-question time,
  attempt metadata A4, resume-after-kill; wrong answers → Vault with cause
  prompt (A1); post-attempt own-response review incl. guessed-correct (A3);
  **burst drill (A3/Fix 10)** on imported sets. Exact-total unit tests (gate:
  all-correct = 720, dropped-question cases per 02§1.2); resume-after-kill
  test (reliability gate).
- **M5b — JEE CBT engine (entry: M5a gates green).** JEE 75Q CBT reusing the
  M5a shell: 60 MCQ Section A + 15 numeric-entry Section B via on-screen
  virtual keypad, +4/−1 both sections incl. Section-B dropped rule (+4 to all
  appeared, J27 §2.4.2). Own exact-total tests (gate: 75Q/300 totals +
  dropped-Section-B cases); resume-after-kill retest on the numeric surface.
  **Results UI (both engines) renders session/shift label +
  raw≠percentile disclaimer** — "Raw score only. JEE (Main) merit uses
  percentile NTA scores across shifts (02§4.1); this offline app cannot
  compute your percentile" (Fix 13c). **No custom patterns. No bundled
  questions.** (If M3.5 import-reality FAIL fired: M5a/M5b grade only
  in-app-entered ≤30Q sets + quick-log data — §4-M3.5 downgrade.)
- **M6 — Syllabus + dashboard UI.** 106-item checklist with auto-derived progress
  (last attempted / next revision due one tap away, 03§6.8-shape); unit rollup
  from §1b mapping (tag-only units show no progress surface). Cross-mock
  aggregates from **in-app + imported** attempts (A2 — counts *and* quick-log
  rows, not "A1 data only"). Stage labels app-internal only (§5-O6).
- **M7a — Blocker + focus (Tier 1 attempt).** All builds: solve-to-earn focus
  session (in-app rule, §1d). Android only: overlay+FGS blocker per §1d table.
  **Exit criteria: Play declaration submitted (+ demo video per 04§3.1
  answers 13392821/13315670 — validation S2; answer 16558241 not cited for
  FGS) AND Xiaomi-class device test passed — else downgrade to in-app timer
  for v1.0** (store copy loses blocking verbs, §1d banned list). Desktop Tier 2: nudge-while-running.
  Web Tier 2: timer only.
- **M8a — Reminders (Android) + Tier-1 release.** Android scheduled reminders
  with §1d exact-alarm honesty copy; signed Android release at current target
  API (05§4 treadmill); reliability budgets measured (size/perf/airplane loop).
  Desktop/web = badges only in v1 tiers (§1d table — Row 7 reconciled).

### Tier 2 / fast-follow / later / dropped

| Item | Bucket | Reason (evidence) |
|---|---|---|
| iOS build + hard shields | Tier 2, after discovery gate (§5-O7 defaults) + spike-derived filing date (§1d). **Earliest submission-ready: gate +5–7 wks** (runner 1 + extensions/App Group/picker 3–4 + signing/build 1); release = + Apple review, **no SLA — no date promised** (R2-3 arithmetic, §4 intro) | Entitlement (Apple review, no SLA) + ≥3 Swift extension targets + App Group + macOS CI slot week-1-of-entry, quote-gated (04§3.2; spike §1d) |
| Web preview (Vault capture, persistence) | Tier 2, after discovery gate. **Entry gate T2-W0 first** (de-pulled M2 web scaffolding, R2-4: backend detection + `persist()`/`persisted()` + `chosenImplementation` surfacing + export-trigger wiring, 1 wk), then build. **Earliest preview-ready: gate +3–4 wks** | Blob→bytes path + real-browser test + §1d persistence gates (04§1/§2) |
| Desktop preview (Win/macOS/Linux, import-first) | Tier 2, Windows CI runner slot = week 1 of desktop entry (quote-gated). **Earliest: Linux gate +1–2 wks (VM-buildable); Windows gate +4–5 wks** (setup 1 + packaging/preview 3–4); macOS desktop +1–2 incremental after iOS runner/scaffold exists | No camera/crop plugins desktop (04§2); per-OS packaging (04§8); badges-only reminders (§1d) |
| Android home-screen widget (Glance), then iOS WidgetKit | Fast-follow | Two native UIs (04§5); no widget-specific demand evidenced (03) |
| Desktop pure-Dart crop UI; perspective warp (mobile) | Fast-follow spike | `image_cropper`: no perspective-quad warp; default `CropStyle.rectangle` (circle/freeStyle options exist on some platforms) (validation M1, 07 #7); no desktop platform (§1d); ML Kit scanner Android-only in practice (04§2) |
| Windows scheduled toasts (one-time) | Tier-2 follow-up, costed with MSIX | 04§4 (no repeating; MSIX identity) — deferred by the §1d badges-only decision, explicitly |
| Shared-device privacy spec (Fix 13a) | **Fast-follow entry (not silence)** | 03§3.4 shared-device pattern (58% of *rural* shared-device users women — aspirant % not retrieved, not overclaimed; https://india.entrepreneur.com/news-and-trends/internet-users-in-india-set-to-cross-900-mn-led-by-indic/485634 ); 01§8a.4 parents'-phone whitespace. Spec: notification-text privacy, Vault visibility on shared home screen, blocker consent when device owner ≠ user. Owner priority decision §5-O3 |
| Bilingual glossary lite (Fix 13b) | **Scoped fast-follow** | 03§3.5 design read (English term + Indic explanation beats full regional content). Scope: taxonomy labels (A/R/W/S/T names) + 106 seed titles, one Indic gloss each. Language choice = §5-O4. Full regional-medium programme remains rejected (§2) |
| NEET-2027 CBT mode | Contingent milestone, trigger = official bulletin (§1c) | Pattern unnotified (02§6.3/App.B.1); size unknown until bulletin |
| Curated formula/content packs | Later, **THIN** | Standalone graveyard (01§6); needs licensing source first |
| FSRS optimizer; FSRS-7 scheduling migration | Later, trigger-based (§1a) | 04§7 optimizer unnecessary offline; migration trigger = Anki FSRS-7 default (unverified, 04§11) |
| User-chosen-folder sync (SAF persistable / security-scoped bookmarks) | Later | SAF durable ✅ (04§6); Apple bookmarks UNVERIFIED (04§11) — spike first |
| Cloud sync/accounts, subscriptions, ads, AI doubts, parent app, leaderboards/battles, PYQ bank, teacher OMR scanning, percentile prediction, custom OMR patterns | **Dropped for v1** (revisit only on new evidence/funding) | §2 rejected table; 01§8b, 05§5 |

---

## 5. Risks, unknowns & owner decisions

### Risks

| # | Risk / unknown | Status in evidence | Impact / mitigation |
|---|---|---|---|
| R1 | **Reddit/student-forum voice — PARTIALLY closed via archive (App. B); prevalence still open** | Direct reddit.com still 403/JS-challenge both egresses (03 App.A), **but** 03 Appendix B retrieved real content via Arctic Shift archive: **493 unique posts** (r/JEE 163, r/Neet_india 100 as Indian NEET voice [r/NEET is global employment — excluded], r/Anki 100, r/NEET-global filtered) + 9 comment trees/59 comments, all archive-sourced with post URLs/scores. Themes upgraded to *pattern-in-sample* only: forgetting/revision (§1), manual mock-analysis burden + explicit tool requests (§2-A2 evidence), YouTube/phone same-device tension (§1d). Scores mostly 0–5 = existence/wording, **never prevalence** (03 App. B caveat). **Known unfetched gap: r/JEENEETards (617,560 subs, discovered via subreddit search, NOT fetched — bounded scope, 03 App. B)**; Quora still failed (0 results). | Pain-confidence labels upgraded where App. B supports them (§0/§1/§2-A2, this revision, evidence-layering only — no scope change); prevalence claims stay capped at Pattern/THIN. Fetching JEENEETards is a future evidence route, not a v1 blocker |
| R2 | **iOS-India share unknown** | 05§5: no primary-source figure found | Android-first tiering (§4) is robust to either answer; AnkiMobile-style iOS economics unsizable. **THIN** |
| R3 | **NEET-2027 mode unnotified** (rewritten, Fix 1; validation M4 scope) | No 2027 bulletin **on the fetched homepage** at access (latest bulletin heading = 2026, https://neet.nta.nic.in/ ; homepage-scope evidence — no site-wide crawl, 07 #63/M4); compulsory-CBT assertion vs choice-of-modes reporting (02§6.3/App.B.1; critic live row 9) | No NEET-CBT built/claimed; contingent milestone (§1c); bulletin-watch on release checklist |
| R4 | **Weightages inferred, never official** | 02§4.1 official splits only (subject totals) | No static weightage UI (§2); emphasis from student's own imported data |
| R5 | **ExamSide aggregation inferred** | 02§4.2/App.B.3: "2026" sums = exactly 2×180 NEET / 19×25 JEE — inferred arithmetic | Quarantine list (§1b) labelled blog-dataset provenance; relative-core use only (02§4.3). Validation (07 #65/#66) re-summed both totals exactly (360 = 2×180; 1,425 = 19×25×3) — arithmetic VERIFIED, provenance label **unchanged** (inferred/blog) |
| R6 | **Approval-gated timelines unknown** (rewritten, Fix 5) | Apple "reviews your app", no SLA (critic live row 5); Play `specialUse`+demo-video review (04§3.1); spikes list 04§11 | Nothing approval-gated is on the Tier-1 critical path except the Android blocker *attempt*, which has an explicit downgrade exit (§1d/M7a). iOS filing date derives from spike artefacts |
| R7 | **Web permanence/reminders degraded** (rewritten, Fix 3) | Conditional MDN eviction (§1d verbatim); no scheduled web notifications (04§4) | Tier-2 web with defined export trigger + badges-only copy; banned-claims list (§1d) |
| R8 | **Distribution unproven — now gated** (rewritten, Fix 12) | 01 Exec.2/§7/§8 micro-entrants ≤5K; Khan nonprofit-funded exception (01§2.2); jeemate distinctness still 100+ (01§6) | Android-first + discovery gate (§4); ASO/file-share labelled unevidenced hypotheses (§3); success metric includes Console impressions→installs (05§5 flip-condition #2 shape), measured without analytics SDK |
| R9 | **"6 stages" naming unresolved** | 02§0 no NTA/NMC/CBSE basis; provenance unfound (App.B.5) | Exam-fact claim deleted (retained from 08); stage taxonomy = owner decision O6. 106 seed unaffected |
| R10 | **Topper-evidence depth (headline-only)** | 02§5 bodies 403/Cloudflare-blocked; 03§1.6 no aspirant screen-time survey | A3/A5 labelled THIN on body detail/prevalence; no "toppers do X" upgrade in copy |
| R11 | **FSRS-before-Vault sequencing bet + import supply assumption** (Fix 12; R2-2/R2-6) | FSRS-UG demand THIN (03§1.7, 02§5) — App. B theme 1 (forgetting recurring-in-sample) supports the *job*, not FSRS-UG prevalence; engine-first order is a build convenience (critic §1.2). Import supply (machine-readable coaching keys) had **no** fetched source (10§1.2) | Bet stated plainly, now **validated/killed at M3.5 with numeric thresholds** (§4-M3.5: capture/import-file/import-reality/quick-log gates + pre-committed downgrades incl. quick-log-only wedge). Direct demand support for the analysis layer: 03 App. B theme 2 explicit tool requests (§2-A2) |
| R12 | **Reliability is churn-#1** (NEW gate, Fix 9) | 03§4.1 rank-1 (8–9/30, Aakash 5,108 helpful); 03§3.2 4GB-class/4G-only base. **03 App. B theme 5: no storage/RAM/low-end complaints retrieved on Reddit** — honest negative; gate rests on Play-review evidence, Reddit neither confirms nor contradicts | §4 reliability gate with numeric budgets; failure = milestone not done |
| R13 | **Formulae retention format open question** (NEW, 03 App. B theme 6) | Largest retrieved r/Anki formula thread (score 242, https://www.reddit.com/r/Anki/comments/1yefh27/ ): flashcards-alone contested for formulae; practice-problem/derive-why replies endorsed (pattern within one global thread, not India-specific) | **Design caution only, no redesign:** v1 review stays attempt-first/worked-question prompts (§2-A5); formula import (Row 6) makes no "memorise formulae" claim; distinct worked-example/recall format = open question for a future evidence pass (§1a caution) |

### Owner decisions (explicit — PIPELINE.md Stage-5 gate; never silently dropped)

| # | Decision | Synthesis recommendation | Evidence anchor |
|---|---|---|---|
| O1 | **Platform tiering** (Fix 12; defaults per R2-3/R2-7): (a) Android-first Tier 1 + gated Tier 2, or (b) written acceptance of four-platform v1.0 with calendar estimates | **(a), with ratify-or-adjust defaults attached (no blanks):** owner acknowledges "**all devices** (PLAN) now means **all devices, sequenced — Android at Tier-1 launch; iOS/desktop/web only after the §5-O7 discovery gate and per-platform entry gates** (§4 earliest-window arithmetic)"; fail-contingency default = Tier-2 frozen at gate-fail-1 (day 90), **killed for v2 at gate-fail-2 (day 180)** unless owner overrides in writing with a ship-anyway date. Runner cost gate: owner attaches written macOS/Windows CI quotes + sets the ₹ envelope at Stage 5 (no price is stated in evidence — §4 intro). Option (b) remains available only as written acceptance with the §4 calendar | 01§7 distribution burden; PLAN:19-22 buildability; 04§0 matrix breadth (critic §5); 10§5 R2-3 |
| O2 | **Maintenance funding while purchase disabled** (Fix 11d; shape per R2-7): subsidised budget + cadence, *or* dated enable-purchase trigger | **Recommended default shape (orchestrator-set planning allowance — ratify-or-adjust; no ₹ labour rate exists in evidence, so budget = days × owner's own day-rate, filled at Stage 5):** reserve **2–4 focused days per annual target-API cycle** (05§4 treadmill; current instance Android 16/API 36 from 31 Aug 2026) **+ 1 focused day per quarter** for maintenance/entitlement-query triage = **6–8 focused days/yr** (2–4 + 4×1, arithmetic shown). Alternative default trigger if owner prefers not to subsidise: enable-purchase decision forced at **discovery-gate PASS (day 90)** — enable the §3 SKU at the first post-v1 feature release, or renew the subsidy for one more annual cycle, in writing. Either way silent fully-free-forever is rejected (05§5); offline marginal server cost ≈ zero (05§4) so labour days *are* the budget | 05§4 API-36 treadmill; 05§5 flip conditions (conversion <1% → redraw line) |
| O3 | **Shared-device risk** (Fix 13a): accept for v1 (fast-follow spec §4) vs pull privacy spec into Tier 1 | Fast-follow spec written (§4); Tier-1 copy must not assume single-user device | 03§3.4; 01§8a.4 |
| O4 | **Bilingual-lite language + timing** (Fix 13b) | Fast-follow, taxonomy + seed titles first; pick first Indic language at scoping | 03§3.5 (98% Indic access; PW English+Marathi praise vs single-review Hindi complaint — both kept) |
| O5 | **Premium price point at enable-time** (Fix 11c; validation S1) | ₹499–₹999 is a THIN untested anchor resting **only** on verified Testbook ₹799/yr + AnkiMobile ₹2,499 legs (PW leg struck UNVERIFIED, 07 S1 — no PW price quoted); validate before SKU creation | §3 price-THIN analysis (01§2.2, 05§1; 07 #60/#61/#62) |
| O6 | **Stage/progression naming** (app-internal labels) | Any labels are product vocabulary, never exam-structure claims (02§0) | 02§0/App.B.5 |
| O7 | **Discovery-gate threshold + reliability-budget ratification** (Fix 9/12; decision-ready defaults per R2-7 — owner ratifies numbers, does not fill blanks) | **Defaults to ratify-or-adjust before public launch:** (i) *Discovery gate PASS* = ≥500 installs **and** ≥20,000 impressions **and** ≥2.5% impressions→installs within 90 days of public listing (Console aggregates only; arithmetically consistent — 20,000 × 2.5% = 500; **orchestrator-set risk-appetite gates, not market benchmarks** — scale context only from 01 Exec.2 micro-entrants ≤100–5,000). Fail at day 90 → re-review day 180; second fail → Tier-2 killed for v2 by default (§4/O1). (ii) *Reliability budgets ratified as-is by default:* ≤25 MB per-ABI AAB, ≤3 s cold start on physical 4GB-class device, <30 s median capture (operationalised at M3.5), resume-after-kill, airplane-mode loop (§4). (iii) *M3.5 pilot thresholds* (§4) ratified with the same act | 05§5 flip-condition #2; 03§4.1/§3.2; 01 Exec.2 |

**Locked here (not owner decisions):** seed = 106 with tag-only rule (§1b, Fix 7);
FSRS-6 own-code + 34-param reading (§1a, Fix 6); NEET-CBT contingent (§1c, Fix 1);
premium free-core set + grandfather mechanism (§3, Fix 11); badges-only
desktop/web reminders in v1 tiers (§1d, Fix 4).
**Synthesis-set defaults awaiting owner ratification (not locked, not blanks):**
Tier-1 calendar ranges (§4, R2-1), M3.5 pilot thresholds (§4, R2-2/R2-6),
discovery-gate numbers + Tier-2 fail-contingency (§4/§5-O1/O7, R2-3/R2-7),
subsidy day-shape (§5-O2, R2-7). All are labelled orchestrator-set gates in
place; Stage 5 ratifies or adjusts the numbers.

---

## Appendix — Fix Log (FIX-1..13 → where/how addressed)

| Fix | Where addressed | How (scope decision, not prose patch) |
|---|---|---|
| FIX-1 NEET-CBT flip | §0 Conflict 3, §1 Row 4, **§1c rewritten**, §4-M5a/M5b, §5-R3 | "Flip" sentence deleted; JEE-CBT ≠ NEET-CBT stated; NEET-2027-CBT = contingent post-bulletin milestone, unknown size, bulletin-watch checklist item; M5 = NEET bubbling + JEE CBT only |
| FIX-2 Desktop/web Vault | §1 Row 1 platform cell, **§1d desktop/web paragraphs**, §4-M3, Tier-2 table | Desktop MVP = import/view/tag/search, **crop deferred** (pure-Dart crop-UI spike fast-follow); web = blob→Uint8List→storage path + HTTPS + real-browser (Chrome+Safari) M3 exit test; no ✅ for desktop crop anywhere |
| FIX-3 Safari/web persistence | §1 Rows 5/6/8, **§1d web-persistence paragraph** (MDN verbatim quote), §4-M2 gates, §5-R7 | Conditional MDN wording quoted (tracking-prevention on + no interaction in last 7 days *of browser use*, script-created only); `persisted()` + `chosenImplementation` surfacing gates; defined export trigger (unsafe/in-memory backend OR persistence refused); Rows 5/6 carry "persistence ⚠️ on web" |
| FIX-4 Blocker/reminders uniformity | §1 Rows 3/7, **§1d enforcement + reminders tables + banned phrases**, §4-M7a/M8a, §5-R6 | "Identical" deleted (in-app rule only); per-platform enforcement table; banned store-copy phrases listed; reminders reconciled to **badges-only desktop/web in v1 tiers** (Windows toasts deferred+costed, Row 7 = M8a); Android non-grant exact-alarm timing stated (inexact/badge is truth); M7a exit = Play declaration submitted + Xiaomi-class test or downgrade |
| FIX-5 iOS entitlement | §1 Row 3, **§1d spike paragraph**, §4-M1, Tier-2 table, §5-R6 | "File at M1" replaced by FamilyControls readiness spike: (i) what-Apple-reviews documented, (ii) extension scaffold on macOS CI runner (dated M1-adjacent task), (iii) filing date derived or explicitly deferred to M7b with risk accepted; extension targets enumerated in Tier-2 row |
| FIX-6 FSRS adopt/own + FSRS-7 | **§1a rewritten** (option b), §1 Row 2, §4-M1/M2 | Own-code chosen with stated rejection reason for official `fsrs` (unexplained weight discrepancy); 10-item scheduler surface enumerated + named vector source (wiki+py-fsrs); M2 `algorithm_version` per preset; 34-param *reading* compat defined (parse/store/display, never scheduled in v1); obsolescence trigger named; fsrs_dart 306 labelled past-30-days |
| FIX-7 Syllabus lock/mapping/quarantine | **§1b rewritten with 4 mapping tables**, §1 Row 5, §4-M1 | **106 LOCKED** (owner-flip deleted); tag-only schema rule for practical Chem (+ chapters-less units); granularity typed (`chapter`/`unit-item`/`topic`); full enumerated unit-mapping tables incl. Maths 25→14 units + 2 no-unit topics labelled; quarantine = closed 9-item list + Mathematical Induction, each provenance-labelled; 02 App.A declared normative-by-reference with version |
| FIX-8 Question source + cross-mock | §0 wedge paragraph, **§2-A2 rewritten (option i)**, §1c (JEE dropped rule + custom patterns cut), §4-M2/M3/M5a/M5b/M6 | MVP adds paper-import format (full schema) + manual key entry (entry cost stated) + attempt quick-log; M5a/M5b grading consumes imports; M6 aggregates span imported attempts (no longer "A1 data only"); JEE dropped rule explicit; custom patterns cut from MVP with reason. **R3 add:** import path itself piloted at M3.5 with pre-committed quick-log-only downgrade (R2-2, §4-M3.5/§2-A2) |
| FIX-9 Reliability gate | **§4 reliability-gate block** (numeric budgets), §4-M3/M3.5/M5a/M5b/M8a gates, §5-R12 | Budgets stated numerically (≤25 MB AAB, ≤3 s cold start on 4GB-class physical device, <30 s median capture labelled-inference test, resume-after-kill, airplane-mode loop); gate failure = milestone not done |
| FIX-10 Burst drill | §2-A3 rewritten, §4-M5a | Named burst drill scoped S: 10–12 unseen / 30 min / zero-phone / 2–3 min bail prompt / post-set guessed-correct review; 30–40-mark magnitude kept labelled publisher rhetoric; per-Q timer alone no longer claimed to cover 03§6.4 |
| FIX-11 Monetization | **§3 rewritten** (exhaustive free/premium table, grandfather mechanism, price THIN, §5-O2), §4-M2 entitlement fields | Free blocker = in-session Android block stated (Freedom parity); "basic counts" defined evergreen-free; premium analytics = enumerated post-v1 trend features only; grandfather = v1-cohort flag mechanism + store-receipt restore (Play/iOS), web/desktop premium disabled; ₹499–₹999 marked THIN/untested with Testbook relevance downgraded (01§2.2) + <1% flip condition; subsidy-vs-trigger recorded as O2; pub.dev figures labelled past-30-days. **R3 add:** PW price leg struck UNVERIFIED (validation S1) — range rests on Testbook+AnkiMobile only; subsidy cadence given numbers (O2, R2-7) |
| FIX-12 Distribution/tiering/CI | §0, §3 distribution paragraph, **§4 tiering + discovery gate**, §5-R8/R11 + O1/O7 | Option (a) adopted: Android-first Tier 1, discovery gate (Console impressions→installs) before Tier-2 spend; Forest-ASO + file-share labelled unevidenced hypotheses; FSRS sequencing bet in R11 with M3.5 kill criterion. **R3 CLOSES the PARTIAL (10§2):** T0-anchored calendar ranges for every Tier-1 milestone (§4 table, R2-1), dated CI slots (M1 trial T0+4–7 wks; full macOS/Windows = week 1 of Tier-2 entry, quote-gated — no invented prices), Tier-2 earliest-window arithmetic + day-90/day-180 fail-contingency (§4 intro, R2-3), decision-ready O1/O2/O7 numbers (R2-7). Residual: owner ratification at Stage 5 (numbers present, act is owner's) |
| FIX-13 Shared-device/bilingual/percentile | §2 rejected-table rows, §4 Tier-2 table (shared-device spec + glossary-lite entries), §4-M5a/M5b disclaimer, §5-O3/O4 | (a) Shared-device fast-follow spec entry + O3 decision (no aspirant-% overclaim); (b) bilingual glossary lite scoped fast-follow (taxonomy + seed titles), language = O4; (c) M5 results UI renders raw≠percentile disclaimer + session/shift label |

### ROUND-2 fixes (10§5 R2-1..R2-7 → where/how applied in R3)

| Round-2 fix | Where | How |
|---|---|---|
| R2-1 Calendar-size Tier 1 / split M5 | §4 calendar table; §1c; Row 4; §4-M5a/M5b + entry criteria | Per-milestone focused-week ranges anchored at T0 (25–37 wks total, arithmetic shown) with counted-scope derivations + cumulative windows; M5 split into **M5a (NEET 180Q)** / **M5b (JEE 75Q numeric)** with entry criteria (M5a: import frozen + quick-log + M3.5 import-file pass; M5b: M5a gates green). §2 relative sizes subordinated to §4 calendar where they conflict. Also added §1a FSRS stall-rule fallback (10§1.3) |
| R2-2 Pilot the import path | §4-M3.5 tasks T2/T3/T4; §2-A2 supply+downgrade; §0 wedge para; §5-R11 | Timed full-paper CSV/JSON import (T2), real-key reality test (T3: participant's own latest key in its actual form), quick-log timing (T4) alongside capture — with the pre-committed downgrade (**quick-log-only MVP aggregates**; M5a/M5b grade ≤30Q in-app sets only) if keys prove unavailable |
| R2-3 Credible Tier-2 dating + fail-contingency | §4 intro (gate arithmetic); Tier-2 table; §5-O1 | Per-platform earliest windows as gate+build arithmetic (web gate+3–4, Linux +1–2, Windows +4–5, iOS submission-ready +5–7 wks; Apple release undated/no-SLA); runner calendar slots (M1 trial, Tier-2 week-1) + quote-gate costs (no invented prices); fail-contingency: fail@90d freeze → fail@180d Tier-2 killed for v2 by default, Android-only accepted; "all devices = after the gate" acknowledgement drafted for O1 |
| R2-4 De-pull M2 web scaffolding | §4-M2; §1d gates retimed to T2-W0; Tier-2 table | Drift detection/`persist()`/export-trigger wiring **moved from M2 to Tier-2 web entry gate T2-W0** (1 wk, counted in web window); M2 keeps documentation/honesty only; M1/M2 loads reconciled in calendar table (M2 3–4 wks web-free) |
| R2-5 Validation-proof formatting | §1 Row 5 (4 verbatim CBSE URLs); §1d Drift ladder live names; §0/§1/§3 volatile stamps; §1b per-row traceability | CBSE URLs expanded from 02§8; ladder corrected to `opfsShared`/`opfsLocks`/`sharedIndexedDb`/`unsafeIndexedDb`/`inMemory` (10 SC-3); Play buckets/PW/Testbook/pub.dev figures date-stamped "accessed Dec 2026; volatile"; **MistakeVault "1+" re-verified** (fresh fetch 2026-12-10, Play markup) and retained date-stamped (also 07-verified A1) |
| R2-6 Specify M3.5 pilot method | §4-M3.5 full spec | Cohort (§0 verbatim), n=12 (6 NEET + 6 JEE, derivation shown), owner-channel recruitment protocol (no paid ads/open listing; runbook-gated), named facilitator + external timing, 4-task script, numeric pass/fail for capture + import + quick-log, FSRS-prominence fallback numeric trigger (Capture FAIL rule), retest rules, who/what changes in M4 |
| R2-7 Decision-ready O1/O2/O7 | §5-O1/O2/O7; §4 intro gates | Defaults attached instead of blanks: discovery gate ≥500 installs + ≥20,000 impressions + ≥2.5% in 90d (arithmetically consistent; orchestrator-set, labelled); subsidy shape 6–8 focused days/yr (2–4 annual-cycle + 4×1 quarterly; ₹ = days × owner rate, formula given) or day-90 enable-purchase forced choice; reliability budgets carried as ratify-as-is defaults |

### Validation strikes applied (07-validation-audit.md — 77/77, 0 DEAD/UNFETCHABLE)

| Strike | Where applied | Action |
|---|---|---|
| **S1 PW price UNVERIFIED** | §3 Price para; §5-O5 | PW ₹999+ citation **struck** (fetched pw.live pages contain no batch prices, 07 #61); no PW price quoted anywhere as an anchor; ₹499–₹999 rests on verified Testbook ₹799/yr (#60) + AnkiMobile ₹2,499 (#62) only, labelled THIN. (Supersedes 10 SC-6's JSON-price note per the validation instruction — 07 is the controlling audit here.) |
| **S2 FGS demo-video citation** | §1 Row 3; §1d table/M7a exit; §4-M7a | Answer 16558241 (AccessibilityService) **no longer cited for FGS**; replaced with 04§3.1 sources answers 13392821/13315670 + fgs-types-required for type/`specialUse`. FGS declaration+demo-video requirement itself stands (04§3.1) |
| M1 `image_cropper` wording | §1 Row 1; §4-M3; Tier-2 table | "Rectangular-only/rect-only" → "no perspective-quad warp; default `CropStyle.rectangle` (circle/freeStyle on some platforms)" (07 #7) |
| M2 Anki-preset framing | §1a vector-source bullet | "Current Anki presets use FSRS-6" framed as **ecosystem-inferred** (07 A11 round-trip + py-fsrs), not stated on the Anki manual page (#13) — same hedge as FSRS-7-default |
| M3 Play "India table" | §3 funding para | Corrected: no India heading on current fee page; India = "all remaining markets … 15% first $1M" (07 #56); conclusion unchanged |
| M4 Homepage scope | §0 Conflict 3; §1c; §5-R3 | "No 2027 bulletin" scoped to **fetched homepage** at access (07 #63); site-wide crawl explicitly not performed |

### Evidence update incorporated — 03 Appendix B (Reddit via Arctic Shift)

03 gained Appendix B mid-revision (493 unique posts: r/JEE 163, r/Neet_india 100,
r/Anki 100, r/NEET-global filtered; + 9 comment trees/59 comments; scores are
archive snapshots, mostly 0–5 → existence/wording evidence, never prevalence).
Layered in **without scope churn** (7-fix mandate primary): forgetting/
revision recurring-in-sample noted at §5-R11; **manual mock-analysis burden +
explicit tool requests (r/JEE theme 2) cited as direct demand evidence for the
§2-A2 import/analysis wedge** (URLs in §2-A2); YouTube/phone same-device
tension recorded as a §1d blocker design caution (Row 3 prevalence still
THIN); **Anki formula counter-evidence flagged explicitly** in §1a/Row 6/§5-R13
(flashcards-alone contested for formulae — caution/open question, no redesign);
OMR stays thin (theme 4, §1c — no upgrade); no-storage/RAM-complaints negative
noted at §5-R12; **r/JEENEETards (617k subs) recorded as discovered-but-NOT-fetched
gap** in §5-R1. Direct-reddit zero-claims banner superseded only for
archive-sourced content (03 App. B honesty note).

**Spot-check overstatement fixes (beyond FIX-1..13):** MDN Safari wording corrected
to the conditional verbatim form (§1d, FIX-3); NEET-CBT "only the bulletin" claim
deleted (§1c, FIX-1); **all YouTube view counts removed** (the mistake-copy and
phone-addiction counts were UNFETCHABLE JS-shell per critic §2 row 10 —
titles/qualitative demand kept, counts downgraded to unverified and not quoted;
the remaining YouTube counts from 03§1.3/§1.6 are likewise no longer quoted
anywhere in this revision, same provenance caution applied uniformly).

**Rebuttals:** none. Every FIX-1..13 correction is implemented as demanded
(allowed either/or branches chosen: FIX-6 option b own-code; FIX-8 option i
ship-the-import; FIX-12 option a Android-first; FIX-4 badges-only branch).

**Validation note (updated):** Stage-3.5 validation (07) has LANDED and its
strikes/downgrades are applied above (S1/S2/M1–M4) — no longer "running/not
awaited". The 10§4 suspects are dispositioned in the header box; the one
remaining live suspect is ExamSide quarantine provenance (§1b/§5-R5, label
unchanged after 07's exact re-sum).

*End of synthesis R3. Every load-bearing claim traces to §§1–5 of reports 01–05
(with URLs), critic live checks in 06§2/10§3, validation 07, or 03 Appendix B
(archive-sourced) where marked; every number the reports do not contain
(calendar weeks, pilot n/thresholds, gate installs, subsidy days) is labelled
an orchestrator-set gate/planning estimate with its derivation shown — no
market statistic invented. Wedge (§0) and monetization line (§3) intact except
where a round-2 fix or validation strike required it (M3.5 import pilot +
downgrade, PW-leg strike). Re-check scope for round 2: R2-1..R2-7 items
(§4 calendar/M3.5/Tier-2 dating/M2-de-pull, §5-O1/O2/O7, Row 5 URLs, §1d ladder),
validation S1/S2/M1–M4 sites, + §0/§3 regressions.*
