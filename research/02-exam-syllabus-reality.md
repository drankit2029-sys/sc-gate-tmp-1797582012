# 02 — Exam & syllabus reality (NEET-UG / JEE Main, 2025–27)

**Status:** Complete draft for Stage-3 critic spot-check. Accessed 9–10 Dec 2026.
**Assignment:** Replace v1 assumptions (PLAN.md: NEET 180Q / JEE 75Q Digital OMR +4/−1;
"174 NCERT chapters, 6 stages") with current NTA/NMC/NCERT/CBSE reality; every
load-bearing claim cited; disagreements reported with both versions; blog-only
claims flagged **[BLOG]**.

## How to read citations

Inline tags like `[N25]` map to the Source Inventory (§8) with full URLs.
Evidence tiers: **OFFICIAL** (NTA/NMC/CBSE bulletins & syllabus PDFs, downloaded
and parsed with `pdftotext`) > reputable reporting (headlines via Google News RSS,
bodies sometimes publisher-blocked — flagged) > **[BLOG]** commercial/coaching
content (Aakash blog, ExamSide dataset). Where sources disagree, both versions
are stated.

**Method limits (honest):** the `websearch` tool returned HTTP 402 throughout;
Bing/DuckDuckGo/Brave scraping was bot-blocked or returned homepage-only results.
Workable routes were: direct `curl` to NTA/NCERT/CBSE (NCERT needs `curl -k`;
its textbook PDFs returned an HTML fallback page, so CBSE's official 2025–26
syllabus PDFs were used for chapter enumeration — see §3.2), publisher sites via
`curl`, and Google News RSS for reputable-reporting headlines (article bodies
for ThePrint/Careers360/Shiksha/TOI were Cloudflare/403-blocked to this fetcher;
those claims are used **headline-level only** and labelled as such).

---

## 0. Verdict on v1 claims (one-glance)

| v1 claim (PLAN.md) | Reality | Verdict |
|---|---|---|
| NEET Digital OMR 180Q, +4/−1 | 180 compulsory MCQ, 720 marks, Physics 45 / Chemistry 45 / Biology 90, 180 min, **+4/−1/0**, single-section, pen-&-paper OMR (2025 & 2026) `[N25][N26]` | **Correct numbers**; mode caveat §6 (2027 CBT reports) |
| JEE 75Q, +4/−1 | Paper-1 (B.E./B.Tech.): 75Q, 300 marks, per subject 20 MCQ (Section A) + 5 numerical (Section B), **+4/−1/0 for both sections**, CBT, 3 h (2025 & 2027 bulletins) `[J25][J27]` | **Correct**, but simulator must model numerical-entry, not just MCQ bubbling |
| "174 NCERT chapters" seed | Official rationalised-textbook enumeration = **106 unique subject-chapters** across Physics+Chemistry+Biology+Maths (107 incl. Chemistry practical chapter); NEET subset 79, JEE subset 74 `[CBSE-*]` | **Wrong / irreproducible** — see §3.3 reconciliation |
| "6 stages" per chapter | No basis in any NTA/NMC/CBSE document found; it is an app-internal progression idea, not an exam structure | **Unverifiable as exam fact**; keep only if justified on learning-science grounds, not syllabus grounds |
| OMR-only practice model | NEET is still pen-&-paper OMR in 2025/26 `[N25][N26]`, JEE is CBT with on-screen virtual numeric keypad `[J25]`; credible Nov-2026 reporting says NEET-UG 2027 may add/switch to CBT `[GN-CBT]` | **Incomplete** — v2 needs dual-mode practice (§6) |

---

## 1. NEET-UG pattern 2025 & 2026 — DOCUMENTED `[N25][N26]`

### 1.1 The change that defines the current pattern (2025)

