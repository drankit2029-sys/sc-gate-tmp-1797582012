# 07 — Stage 3.5 Validation Audit (independent re-fetch)

**Subject:** `08-synthesis-draft.md` (Study Companion v2 feature-set synthesis draft)
**Validator role:** independent Stage 3.5 agent — re-fetched every load-bearing
citation live, stricter than sampling.
**Fetch session:** Dec 2026 (2026-12-09 UTC; several sites masthead 10 Dec 2026 IST).

## Coverage statement (exact)

- **Primary universe = 66 claim–URL checks, validated 66/66.**
  Definition: every *unique external URL string cited verbatim in the draft*
  (63 unique strings, 70 occurrences) **plus** the 3 CBSE PDFs named in-row by
  filename only in draft §1 row 5 ("Chemistry_/Biology_/Maths_SrSec_2025-26.pdf
  (same directory)") whose full URLs are in `02` Appendix A — 63 + 3 = 66.
  Rows are in draft order of first appearance; a repeated URL covering a
  distinct draft claim at a second location is noted in that row's evidence
  (e.g. Forest Play listing appears as #24 `…&hl=en_IN` and #44 without it).
- **Appendix tranche (section-only claims) = 11 claim–URL checks, validated 11/11.**
  These are load-bearing claims the draft cites *only* by report section
  (01§1.2/§4/§5/§6, 04§7, 05§3); their URLs were taken from those report
  sections per the task instruction and fetched the same way. They are counted
  separately so the primary total stays auditable.
- **Total checks attempted: 77/77. No URL was skipped.**
- Internal cross-references to report sections (e.g. "03§1.3", "04§7") whose
  claim+URL already appears elsewhere in the draft are traced to that primary
  row rather than double-counted. Pure synthesis judgements (milestone sizing,
  scope calls labelled as judgement in the draft) are not external citations
  and are out of scope for live re-fetch.
- **VM tier-3 note:** `ssh kinetix3d` was tested and worked (example.com → 200),
  but **no URL required it** — every laptop fetch returned a response. Recorded
  below as method `curl-laptop` unless noted. This is smaller than the draft's
  own Stage-1 experience (Reddit etc., draft R1, out of scope here: those are
  *absence* claims about failing fetches, not cited URLs).

## Method

- `curl -sL -A "<Chrome UA>" --max-time 35` per URL, 0.6 s sleep between
  requests, recording HTTP code, content-type, effective URL and size.
- HTML stripped to text and keyword/quote-checked against the specific draft
  claim. PDFs via `pdftotext -layout`; the two scanned-image NTA notices
  (#52, #53, pdftotext → 1–2 bytes) were rendered with `pdftoppm` and read
  visually. YouTube (#2, #23) checked in raw HTML JSON (`viewCount`, meta
  description). Apple Developer docs (#18, #19, #42) are JS shells in HTML
  (200, title only) — verified via Apple's official JSON endpoint
  (`/tutorials/data/documentation/…​.json`, curl 200) whose text is quoted.
- Play Store figures are the bands/details visible in the fetched listing on
  the fetch date (bands drift over time; see Limitations).
- Recomputations performed live: ExamSide 2026 sums (#65, #66), CBSE chapter
  counts (#31–#34), NMC/JEE unit counts (#48, #49) — methods in notes below.
- PW pricing (#61) was attempted by **both** curl and `webfetch`; neither
  render contains batch prices (see strike S1).

## Summary counts (reconciles to tables below)

| Universe | VERIFIED | MISMATCH | DEAD | UNFETCHABLE | Total |
|---|---|---|---|---|---|
| Primary (#1–#66) | 64 | 2 | 0 | 0 | 66 |
| Appendix section-only (A1–A11) | 11 | 0 | 0 | 0 | 11 |
| **Total** | **75** | **2** | **0** | **0** | **77** |

All 77 URLs returned **HTTP 200** on first laptop attempt (redirects followed:
Freedom #55 pricing→/premium is the only URL change of path). Zero DEAD and
zero UNFETCHABLE is the fetched result, not an assumption.

---

## Primary table (#1–#66, draft order)

Method codes: `curl` = curl-laptop 200 unless noted. Sizes are downloaded bytes.

| # | Claim (short, draft location) | URL | Status | Evidence note / code |
|---|---|---|---|---|
| 1 | §1 row1 + §2 A1: ALLEN A/R/W/S/T mistake labelling, recoverable-marks bucket | https://news.allen.in/jee-2027-tips-to-improve-your-mock-test-score/ | VERIFIED | curl 200, 134,130 B. "label each one with a single letter: A for Approach (studied the topic, couldn't start the problem), R for Retention (forgot a known formula), W for Weak Subject…, S for Silly Mistake…, T for Time Management"; "largest bucket of recoverable marks". Also blank-page re-attempt drill (feeds A5). |
| 2 | §1 row1: YouTube "still repeating the same mistakes", 26,000 views | https://www.youtube.com/watch?v=SLBF--zbBOo | VERIFIED | curl 200, raw-JSON check. Meta description: "still repeating the same mistakes in mock tests"; title "How to Make a Mistake Copy for NEET…"; `"viewCount":"26,012 views"` (≈ draft's rounded 26,000). |
| 3 | §1 row1/Conflict 1: Mistake Notebook standalone scale 100+ | https://play.google.com/store/apps/details?id=com.wallex.yanlisdefterim&hl=en_IN | VERIFIED | curl 200. Listing shows "100+ Downloads"; "Mistake Notebook: JEE & NEET". |
| 4 | §1 row1/Conflict 1: ALLEN app 1Cr+; "Improvement Booklets built from your mistakes" | https://play.google.com/store/apps/details?id=digital.allen.study&hl=en_IN | VERIFIED | curl 200. "1Cr+ Downloads"; verbatim bullet "Improvement Booklets built from your mistakes". Same page also lists "1 lakh+ chapter-wise PYQ" (supports §2 rejected-table ALLEN PYQ line). |
| 5 | §1 row1: desktop has no `camera` impl (platforms Android/iOS/web) | https://pub.dev/packages/camera | VERIFIED | curl 200, 29,170 B. Platform line: "Android iOS web" (no desktop); "A Flutter plugin for controlling the camera." |
| 6 | §1 row1: `image_picker` desktop = import only by default (camera not supported w/o custom delegate) | https://pub.dev/packages/image_picker | VERIFIED | curl 200. Platforms incl. desktop for picking, but README: "By default, ImageSource.camera is not supported, since unlike on Android and iOS there is no system-provided UI for taking photos. However, the desktop implementations allow delegating to a camera handler by setting a cameraDelegate…" — exactly the draft's import-first/custom-native position. |
| 7 | §1 row1/§1d: `image_cropper` rectangular crop; no desktop platform listed | https://pub.dev/packages/image_cropper | VERIFIED | curl 200. Platforms "Android iOS web"; "CropStyle.rectangle" is the default crop style (§4 shorthand "rectangular-only" should be reworded — minor note M1 below; no perspective-warp feature found). |
| 8 | §1 row1/§1d: `image` is pure-Dart processing, works everywhere incl. desktop/web | https://pub.dev/packages/image | VERIFIED | curl 200. "It's written in pure Dart with no native dependencies, so it works everywhere Dart does… and the web." Platforms list all six. |
| 9 | §1 row2/§1a: FSRS-6 = 21 params, trainable decay `w20`; FSRS-5 = 19; FSRS-7 = 34, dual stability, iterative | https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm | VERIFIED | curl 200. FSRS-6 default-params array has 21 values; "The forgetting curve's decay is trainable: R(t,S) = (…)^{-w20}"; FSRS-5 "This version uses 19 parameters"; "FSRS-7 uses 34 parameters in total… two values: long-term stability (S_long) and short-term…"; FSRS-7 intervals "calculated iteratively". |
| 10 | §1 row2/§1a: py-fsrs defaults = FSRS-6 weights; scheduler + optional optimizer | https://github.com/open-spaced-repetition/py-fsrs | VERIFIED | curl 200. README defaults are the identical 21-value FSRS-6 array (0.212, 1.2931, …, 0.1542) with `desired_retention = 0.9`; TOC includes "Optimizer (optional)". |
| 11 | §1a: official Dart `fsrs` 2.0.1, ~17 mo stale, defaults differ from wiki/py-fsrs | https://pub.dev/packages/fsrs | VERIFIED | curl 200. "fsrs 2.0.1 … Published 17 months ago"; its defaults start [0.2172, 1.1771, 3.2602, 16.1507…] ≠ wiki/py-fsrs [0.212, 1.2931, 2.3065, 8.2956…]. |
| 12 | §1a: `fsrs_dart` 0.3.0, Rust FFI, no web, 306 downloads | https://pub.dev/packages/fsrs_dart | VERIFIED | curl 200. "fsrs_dart 0.3.0 … 306 downloads"; "powered by the official Rust fsrs-rs engine via FFI"; platform list "Android iOS Linux macOS Windows" — web absent. Metadata now reads "FSRS-7 and FSRS-6" (still supports §1a's FSRS-6 point). |
| 13 | §1a: Anki manual — FSRS vs SM-2/default, desired-retention control (not weight tweaking) | https://docs.ankiweb.net/faqs/what-spaced-repetition-algorithm.md | VERIFIED | curl 200 text/markdown. Contrasts FSRS with "Anki's default algorithm"; "all you need to do is choose an appropriate value of desired retention… users can target a specific value of retention". (Page does not itself state an FSRS version number — the draft does not claim it does; see minor note M2.) |
| 14 | §1 row2: AnkiMobile advertises FSRS (US store) | https://apps.apple.com/us/app/ankimobile-flashcards/id373493387 | VERIFIED | curl 200. "The same SM-2 and FSRS scheduling as desktop Anki"; US price $24.99 shown on same page. |
| 15 | §1 row3: Android usage-stats detection via `UsageStatsManager` (needs PACKAGE_USAGE_STATS) | https://developer.android.com/reference/android/app/usage/UsageStatsManager | VERIFIED | curl 200. API ref present; "The caller must have Manifest.permission.PACKAGE_USAGE_STATS to query…". |
| 16 | §1 row3 (+§1d, M7a echoes): Play FGS requirement cited as "Play-declared (type+demo video+justification)" via this URL | https://support.google.com/googleplay/android-developer/answer/16558241 | **MISMATCH** | curl 200, but citation misattributed. This page's declaration+demo-video requirement is for **AccessibilityService**: "Provide a clear Play Console declaration and demo video if using AccessibilityService API." No FGS demo-video requirement found on this page (full-text search: no FGS declaration/video section). The FGS type/justification half is verified by #17; the FGS demo-video half lives in 04§3.1 via answers 13392821/13315670, which the draft row does not cite. → Strike S2. |
| 17 | §1 row3: Android 14+ FGS types required; `specialUse` + justification property | https://developer.android.com/about/versions/14/changes/fgs-types-required | VERIFIED | curl 200. Heading "Foreground service types are required"; lists `specialUse`; shows `<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE">` with text "to let the reviewer see why you need to use the specialUse [type]". |
| 18 | §1 row3: iOS FamilyControls framework exists (authorization, entitlement-gated) | https://developer.apple.com/documentation/familycontrols | VERIFIED | HTML curl 200 (JS shell, 18,280 B) + official JSON endpoint curl 200. "Authorize your app to provide parental controls… You must add the Family Controls capability to your app before you call [AuthorizationCenter]… Before submitting your app to the App Store, you must [request the entitlement]". |
| 19 | §1 row3/§1d: distribution entitlement requested by Account Holder before submission; Apple reviews the app | https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement | VERIFIED | HTML curl 200 (JS shell) + JSON endpoint curl 200. "Before you distribute an app that uses Family Controls, your Apple Developer Account Holder must request permission to use the entitlement… Apple reviews your app, and if it's approved, adds the entitlement to your developer account". No SLA stated (supports draft "timeline unknown"). |
| 20 | §1 row3: `screen_time_kit` 26 downloads; hand-built extension still required on iOS | https://pub.dev/packages/screen_time_kit | VERIFIED | curl 200. "26 downloads"; wraps "iOS FamilyControls / DeviceActivity / ManagedSettings"; README: "Requires a separate DeviceActivityReportExtension target", "add a Device Activity Report Extension" in Xcode. |
| 21 | §1 row3: desktop cannot force foreground (Win32 restriction) | https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setforegroundwindow | VERIFIED | curl 200. Remarks: "The system restricts which processes can set the foreground window… An application cannot force a window to the foreground while the user is working with another window. Instead, Windows flashes the taskbar button…". |
| 22 | §1 row3/row8/§1d: web storage eviction — Safari 7-day script-data deletion; all-or-nothing per origin | https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria | VERIFIED | curl 200. "If an origin has no user interaction… in the last seven days of browser use, its data created from script will be deleted"; "criteria… apply to an entire origin"; "all of its data, not parts of it, is deleted at the same time". |
| 23 | §1 row3: 231K-view phone-addiction/JEE video (demand pattern only) | https://www.youtube.com/watch?v=9KKlylagdmo | VERIFIED | curl 200, raw-JSON check. Title "Phone Addiction during JEE preparation - ULTIMATE SOLUTION!"; `"viewCount":"231,570 views"` (≈ draft's 231K). |
| 24 | §1 row3/§3: Forest — allowlist blocker, NEET/JEE exam positioning, scaled (5Cr+) | https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN | VERIFIED | curl 200. "5Cr+ Downloads"; "Crack UPSC, JEE & NEET with the ultimate Pomodoro study timer…"; "Personalized Allowlist (App Blocker): Lock distracting apps and social media while keeping essential study apps accessible…". |
| 25 | §1 row3: StudyLock earn-back mechanic, 5K+ | https://play.google.com/store/apps/details?id=com.sophossoft.studylock&hl=en_IN | VERIFIED | curl 200. "5K+ Downloads"; "lock distracting apps and earn screen time through focused study sessions… Earn screen time for every minute of focused work". |
| 26 | §1 row4/§1c: NEET 2025 — 180 compulsory questions, +4/−1/0, OMR (pen-&-paper pattern) | https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2025/02/2025020754.pdf | VERIFIED | curl 200 application/pdf, 7,319,951 B; pdftotext. "The question paper will consist of 180 compulsory questions which must be attempted… in 180 minutes"; marking "Four marks (+4)… minus one mark (-1)… Unanswered: No mark (0)"; multi-correct/dropped rule present (+4 to those who marked a correct option); OMR display/challenge chapter present. |
| 27 | §1 row4/§1c: NEET 2026 — same 180Q/720, +4/−1/0, pen-&-paper | https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/02/202602231394640855.pdf | VERIFIED | curl 200 application/pdf, 10,420,086 B. Pattern table Physics 45/180 + Chemistry 45/180 + Biology 90/360 (= 180Q/720); identical +4/−1/0 and dropped/multi-correct clauses; OMR chapters present. |
| 28 | §1 row4/§1c: JEE (Main) 2025 — 75Q/300, Section B integer via on-screen virtual keypad, +4/−1 both sections | https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2024/10/2024102824.pdf | VERIFIED | curl 200 application/pdf, 5,208,139 B. Subject table totals "75 … 300" (20+5 per subject); "There will be negative marking for incorrect answer in Section A and Section B"; "enter the correct integer value… using the mouse and the on-screen virtual numeric keypad"; numerical marking −1 shown. |
| 29 | §1 row4/§1c: JEE (Main) 2027 — same pattern | https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/202610241890224107.pdf | VERIFIED | curl 200 application/pdf, 6,576,588 B. Bulletin tithed JEE (Main) 2027; identical subject table (75/300), negative-in-both-sections sentence, virtual-keypad sentence and −1 numerical scheme as #28. |
| 30 | §1 row4: EvalBee teacher OMR scanner/grader at scaled end, 5L+ | https://play.google.com/store/apps/details?id=com.ekodroid.omrevaluator&hl=en_IN | VERIFIED | curl 200. "5L+ Downloads"; "EvalBee application is designed to help teachers for creating OMR sheet based multiple choice exams…"; "designed for teachers, schools, colleges, coaching institutes". |
| 31 | §1 row5/§1b: CBSE Physics 2025–26 chapters (count feeds 28 of the 106 seed) | https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Physics_SrSec_2025-26.pdf | VERIFIED | curl 200 application/pdf, 370,951 B. "PHYSICS Subject Code – 042 Class XI-XII (2025-26)"; course-structure entries Chapter-1…Chapter-14 for Class XI and Chapter-1…Chapter-14 for Class XII (counted live: 14+14 = 28 subject-chapters, matching draft/02§3.2). |
| 32 | §1 row5/§1b: CBSE Chemistry 2025–26 units (feeds 19 of 106; +1 practical tag) | https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Chemistry_SrSec_2025-26.pdf | VERIFIED | curl 200 application/pdf, 681,640 B. Class XI "Unit 1: Some Basic Concepts of Chemistry … Unit 9: Hydrocarbons" (9), Class XII "Unit 1: Solutions … Unit 10: Biomolecules" (10) = 19, counted live. Separate Practical syllabus section present (supports "appears in CBSE only under Practicals" framing in §1b; the Unit-20 exam tag itself is in #48). Full URL from `02` App. A — draft names the file in-row. |
| 33 | §1 row5/§1b: CBSE Biology 2025–26 chapters (feeds 32 of 106; Bot/Zoo tag not split lists) | https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Biology_SrSec_2025-26.pdf | VERIFIED | curl 200 application/pdf, 321,132 B. Single "BIOLOGY" sequence: Chapter-1 The Living World … Class XI Ch.1–19 and Class XII Ch.1–13 counted live (= 32); no Botany/Zoology split lists in the document. |
| 34 | §1 row5/§1b: CBSE Maths 2025–26 topics (feeds 27 of 106) | https://cbseacademic.nic.in/web_material/CurriculumMain26/SrSec/Maths_SrSec_2025-26.pdf | VERIFIED | curl 200 application/pdf, 478,007 B. Topic lists counted live from the syllabus sections: Class XI 14 topics (Sets … Probability) and Class XII 13 topics (Relations & Functions … Probability) = 27, matching draft/02§3.2. |
| 35 | §1 row5: Aakash [BLOG] 80–97 chapter range for NEET (reconciliation evidence) | https://www.aakash.ac.in/blog/neet-syllabus-2027/ | VERIFIED | curl 200. "20 in Chemistry, and 10 in Biology, with each unit expanding into one or more chapters. Across the three subjects, this works out to somewhere between 80 and 97 individual chapters depending on how granularly a source counts them." |
| 36 | §1 row6: `file_picker` import path, all platforms | https://pub.dev/packages/file_picker | VERIFIED | curl 200. Platforms "Android iOS Linux macOS web Windows"; "allows you to use a native file explorer to pick single or multiple files, with extensions filtering support". |
| 37 | §1 row7: scheduled notifications per-platform limits (iOS 64 cap; Windows no repeating; Linux no scheduler; web no scheduled) | https://pub.dev/packages/flutter_local_notifications | VERIFIED | curl 200. "it will only keep the 64 notifications that were last set" (iOS pending limit); "Windows does not support repeating notifications, so periodicallyShow… will throw UnsupportedError"; Linux: "Scheduled/pending notifications is currently not supported due to the lack of a scheduler API"; Web: "Browsers don't support scheduled or repeating notifications". All four draft limits verbatim. |
| 38 | §1 row7: `workmanager` background scheduling (Android/iOS) | https://pub.dev/packages/workmanager | VERIFIED | curl 200. "allows you to schedule background work on Android and iOS"; web support noted as experimental via separate package (consistent with draft's web-negative position). |
| 39 | §1 row7: web has no scheduled local notifications (push needs active SW/server push) | https://developer.mozilla.org/en-US/docs/Web/API/Push_API | VERIFIED | curl 200. "receive messages pushed to them from a server… For an app to receive push messages, it has to have an active service worker… using PushManager.subscribe()". No local scheduling API described; supports draft's "fire only while tab/SW alive" honesty. |
| 40 | §1 row7: widgets via `home_widget` bridge = Android+iOS only | https://pub.dev/packages/home_widget | VERIFIED | curl 200. Platform list "Android iOS" only; "provide a common interface for creating HomeScreen Widgets for Android and iOS". (App-Group setup detail is in linked native docs, not the trimmed README excerpt fetched; platform claim itself is exact.) |
| 41 | §1 row7/§4: Android widgets = Glance (native) | https://developer.android.com/jetpack/androidx/releases/glance | VERIFIED | curl 200. Glance release page, "For AppWidgets support implementation androidx.glance:glance-appwidget…". |
| 42 | §1 row7/§4: iOS widgets = WidgetKit (native) | https://developer.apple.com/documentation/widgetkit | VERIFIED | HTML curl 200 (JS shell) + JSON endpoint curl 200. "Extend the reach of your app by creating widgets… On iPhone and iPad, people put widgets in Today View, on the Home Screen, and on the Lock Screen. On Mac, people put native Mac app widgets…" — native-framework claim exact. |
| 43 | §1 row8: AnkiWeb sync is the scaled norm (backup must substitute) | https://apps.ankiweb.net/ | VERIFIED | curl 200. "Synchronization — The free AnkiWeb synchronization service lets you sync your cards across devices." |
| 44 | §1 row8/§3: Forest Pro login-loss review, 279 helpful (entitlement churn) | https://play.google.com/store/apps/details?id=cc.forestapp | VERIFIED | curl 200 (same listing as #24, no `hl` param). Visible review: "I can't even log in and get all my stuff, despite having purchased the pro version ages ago. Not cool, guys. **279 people found this review helpful**". |
| 45 | §1 row8/§1d: Drift web backends (WASM/OPFS), informs chosen storage mode, persistence varies | https://drift.simonbinder.eu/platforms/web | VERIFIED | curl 200 (effective …/web/). "Using modern browser APIs such as WebAssembly and the Origin-Private File System API, you can use drift databases for the web…"; "Drift informs you about the chosen storage mode, so depending on how critical persistence is to your app, you can instruct users to download a native app or use a different browser…". |
| 46 | §1 row8/§1d: web must call `persist()`/`persisted()`; grant may be refused | https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/persist | VERIFIED | curl 200. "returns a Promise that resolves to true if permission is granted and bucket mode is persistent, and false otherwise. The browser may or may not honor the request, depending on browser-specific rules." |
| 47 | §1 row8: Android SAF persistable URI survives reboot (`takePersistableUriPermission`) | https://developer.android.com/training/data-storage/shared/documents-files | VERIFIED | curl 200. "Persist permissions" section: default grant "lasts until the user's device restarts"; code uses `contentResolver.takePersistableUriPermission(uri, takeFlags)`; caution that moved/deleted documents lose access (matches draft's durable-native framing). |
| 48 | §1b: NEET (NMC) units — Physics 1–20, Chemistry 1–20 (incl. Unit 20 Practical Chemistry), Biology 1–10 = 50 units | https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/01/202601081066816297.pdf | VERIFIED | curl 200 application/pdf, 873,171 B. NMC NEET(UG) syllabus annexure; UNIT headings counted by subject section: Physics UNIT 1–20, Chemistry UNIT 1–20 with "UNIT 20: PRINCIPLES RELATED TO PRACTICAL CHEMISTRY", Biology UNIT 1–10 (unit numbers 1–10 occur 3×, 11+ 2×, as expected). |
| 49 | §1b: JEE 2027 units — Paper-1 Physics 20 + Chemistry 20 + Maths 14 = 54; Paper-2A/2B repeat Maths (de-duplicated) | https://cdnbbsr.s3waas.gov.in/s3f8e59f4b2fe7c5705bf878bbd494ccdf/uploads/2026/10/20261024683680768.pdf | VERIFIED | curl 200 application/pdf, 1,233,123 B. "Syllabus for JEE (Main) - 2027… Paper 1… MATHEMATICS UNIT 1…" then Physics/Chemistry 1–20 sections; separate "Syllabus for JEE (Main) Paper 2A (B.Arch.) - Mathematics…" and "Paper 2B (B.Planning) - Mathematics…" repeat Part-I Maths units — de-dup claim supported. |
| 50 | §2 A1: Aakash PYQ error-log taxonomy (concept/formula-or-reaction/NCERT-fact/calculation/misread/time) | https://www.aakash.ac.in/blog/neet-previous-year-question-paper-analysis-trends-repeated-concepts-difficulty/ | VERIFIED | curl 200. "Maintain a PYQ Error Log… classify the mistake. Concept not understood / Formula or reaction forgotten / NCERT fact missed / Calculation error / Misread question / Time-management issue" — all six draft buckets verbatim. |
| 51 | §2 A3/R10: topper-strategy evidence is headline-level (Google News RSS), bodies THIN | https://news.google.com/rss/search?q=NEET+topper+strategy+mock+test+revision+NCERT+interview&hl=en-IN&gl=IN&ceid=IN:en | VERIFIED | curl 200 application/xml, 70,315 B. Feed contains 53 items incl. "NEET 2026 Topper Interview AIR 1…", "Mock Test Strategy and Daily Routine", "NCERT Books and Mock Tests Are Keys To Success" headlines. Verifies the *headline-level* claim exactly as scoped (draft already labels body detail THIN — do not upgrade). |
| 52 | §2 A4: NEET-2026 re-exam 21 Jun 2026; window extended 195 min, 2:00–5:15 PM incl. formalities | https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/06/202606121235115637.pdf | VERIFIED | curl 200 application/pdf, 539,469 B, scanned image (pdftotext empty) — read rendered page image. NTA Public Notice 12 June 2026: exam "scheduled to be held on 21 June 2026"; "the examination window has been extended to 195 minutes and will be from 2:00 PM to 5:15 PM. This includes the time required for mandatory examination formalities…". |
| 53 | §2 A4: re-exam notice (21 Jun 2026, Pen & Paper, 2:00–5:15 incl. formalities) | https://cdnbbsr.s3waas.gov.in/s37bc1ec1d9c3426357e69acd5bf320061/uploads/2026/05/20260515960654684.pdf | VERIFIED | curl 200 application/pdf, 845,362 B, scanned image — read rendered pages. NTA Public Notice 15 May 2026: "conduct the re-examination of NEET (UG)- 2026… on 21 June 2026 (Sunday). The duration… will be from 02:00 PM to 05:15 PM (IST) including time for examination formalities"; "Pen & Paper Mode (Offline) in 13 languages". |
| 54 | §3: one-sec headlines "doesn't sell or analyze your data" / essentials free (privacy-as-brand, waiver precedent via 05) | https://one-sec.app/ | VERIFIED | curl 200. "Your data is private. Unlike other apps, we don't sell or analyze your data… Essentials are free." (Waiver/"mail us" wording itself is in 05§3's FAQ quote from one-sec.app/faq — not on this homepage; homepage supports the privacy-headline claim as cited.) |
| 55 | §3: Freedom free tier (sync/block, unlimited devices) + Premium adds scheduling/locked mode/2h+ sessions | https://freedom.to/pricing | VERIFIED | curl 200; effective URL redirects to /freedom.to/premium (same pricing page). Free $0: "Block Apps, Websites, or the entire Internet… Sync sessions - multiple devices… Unlimited Devices"; Premium $8.99/mo (or $3.33/mo yearly, Forever $99.50) "Everything in Free, plus: Scheduling… Locked Mode – prevents quitting… Unlimited Sessions – 2+ hours…". |
| 56 | §3: Play service fee 15% at indie scale (India) | https://support.google.com/googleplay/android-developer/answer/112622 | VERIFIED | curl 200. Current page structure: new AU/EEA/JP/UK/US tiers, but "For all remaining markets until the announced updated service fees are rolled out globally: Developers enrolled in the 15% service fee tier — 15% for the first $1M (USD) revenue… each year" — India sits in remaining markets; also "99% are eligible for a fee of 15% or less". Draft's indie-scale 15% conclusion holds (page no longer has a separate "India table" heading; see minor note M3). |
| 57 | §3: Apple Small Business commission 15% | https://developer.apple.com/app-store/small-business-program/ | VERIFIED | curl 200. "It features a reduced commission rate of 15% on paid apps and Apple In-App Purchases". |
| 58 | §3: annual target-API treadmill (release-gate cost) | https://developer.android.com/google/play/requirements/target-sdk | VERIFIED | curl 200. "Starting August 31 2026: New apps and app updates must target Android 16 (API level 36) or higher to be submitted to Google Play…" — dated annual-style requirement present. |
| 59 | §3: alternative-billing compliance path exists for India (judged not worth it at indie volume per 05§4) | https://support.google.com/googleplay/android-developer/answer/13306652 | VERIFIED | curl 200. "offer an alternative billing system alongside Google Play's for their mobile and tablet users in India… the Google Play service fee will be reduced by 4%". Existence claim exact; the "not worth it" half is a 05 judgement, not a page claim. |
| 60 | §3: Testbook Pass ₹799/year anchor ("below Testbook ₹799/year") | https://testbook.com/pass | VERIFIED | curl 200. "Testbook Pass Valid for 365 days… 33% OFF ₹1199 ₹799 To Pay ₹799… Buy Yearly Testbook Pass Now". |
| 61 | §3: "PW promo batches ₹999+" as price anchor, cited to PW NEET landing page | https://www.pw.live/neet | **MISMATCH** | curl 200 (800,219 B) **and** webfetch 200 text render — neither contains any batch price. The only "999" strings are `"strikePrice":"999"` for PYQs/Mindmap add-on modules in page data and a free-kit `"totalStrikePrice":"1597","totalPrice":"0!"`. Batches are listed by name with Enroll links and no prices. Batch pages from 05's appendix (Arjuna NEET 2027, NEET 360, Yakeen 2.0) also fetched 200 by curl (+ webfetch for Arjuna) with no rendered price strings. → Strike S1: downgrade to UNVERIFIED at cited URL. |
| 62 | §3: AnkiMobile India price ₹2,499 (ceiling anchor) | https://apps.apple.com/in/app/ankimobile-flashcards/id373493387 | VERIFIED | curl 200 (IN storefront). Price line shows "₹ 2,499"; description again states FSRS scheduling as desktop. |
| 63 | R3: no NEET-2027 bulletin on NTA site at access; latest bulletin shown is 2026 | https://neet.nta.nic.in/ | VERIFIED | curl 200. Homepage lists "Information Bulletin for NEET(UG)-2026", "Score Card for NEET (UG) – 2026", archive "NEET(UG)-2025"; no 2027 bulletin visible on the fetched homepage. Scope note: homepage-level evidence (site-wide absence is the draft's access-time claim, consistent with what the homepage shows). |
| 64 | R3/Conflict 3: Aakash blog asserts NEET 2027 moves to CBT (contested vs headlines) | https://www.aakash.ac.in/blog/neet-2027-cbt-mode/ | VERIFIED | curl 200. "Yes. NEET UG is set to move from the pen-and-paper format to a Computer-Based Test (CBT) from 2027." Verifies the *blog-assertion* side of the conflict exactly as the draft frames it (not as official fact). |
| 65 | R5: ExamSide NEET "2026" sums = 2×180 (inferred aggregation; re-summed in this pass) | https://questions.examside.com/past-years/medical/neet | VERIFIED | curl 200. Live re-sum: 95 chapter entries tagged "2026 N questions" sum to **360** (= 2×180), e.g. "Mechanics Units & Measurement 2026 5 questions 5.56%"; percentages use per-subject two-sitting denominators. Inference in 02§4.2/App.B.3 reproduced exactly. |
| 66 | R5: ExamSide JEE "2026" sums = 19×25 per subject (inferred) | https://questions.examside.com/past-years/jee-main | VERIFIED | curl 200; effective URL …/past-years/jee/jee-main. Live re-sum: 95 entries tagged 2026 sum to **1,425** = 3 subjects × 475 (= 19×25 per subject), e.g. "Mechanics Units & Measurements 2026 33 questions 6.95%" (33/475). Inference reproduced exactly. |

---

## Appendix — section-only claims traced to report-section URLs (A1–A11)

Draft cites these only as e.g. "01§5", "05§3", "04§7". URLs below are from
those report sections. Same fetch method (curl-laptop, all 200).

| # | Claim (draft location → report §) | URL (from report §) | Status | Evidence note / code |
|---|---|---|---|---|
| A1 | Conflict 1: MistakeVault standalone = 1+ download (01§5) | https://play.google.com/store/apps/details?id=com.mony.mistakevault&hl=en_IN | VERIFIED | curl 200. Listing shows "1+ Downloads". |
| A2 | §1 row6: jeemate NEET formulas graveyard 100+ (01§6) | https://play.google.com/store/apps/details?id=com.jeemate.neetformulas&hl=en_IN | VERIFIED | curl 200. "100+ Downloads"; chapter-wise formula sheets Pitch. |
| A3 | §1 row6: jeemate JEE formulas graveyard 100+ (01§6) | https://play.google.com/store/apps/details?id=com.jeemate.jeeformulas&hl=en_IN | VERIFIED | curl 200. "100+ Downloads". |
| A4 | §1 row4: OMR Master student bubble practice 5K+ (01§4) | https://play.google.com/store/apps/details?id=in.rankguard.mcqmarker&hl=en_IN | VERIFIED | curl 200. "5K+ Downloads". |
| A5 | §1 row4/§2: OMR Sheet Practice & Battle 1L+ social variant (01§4) | https://play.google.com/store/apps/details?id=com.famesun.omr&hl=en_IN | VERIFIED | curl 200. "1L+ Downloads". |
| A6 | Conflict 2 + §3: Quizlet scaled (5Cr+) and 952-helpful paywall revolt (01§1.2, 05§3) | https://play.google.com/store/apps/details?id=com.quizlet.quizletandroid&hl=en_IN | VERIFIED | curl 200. "5Cr+ Downloads". Visible review ends "…pay a dumb subscription, just to get good grades?… **952 people found this review helpful**", followed by the "Paid for subscription yet all premium features are unavailable…" review — both 05§3 quotes present in fetched page. |
| A7 | Conflict 2: AnkiDroid 1Cr+ scaled SR market (01§1.2) | https://play.google.com/store/apps/details?id=com.ichi2.anki&hl=en_IN | VERIFIED | curl 200. "1Cr+ Downloads". |
| A8 | §3 rejected models: Embibe ₹799/month subscription revolt (05§1a/§3) | https://play.google.com/store/apps/details?id=com.embibe.student&hl=en_IN | VERIFIED | curl 200. Developer reply (13 July 2026) in fetched reviews: "EMBIBE now offers 6 apps and unlimited learning for ₹799/month"; the coin-unlock complaint review is also visible. (₹799/month is a developer-stated price, as 05 states — not a vendor pricing page.) |
| A9 | §3: Testbook 85-helpful promo-intrusion complaint (05§3) | https://play.google.com/store/apps/details?id=com.testbook.tbapp&hl=en_IN | VERIFIED | curl 200. Visible review: "when you open the app, here comes the promotional banner… two and three promotional ads for their own course… This app is all about marketing. **85 people found this review helpful**". |
| A10 | §3: Unacademy in-class ads complaint (05§3) | https://play.google.com/store/apps/details?id=com.unacademyapp&hl=en_IN | VERIFIED | curl 200. Visible review (9 October 2026 thread): "It also contains many ads during live classes." (Draft cites no helpful-count for this one; none needed.) |
| A11 | §1a: 21-param FSRS-6 Anki-preset ecosystem evidence behind 04§7 (round-trip vs Anki 26.9.3) | https://github.com/open-spaced-repetition/awesome-fsrs | VERIFIED | curl 200. StudyDaily entry: "built around FSRS-6… A published round-trip test moves a deck built with Anki 26.9.3 into StudyDaily and back… Uses the official Dart package fsrs with the 21 FSRS-6 parameters… Imported Anki presets keep their desired retention, learning steps and FSRS parameters." Supports 04§7's paraphrase; note the Anki-docs page (#13) itself does not state a version (minor note M2). |

---

## Strike / downgrade list (for synthesis revision)

Only MISMATCH rows require action. There are **no DEAD and no UNFETCHABLE**
claims to strike.

### S1 — STRIKE the PW price anchor at the cited URL; downgrade claim to UNVERIFIED
- **Claim as written (draft §3, premium-line paragraph):** "Price anchor ₹499–₹999
  derived in 05§5: below Testbook ₹799/year (https://testbook.com/pass) and
  **PW promo batches ₹999+ (https://www.pw.live/neet)**…"
- **Diff:** Fetched pw.live/neet (curl 200 + webfetch 200) lists paid batches by
  name with **no prices at all**; the only ₹999 strings are add-on module
  strike prices. 05's own batch-page URLs also render no prices via curl/webfetch.
- **Action:** Remove "(https://www.pw.live/neet)" as evidence for "₹999+". Mark
  the PW-price sub-claim **UNVERIFIED** in the revision. The ₹499–₹999 range may
  still be argued from the verified anchors (#60 Testbook ₹799/365 days, #62
  AnkiMobile ₹2,499 ceiling), but it must be labelled THIN/untested for the PW
  leg — the current derivation overstates its evidence.

### S2 — STRIKE the demo-video attribution to answer 16558241; replace citation (underlying requirement stands via other sources)
- **Claim as written (draft §1 row 3 platform scoping; echoed §1d and M7a):**
  Android blocker is "Play-declared (**type+demo video+justification**)"
  citing https://support.google.com/googleplay/android-developer/answer/16558241
  (with UsageStatsManager and fgs-types-required).
- **Diff:** Page 16558241 requires a Play Console declaration + demo video for
  **AccessibilityService** ("Provide a clear Play Console declaration and demo
  video if using AccessibilityService API"), not for foreground services. FGS
  *type* + `specialUse` justification is verified at #17
  (PROPERTY_SPECIAL_USE_FGS_SUBTYPE "to let the reviewer see why…").
- **Action:** Do not cite 16558241 for the FGS demo-video requirement. Either
  cite the FGS declaration pages used in 04§3.1 (answers 13392821 / 13315670)
  or reword to "type+justification via #17; AccessibilityService route (rejected
  here) would additionally demand declaration+demo video per 16558241". The
  Android release-gate warning itself is **not** struck — only its citation.

### Minor wording downgrades (VERIFIED rows — fix phrasing, no claim struck)
- **M1 (#7, §4 table):** "`image_cropper` is rectangular-only" → reword to
  "no perspective-quad warp; default CropStyle.rectangle (circle/freeStyle
  options exist on some platforms)".
- **M2 (#9/#13, §1a):** "FSRS-6 … is what current Anki presets … use" is
  ecosystem-inferred (A11 round-trip + #10 py-fsrs defaults), not stated on the
  Anki manual page #13. Keep the draft's existing hedge for FSRS-7 and apply
  the same "ecosystem evidence" framing to the Anki-preset sentence.
- **M3 (#56):** "Play India table" — the current service-fee page has no
  India-specific heading; India falls under "all remaining markets … 15% for
  the first $1M". Conclusion unchanged; update the parenthetical.
- **M4 (#63):** "no 2027 bulletin existed" is homepage-verified in this pass
  (latest bulletin heading on neet.nta.nic.in is 2026). Keep the access-time
  framing; a site-wide crawl was not performed.

---

## Limitations of this audit

- Play Store download bands and visible "helpful" counts are as rendered on the
  fetch date and will drift; review texts quoted are those visible in the
  static listing HTML (top reviews), which matched every draft-cited review
  checked (Forest 279, Quizlet 952, Testbook 85, Embibe ₹799 reply).
- PW prices are loaded client-side; absence in curl/webfetch renders proves
  "not evidenced at the cited URL", not "PW batches never cost ₹999+" anywhere.
  S1 is framed accordingly (downgrade to UNVERIFIED, not "false everywhere").
- Apple Developer HTML is a JS shell; verification used Apple's official JSON
  documentation endpoint for the same pages (also curl 200), quoted above.
- Negative/absence claims in the draft that have no citable URL (e.g. "6 stages:
  no basis found", R1 Reddit fetch failures, R2 iOS-India share unknown) were
  **not** re-litigated as live citations; where the draft already labels them
  UNVERIFIED/THIN/absent, this audit leaves that labelling intact. #63 is the
  one absence claim backed by a fetched homepage and is scoped as M4.
- CBSE counts (#31–#34) count course-structure chapter/topic entries in the
  official PDFs (the draft's stated method in 02§3.2); they do not re-derive
  NCERT textbook pagination.

*End of Stage 3.5 audit. Primary 66/66 fetched (64 VERIFIED, 2 MISMATCH,
0 DEAD, 0 UNFETCHABLE) + appendix 11/11 VERIFIED = 77 checks. Revision must
action S1 and S2 above.*
