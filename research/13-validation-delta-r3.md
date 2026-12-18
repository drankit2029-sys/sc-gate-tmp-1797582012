# 13 — Stage 3.5 DELTA Validation (r3): new/changed claims only

**Subject:** `11-synthesis-r3.md` vs original draft `08-synthesis-draft.md`,
as audited in `07-validation-audit.md` (77/77 checks, 75 VERIFIED, strikes
S1 PW price / S2 FGS demo-video citation, downgrades M1–M4).
**Validator role:** Stage 3.5 delta agent — re-fetch only new or changed
load-bearing claims in r3. Claims already VERIFIED in 07 and unchanged in
r3 were **not** re-fetched (traced to 07 rows, §4 below).
**Fetch session:** 2026-12-10 (task date in r3/03B), laptop egress,
`curl -sL` Chrome UA, `--max-time 35`, 2–3 s sleeps between heavy fetches.
VM tier (`ssh kinetix3d` curl) was **not needed** — every laptop fetch
returned a response. Arctic Shift archive API used for Reddit (direct
reddit.com permalinks are constructed citations per 03 App. B; archive
IDs/titles/scores verified live instead — see D9–D14).

## Coverage statement (exact)

- **r3 URL census (computed from file text):** r3 cites **74 unique URL
  strings** (97 occurrences). Of these, **59 are carried over verbatim
  from 08** and **15 are new strings vs 08** (enumerated in §2). Four 08
  URLs were removed in r3: `pw.live/neet` (S1), answer `16558241`
  (S2, as FGS evidence), `cc.forestapp` without `hl=` (replaced by the
  `&hl=en_IN` variant, same listing), `aakash.ac.in/blog/neet-2027-cbt-mode/`
  (claim now traced via 02§6.3/critic to 07 #64, no in-row URL).
- **Of the 15 new strings:** 5 were already VERIFIED in 07 (3 expanded
  CBSE PDFs #32–#34 — Physics #31 was already verbatim in 08 — plus
  MistakeVault A1 and OMR Master A4, which 08 cited section-only);
  **10 are brand-new to the whole corpus** (2 support.google.com FGS
  pages, `camera_web`, vidyamandir.com, india.entrepreneur.com, 5 reddit
  permalinks) and were fetched live here.
- **Changed claims on carried-over URLs re-fetched here (2):** Drift
  web ladder labels (D4) and the conditional MDN Safari-eviction wording
  (D8) — same URLs as 07 #45/#22, materially changed claim text.
- **Delta external universe for this report = 19 claim-checks:**
  14 fetched live this pass (D1–D14) + 5 traced to 07 without re-fetch
  (T1–T5). All 19 VERIFIED (see §2–§4).
- **Internal delta checks (no fetch possible/needed):** S1/S2 textual
  compliance, M1–M4 wording, YouTube-count removal, calendar/Tier-2/
  discovery-gate/subsidy arithmetic, syllabus mapping counts, pilot
  derivability (§5–§6). Results: mostly VERIFIED; **3 minor internal
  mismatches** (iOS Tier-2 component sum, pilot n=6 retest scaling,
  YouTube "UNFETCHABLE" justification wording) — downgrade list in §7.
  None is an external-citation failure.
- **Unchanged carried-over claims:** every r3 claim whose citation and
  wording are unchanged from 08 rests on a 07 VERIFIED row (primary
  #1–#66 or appendix A1–A11) and was **not re-fetched**, per task rule.
  They are traced in §4 by exception only where r3 changed the wording.

## Method

- `curl -sL -A "<Chrome UA>" --max-time 35` per URL, recording HTTP code,
  effective URL, size; HTML stripped to text and keyword/quote-checked
  against the specific r3 claim. Play listing checked in raw markup
  (download band div). Drift docs checked in rendered text
  (`chosenImplementation` ladder). Reddit via Arctic Shift API
  (`/api/posts/ids`, `/api/comments/tree`) with the same light fields
  03 App. B used (`title,selftext,score,id,subreddit,num_comments,created_utc`).
- Arithmetic recomputed independently (calendar cumulative sums were
  re-added row by row; Tier-2 component sums, gate products, syllabus
  table counts, and pilot ratios recomputed from the numbers printed
  in r3 — labelled orchestrator-set estimates, so only internal
  consistency was validated, not market truth).

## Summary counts

| Universe | VERIFIED | MISMATCH | DEAD | UNFETCHABLE | Total |
|---|---|---|---|---|---|
| External delta, fetched this pass (D1–D14) | 14 | 0 | 0 | 0 | 14 |
| External delta, traced to 07, no re-fetch (T1–T5) | 5 | 0 | 0 | 0 | 5 |
| Internal/wording delta (§5–§6) | all verified except N1–N3* | 3 minor* | 0 | 0 | — |

\* All 3 internal mismatches are minor wording/arithmetic slips in
orchestrator-set planning numbers or a downgrade justification; **no
external citation is struck** (no S3). See downgrade list §7.
Every fetched URL returned **HTTP 200** (one redirect, D2). Zero DEAD,
zero UNFETCHABLE in this pass.

---

## 1. Fetched delta — S2 replacement citations (D1–D2)

| # | r3 claim (location) | URL | Status | Evidence (curl-laptop, 2026-12-10) |
|---|---|---|---|---|
| D1 | FGS Play declaration incl. demo video (Row 3; §1d/M7a exit; §4-M7a) | https://support.google.com/googleplay/android-developer/answer/13392821 | VERIFIED | HTTP 200, 1,691,078 B. Title "Understanding foreground service and full-screen intent requirements". "you'll need to declare any foreground service types that you use in a new declaration on the App content page… in Play Console. For each foreground service type you declare… Provide a description of the app functionality that is using each foreground service type… **Include a link to a video demonstrating each foreground service feature.** The video should demonstrate the steps the user needs to take in your app in order to trigger the feature." Type + description + demo-video requirement exact. (`specialUse` string itself is on the already-verified fgs-types-required page, 07 #17 — not on this page.) |
| D2 | FGS Play declaration incl. demo video + justification (same locations) | https://support.google.com/googleplay/android-developer/answer/13315670 | VERIFIED | HTTP 200, 1,675,678 B; **redirects to** `answer/16559646` (Device and Network Abuse — FGS policy page). "For apps targeting Android 14+ you must declare valid Foreground Service (FGS) types in the manifest and Play Console, **providing descriptions, user impact, and a demo video justifying their use** based on user-initiated, perceptible actions." + "Submit a declaration form in your Play Console if targeting Android 14+ and describe the use case for each Foreground Services (FGS) permission used." Justification leg exact. Citation URL resolves (200 via redirect); effective-URL change noted, content intact. |

**S2 disposition:** r3 no longer cites 16558241 for FGS (URL string absent
from r3; the answer number appears only in meta-text explaining the
strike and the rejected AccessibilityService route). FGS
type+`specialUse` justification stands via 07 #17 (unchanged);
demo-video + description/justification now stand via D1/D2. **S2 fix
VERIFIED as applied.**

## 2. Fetched delta — other new/changed external claims (D3–D14)

| # | r3 claim (location) | URL / route | Status | Evidence (curl-laptop unless noted) |
|---|---|---|---|---|
| D3 | MistakeVault standalone = "1+" downloads, re-verified 2026-12-10 (§0, Row 1) | https://play.google.com/store/apps/details?id=com.mony.mistakevault&hl=en_IN | VERIFIED | HTTP 200, 1,091,880 B. Raw markup: `<div class="ClM7O">1+</div><div class="g1rdde">Downloads</div>`; listing title "MistakeVault: Error Notebook", text "1+ Downloads". Exactly as claimed (also 07 A1). |
| D4 | Drift web ladder live names `opfsShared`→`opfsLocks`→`sharedIndexedDb`→`unsafeIndexedDb`→`inMemory`; `chosenImplementation` surfacing; export trigger on unsafe/inMemory (§1d, Fix 3) | https://drift.simonbinder.eu/platforms/web | VERIFIED | HTTP 200 (→`/web/`), 123,291 B. "The following implementation strategies are supported by drift (**listed in order of descending preference**). You can view the chosen strategy via the **WasmDatabaseResult.chosenImplementation** returned by WasmDatabase.open. **opfsShared**: Uses the origin-private filesystem access API in a shared web worker… **opfsLocks**: Uses the origin-private filesystem access API, but without shared workers… **sharedIndexedDb**: Uses IndexedDB… hosted in a shared web worker. **unsafeIndexedDb**: This also uses the IndexedDB database, but without a shared worker… **inMemory**: When no persistence API is available, drift will fall back to an in-memory database." All five labels verbatim, in r3's order. Docs even suggest the warning r3 implements: "if drift has chosen the **unsafeIndexedDb or the inMemory** implementation… you may want to show a warning to the user". Ancillary check per task: https://pub.dev/packages/drift HTTP 200 but contains none of the five labels (package listing page) — r3 cites the docs URL, so this is not a mismatch; the labels live on the cited docs page. Minor shorthand noted: r3 writes bare `chosenImplementation`; live form is `WasmDatabaseResult.chosenImplementation`. |
| D5 | Web capture path: `camera_web` returns blob URL; `Image.file`/`dart:io` throws on web; bytes→`Image.memory`; HTTPS/secure context (Row 1, §1d) | https://pub.dev/packages/camera_web | VERIFIED | HTTP 200, 28,388 B (camera_web 0.3.6, platform "web"). "The web platform does not support dart:io. **Attempts to display a captured image using Image.file will throw an error.** The capture image contains a network-accessible URL pointing to a location within the browser **(blob)** and can be displayed using Image.network or **Image.memory after loading the image bytes to memory**." + "Accessing camera devices requires a secure browsing context… serve your web application over HTTPS (or localhost…)". All four sub-claims exact. |
| D6 | vidyamandir.com = ecosystem context for companion-inside-incumbents (03§3.6 via §2-A2) | https://www.vidyamandir.com/ | VERIFIED | HTTP 200 (effective https://vidyamandir.com/), 264,554 B. Homepage Test Series card verbatim: "**Practice exam-pattern tests with detailed solutions and performance analysis.**" Matches 03§3.6's quote. r3's use is explicitly "ecosystem context" only — verified as cited (light claim, not demand proof). |
| D7 | Women = 58% of rural shared-device users; 887/886M-class ICUBE figures behind Fix 13a/O3/O4 (§4 Tier-2 table; 03§3.4) | https://india.entrepreneur.com/news-and-trends/internet-users-in-india-set-to-cross-900-mn-led-by-indic/485634 | VERIFIED | HTTP 200, 138,747 B. "**Female internet users now form a significant 58 per cent of shared device users in rural India**"; 47% of internet users women; 886M active users 2024, rural 488M (55%); 98% accessed Indic content; 57% urban prefer regional. 58% claim exact; r3 correctly does not quote 58% as an aspirant figure. |
| D8 | Conditional MDN Safari eviction: tracking-prevention on + no interaction "in the last seven days of browser use", script-created data only; all-or-nothing per origin (§1d, Fix 3) | https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria | VERIFIED | HTTP 200, 165,525 B. "**Safari proactively evicts data when cross-site tracking prevention is turned on. If an origin has no user interaction, such as click or tap, in the last seven days of browser use, its data created from script will be deleted.**" + "all of its data, not parts of it, is deleted at the same time" + "apply to an entire origin". r3's verbatim quote is exact (this conditional form replaces 08's unconditional shorthand; same URL as 07 #22). |
| D9 | r/JEE YouTube-shorts distraction post (Row 3, App. B theme 3) | Arctic `posts/ids?ids=1u6epve` (permalink https://www.reddit.com/r/JEE/comments/1u6epve/) | VERIFIED | Arctic API HTTP 200. id 1u6epve, r/JEE, **score 2, 4 comments**: "My biggest distraction is watching youtube shorts while self studying and many a times after studying for just 10 minutes, I get distracted by watching youtube…" Matches 03B ("score 2, 4 comments") and r3's pattern-in-sample framing (no prevalence claimed). |
| D10 | Same-device tension "padhna bhee ussi se hai na" (Row 3; §1d caution) | Arctic `ids=1t2nuop` (https://www.reddit.com/r/JEE/comments/1t2nuop/) | VERIFIED | Arctic HTTP 200. id 1t2nuop, r/JEE, **score 1, 6 comments**, title "YOUTUBE DISTRACTION", selftext contains verbatim "**padhna bhee ussi se hai na**, kya kisi ke pas kuch tareeka hai jissse yt se sara distractiong contenet gayab ho jaye sirf padhai se related hee rhe". Quote exact. |
| D11 | Explicit mock-analysis tool request (quote) (§2-A2, App. B theme 2) | Arctic `ids=1s7199j` (https://www.reddit.com/r/JEE/comments/1s7199j/) | VERIFIED | Arctic HTTP 200. id 1s7199j, r/JEE, **score 1**, title verbatim: "Are there any JEE mock test tools that eliminate the need for manual analysis by providing personalized, contextual insights over time—explaining why students make mistakes, identifying patterns, and suggesting what to improve next?" Matches r3's quotation. |
| D12 | Manual re-attempt burden "bohot ghante lg jaate hai almost pura din" (§2-A2) | Arctic `ids=1vpn4zk` (https://www.reddit.com/r/JEE/comments/1vpn4zk/) | VERIFIED | Arctic HTTP 200. id 1vpn4zk, r/JEE, **score 1, 1 comment**, title contains "After mock, agar jo qs galat hue hai ya nhi likhe sbko reattempt kre (**bohot ghante lg jaate hai almost pura din**)??". Quote exact. |
| D13 | Largest r/Anki formulae thread: score 242, 41 comments (§1a caution, Row 6, §5-R13) | Arctic `ids=1yefh27` (https://www.reddit.com/r/Anki/comments/1yefh27/) | VERIFIED | Arctic HTTP 200. id 1yefh27, r/Anki, **score 242, num_comments 41**, title "How do you guys memorize mathematical formulas / numerical stuff?", selftext ends "Cloze is pretty good, but there's gotta be a better way" — all as r3/03B state. |
| D14 | In-thread top replies score 93 / 32 / 29 endorsing practice-problems/derive-why over cloze (§1a) | Arctic `comments/tree?link_id=t3_1yefh27&limit=100` | VERIFIED | Arctic HTTP 200, 104,009 B. Score **93**: "for math I found anki to not be very helpful… do dozens of practice problems so that I could understand why the formula was useful"; score **32**: derive-the-formula reply; score **29** (child of 93): "do each card as a practice problem… It helped me." All three scores and paraphrases exact. |

**Reddit method honesty:** D9–D14 were fetched via the Arctic Shift
archive API (the route 03 App. B documents), **not** by clicking the
reddit.com permalinks — direct reddit remains 403/JS-challenge from
both egresses per 03 App. A (not re-tested this pass; the permalinks
in r3 are constructed archive citations, and every ID/title/score/
comment-count they rest on matches the live archive record). No 422s
were hit: both Arctic calls returned HTTP 200 first try. Prevalence
is nowhere claimed from these posts in r3 (existence/wording only) —
verified against r3's own caveats in Row 3/§1d/§2-A2/§5-R1.

## 3. Traced to 07 — new strings, no re-fetch (T1–T5)

| # | Claim | URL | 07 row | Disposition |
|---|---|---|---|---|
| T1 | CBSE Physics 28 chapters (Row 5 expanded URLs) | https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Physics_SrSec_2025-26.pdf | #31 VERIFIED | Unchanged claim, URL already verbatim in 08. Not re-fetched per task rule. |
| T2 | CBSE Chemistry 19 units-as-items | …/Chemistry_SrSec_2025-26.pdf | #32 VERIFIED | URL newly spelled out in r3 (R2-5) but identical to the URL 07 fetched via 02 App. A. Not re-fetched. |
| T3 | CBSE Biology 32 chapters | …/Biology_SrSec_2025-26.pdf | #33 VERIFIED | As T2. |
| T4 | CBSE Maths 27 topics | …/Maths_SrSec_2025-26.pdf | #34 VERIFIED | As T2. (Row 5's "28+19+32+27 = 106" re-added in §6 — arithmetic verified here.) |
| T5 | OMR Master student practice 5K+ (Row 4, now in-row URL) | https://play.google.com/store/apps/details?id=in.rankguard.mcqmarker&hl=en_IN | A4 VERIFIED | Claim unchanged; 08 cited it section-only (01§4). No fresh-fetch claim in r3 (unlike MistakeVault D3), so no re-fetch per task rule. Date-stamped "volatile" in r3 — correct handling. |

## 4. Changed wording on carried-over citations — traced to 07 (no re-fetch)

These r3 sentences changed the *claim wording* against a 07-verified
source. The application of each 07 downgrade was checked textually
against the 07 evidence note; sources themselves were not re-fetched
(except D4/D8 above, where the changed words needed the live page).

- **M1 crop wording (§1 Row 1, §4-M3, Tier-2 table):** r3 now says
  "default `CropStyle.rectangle`; no perspective-quad warp
  (circle/freeStyle options exist on some platforms)" — matches 07
  #7's required rewording. VERIFIED as applied.
- **M2 Anki-preset framing (§1a):** "current Anki presets use FSRS-6"
  explicitly reframed as ecosystem-inferred (07 A11 round-trip +
  py-fsrs #10), manual #13 cited only for FSRS-vs-default +
  desired-retention. Matches 07 #13/M2. VERIFIED as applied.
- **M3 Play-fee heading (§3):** "no separate India table heading;
  India sits in 'all remaining markets … 15% for the first $1M'" —
  matches 07 #56. VERIFIED as applied.
- **M4 homepage scope (§0 Conflict 3, §1c, §5-R3):** "no 2027 bulletin
  **on the fetched homepage**… site-wide crawl not performed" —
  matches 07 #63/M4. VERIFIED as applied.
- **S1 textual compliance (§3, §5-O5):** `pw.live/neet` URL string is
  absent from r3; no PW price is quoted as an anchor anywhere (the
  only "PW ₹999+" strings are in meta-text describing the strike).
  ₹499–₹999 is labelled THIN/untested resting only on Testbook
  ₹799/yr (07 #60) + AnkiMobile ₹2,499 (07 #62) — exactly the form
  07's S1 action permits. VERIFIED as applied.
- **Volatile date-stamps (R2-5):** Play buckets, pub.dev counts
  (fsrs_dart 306, screen_time_kit 26 past-30-days), Testbook promo
  now carry "accessed Dec 2026; volatile" in r3. Formatting change
  only; underlying figures are the 07-verified Dec-2026 renders.
  VERIFIED as formatting; figures not re-fetched (volatile by r3's
  own label, non-load-bearing).
- **YouTube view-count removal (Row 1, Row 3):** no view count
  (26,000 / 231K or variants) appears anywhere in r3 — removal
  VERIFIED textually. The *justification* ("UNFETCHABLE JS-shell per
  critic §2 row 10") is, however, inaccurate against 07: the
  validator fetched both counts from raw-JSON `viewCount`
  (07 #2: 26,012; #23: 231,570). Removal is the safe direction and
  no load-bearing claim rests on the counts either way, but the
  stated reason should be corrected. → Downgrade note N3 (§7), not
  a citation strike.

All other carried-over claims (59 URL strings shared with 08, every
unmodified sentence) rest on 07 VERIFIED rows and were not re-fetched.

## 5. Arithmetic — calendar, Tier-2 windows, gates (recomputed)

These numbers are labelled orchestrator-set planning estimates in r3;
only internal arithmetic was validated.

**Tier-1 calendar table (§4) — every row recomputed:**

| Milestone | Focused wks (r3) | Cumulative (r3) | Recomputed cum. | ✓ |
|---|---|---|---|---|
| M0 | 1–2 | 1–2 | 1–2 | ✓ |
| M1 (incl. stall contingency wk) | 3–5 | 4–7 | 4–7 | ✓ |
| M2 | 3–4 | 7–11 | 7–11 | ✓ |
| M3 | 3–4 | 10–15 | 10–15 | ✓ |
| M3.5 | 2 | 12–17 | 12–17 | ✓ (see note below) |
| M4 | 2–3 | 14–20 | 14–20 | ✓ |
| M5a | 3–4 | 17–24 | 17–24 | ✓ |
| M5b | 2–3 | 19–27 | 19–27 | ✓ |
| M6 | 2–3 | 21–30 | 21–30 | ✓ |
| M7a (Play wait excluded) | 2–4 | 23–34 | 23–34 | ✓ |
| M8a | 2–3 | **25–37** | 25–37 | ✓ |

Row sums: lows 1+3+3+3+2+2+3+2+2+2+2 = **25**; highs 2+5+4+4+2+3+4+3+3+4+3 =
**37** — matches the stated total. Months: 25÷4.33 = 5.8 → "6";
37÷4.33 = 8.5 → "9" (r3 "≈6–9 elapsed months", rounding labelled ≈).
M1 macOS trial slot "T0+4–7 wks" sits inside M1's cumulative window
(4–7) ✓. *Note:* M3.5's derivation says "1 wk recruiting overlaps M3
tail" yet the cumulative adds the full 2 wks sequentially — the
cumulative is therefore conservative (overlap not credited). Not
counted as a mismatch, but the overlap credit should either be taken
(cum. 11–16 at that point, total 24–36) or the parenthetical dropped
at Stage 5. See N4.

**Tier-2 earliest windows (§4 intro + Tier-2 table):**

| Platform | r3 claim | Components | Recomputed | ✓ |
|---|---|---|---|---|
| Gate itself | day 90 ≈ 13 wks | 90÷7 = 12.86 | ≈13 ✓ | ✓ |
| Web | gate +3–4 wks; launch+16–17 | T2-W0 1 + build/tests 2–3 = 3–4; 13+3–4 = 16–17 | ✓ | ✓ |
| Desktop-Linux | gate +1–2 wks | (no components stated) | — | ✓ as stated |
| Desktop-Windows | gate +4–5 wks; launch+17–18 | setup 1 + packaging/preview 3–4 = 4–5; 13+4–5 = 17–18 | ✓ | ✓ |
| **iOS submission-ready** | **gate +5–7 wks; launch+18–20** | runner 1 + extensions/picker 3–4 + signing/build 1 = **5–6** | **✗ upper bound +1 wk** | **MISMATCH (minor)** |

The iOS launch-relative figures (13+5=18, 13+7=20) are consistent
with the *stated* gate+5–7, but the stated gate window does not sum
from its own components (1+4+1 = 6, not 7). Direction is conservative
(overstates the wait by ≤1 wk at the top end). → Downgrade N1.

**Discovery gate (§4, §5-O7):** ≥500 installs ∧ ≥20,000 impressions ∧
≥2.5% conversion. 20,000 × 2.5% = **500** exactly — the three
minimums are mutually consistent as claimed. Fail-contingency
day 90 → re-review day 180 = second 90-day window ✓.

**Subsidy shape (§5-O2):** 2–4 days (annual cycle) + 4 × 1 day
(quarterly) = **6–8 days/yr** ✓ (2+4=6, 4+4=8).

**Syllabus sums (§1b tables, sources T1–T4/#48/#49):** 28+19+32+27 =
**106** ✓; NEET 28+19+32 = **79** ✓; JEE 28+19+27 = **74** ✓.
Per-subject mapping tables re-counted from their own rows: Physics
28 ✓ (1+2+1+1+1+1+3+1+1+2+2+1+2+2+1+2+1+2+1+0), Chemistry 19 ✓,
Biology 32 ✓ (4+3+3+3+6+3+3+2+2+3), Maths 25 mapped + 2 no-unit = 27
✓. Marks: 180×4 = 720 ✓, 75×4 = 300 ✓, 60+15 = 75 ✓. ExamSide
totals (R5) already re-summed in 07 (#65/#66: 360 = 2×180;
1,425 = 19×25×3) — unchanged, not re-fetched. Corpus arithmetic in
§5-R1: 163+130+100+100 = **493** ✓.

## 6. Pilot thresholds — internal derivability (§4-M3.5)

| Element | r3 statement | Derivation check | ✓ |
|---|---|---|---|
| Sample | n=12 (6 NEET + 6 JEE), over-recruit 14 | 6+6 = 12 ✓; split forced by two fixtures (stated) | ✓ |
| T1 captures | 3 × 12 = 36 timed captures | 36 ✓ | ✓ |
| Capture PASS | median(36) ≤30 s ∧ p75 ≤45 s ∧ ≥10/12 complete all 3 unassisted | ≤30 s is the labelled 03§4.6 inference (reliability gate); 10/12 = 83% is a stated gate, internally well-formed | ✓ |
| Import-file PASS | ≥10/12 complete T2 ∧ median ≤5 min | well-formed gate | ✓ |
| Import-reality PASS | ≥8/12 machine-readable **or** median T3-via-quick-log ≤10 min | 8/12 = 67% gate + stated fallback; either/or well-formed | ✓ |
| Quick-log PASS | median T4 ≤10 min for 15 rows ≈ 40 s/row | 600 s ÷ 15 = **40 s exactly** ✓ | ✓ |
| Retests | capture retest "n=6 subset, **same thresholds**"; import-file retest n=6 | **✗ literal reading impossible:** ≥10/12 (and ≥8/12) absolute counts cannot be met by 6 people | **MISMATCH (minor)** |

The main-pass thresholds are all derivable and internally consistent
(n is explicitly a gate, not a statistic — as required). The retest
scaling is not: "same thresholds" must be restated proportionally
(e.g. ≥5/6 completers, same time medians) or as time-thresholds-only.
→ Downgrade N2. (Relatedly, the reliability gate's "median of 10
timed captures" phrasing in §4 vs the pilot's median-of-36 is a
superseded shorthand — the detailed M3.5 spec governs; no action
beyond Stage-5 tidying.)

## 7. Strike / downgrade list

**No external citation is struck. There are no new S1/S2-class
strikes, no DEAD and no UNFETCHABLE claims in the r3 delta.**
All 10 brand-new URLs and both changed-wording re-fetches returned
HTTP 200 with content matching the r3 claims. The failures below are
internal planning-number/wording slips only.

### N1 — DOWNGRADE (arithmetic): iOS Tier-2 upper bound overstates by 1 wk
- **Where:** §4 intro ("gate +5–7 wks… runner 1 + extensions 3–4 +
  signing 1"), Tier-2 table iOS row, and the launch-relative
  "launch+18–20 wks".
- **Diff:** components sum to 5–6 wks (1+3+1=5, 1+4+1=6), so
  launch-relative should read ≈ launch+18–19 wks (13+5–6).
- **Action:** correct to gate+5–6 / launch+18–19, or add the missing
  component week explicitly. Conservative direction; no scope impact.

### N2 — DOWNGRADE (internal consistency): pilot retest thresholds don't scale to n=6
- **Where:** §4-M3.5 consequences (capture retest "n=6 subset, same
  thresholds"; import-file retest n=6 pass undefined for 6 people).
- **Diff:** main gates are absolute counts (≥10/12, ≥8/12); applied
  literally to n=6 they are unsatisfiable.
- **Action:** restate retest passes proportionally (e.g. ≥5/6
  completers) with time thresholds (medians) unchanged, before the
  pilot runbook is frozen.

### N3 — DOWNGRADE (wording): YouTube counts were fetchable in 07; keep removal, fix reason
- **Where:** Row 1 / Row 3 ("view count removed: UNFETCHABLE
  JS-shell per critic §2 row 10").
- **Diff:** 07 #2/#23 fetched both counts via raw-JSON `viewCount`
  (26,012; 231,570). "UNFETCHABLE" holds only for the critic's
  text-render method, not absolutely.
- **Action:** keep the counts removed (safe, non-load-bearing) but
  reword the justification to "removed — method-dependent render;
  see 07 #2/#23 raw-JSON values if ever needed".

### N4 — NOTE (no action required): M3.5 overlap not credited in cumulative
Calendar cumulative adds M3.5's full 2 wks after M3 despite the
"1 wk recruiting overlaps M3 tail" derivation note. Totals are
conservative by ≤1 wk. Credit the overlap or drop the parenthetical
at Stage 5.

## 8. Limitations

- Play download bands (D3) are as rendered on the fetch date and will
  drift; D3's band (1+) is the lowest possible band and matched both
  07 A1 and r3's fresh-fetch claim.
- D2's citation URL (answer 13315670) now redirects to answer
  16559646; verified at the effective URL. If Google renumbers again,
  cite the FGS policy summary text, not the ID.
- Reddit verification is archive-API only (D9–D14). Archive scores
  are snapshots (finalise ~36 h post-posting per Arctic docs, and
  03B already warns most r/JEE scores are 1–2); titles/selftext match
  exactly, which is what r3 quotes. Direct-permalink clickability
  from India egresses was not tested this pass (03 App. A evidence
  stands, unchanged).
- pub.dev volatile counts (D5's neighbours: fsrs_dart 306,
  screen_time_kit 26) were not re-fetched — r3 date-stamps them
  volatile and nothing load-bearing rests on their exact values.
- Calendar/Tier-2/pilot numbers are orchestrator-set estimates by
  r3's own labelling; this pass validated their arithmetic and
  derivability only, not their realism against any market benchmark
  (none exists in 01–05, as r3 states).

*End of delta validation. External delta: 19/19 VERIFIED (14 fetched
200 this pass + 5 traced to 07), 0 MISMATCH/DEAD/UNFETCHABLE.
Internal delta: 3 minor downgrades (N1 iOS +1 wk upper bound,
N2 n=6 retest scaling, N3 YouTube justification wording) + 1 note
(N4). No strikes. S1/S2/M1–M4 applications in r3 verified as correct.*