NEET (UG)-2025 bulletin §3.2, verbatim substance: *"starting from NEET (UG)-2025
will revert back to pre-COVID pattern vide public notice dated 25.01.2025. The
question paper will consist of 180 compulsory questions which must be attempted
by the candidates in 180 minutes"* `[N25]`. This ended the 2021–24 format in which
candidates answered 180 of 200 questions (reporting at the time framed the 2025
change as reduced duration/questions `[GN-NEET25]`; the pre-2025 counts are
**not** stated in the 2025 bulletin, so they are not asserted here beyond the
bulletin's own "revert to pre-COVID" statement).

### 1.2 Pattern table (identical 2025 and 2026)

| Subject | Questions | Marks | Type |
|---|---|---|---|
| Physics | 45 | 180 | MCQ, 4 options, single/best answer |
| Chemistry | 45 | 180 | " |
| Biology (Botany & Zoology) | 90 | 360 | " |
| **Total** | **180** | **720** | all compulsory, single section (no Section B choice) |

2025 table `[N25]` §3.2; 2026 table `[N26]` Ch.4 §2 (daily window 2:00–5:00 PM,
but see 2026 re-exam window change in §6.2).

- **Duration:** 180 minutes (3 hours) `[N25][N26]`. PwBD compensatory time +1 hour
  for the 3-hour paper `[N25]` §3.4.
- **Marking (+4/−1 still applies):** correct/best answer **+4**; any incorrect
  option marked **−1**; unanswered **0** `[N25][N26]`. Multi-correct / dropped
  questions: +4 to those who marked a correct option (or all who attempted, if
  all options correct; all appeared candidates, if dropped/wrong) `[N25][N26]` —
  a simulator that auto-grades practice papers should implement the
  dropped-question rule explicitly, since it changes expected scores.
- **Mode:** *"single exam in PEN and PAPER mode"* (2025) `[N25]` §3.3; 2026:
  *"single day/ single shift exam in PEN and PAPER mode as was conducted in
  2025"* `[N26]` Ch.4 §4. Answers are bubbled on an OMR sheet; NTA post-exam
  displays scanned OMR sheets/responses and invites grading challenges
  `[N26]` Ch.15; the scanned OMR is also mailed to candidate + parent/guardian
  e-mail `[N26]` (application instructions). **Physical-OMR fluency is therefore
  still a real exam skill in 2026.**
- **Syllabus authority:** the paper is based on the syllabus notified by the
  National Medical Commission (NMC) — 2025 bulletin points to the NMC syllabus
  PDF `[N25]` §3.1; 2026 bulletin: *"NMC has notified the syllabus of NEET (UG) -
  2026… (Appendix-III)… on NTA and NMC websites"* `[N26]` Ch.4 §1. The
  December-2025 NMC letter in the 2026 syllabus PDF confirms the updated
  NEET(UG)-2026 syllabus was notified 22-12-2025 `[NSYL26B]`.

**No disagreement found** between the 2025 and 2026 bulletins on pattern,
marking, or duration.

## 2. JEE (Main) pattern 2025 & 2027 — DOCUMENTED `[J25][J27]`

### 2.1 Papers

JEE (Main) has two papers. **Paper 1** (B.E./B.Tech.) is the engineering paper
and the JEE-Advanced eligibility test; it is run in **two sessions**
(January & April) with percentile (NTA score) normalisation across shifts
`[J25]` §1.3, §2.4. **Paper 2A** (B.Arch.: Maths + Aptitude CBT, Drawing
pen-&-paper on A4 sheet) and **Paper 2B** (B.Planning: Maths + Aptitude +
Planning CBT) are out of scope for a PCM app except for the shared Maths
syllabus section `[J25]`.

### 2.2 Paper-1 pattern (identical in 2025 and 2027 bulletins)

| Subject | Section A (MCQ) | Section B (numerical value) | Marks |
|---|---|---|---|
| Mathematics | 20 | 5 | 100 |
| Physics | 20 | 5 | 100 |
| Chemistry | 20 | 5 | 100 |
| **Total** | **60** | **15** | **75Q / 300** |

`[J25]` §2.4; `[J27]` §2.4 (same table). Duration **3 hours** for Paper 1
(PwBD with scribe: 4 hours) `[J27]` §2.5. Mode: **CBT only** for Paper 1 `[J25]`.

- **Marking:** MCQ correct **+4**, incorrect **−1**, unanswered/marked-for-review
  **0**; numerical-value questions correct **+4**, incorrect **−1**, unanswered
  **0** `[J25]` §2.4; identical in `[J27]` §2.4.1–2.4.2. **So +4/−1 applies to
  JEE numericals too — unlike most coaching simulators that treat NAT-type
  answers as no-negative.**
- **Numerical entry mechanics:** the answer is typed with the mouse via an
  **on-screen virtual numeric keypad**, rounded to the nearest integer `[J25]`
  §2.4. Candidates must practise integer entry under time pressure; a
  bubbling-only OMR simulator does **not** rehearse this skill.
- **2025 change (documented):** the 2025 pattern scrapped optional questions —
  reputable reporting on 17–18 Oct 2024 announced *"NTA announces change in JEE
  Main exam pattern for 2025"* (TOI) / *"scraps optional Questions in Section
  B"* (The Hindu) / *"no more optional questions in section B"* (India Today)
  `[GN-JEE25]`. The 2025 bulletin table above (all 75 compulsory) is the primary
  evidence; the exact pre-2025 attempt counts are not asserted here.
- **2027 (current bulletin, Oct 2026):** pattern unchanged — 75Q/300, +4/−1 in
  both sections, 3 h Paper 1; Session 1 dates 20–28 Jan 2027, Session 2
  2–7 Apr 2027 `[J27]`. The JEE syllabus PDF linked from the 2026 archive is
  headed "Syllabus for JEE (Main) - 2027" `[JSYL]`.

**No disagreement** between `[J25]` and `[J27]` on Paper-1 pattern. (Paper 2A/2B
totals — 77Q/400 and 100Q/400 respectively — are identical across both bulletins
too `[J25][J27]`.)

## 3. Syllabus & the real chapter count

There are **three different granularities** in official documents, and conflating
them is how a number like 174 arises. They must not be mixed in the app seed:

1. **Exam-syllabus units** (NTA/NMC bulletins' syllabus PDFs): NEET Physics 20
   units, Chemistry 20 units, Biology 10 units `[NSYL26]`; JEE Physics 20,
   Chemistry 20, Maths 14 units `[JSYL]`.
2. **Textbook chapters** (rationalised NCERT books as enumerated in CBSE's
   official Senior-Secondary syllabus, which implements the rationalised
   textbooks): counted mechanically in §3.2.
3. **Legacy/coaching chapter lists** (pre-rationalisation splits + deleted
   chapters): e.g. ExamSide lists 95 NEET and 95 JEE "chapters" including
   out-of-syllabus legacy entries `[EX-NEET][EX-JEE]`; Aakash's blog says NEET
   works out to *"somewhere between 80 and 97 individual chapters depending on
   how granularly a source counts them"* **[BLOG]** `[AA-SYL]`.

### 3.1 Exam syllabus units (verbatim counts from the PDFs)

**NEET (NMC-notified, 2025 file `[NSYL25]` = 2026 file `[NSYL26B]` — unit lists
are identical between the two PDFs):**
Physics Units 1–20 (Physics and Measurement … Experimental Skills);
Chemistry Units 1–20 (Some Basic Concepts … Principles Related to Practical
Chemistry — note Unit 15 Hydrocarbons is misprinted "UNITS 15" in the PDF, and
silently missed by naive heading greps); Biology Units 1–10 (Diversity in
Living World … Ecology and Environment) `[NSYL25][NSYL26B]`.
**NEET total = 50 exam units.**

**JEE (Main) 2027 syllabus `[JSYL]`:** Physics Units 1–20 and Chemistry Units
1–20 are the *same unit titles/bodies* as the NEET/NMC Physics & Chemistry
units (verified side-by-side in the extracted text); Maths Units 1–14 (Sets,
Relations and Functions … Trigonometry). The PDF then repeats the Maths unit
list for Paper 2A and 2B — anyone counting headings naively gets 14×3 Maths
units. **JEE Paper-1 total = 54 exam units.** (The PDF's Paper-2A/2B repeats
must be de-duplicated in any automated seed builder.)

Important granularity warning: exam **units bundle multiple textbook chapters**.
Example: NEET Biology Unit 5 "Human Physiology" contains six separately-titled
rationalised-textbook chapters (Breathing… through Chemical Coordination) `[NSYL25]`;
JEE Maths Unit 10 "Co-ordinate Geometry" bundles straight lines, circles and
conic sections `[JSYL]`. A chapter checklist seeded at unit granularity would
under-count study tasks; seeded at textbook-chapter granularity it matches how
students actually read NCERT.

### 3.2 Rationalised textbook chapters — mechanical count

Source: CBSE Senior Secondary (Classes XI–XII) syllabus 2025–26 PDFs
`[CBSE-PHY][CBSE-CHEM][CBSE-BIO][CBSE-MATH]`, linked from the official CBSE
curriculum index `[CBSE-IDX]`. These PDFs prescribe the current NCERT
textbooks (e.g. Physics Part-I/II `[CBSE-PHY]`) and carve out *"content
indicated in NCERT textbooks as excluded for the year 2025-26"* `[CBSE-PHY]`
— i.e. they enumerate the rationalised scope. (NCERT's own catalogue page
`[NCERT-TB]` serves the same books, but direct PDF fetching from ncert.nic.in
returned an HTML fallback in this environment, hence CBSE as the fetchable
official enumeration; chapter titles below are CBSE's.)

| Subject | Class XI chapters | Class XII chapters | Total |
|---|---|---|---|
| Physics | 14 (Ch.1 Units and Measurements … Ch.14 Waves) | 14 (Ch.1 Electric Charges and Fields … Ch.14 Semiconductor Electronics) | **28** |
| Chemistry | 9 (Units 1–9: Some Basic Concepts … Hydrocarbons) | 10 (Units 1–10: Solutions … Biomolecules) | **19** (+1 practical chapter, see note) |
| Biology (Botany+Zoology combined book) | 19 (Ch.1 The Living World … Ch.19 Chemical Coordination and Integration) | 13 (Ch.1 Sexual Reproduction in Flowering Plants … Ch.13 Biodiversity and its Conservation) | **32** |
| Mathematics | 14 topics | 13 topics | **27** |

Full enumerated lists: Appendix A.

**The real counts for an app seed (textbook-chapter granularity):**

- **NEET subjects (P+C+B): 28 + 19 + 32 = 79 chapters** (80 if Chemistry
  "Principles Related to Practical Chemistry" is seeded as a chapter — it is
  Unit 20 of the exam syllabus `[NSYL25]` but appears in CBSE only under
  Practical syllabus `[CBSE-CHEM]`; both versions reported, see §3.3).
- **JEE subjects (P+C+M): 28 + 19 + 27 = 74 chapters** (75 with the same
  practical-chemistry chapter).
- **Union across both exams (unique subject-chapters, the right seed size for
  one app serving both): 28 + 19 + 32 + 27 = 106 chapters** (107 with practical
  Chemistry).

### 3.3 Reconciling "174" — disagreement reported, v1 number rejected

No official list reproduces 174. The candidate provenances, all weaker than §3.2:

- **Exam-unit counts:** NEET 50 + JEE 54 = 104 unit-instances (98 unique, since
  Physics+Chemistry units are shared) `[NSYL25][JSYL]` — not 174.
- **CBSE rationalised chapters, summed per exam with double-counting the
  shared subjects:** 79 (NEET) + 74 (JEE) = 153 — not 174. Unique union = 106.
- **Legacy coaching lists:** ExamSide's chapter taxonomy lists 95 NEET entries
  (26 Physics + 31 Chemistry + 38 Biology) and 95 JEE entries (31 + 32 + 32),
  *including* chapters it tags "Out of syllabus" / "Syllabus reduced"
  (e.g. Gaseous State, Solid State, Surface Chemistry, s-Block, Hydrogen,
  Transport in Plants, Mineral Nutrition, Digestion and Absorption,
  Environmental Issues) `[EX-NEET][EX-JEE]`. 95 + 95 = 190 listed entries;
  deleting the out-of-syllabus ones lands near the low-80s per exam.
- **[BLOG] Aakash (Sep 2026):** NEET = *"roughly 20 units in Physics, 20 in
  Chemistry, and 10 in Biology… somewhere between 80 and 97 individual chapters
  depending on how granularly a source counts"* `[AA-SYL]` — the 80 end
  corroborates §3.2's 79; the 97 end is the legacy split count.
- A plausible (unverified) reconstruction of 174 is *97 (legacy NEET count) +
  77 (legacy JEE count)*, but no source stating a 77-chapter JEE total was
  found; this is recorded as a hypothesis, **not** a finding. Do not encode
  174, and do not encode 97/95 either: encode the §3.2 lists, versioned
  (see §6.1), because the rationalisation deletions are exactly what the
  legacy lists still contain.

**Botany vs Zoology split:** the rationalised Biology book is a single
sequence (XI: Ch.1–19, XII: Ch.1–13); CBSE does not split it into Botany/Zoology
chapter sets `[CBSE-BIO]`. Coaching lists that split it (ExamSide: 26 Botany +
12 Zoology listed entries incl. deletions `[EX-NEET]`) force mixed chapters
(Cell, Biomolecules, Biotechnology, Ecology) into one column. For the app,
seed Biology as 32 chapters with a Botany/Zoology *tag* per chapter if needed,
not as two disjoint lists.

## 4. Weightage evidence — what actually recurs

### 4.1 Official splits (the only "official" weightages that exist)

- NEET: Biology is 50% of the paper (90Q/360), Physics and Chemistry 25% each
  (45Q/180) `[N25][N26]`.
- JEE Paper-1: exactly equal subject weightage — 100 marks each for Maths,
  Physics, Chemistry `[J25]` §2.3 ("equal weightage to Mathematics, Physics
  and Chemistry"). Merit is by **percentile NTA scores** merged across shifts,
  not raw marks `[J25]` §2.4 — a mock app reporting only raw totals misleads
  JEE students about shift comparability.

There is **no official chapter-wise weightage** from NTA for either exam.
CBSE's board-exam unit marks (e.g. Maths XII Calculus 35/80 `[CBSE-MATH]`)
are board-paper design, explicitly *"No chapter/unit-wise weightage"* for
Maths `[CBSE-MATH]` — do not import board weightages into NEET/JEE features.

### 4.2 Dataset evidence: ExamSide 2026 aggregates **[BLOG-dataset]**

ExamSide publishes per-chapter 2026 question counts `[EX-NEET][EX-JEE]`.
Mechanical sums of the extracted page show their "2026" NEET counts aggregate
**two** 180-question papers (Physics 90 + Chemistry 90 + Biology 180 = 360 —
exactly 2× the paper; inferred, as the page does not state it) and their JEE
counts aggregate **19 papers** (475 per subject = 19 × 25; same inference).
Percentages on the page use subject denominators (NEET Physics % = count/90),
so cross-subject % comparisons on that page are invalid; raw counts are used
here. Treating the dataset at face value, the recurring leaders are:

**NEET 2026 (counts across the 2 papers; max per chapter ≈ 2×45/90):**
Physics — Heat and Thermodynamics 7, Current Electricity 6, Atoms and Nuclei 6,
Units & Measurement 5, Oscillations 5, Geometrical Optics 5, Dual Nature 5,
Semiconductor 5. Chemistry — Coordination Compounds 9, Organic Compounds
Containing Nitrogen 7, d/f-Block 6, Thermodynamics 5, Chemical Kinetics 5,
Chemical Bonding 5, p-Block 5, Aldehydes/Ketones/Carboxylic Acids 5.
Biology — Cell: Unit of Life 11, Biotechnology: Principles 9, Evolution 9,
Photosynthesis 8, Principles of Inheritance 8, Human Reproduction 8,
Morphology of Flowering Plants 7, Biomolecules 7, Sexual Reproduction in
Flowering Plants 7, Animal Kingdom 7, Locomotion 7, Organisms and Populations
7 `[EX-NEET]`.

**JEE Main 2026 (counts across 19 papers; per-paper expectation = count/19):**
Physics — Geometrical Optics 34 (≈1.8/paper), Units & Measurements 33,
Current Electricity 28, Rotational Motion 27, Electrostatics 26, Wave Optics
24, Atoms and Nuclei 24. Chemistry — Coordination Compounds 36, Basics of
Organic Chemistry (GOC) 30, Aldehydes/Ketones/Carboxylic Acids 28, Chemical
Kinetics 27, Nitrogen Compounds 27, Structure of Atom 26. Maths — Sequences
and Series 33, Matrices and Determinants 33, 3D Geometry 32, Definite
Integration 31, Vector Algebra 24 `[EX-JEE]`.

Caveats: single-year aggregates; chapter taxonomy is ExamSide's (finer than
rationalised books — e.g. "Vector Algebra" and "Motion in a Plane" are listed
separately with 0–1 questions); 2026 NEET had two sittings (see §6.2) so
"2026 weightage" blends two papers. Use for *relative* emphasis only.

### 4.3 Qualitative high-yield lists **[BLOG]**

Aakash's NEET syllabus-2027 post lists as high-weightage: Physics — Current
Electricity, Electrostatics, Optics, Laws of Motion/Mechanics, Magnetic
Effects, Modern Physics; Chemistry — Chemical & Ionic Equilibrium,
Coordination Compounds, GOC, Organic Nitrogen Compounds & Biomolecules,
p-Block; Biology — Human Physiology, Genetics & Evolution, Molecular Basis
of Inheritance, Reproduction, Ecology, Biotechnology; and as low-yield
"NCERT read-through enough": Hydrogen, Units/Dimensions, isolated Class-11
Biology chapters `[AA-SYL]`. **Disagreement with official syllabus:** the same
post lists "Solutions and Solid State" among high-weightage Chemistry areas
and Hydrogen/s-Block as (low-yield) chapters — but Solid State, Hydrogen and
s-Block are **not** units in the NMC NEET syllabus `[NSYL25]` and are tagged
"Out of syllabus" by ExamSide `[EX-NEET]`. Blog weightage lists lag the
rationalisation; any weightage UI in v2 must be generated from the §3 lists,
with deleted chapters excluded, not copied from blogs.

Aakash's PYQ-analysis post adds the (blog-level) observation that NEET 2025
was *"more demanding in Physics with a significant numerical component"*, and
2024 Physics was *"comparatively difficult and lengthy"* `[AA-PYQ]`. This is
consistent with ExamSide's 2026 Physics leaders (thermodynamics/current/
modern-physics numericals) but is single-source qualitative reporting.

**Cross-source agreement (the defensible high-yield core):** Coordination
Compounds (Chem, both exams), Current Electricity + Electrostatics + Optics
(Physics), GOC/organic mechanisms (Chem), Human Physiology + Genetics +
Cell/Biotech/Evolution (Biology, NEET) recur in both `[EX-*]` datasets and
`[AA-SYL]/[AA-PYQ]`. Everything beyond that core is year-dependent noise;
v2 should surface "recurring across years" from the student's own PYQ/error
data rather than hard-coding a static high-yield table.

## 5. How aspirants actually revise, log errors, and practise OMR/CBT today

Evidence tiers are labelled per claim; generic advice is excluded.

**Exam-mode reality that practice must mirror (OFFICIAL):**
- NEET = pen-&-paper bubbling on OMR, single shift; NTA later publishes scanned
  OMR images for challenge `[N26]`. Coaching mock PDFs + physical OMR sheets
  remain the faithful rehearsal format — Aakash's PYQ post explicitly prescribes
  *"solve complete papers under timed conditions using Aakash's NEET mock test
  PDFs"* and *"regular paper practice"* alongside its app **[BLOG]** `[AA-PYQ]`.
- JEE = CBT; Section B answers entered via mouse-driven on-screen virtual
  numeric keypad, integer-rounded `[J25]`. Screen-based numeric entry (not
  bubbling) is the rehearsed skill; NTA itself links its "National Testing
  Abhyas" mock platform from the JEE site `[JEE-HOME]` (target page
  unreachable from this environment — existence evidenced by the official link).
- Both exams publish question papers + recorded responses + answer keys for
  challenge `[J25]` §5.6–5.7; `[N26]` Ch.15 — i.e. post-test *response-sheet
  review* is an official part of the cycle students are trained into.

**Topper routines (reputable reporting, headline-level via Google News RSS —
publisher bodies were fetch-blocked; headlines/dates below are verbatim from
the RSS items `[GN-TOP]`):**
NEET 2026 AIR 7 Aryan Dubey — "shares his book list, mock test strategy and
daily routine" (Careers360, 17 Jul 2026); RE-NEET AIR 3 Uplakshya Goyal —
"No Social Media, Daily Revision and Mock Tests" (Careers360, 17 Jul 2026);
NEET 2026 AIR 20 — "I deactivated Instagram in Class 11; shares study
strategy" (TOI, 19 Jul 2026); JEE Main 2026 Session-1 topper Kabeer Chhillar —
"'Take Mock Tests Seriously'" (Shiksha, 18 Feb 2026); JEE Main 2026 topper
Chiranjib Kar — "Time Management Is the Key to Success" (Careers360,
21 Apr 2026); Session-1 topper Bharath Madhusudhan — "'Self-reflection Is Key
for Success'" (Shiksha, 21 Feb 2026). The recurring *publicly reported* pillars
are: timed mock tests, daily/spaced revision, post-test self-analysis, and
(stated by several) removal of phone/social distractions. **Limitation:** only
headlines were retrievable here; do not quote body details beyond these titles.

**Error logging (blog-prescribed, not topper-attributed):** Aakash's PYQ guide
prescribes a PYQ error log classifying each wrong answer as *concept not
understood / formula or reaction forgotten / NCERT fact missed / calculation
error / misread question / time-management issue*, solving chapter-wise PYQs
immediately after each chapter, then full timed papers, checking even guessed-
correct answers, and re-attempting logged errors after a few days without
seeing the solution **[BLOG]** `[AA-PYQ]`. This taxonomy — not "197 mistakes
counted" vanity metrics — is the evidenced design pattern for a Mistake Vault:
error *cause* + chapter + re-test-due, with spaced re-attempt.

**Revision tracking:** the [GN-TOP] headlines + `[AA-PYQ]` converge on
chapter-wise PYQ-after-chapter → full-paper timed mocks → error-log-driven
re-revision loops, executed mostly on paper/booklets + coaching test-series
material, with apps (Aakash app, NTA Abhyas) as supplements. No evidence was
found that toppers track revision *primarily* inside a spaced-repetition app;
FSRS-style scheduling in v2 is therefore a differentiator to validate with
users, not a documented topper behaviour. (Whether that differentiates or
disappoints is a Stage-2 synthesis question — flagged here honestly.)

## 6. 2025/26 changes (and 2027 outlook) that alter what the app must track

### 6.1 Syllabus is versioned & authority-shifted (OFFICIAL)
NEET syllabus authority moved to NMC-notified units (2025 `[N25]`, Dec-2025
update for 2026 `[NSYL26B]`); units were stable 2025→2026, but the seed must be
a **versioned asset** (NEET-2026/NMC units mapped to the 106 rationalised
chapters), with deleted legacy chapters (Solid State, Hydrogen, s-Block,
Transport/Mineral/Digestion chapters, etc.) excluded or quarantined as
"legacy — not in current syllabus" rather than silently seeded `[NSYL25][EX-NEET]`.
JEE syllabus likewise stable 2025→2027 at unit level `[JSYL]`.

### 6.2 NEET 2026 was re-held; the clock trainees face changed (OFFICIAL)
After the originally scheduled 3 May 2026 sitting, NTA ordered a full
re-examination on **21 June 2026** (no fee; pen-&-paper, 13 languages)
`[N26-REXAM]`. For that sitting NTA extended the exam *window* to
**2:00–5:15 PM (195 minutes including formalities)**, increased rough-work
pages 2→4, and split them front+back of the booklet for left-handed
candidates `[N26-SF]`. Design consequences: (a) mock timers should distinguish
"195-min window incl. formalities" from "180-min answering" rather than
hard-coding one number; (b) a "re-exam/duplicate sitting" data model (two
attempts on the same syllabus version, results not pooled) is not hypothetical —
it happened in 2026.

### 6.3 NEET 2027 mode is contested — build dual-mode, encode neither as certain
Reporting through Sep–Nov 2026 (headline-level `[GN-CBT]`): Jagran Josh —
"NTA begins search for centres, seeks AICTE help" for a CBT NEET-UG 2027
(4 Sep 2026); Education Times / Economic Times — "offline CBT drills,
revamped Abhyas app" (20 Nov 2026); PW — "NTA chief says CBT is the future,
Nilekani panel at work" (29 Nov 2026); ThePrint — "Centre *weighs letting
students choose* between computer-based & pen-and-paper tests" (24 Nov 2026);
Delhi government proposals for a two-stage CBT NEET `[GN-CBT]`.
**Disagreement (both versions):** Aakash's blog asserts flatly *"NEET UG will
move from pen-and-paper to CBT mode in 2027"* and *"Yes… set to move"* in its
FAQ **[BLOG]** `[AA-CBT]` — while the same article concedes the pattern
*"will be confirmed through the NTA's information for NEET UG 2027"* and no
2027 bulletin existed on the NTA NEET site as of this access (latest bulletin
listed there is the 2026 bulletin `[NEET-HOME]`). ThePrint's "choice between
modes" variant directly contradicts a compulsory-CBT reading. **Design rule:**
Digital OMR (bubbling, OMR-scan review, +4/−1) **and** a CBT mode (on-screen
navigation, mark-for-review, timer) must both exist; mode-of-record per exam
year must be a config flag flipped by the official bulletin, never hard-coded.
Multiple-shift normalisation for NEET is speculative `[AA-CBT]` — do not build
percentile prediction for NEET unless/until notified (JEE already normalises
`[J25]`).

### 6.4 JEE: numerical-entry + percentile are permanent features (OFFICIAL)
All-compulsory 75Q since 2025 `[J25][GN-JEE25]`; Section-B integer entry via
virtual keypad with −1 marking `[J25]`; multi-shift percentile NTA scores
`[J25]`. v2's JEE mock must therefore include: numeric-entry drills, per-shift
percentile-style reporting (or at least raw-vs-cohort percentile framing), and
tie-break-aware scoring is unnecessary for practice. Two sessions/year means
"Session 1 vs Session 2" attempt tracking is a first-class concept `[J27]`.

### 6.5 Exam-day integrity rules shape ancillary features (OFFICIAL, minor)
NEET 2025/26 deploys biometric verification, dress-code/permissible-items
advisories, and scanned-OMR challenge windows `[NEET-HOME]` notices (Jun–Jul
2026); answers may not be written anywhere except the OMR sheet `[N26]`.
Implication is narrow: practice tools should rehearse *where* answers may be
recorded (rough pages vs OMR/CBT palette), not simulate exam-day restrictions.

---

## Appendix A — Rationalised chapter lists (CBSE 2025–26 enumeration `[CBSE-*]`)

**Physics XI (14):** 1 Units and Measurements · 2 Motion in a Straight Line ·
3 Motion in a Plane · 4 Laws of Motion · 5 Work, Energy and Power ·
6 System of Particles and Rotational Motion · 7 Gravitation ·
8 Mechanical Properties of Solids · 9 Mechanical Properties of Fluids ·
10 Thermal Properties of Matter · 11 Thermodynamics · 12 Kinetic Theory ·
13 Oscillations · 14 Waves.
**Physics XII (14):** 1 Electric Charges and Fields · 2 Electrostatic
Potential and Capacitance · 3 Current Electricity · 4 Moving Charges and
Magnetism · 5 Magnetism and Matter · 6 Electromagnetic Induction ·
7 Alternating Current · 8 Electromagnetic Waves · 9 Ray Optics and Optical
Instruments · 10 Wave Optics · 11 Dual Nature of Radiation and Matter ·
12 Atoms · 13 Nuclei · 14 Semiconductor Electronics: Materials, Devices and
Simple Circuits.

**Chemistry XI (9 units):** 1 Some Basic Concepts of Chemistry · 2 Structure
of Atom · 3 Classification of Elements and Periodicity in Properties ·
4 Chemical Bonding and Molecular Structure · 5 Chemical Thermodynamics ·
6 Equilibrium · 7 Redox Reactions · 8 Organic Chemistry – Some Basic
Principles and Techniques · 9 Hydrocarbons.
**Chemistry XII (10 units):** 1 Solutions · 2 Electrochemistry · 3 Chemical
Kinetics · 4 d and f Block Elements · 5 Coordination Compounds ·
6 Haloalkanes and Haloarenes · 7 Alcohols, Phenols and Ethers ·
8 Aldehydes, Ketones and Carboxylic Acids · 9 Amines · 10 Biomolecules.
(+ "Principles Related to Practical Chemistry" = exam Unit 20 `[NSYL25]`,
listed under Practicals by CBSE `[CBSE-CHEM]`.)

**Biology XI (19):** 1 The Living World · 2 Biological Classification ·
3 Plant Kingdom · 4 Animal Kingdom · 5 Morphology of Flowering Plants ·
6 Anatomy of Flowering Plants · 7 Structural Organisation in Animals ·
8 Cell-The Unit of Life · 9 Biomolecules · 10 Cell Cycle and Cell Division ·
11 Photosynthesis in Higher Plants · 12 Respiration in Plants ·
13 Plant-Growth and Development · 14 Breathing and Exchange of Gases ·
15 Body Fluids and Circulation · 16 Excretory Products and their Elimination ·
17 Locomotion and Movement · 18 Neural Control and Coordination ·
19 Chemical Coordination and Integration.
**Biology XII (13):** 1 Sexual Reproduction in Flowering Plants ·
2 Human Reproduction · 3 Reproductive Health · 4 Principles of Inheritance
and Variation · 5 Molecular Basis of Inheritance · 6 Evolution ·
7 Human Health and Diseases · 8 Microbes in Human Welfare ·
9 Biotechnology-Principles and Processes · 10 Biotechnology and its
Applications · 11 Organisms and Populations · 12 Ecosystem ·
13 Biodiversity and its Conservation.

**Mathematics XI (14):** Sets; Relations & Functions; Trigonometric Functions;
Complex Numbers and Quadratic Equations; Linear Inequalities; Permutations
and Combinations; Binomial Theorem; Sequence and Series; Straight Lines;
Conic Sections; Introduction to Three-dimensional Geometry; Limits and
Derivatives; Statistics; Probability.
**Mathematics XII (13):** Relations and Functions; Inverse Trigonometric
Functions; Matrices; Determinants; Continuity and Differentiability;
Applications of Derivatives; Integrals; Application of the Integrals;
Differential Equations; Vectors; Three-dimensional Geometry; Linear
Programming; Probability. (CBSE topic enumeration `[CBSE-MATH]`; note
"Mathematical Induction" appears only as formative-only content `[CBSE-MATH]`
and is "Out of syllabus" for JEE in `[EX-JEE]`.)

Counts: Physics 28 · Chemistry 19 (+1 practical) · Biology 32 · Maths 27 ·
**Union = 106 (107 with practical Chemistry)**; NEET = 79 (80); JEE = 74 (75).

## Appendix B — Open unknowns (do not paper over)

1. NEET-UG 2027 bulletin: mode (CBT compulsory vs choice vs pen-&-paper),
   shifts/normalisation, duration — **unnotified** as of 10 Dec 2026 `[AA-CBT][GN-CBT][NEET-HOME]`.
2. Whether NMC updates the NEET syllabus again for 2027 (minor additions
   rumoured in `[AA-SYL]` — unconfirmed, blog-level).
3. ExamSide's exact 2026 paper aggregation (2 NEET papers / 19 JEE papers here
   is *inferred from exact arithmetic sums*, not stated on the pages) `[EX-NEET][EX-JEE]`.
4. Topper-interview body details (only headlines retrieved; publishers blocked) `[GN-TOP]`.
5. Provenance of v1's "174" and "6 stages" — no source found; both treated as
   unevidenced legacy numbers, to be replaced per §3.2/§0.

## 8. Source inventory (all accessed 9–10 Dec 2026)

- `[N25]` OFFICIAL NTA NEET(UG)-2025 Information Bulletin (159pp PDF):
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2025/02/2025020754.pdf
  (§3.1 syllabus/NMC, §3.2 pattern+marking, §3.3 pen-&-paper, §3.4 duration)
- `[N26]` OFFICIAL NTA NEET(UG)-2026 Information Bulletin:
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/02/202602231394640855.pdf
  (Ch.4 §§1–5 syllabus/pattern/marking/mode/duration; Ch.15 OMR display)
- `[N26-REXAM]` OFFICIAL NTA Public Notice 15 May 2026, re-examination 21 Jun 2026 (scanned PDF, read as image):
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/05/20260515960654684.pdf
- `[N26-SF]` OFFICIAL NTA Public Notice 12 Jun 2026, student-friendly measures (195-min window; 4 rough-work pages) (scanned PDF, read as image):
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/06/202606121235115637.pdf
- `[NSYL25]` OFFICIAL(→NMC) Syllabus for NEET(UG)-2025 (Physics 20 / Chemistry 20 / Biology 10 units):
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/01/20260102588210790.pdf
- `[NSYL26B]` OFFICIAL NMC letter 22-12-2025 + Syllabus for NEET(UG)-2026 (same unit lists):
  https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/01/202601081066816297.pdf
- `[NEET-HOME]` OFFICIAL NTA NEET portal (latest bulletin listed = 2026; 2026 notice stream):
  https://neet.nta.nic.in/
- `[J25]` OFFICIAL NTA JEE(Main)-2025 Information Bulletin (§§1.3, 2.3–2.6):
  https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2024/10/2024102824.pdf
- `[J27]` OFFICIAL NTA JEE(Main)-2027 Information Bulletin (§§2.4–2.5 pattern/duration; Jan/Apr 2027 sessions):
  https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/202610241890224107.pdf
- `[JSYL]` OFFICIAL Syllabus for JEE(Main)-2027 (Paper-1: Maths 14 / Physics 20 / Chemistry 20 units; Paper-2 repeats de-duplicated):
  https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/20261024683680768.pdf
- `[JEE-HOME]` OFFICIAL NTA JEE portal (links syllabus/bulletin; links National Testing Abhyas at https://www.nta.ac.in/abhyas):
  https://jeemain.nta.nic.in/
- `[CBSE-IDX]` OFFICIAL CBSE curriculum index 2025–26:
  https://cbseacademic.nic.in/curriculum_2026.html
- `[CBSE-PHY]` OFFICIAL CBSE Class XI–XII Physics syllabus 2025–26 (XI 14 + XII 14 chapters):
  https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Physics_SrSec_2025-26.pdf
- `[CBSE-CHEM]` OFFICIAL CBSE Chemistry 2025–26 (XI 9 + XII 10 units; practical chapter):
  https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Chemistry_SrSec_2025-26.pdf
- `[CBSE-BIO]` OFFICIAL CBSE Biology 2025–26 (XI 19 + XII 13 chapters):
  https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Biology_SrSec_2025-26.pdf
- `[CBSE-MATH]` OFFICIAL CBSE Mathematics 2025–26 (XI 14 + XII 13 topics; "No chapter wise weightage"):
  https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Maths_SrSec_2025-26.pdf
- `[NCERT-TB]` OFFICIAL NCERT textbooks catalogue (rationalised Part-I/II books; direct chapter PDFs fetch-blocked here):
  https://ncert.nic.in/textbook.php
- `[EX-NEET]` **[BLOG-dataset]** ExamSide NEET chapter-wise PYQ counts 2026 (sums: Phys 90 + Chem 90 + Bio 180 = 360):
  https://questions.examside.com/past-years/medical/neet
- `[EX-JEE]` **[BLOG-dataset]** ExamSide JEE Main chapter-wise PYQ counts 2026 (sums: 475/subject = 19 papers, inferred):
  https://questions.examside.com/past-years/jee-main
- `[AA-SYL]` **[BLOG]** Aakash, "NEET Syllabus 2027: Physics, Chemistry, Biology Chapter-Wise Breakdown" (80–97 chapter range; high/low-yield lists):
  https://www.aakash.ac.in/blog/neet-syllabus-2027/
- `[AA-PYQ]` **[BLOG]** Aakash, "NEET Previous Year Question Paper Analysis: Trends, Repeated Concepts & Difficulty" (error-log taxonomy; 2025 Physics difficulty):
  https://www.aakash.ac.in/blog/neet-previous-year-question-paper-analysis-trends-repeated-concepts-difficulty/
- `[AA-CBT]` **[BLOG]** Aakash, "NEET 2027 CBT Mode: Changes, Difficulty & Prep Tips" (asserts CBT move; concedes no NTA bulletin yet):
  https://www.aakash.ac.in/blog/neet-2027-cbt-mode/
- `[GN-NEET25]` Reputable reporting via Google News RSS (Jagran Josh headline on reduced duration/questions, 2025):
  https://news.google.com/rss/search?q=NEET+UG+2025+pattern+pre+COVID+change&hl=en-IN&gl=IN&ceid=IN:en
- `[GN-JEE25]` Reputable reporting via Google News RSS (The Hindu/TOI/India Today, Oct 2024, JEE scraps optional Section B):
  https://news.google.com/rss/search?q=JEE+Main+2025+pattern+change+75+questions+Section+B+compulsory+NTA&hl=en-IN&gl=IN&ceid=IN:en
- `[GN-CBT]` Reputable reporting via Google News RSS, Sep–Nov 2026 (ThePrint choice-of-mode; PW NTA-chief/Nilekani panel; Jagran Josh centre search/AICTE; Education Times Abhyas drills):
  https://news.google.com/rss/search?q=NEET+2027+CBT+mode+NTA&hl=en-IN&gl=IN&ceid=IN:en
- `[GN-TOP]` Topper interviews via Google News RSS (Careers360/Shiksha/TOI headlines, Feb–Jul 2026; bodies fetch-blocked — headline-level only):
  https://news.google.com/rss/search?q=NEET+topper+strategy+mock+test+revision+NCERT+interview&hl=en-IN&gl=IN&ceid=IN:en
  — and —
  https://news.google.com/rss/search?q=JEE+Main+topper+strategy+mock+test+analysis+interview&hl=en-IN&gl=IN&ceid=IN:en
