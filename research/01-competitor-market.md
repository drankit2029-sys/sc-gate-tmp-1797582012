# Competitor & Market Scan — Study Companion v2 (NEET/JEE, India)

**Date accessed:** 10 Dec 2026 (all sources below fetched live on this date unless a publication/update date is given)
**Product frame:** Flutter app (Android/iOS/desktop/web) for NEET/JEE aspirants in India. The provisional hypothesis — *offline-first, no accounts / no ads / no analytics* — is treated as challengeable, and is challenged in §7 with evidence.
**Evidence rule:** Published scale is quoted **only** where the cited live source states it, exactly as displayed (Play Store bands in Cr/L/M, or a dated claim in listing/wiki text). Anything not found is written as *not published/found*. Developer/store marketing claims are labelled **(marketing claim)** and kept distinct from evidenced facts (store banners, update dates, prices on an official pricing page).
**Pricing note:** A separate agent covers pricing depth; competitor price facts found here are kept, with currency and date.

---

## 0. Method and access failures (a finding in itself)

The built-in web-search tool returned **HTTP 402 on every query (once 429)** — before the pause and throughout. Search-engine fallbacks were also unusable: DuckDuckGo returned a bot challenge, Bing returned irrelevant foreign-forum results, Brave returned HTTP 429, Ecosia HTTP 403, Google returned only a "trouble accessing Google Search" page, Yahoo returned empty, Yandex returned a smart-captcha page, and Startpage returned an Anubis verification page. The scan therefore relied on **direct webfetch/curl of known official, Google Play, Apple App Store and iTunes Search API URLs**, plus Play Store *search-result pages* (which worked reliably and expose app IDs, ratings and, for the top hit, download bands).

Recorded access failures (each is a finding about how closed/blocked these vendors' public web presence is):

| Source | Failure |
|---|---|
| Built-in web search | HTTP 402 (rate/quota) on all queries |
| brave.com/search, ecosia.org/search, duckduckgo html, yandex, startpage, google.com/search, search.yahoo.com | 429 / 403 / bot-challenge / captcha / empty |
| quizlet.com/plus | HTTP 403 via webfetch; curl returns a "Captcha Challenge" page |
| apps.apple.com search & /in/app/quizlet… | HTTP 429 (workaround used: iTunes Search/Lookup API, itunes.apple.com/search — worked) |
| one-sec.com | DNS/transport failure — the working official domain is one-sec.app (linked from developer site riedel.wtf) |
| memorize.education | Transport error |
| khanacademy.org/about & homepage | "Client Challenge — JavaScript is disabled" interstitial |
| embibe.com/plans, embibe.com/subscription, embibe.com/blog/error-notebook/ | HTTP 404 |
| unacademy.com/goal/neet-ug | HTTP 500 |
| testbook.com/testbook-pass | HTTP 404 (the working pricing URL is testbook.com/pass) |
| docs.ankiweb.net/manual/scheduler.html | HTTP 404 |
| faqs.ankiweb.net (algorithm FAQ) | SSL handshake timeout, then webfetch timeout |
| PW, Vedantu, Testbook, Embibe, Unacademy pricing | Largely JS/API-rendered; only partial prices exist in static HTML/embedded JSON (see each entry). Absence of a clean public price list is itself consistent across all five Indian platforms. |

Sources that **did** work reliably: play.google.com (detail + search pages), apps.apple.com (individual US app pages, intermittently), itunes.apple.com Search/Lookup API, en.wikipedia.org REST summary API, apps.ankiweb.net, freedom.to/pricing, one-sec.app, forestapp.cc, pw.live / vedantu.com / testbook.com static HTML + embedded JSON.

---

## Executive takeaways

1. **The Indian incumbents are content-plus-tests businesses with apps as delivery channels, not study-tools businesses.** PW, Vedantu, Unacademy, ALLEN and Aakash all pitch live/recorded classes, educator brands, PYQs and test series first (Play descriptions, §2). A solo study-tool app is not competing with their content libraries; it competes for the *practice/revision layer* those libraries currently serve awkwardly.
2. **The offline/no-account/no-ads/no-analytics hypothesis is a niche, not the market norm — but it is a real, evidenced niche.** Every scaled competitor except Khan Academy monetises via accounts, ads and/or in-app purchases and sells analytics (§7). At the same time, several tiny 2026 entrants pitch exactly the hypothesis — no account, no ads, on-device only (Mistake Notebook, MistakeVault, jeemate formula apps, StudyDaily FSRS) — and all of them have ≤100–5,000 downloads. The hypothesis is differentiable; it is not yet proven demand.
3. **FSRS is no longer an Anki exclusive.** Desktop Anki/iOS AnkiMobile ship SM-2+FSRS (App Store text). iTunes India search in Dec 2026 also surfaced explicit FSRS clones/marketing ("Repeto uses proven spaced repetition (FSRS)", "StudyDaily … FSRS-6 … No account needed"). FSRS alone will not differentiate in 2027.
4. **Digital OMR splits into two markets:** teacher/institute *scanning* (EvalBee, 5L+ downloads — the scaled end) and student *bubble practice without paper* (OMR Master 5K+, OMR Sheet: Practice & Battle 1L+) — the student end is thin and unsettled.
5. **Standalone mistake-log and formula apps are graveyards *so far*:** the best-documented standalone mistake notebooks show 100+ and 1+ Play downloads; standalone NEET/JEE formula apps show 100+ each. The scaled mistake-tracking feature lives *inside* coaching apps (ALLEN: "Improvement Booklets built from your mistakes", 1Cr+ downloads).
6. **Focus apps can block other apps, and the scaled ones prove multi-device + scheduled/locked modes are the paid tier** (Freedom pricing page; Forest allowlist; one sec interruptions + blocking). Any study app bundling focus must match "block distracting apps / schedule" at minimum, not just a timer.
7. **Dormancy is visible in the stores:** Toppr's Answr app (50L+) was last updated 14 Dec 2023; BYJU'S — The Learning App (10Cr+) on 11 Jun 2024; the Toppr-developed Aakash app (1Cr+) on 30 Dec 2023, coexisting with a newer Aakash app (5L+, updated Aug 2026). Legacy scale ≠ current products (§8c).

---

## 1. Spaced repetition

### 1.1 Summary table

| Product | Target user (stated) | Core features (evidenced) | Pricing (Dec 2026) | Platforms | Published scale (as displayed) |
|---|---|---|---|---|---|
| Anki desktop + AnkiWeb | Self-directed learners, med students (wiki) | Decks/notes→cards, cloze, media/MathJax, statistics, add-ons, shared decks, free sync | Desktop **free**; AnkiWeb sync **free** (apps.ankiweb.net) | Windows/macOS/Linux desktop; AnkiWeb web | AnkiMobile listing: "**more than 15 million learners worldwide**" **(marketing claim)** (apps.apple.com) |
| AnkiMobile (iOS) | iPhone/iPad companion users | Same SM-2 **and FSRS** scheduling as desktop, offline study, 100k+ cards, stats, Pencil support | **₹2,499 (India) / $24.99 (US), one-time, no subscription** — iTunes Lookup API country=in/us, Dec 2026 | iOS/iPadOS | As above (marketing claim) |
| AnkiDroid (Android) | Android companion users | Anki-compatible + sync, premade decks, TTS, stats, widgets, open source | **Free** (Play listing; donations) | Android | **1Cr+ downloads** (Play IN listing, Dec 2026) |
| Quizlet | K-12 / higher-ed; Play IN text explicitly pitches JEE/NEET/CBSE/ICSE/IELTS | Flashcards, quizzes, mock tests, notes→study guides (AI), progress tracking, shared sets | Free tier **with ads**; Quizlet Plus via IAP — **exact INR price not published/found in accessible listing text** (quizlet.com/plus captcha-walled; Play shows "Contains ads / In-app purchases") | Web, iOS, Android | **5Cr+ downloads** (Play IN). Play/iTunes text: "**300+ million students worldwide**" **(marketing claim)**. Wikipedia (dated): ">60 million monthly active users … as of 2021" |
| Memorize (UCL-type app) | — | — | — | — | **Not found** (see below) |

### 1.2 Anki / AnkiDroid / AnkiMobile

- **FSRS:** AnkiMobile's App Store description states it has "*The same SM-2 and FSRS scheduling as desktop Anki*" (https://apps.apple.com/us/app/ankimobile-flashcards/id373493387). Wikipedia's Anki article states FSRS was integrated as an optional native feature in Anki 23.10 (Oct 2023) and describes the DSR model and default parameters trained on ~727M reviews (https://en.wikipedia.org/wiki/Anki). By contrast, AnkiDroid's Play description in Dec 2026 still lists "*spaced repetition (supermemo 2 algorithm)*" and the fetched AnkiDroid manual (https://docs.ankidroid.org/) contains **zero** occurrences of "FSRS" — so FSRS-on-Android is **not evidenced from primary sources in this scan**; do not assume feature parity across Anki clients.
- **Pricing/platform facts:** "The free computer version is available for all major platforms" and "The free AnkiWeb synchronization service" (https://apps.ankiweb.net/). AnkiMobile India price **₹2,499** and US **$24.99**, one-time ("Sync is included at no extra cost: no subscription, no sync fees") — iTunes Lookup API, country=in / country=us, id 373493387, fetched Dec 2026 (https://itunes.apple.com/lookup?id=373493387&country=in).
- **Clone risk (evidenced anecdote):** A top helpful Play review (Jan 2025) on AnkiDroid warns that a third-party "Anki Pro" is unaffiliated/closed-source/expensive; the AnkiDroid team replied to it (https://play.google.com/store/apps/details?id=com.ichi2.anki&hl=en_IN). iTunes India search in Dec 2026 surfaced the same lineage renamed: "Noji (formerly Anki Pro)" (iTunes Search API, term="Quizlet flashcards study", country=in). Brand-confusion clones are a live category feature.
- **Content caution (wiki, dated):** Wikipedia notes Anki's manual discourages over-reliance on shared decks vs self-made cards, while a large shared-deck database exists (https://en.wikipedia.org/wiki/Anki) — relevant to any "premade NEET decks" plan: incumbents' own guidance is ambivalent.

### 1.3 Quizlet

- **Positioning for India is explicit:** the Play IN description pitches "entrance or school exams such as JEE, NEET, CBSE, IELTS, or ICSE" and "millions of Indian students" (marketing claim), lists mock tests and notes→practice questions, and upsells Plus for "advanced study modes, AI-enhanced learning, and an ad-free experience" (https://play.google.com/store/apps/details?id=com.quizlet.quizletandroid&hl=en_IN, updated 8 Dec 2026).
- **Monetisation:** Play banners: **Contains ads + In-app purchases**. Wikipedia infobox: Revenue = "Freemium (ads/subscriptions)", registration optional (https://en.wikipedia.org/wiki/Quizlet). The exact Quizlet Plus INR price was **not found** in any accessible Dec 2026 source (pricing page captcha/403; Play page exposes only the IAP banner in fetched text; iTunes Lookup returns no IAP price list for id 546473125).
- **Scale, with metric discipline:** Play IN band **5Cr+ downloads**. The "300+ million students" line in current store text (Play + iTunes IN) conflicts in kind/date with Wikipedia's sourced "more than 60 million monthly active users … as of 2021" — treat the 300M figure as an unverified current marketing claim, not a measured user count.
- **Historical churn (wiki):** premium offer launched 2017 as "Quizlet Go", later renamed Quizlet Plus; Slader acquired 2021 and folded into Plus; AI features (Q-Chat etc.) launched 2023; Coconote acquired Feb 2026 and ChatGPT integration Mar 2026 per Wikipedia (https://en.wikipedia.org/wiki/Quizlet). Feature names/brands in this category are unstable — a graveyard-adjacent signal (§8c).
- Visible Dec 2026 Play reviews complain about paywalled re-use of core modes and Plus features not working in-app (anecdotal, 2-34 helpful votes) — consistent with a free-tier-squeeze, but not market sizing.

### 1.4 "Memorize" — not found (recorded as a finding)

No UCL-branded "Memorize" spaced-repetition app surfaced in: Play IN search "Memorize spaced repetition" and "Memorize vocabulary UCL", Play US (hl=en_US) search "Memorize UCL flashcards", iTunes Search API country=in term="Memorize spaced repetition", or country=us terms "Memorize" / "Memorize flashcards" (results are unrelated apps: Memorize By Heart, Memorize — Learn and Remember, Koki, etc.). memorize.education itself failed to load (transport error). **Conclusion limited to evidence:** as of Dec 2026 this product is either discontinued, renamed, or not distributed in IN/US stores under that name; its FSRS/pricing/scale are *not published/found*. Do not cite it as a live competitor without fresh primary evidence.

### 1.5 FSRS entrants visible in iTunes IN (Dec 2026)

The iTunes Search API (country=in) surfaced new explicit-FSRS marketing that a Dec 2026 scan must register: "Repeto: Spaced Repetition — …uses proven spaced repetition (FSRS)…" and "StudyDaily … study with FSRS-6 spaced repetition. Making flashcards, importing decks and studying offline are free. No account needed." (https://itunes.apple.com/search?term=Memorize+spaced+repetition&country=in). Pricing/scale for these: *not published/found in this scan* (search-result level only).

---

## 2. NEET/JEE prep platforms — what students actually use them for; paid vs free reality

Play descriptions are developer marketing; the **evidenced facts** used here are store banners (ads/IAP), download bands, last-updated dates, and prices actually printed on official pages. "Students use X for Y" is therefore stated at the level of *what the platform sells/offers*, not measured behaviour (no usage telemetry was available in any source fetched).

### 2.1 Summary table

| Platform | Core offer (as listed) | Free vs paid (Dec 2026 evidence) | Platforms | Published scale (as displayed) |
|---|---|---|---|---|
| Physics Wallah (PW) | Live classes, NEET/JEE batches, mock/topic tests, test series, revision notes, AI doubt tool, offline downloads | Free resources claimed + paid batches, dynamic pricing (see 2.2); Play: **In-app purchases**, no ads banner | Android, iOS (iTunes IN: "PW - India's Learning Platform"), web (pw.live) | **5Cr+ downloads**, updated 4 Dec 2026 (Play IN) |
| Vedantu | LIVE classes, instant doubts, quizzes/leaderboards, NCERT/PYQ/revision material, test series, long-term/crash/micro courses, offline downloads | NEET Prime **from ₹3,999**; repeater **₹6,999+**; range **₹3,999–₹11,499** per its own NEET page FAQ; 1-to-1 from **₹800/hr** (NEET page) / cards at **₹1,099–₹1,499/hr** (homepage) | Android, iOS, web | **50M+ downloads**, updated 7 Dec 2026 (Play IN) |
| Testbook | **Govt-exam-first**: 2L+ mock tests/PYQs, live coaching, analysis (Play text is SSC/Railways/Banking/etc.-led; NEET/JEE are not headline categories in the fetched description) | Testbook Pass **₹799/year** (₹1,199 struck through, "33% OFF") on official /pass page, Dec 2026; free live tests/quizzes also listed | Android, iOS, web | **5Cr+ downloads**, updated 4 Dec 2026 (Play IN) |
| Embibe | Personalised/diagnostic learning journeys, 3D videos, practice from books, AI mentor "MB", improvement plans | Plan prices **not published/found** (embibe.com/plans & /subscription 404; Play IN extraction showed no ads/IAP banner for com.embibe.student) | Android, iOS, web + parent/homework/classroom companion apps (Play search) | **50L+ downloads**, updated 23 Aug 2026 (Play IN) |
| Toppr (Answr) | Homework/doubt repository, "Ask an Expert", cheatsheets/mind maps, JEE/NEET mentioned | No ads/IAP banner in extraction; **dormant** (below) | Android (legacy) | **50L+ downloads** but **last updated 14 Dec 2023** (Play IN, id com.toppr.toppr_ask) |
| Unacademy | Live classes, educators, PRIME recorded lectures, topic question banks/PYQs, mock/sectional tests, performance reports, AI doubt help | Play: **In-app purchases**; exact tier price **not found** in accessible static text ("most affordable…" is a marketing claim) | Android, iOS, web/tablet/desktop sync claimed | **10Cr+ downloads**, updated 8 Dec 2026 (Play IN); description also claims "10M+ learners" (marketing, different metric) |
| Khan Academy | Free videos/exercises/tests, NCERT/CBSE-mapped, Hindi+English, offline downloads, teacher assignments | **Free**: Play calls it "a free learning app"; extraction showed **no ads/IAP banners**; nonprofit per Wikipedia summary | Android, iOS, web | **1Cr+ downloads**, updated 26 Oct 2026 (Play IN) |
| ALLEN (bonus incumbent) | Classes, 1L+ chapter-wise PYQs claim, 2L+ practice questions claim (marketing), mock tests, **flashcards + Improvement Booklets built from mistakes**, AI companion | Play (see URL); exact prices not fetched here | Android (Play IN top hit), iTunes IN search also surfaces coaching apps broadly | **1Cr+ downloads**, updated 8 Dec 2026 (Play IN, digital.allen.study) |
| Aakash (bonus) | PYQs/chapter practice, mock tests, performance analysis, counselling | Two listings coexist (see graveyard) | Android | New app **5L+** (updated 27 Aug 2026, com.aakash.jee.neet.app); Toppr-developed legacy **1Cr+** (updated 30 Dec 2023, com.byjus.aakash.thelearningapp) |

### 2.2 Platform notes (with prices where evidenced)

- **Physics Wallah** — Play (id xyz.penpencil.physicswala, https://play.google.com/store/apps/details?id=xyz.penpencil.physicswala&hl=en_IN): 5Cr+ downloads, IAP, "mock tests, topic-wise tests, test series", "revision notes", "offline downloads", "AI Help Tool", and a "Free Education — PW offers free resources" claim **(marketing)**. Official batch pages are JS/API-rendered: the single-batch pages' embedded fee JSON (fetched Dec 2026) showed list amounts ₹6,000 (Lakshya NEET 2027) / ₹6,000 (Yakeen NEET 2027 dropper) / ₹6,300 (Arjuna NEET English 2027) with discounted totals ₹1,499.20 / ₹3,499.20 / ₹1,999.20 respectively, and a YouTube description on the Lakshya page advertised "@₹5000/- (Use Code LAKSH200 Valid till 31st March)". **Interpretation (cautious):** PW online-batch pricing is dynamic, discount- and code-driven, with list prices in the ~₹5,000–6,300 zone and promo totals materially lower in Dec 2026 page data — quote a range, never a single "PW price". URLs: https://www.pw.live/neet/class-12/batches/lakshya-neet-2027-018988 , https://www.pw.live/neet/dropper/batches/yakeen-neet-2027-177201 , https://www.pw.live/neet/batches . Wikipedia summary: started 2016 as a YouTube channel for JEE/NEET/CBSE physics; company established 2020 (https://en.wikipedia.org/api/rest_v1/page/summary/Physics_Wallah).
- **Vedantu** — NEET page (https://www.vedantu.com/neet/neet-courses, Dec 2026): its own FAQ/schema states NEET Prime starting ₹3,999 (Classes 11/12), repeater ₹6,999+, packages "range from ₹3,999 to ₹11,499 … with EMI options"; the same page advertises one-to-one "Classes start from ₹800 per hour", while homepage course cards show ₹1,099/hr, ₹1,149/hr, ₹1,299/hr, ₹1,499/hr starts (different products — do not merge). Play (com.vedantu.app): 50M+ downloads, live classes, test series/assignments, offline access. Wikipedia summary: launched 2014, Bengaluru, grades 4–12 focus (https://en.wikipedia.org/api/rest_v1/page/summary/Vedantu).
- **Testbook** — Important correction to the brief's premise: in fetched Dec 2026 sources Testbook is a **government-exam platform first** (SSC/Railways/Banking/Teaching/Defence/UPSC/State PSCs, 12+ languages, "Real Exam Interface", "Smart Performance Analysis", Rank Predictor in site nav). NEET/JEE appear, if at all, as peripheral "other competitive exams" (Play: "covering all government & competitive exams"). What the market actually buys from Testbook is breadth of mock tests at a low flat price: **Testbook Pass ₹799 for 365 days (₹1,199 struck through)** on https://testbook.com/pass (Dec 2026), bundling "150,000+ Mock Tests … 30,000+ Previous Year papers … 10,000+ Study Notes" per that page's text. Scale: 5Cr+ Play downloads (com.testbook.tbapp). Implication: Testbook is the price anchor for "unlimited mocks" (~₹67/month) in govt exams, *not* evidence of NEET/JEE mock-market pricing.
- **Embibe** — Play (com.embibe.student, 50L+, only 13.8K reviews in extraction — unusually low review velocity vs PW/Vedantu): diagnostic test → learning-gap detection → personalised improvement plan; AI mentor "MB"; questions "from your course books and over 1400+ popular books" **(marketing)**. iTunes IN confirms iOS presence + companion apps (Classroom, Lens, Parent, Homework). No plan price was found on any fetched embibe.com page (404s above) — **pricing: not published/found in this scan**.
- **Toppr** — The standalone Toppr Answr app (com.toppr.toppr_ask, 50L+, "1.2 million solved homework repository" marketing claim) was **last updated 14 Dec 2023** — i.e. dormant for ~2 years by Dec 2026 despite scale (https://play.google.com/store/apps/details?id=com.toppr.toppr_ask&hl=en_IN). Play search results in Dec 2026 simultaneously show the BYJU'S app and the Aakash app with developer "**Toppr**" (Play search: Vedantu NEET JEE; Khan Academy), i.e. the brand's live surface is now inside other companies' apps. Wikipedia's "Toppr" title currently redirects to the BYJU'S article (REST summary for Toppr returns BYJU'S content, valley $22B in 2022 → "effectively dropped to zero" by Oct 2024 per that summary's media-report framing, and "over 150 million registered students" claimed as of Apr 2023). Treat all Toppr/BYJU'S scale figures as **dated marketing/media claims**, and the Dec-2023 update date as the hard evidenced fact.
- **Unacademy** — Play (com.unacademyapp, 10Cr+, updated 8 Dec 2026): PRIME recorded lectures, topic-wise question banks + PYQs, mock/sectional/full tests, "Detailed performance reports", AI doubt assistance, 1:1 mentorship, multi-device sync claim. Description's "trusted choice of 10M+ learners" and "Most affordable online coaching in India" are **marketing claims** (and sit oddly next to the 10Cr+ download band — different metrics, neither verified here). Wikipedia summary (Dec 2026 fetch) reports a May 2022 valuation of US$3.44B and an acquisition by upGrad in Sep 2026 "for over $200 Million" — **reported by Wikipedia only in this scan; not independently confirmed from a primary source**, so excluded from load-bearing conclusions. Exact subscription price: *not found* in accessible static text.
- **Khan Academy** — The outlier: nonprofit ("provides free online learning resources", Wikipedia summary https://en.wikipedia.org/api/rest_v1/page/summary/Khan_Academy), Play IN text: "a free learning app … aligned to NCERT and CBSE syllabus … available in Hindi, English and many more regional languages", 40,000+ exercises claim, offline downloads, teacher assignment/tracking. No ads/IAP banners in extraction. Scale: 1Cr+ downloads. Khan proves a free, no-ads model at 10M+ download scale — funded and organised completely differently (nonprofit/donations) from any solo-team assumption.
- **ALLEN / Aakash (context the brief didn't list but the market requires):** ALLEN's Play description (digital.allen.study, 1Cr+, updated 8 Dec 2026) claims 1L+ chapter-wise PYQs and 2L+ practice questions **(marketing)** and — critically for §5 — "*Smart Revision Tools – Flashcards, interactive notes, and Improvement Booklets built from your mistakes*". Aakash's current app (com.aakash.jee.neet.app, 5L+, Aug 2026) pitches chapter/year PYQ practice + performance analysis; its Toppr-developed predecessor (1Cr+) is frozen at 30 Dec 2023 with 2022-exam copy still in the listing. Coaching incumbents have already absorbed flashcards + mistake-booklets + PYQ banks into the app (§8b).

**Paid-vs-free reality (synthesis):** Free tiers/resources are universal as acquisition (PW "free resources", Testbook free live tests, Vedantu free material, Khan fully free). Money concentrates in (a) live educator batches (PW ~₹5–6k list promo-priced; Vedantu ₹3,999–11,499), (b) flat unlimited-test subscriptions (Testbook ₹799/yr govt-exam benchmark), and (c) 1-to-1 tutoring (Vedantu ₹800–1,499/hr starts). No fetched source supports "students pay nothing" or "everything is paywalled" — both extremes are false.

---

## 3. Focus / blocker apps — can they block other apps? Monetisation? India usage?

### 3.1 Summary table

| App | Blocks other apps? (evidenced mechanism) | Monetisation (Dec 2026) | Platforms | Published scale |
|---|---|---|---|---|
| Forest (Seekrtech) | **Yes, allowlist-based:** "Personalized Allowlist (App Blocker): Lock distracting apps…while keeping essential study apps accessible" + scheduled Time Guard (Play text) | Play IN: **Contains ads + In-app purchases**; iTunes IN: Free. Exact INR tier price: **not reliably attributable** from fetched markup (raw IAP ranges polluted by similar-app items) | Android, iOS; browser extensions (Chrome/Firefox per Wikipedia summary) | **5Cr+ downloads** (Play IN, updated 25 Nov 2026); "**Over 60,000,000 users worldwide**" + "Top productivity app in 157 countries" **(marketing claims**, Play + forestapp.cc; iTunes text says 136 countries — internal inconsistency noted) |
| one sec (riedel.wtf) | **Yes, plus friction-first:** breathing-pause intervention before distracting apps open; app blocker (instant/schedule), time limits, Shorts/Reels blockers, focus times, desktop browser extension (Play text) | **Essentials free** (official site: "Essentials are free"); Play: **In-app purchases, no ads banner**; exact price **not published/found** (one-sec.app has no /pricing page — 404) | iPhone/iPad, Android (launched 2023), Chrome/Firefox/Safari/Edge extensions, macOS app (one-sec.app/platforms) | **10L+ downloads** (Play IN, updated 21 Nov 2026); "57% fewer app openings" + PNAS 2023 study link **(developer claim citing peer-reviewed study)** |
| Freedom (Eighty Percent Solutions) | **Yes, multi-device sessions:** block apps/websites/entire internet; same session across phone+computer+tablet; Premium adds schedules, **Locked Mode** (can't end early), >2h sessions, Perks | Official pricing page: **Free $0** (unlimited ≤2h sessions, all devices) / **Premium $8.99/month monthly, or $3.33/month billed yearly** / **Lifetime $99.50 (was $199)**, +tax, 7-day trial (https://freedom.to/pricing, Dec 2026) | Android, iOS, macOS, Windows, Chromebook (Play + pricing page) | **10L+ downloads** (Play IN, updated 8 Dec 2026); "**used by more than 4 million people**" **(marketing claim**, Play text); PNAS Nexus 2025 RCT claim in listing (marketing, unverified here) |
| StudyLock (Sophos Soft) | **Yes, earn-back model:** select apps to block → focus session → "earn screen time" to unlock; Pomodoro; stats (Play text) | Play: **Contains ads + IAP**; "100% Free — core features" + optional Premium (ad-free/advanced/analytics) **(marketing)**; exact price not found. Claims "Zero data collection… Accessibility API ONLY" **(marketing claim)** | Android (Play IN) | **5K+ downloads** (Play IN, updated 28 Jul 2026) — i.e. negligible scale despite exam-prep SEO copy |

### 3.2 Notes

- **Forest is explicitly repositioned for Indian competitive exams in its current Play text:** "Crack UPSC, JEE & NEET with the ultimate Pomodoro study timer… Whether you are doing heavy revision for UPSC, practicing mock tests for JEE/NEET…" (https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN). That is evidence of *targeting* Indian aspirants, not of measured India usage (no India split is published in any fetched source — India-specific user counts for all focus apps: **not published/found**).
- **one sec's differentiator is friction, not just blocking**, and it is the only focus app here publishing its underlying study: the official site (https://one-sec.app/) links Grüning et al. 2023, PNAS 120(8) e2213114120, and claims "57% fewer app openings, on average" with government validations (Germany/Denmark) — labelled developer claims citing studies, not independently replicated in this scan. Its privacy line — "we don't sell or analyze your data… either offline or in a private cloud" — is the closest incumbent analogue to the v2 hypothesis, at 10L+ downloads (two orders below Forest's band).
- **Freedom is the monetisation benchmark:** a genuinely free unlimited-device tier (≤2h sessions) with paywalls exactly where a study app would want them — schedules, locked mode, long sessions. Lifetime $99.50 exists as an anti-subscription option. Any v2 focus feature priced above this, or locked behind accounts without a free tier, will look ungenerous against this page.
- **Category commoditisation (evidenced):** Play searches for "Forest focus study timer" and "Study Lock focus lock phone" return dozens of near-identical Pomodoro+blocker clones (Focus Plant, Grow Forest, FocusLock ×2, Flipd, YPT, Study Bunny, Focustown…), most with 4.4–4.8 ratings in search snippets (Play search pages, Dec 2026). A timer+blocker alone is not a moat.
- **Platform constraint for Flutter:** one sec (iOS Shortcuts automation origin, developer blog https://riedel.wtf/one-sec/) and Freedom/Forest all rely on OS-level mechanisms (accessibility/usage-access on Android, Screen Time APIs/Shortcuts on iOS, browser extensions + desktop apps). Cross-platform *blocking* parity from a single Flutter codebase is a native-plugin problem, not a UI problem — budget accordingly (§8a).

---

## 4. OMR / scanner apps — digital OMR practice & answer-checking for NEET/JEE

The market splits cleanly into **(A) teacher/institute camera-scanning of printed OMR sheets** and **(B) student digital bubble practice (no paper, no printing)**. Only (B) matches a study-companion scope; (A) is where the downloads are.

| App (Play ID) | Side | What it does (listing text) | Monetisation | Scale (Play IN) |
|---|---|---|---|---|
| EvalBee: OMR Scanner & Grader (com.ekodroid.omrevaluator) | A — teacher/institute | Create OMR templates (up to 300+ questions, JEE/NEET/SAT templates named), scan sheets by phone camera, instant reports/results sharing | Ads + IAP | **5L+ downloads**, updated 5 Dec 2026 |
| OMR Sheet Scanner (com.omrgrader, Nozda) | A | Camera-grade MCQ sheets (50–160 Q generator built in), answer-key reuse, "batch grading", works offline claim | IAP, no ads banner | **10K+ downloads**, updated 27 Oct 2026 |
| OMR Master (in.rankguard.mcqmarker) | **B — student, offline** | "digital OMR sheet for MCQ practice that works offline": take any book/test/PYQ, fill bubbles in-app (List or Sliding view, per-question timing), add key by typing or **scanning the book's key** (A/B/C/D, 1/2/3/4, Hindi/Bengali/Gujarati), score + negative marking + per-question time/accuracy analysis | Ads + IAP | **5K+ downloads**, updated 25 Nov 2026 |
| OMR Sheet: Practice & Battle (com.famesun.omr) | B + social | Digital practice sheet replacing printed sheets, exam presets for NEET/JEE/UPSC/etc., PDF viewer beside sheet, **1v1/group battle rooms + live leaderboards**, auto-save/resume | Ads, no IAP banner | **1L+ downloads**, updated 17 Nov 2026 |
| NEETsheet (com.neetsheet.application) and ~15 more OMR apps in Play search | B/A mixed | Search page (Dec 2026) lists: OMR Sheet (Wildexor), OMR Sheet Scanner: MCQ Grader, Dynamic OMR sheet, OMR Vision: Scan & Grade, MarkScan, Paper Check OMR, OMR Training, etc. — ratings 3.5–4.7 where shown, no download bands in search view | Mixed (not fetched per-app) | Not published/found per-app in this scan |

URLs: https://play.google.com/store/apps/details?id=com.ekodroid.omrevaluator&hl=en_IN ; …id=in.rankguard.mcqmarker… ; …id=com.omrgrader… ; …id=com.famesun.omr… ; search: https://play.google.com/store/search?q=NEET+OMR+sheet+checker&c=apps&hl=en_IN and ?q=OMR+sheet+practice+NEET

**Findings:**
- No fetched evidence that PW/Vedantu/Testbook/Unacademy/Embibe offer camera-OMR scanning or offline-bubble-practice as a headline feature; their OMR-adjacent claim is "real exam interface" timed online tests (Testbook Play text) and mock/test-series delivery. The dedicated OMR niche is served by small specialists.
- The student-practice end (B) is **thin**: the most on-brief product (OMR Master — offline, key-scanning, negative marking, per-question timing) has 5K+ downloads; the social/battle variant has 1L+. Either demand is unproven, discovery is poor, or students still practise on paper (paper OMR practice at coaching institutes is the incumbent habit both B-apps' copy positions against: "No printing, no paper OMR sheet" / "Say goodbye to printing expensive paper sheets").
- The teacher end (A) at 5L+ (EvalBee) suggests willingness-to-pay sits with institutes grading batches, not with individual aspirants — a pricing/monetisation hint if v2 ever touches OMR.

---

## 5. Mistake-log / error-notebook analogues — physical vs app

**Physical practice:** No coaching-institute primary source fetched in this scan documents a mandated physical error notebook (PW/Vedantu NEET pages fetched contained no "error notebook" mention; an guessed Embibe blog URL 404'd). The physical habit is evidenced only as the *premise* in app marketing: Mistake Notebook — "No more messy notebooks and forgotten corrections"; MistakeVault — errors otherwise "scatter across paper notebooks and camera rolls" (Play texts below). Treat "students maintain paper error notebooks" as **plausible but not independently evidenced here**.

**Digital analogues found — all tiny, all very new:**

| App | Concept (listing text) | Privacy/account stance (listing claim) | Monetisation | Scale / freshness |
|---|---|---|---|---|
| Mistake Notebook: JEE & NEET (com.wallex.yanlisdefterim) | Photo-capture wrong questions from books/mocks, tag subject + error type (silly/concept/calculation/time), spaced-revision resurfacing, "mastered after 3 correct in a row", weak-subject counts | "**No account needed** – your questions and photos are never sent to us" (marketing claim) | IAP, no ads banner | **100+ downloads**, updated **3 Dec 2026** (https://play.google.com/store/apps/details?id=com.wallex.yanlisdefterim&hl=en_IN) |
| MistakeVault: Error Notebook (com.mony.mistakevault) | Photo/gallery/type capture, structured answer+explanation+notes, tags/star, hidden-answer active recall, due-today queue + streak; Pro unlocks Weak-Area Report + pack sharing | "offline-first… OFFLINE, PRIVATE" (truncated listing claim); one-time Pro, "no subscription" | IAP (one-time Pro claimed), no ads banner | **1+ downloads**, updated **8 Dec 2026** (…id=com.mony.mistakevault…) |

Play search "mistake diary error notebook study" (Dec 2026) returned essentially these two purpose-built apps plus generic diary/notes apps (Daybook, Zoho Notebook…) — i.e. **there is no scaled standalone digital error-notebook product in Play IN discovery**.

**Where mistake-tracking actually lives at scale:** inside coaching apps. ALLEN (1Cr+ downloads) markets "Improvement Booklets built from your mistakes" plus flashcards/interactive notes as its Smart Revision Tools (§2.2). Embibe's diagnostic→gap→improvement-plan loop and Unacademy's performance reports are the same function under analytics branding. **Implication:** the mistake log is a proven *feature*, an unproven *standalone product*.

---

## 6. Formula decks / revision apps for NEET/JEE

Two layers exist: **(i) standalone formula-sheet apps — tiny; (ii) revision material bundled inside the big platforms — scaled.**

Standalone (Play IN, fetched Dec 2026):

| App | Contents (listing claim) | Stance | Scale |
|---|---|---|---|
| NEET FORMULAS (com.jeemate.neetformulas, Aspire101) | 88 chapters; 440+ Physics/Chemistry formulas with meaning+exam tip; 800+ Biology short notes, tables, labelled diagrams; weightage tags; "Watch out" common-mistake notes; search; calculator/equation solver | "SIGN IN IS OPTIONAL… We do not show ads" (marketing claim); no ads/IAP banners | **100+ downloads**, updated 28 Oct 2026 |
| JEE FORMULAS (com.jeemate.jeeformulas) | 91 chapters; 1,400+ formulas (Physics/Chemistry/Maths); weightage tags; traps notes; diagrams; calculator (nCr/nPr/trig/logs) | Same as above | **100+ downloads**, updated 28 Oct 2026 |
| Formula Racing – JEE Revision (com.physicswithrakesh.formularacing) | Formula quiz game (Physics/Chemistry/Maths) | No ads/IAP banners in extraction | **1K+ downloads**, updated 29 Apr 2026, 36 reviews |
| JEE & NEET Physics Formulas (com.nimscraze.jee_physics_formulas) et al. | Appears in Play search with Physics Notes, JEE Maths Formulas, Codebug Physics Formula etc. | — | Not fetched per-app: *not published/found in this scan* |

Bundled revision (incumbents): PW Play text lists revision notes + topic tests; Vedantu lists revision notes/NCERT solutions/PYQs and its NEET page surfaces "NCERT, book solutions, revision notes, sample papers"; ALLEN lists flashcards + interactive notes; Khan lists NCERT/CBSE-mapped exercises + offline downloads (§2). **The formula-sheet job is already served free inside platforms students already pay for** — standalone formula apps at 100+ downloads are competing against their own coaching apps' free revision tabs.

Differentiation note: the jeemate apps' genuinely distinct choices already exist in miniature — no ads, guest use, weightage tags, "watch out" traps, diagrams inline. Their 100+ download counts are the market's current verdict on discoverability/demand for that bundle, not on its usefulness.

---

## 7. Challenging the provisional hypothesis (offline-first; no accounts/ads/analytics)

Evidence from §§1–6, weighted:

- **No accounts?** Accounts/sync are the scaled norm: AnkiWeb free sync is Anki's core loop; Freedom syncs sessions across devices; PW/Vedantu/Unacademy/Khan (teacher assignments, progress) are account-based; parent apps exist for PW (PW Parent), Vedantu (VParent) and Embibe (for Parents) in Play search results. Working counter-examples at small scale: Mistake Notebook ("no account needed"), jeemate (guest + optional Google sign-in), StudyDaily iTunes text ("No account needed", FSRS-6). **Verdict:** no-account is a credible *differentiator*, but it forfeits cross-device sync — the single most-praised mechanic in scaled apps. If v2 is accountless, local export/import (file-based deck sharing, QR) must substitute for sync or families/multi-device students will churn to Anki/Quizlet.
- **No ads?** Ads are present in Quizlet, Forest, StudyLock, EvalBee, OMR Master and most small utility apps fetched ("Contains ads" banners). Ads are how free tiers are funded outside Khan's nonprofit model. Counter-examples: one sec (no ads banner), Freedom (no ads banner), Khan (none), jeemate/Mistake apps (none). **Verdict:** no-ads is achievable (subscription/one-time/IAP instead), but then the price must be found somewhere — Freedom's $8.99/mo-or-$99.50-lifetime and AnkiMobile's ₹2,499 one-time are the two evidenced funding templates.
- **No analytics?** Analytics *is* the upsell at every scaled incumbent: Embibe gap diagnostics, Testbook "Smart Performance Analysis", Unacademy "Detailed performance reports", ALLEN improvement-from-mistakes, OMR Master's per-question timing, one sec's screen-time stats. A no-analytics product cannot claim "personalised improvement" — it must instead sell *user-visible* records (mistake log, due queue, streaks) computed **on-device**, which is exactly MistakeVault's pitch and is unproven at scale (1+ downloads). **Verdict:** keep analytics local/private if kept at all; marketing must never claim cloud personalisation.
- **Offline-first?** Offline *downloads* are a claimed feature of PW, Vedantu, Khan and Forest-adjacent tools, and OMR Master/MistakeVault are offline-first by design. Nothing fetched contradicts offline-first as a v2 architecture; the tension is only with sync/accounts above. **Verdict:** offline-first is the least challenged leg — provided content (formula decks, PYQs) ships inside the app/file downloads, since a thin shell over PW/Vedantu content cannot be replicated offline by a solo team.

**Net:** the hypothesis describes a coherent privacy/offline niche with at least five 2026 micro-entrants already occupying it at ≤5K downloads. It is differentiation, not validation. The burden of proof is distribution, not features.

---

## 8. Synthesis

### (a) Whitespace / differentiation opportunities for a solo/small team

Ordered by evidence strength (scaled neighbour + thin specialist):

1. **Student-side digital OMR practice, done properly.** Neighbouring scaled demand exists for OMR *scanning* (EvalBee 5L+); the student offline-bubble niche is 5K+ (OMR Master) and 1L+ (Battle variant) with feature gaps neither fills: book-PYQ key-scan + negative marking + per-question splits *and* chapter/syllabus organisation *and* mistake-log capture in one flow. OMR Master already proves the feature list; its 5K+ downloads suggest the whitespace is execution/distribution, not invention.
2. **Mistake log as the primary loop (not a tab).** Standalone products are pre-scale (100+/1+), but ALLEN's "Improvement Booklets built from your mistakes" at 1Cr+ downloads proves the job inside coaching apps. A study-companion whose home screen is *due mistakes + due reviews* (photo capture from any book/mock, error-type tags, spaced resurfacing — Mistake Notebook's exact feature list) targets a proven job with no scaled standalone owner.
3. **FSRS-grade revision welded to NEET/JEE structure.** Anki has FSRS but is content-agnostic and guidance-ambivalent about shared decks; Quizlet has content scale but no evidenced FSRS and an ads/IAP squeeze; PW/Vedantu revision is bundled with classes. The gap is a *syllabus-structured* (chapter/weightage-tagged) FSRS deck system — note jeemate already tags weightage in static sheets (100+ downloads): the whitespace is marrying that structure to real scheduling + mistake capture, not another PDF sheet.
4. **Privacy/offline as the explicit brand.** one sec (10L+) shows "doesn't sell or analyze your data" can be a headline at modest scale; Freedom shows generous free tiers win trust. For Indian aspirants using parents' phones/shared devices, on-device-only + no-account + exportable files is a claim none of the top-5Cr+ incumbents can copy without changing their business model.
5. **Focus that knows the study session.** Forest blocks apps but is a generic timer (its NEET copy is marketing); one sec interrupts reflexes; Freedom blocks across devices. None fetched ties blocking to *what* is being revised (e.g. lock Instagram during an OMR mock, auto-schedule around mock-test timetables, earn-back like StudyLock). StudyLock's earn-back mechanic is evidenced but at 5K+ downloads — mechanic proven nowhere, owned by no one scaled. (Caveat §3.2: OS blocking from Flutter needs native plugins per platform; scope to Android first if pursued.)
6. **Teacher-lite OMR grading as a wedge?** EvalBee's 5L+ says institutes pay attention to camera grading. For a solo team this is a B2B pivot away from the student-companion brief — listed for completeness, not recommended within scope.

### (b) Features incumbents have that the v1 hypothesis (as briefed) lacks

- **Live/recorded educator content + batch structure** (PW, Vedantu, Unacademy, ALLEN) — a study-tool v1 has none; students' primary hours are in classes, revision is secondary. Any companion must sit *beside* classes (capture from them), not pretend to replace them.
- **PYQ/question banks at scale** — ALLEN claims 1L+ chapter-wise PYQs / 2L+ practice questions; Testbook claims 30,000+ PY papers (govt); Embibe claims book-mapped practice. A v1 without a question corpus (or import path from books/PDFs) is a shell.
- **Mock-test infrastructure with rank/analytics** — Testbook Rank Predictor + performance analysis; Unacademy detailed reports; PW All India Test Series (pw.live NEET page). Timed, negatively-marked, analysable mocks are the incumbent core; OMR practice (§4) is the offline analogue v2 can own.
- **AI doubt-solving** — PW AI Help Tool, Testbook AI Doubt Solving, Unacademy contextual AI, Embibe mentor "MB", ALLEN 24×7 AI+expert doubts (all Play-text claims). Note the hypothesis tension: meaningful AI doubts normally imply accounts/cloud — v2 must either omit AI or do on-device/BYOK honestly.
- **Parent visibility** — PW Parent App, VParent, EMBIBE for Parents (Play search, Dec 2026). Indian aspirant purchases are parent-mediated (§2 prices are paid by families); a no-account v1 explicitly cannot serve this buyer — a conscious trade-off to price in.
- **Multi-device sync + offline downloads as separate features** — AnkiWeb sync, Freedom cross-device sessions, Khan offline downloads + teacher tracking. "Offline-first" alone does not cover sync expectations.
- **Shared-content abundance** — Quizlet's user sets (700M sets claim in iTunes IN text; 500M+ sets as of 2021 per Wikipedia), Anki shared decks (1,600+ add-ons per Wikipedia). Network content is a moat a solo team cannot win head-on; curation (NEET/JEE-only, weightage-tagged) is the counter.
- **App-blocking at OS level + schedules + locked mode** (Forest allowlist, one sec interruptions/blocks, Freedom Locked Mode) — a timer that cannot block will be compared unfavourably with all three.
- **Monetisation surface** — ads tiers, subscriptions, one-time unlocks and lifetime deals are all evidenced (§§1–3). A free-only v1 needs a stated funding answer before launch.

### (c) Graveyard signals — features/products every competitor drops or never sustains

1. **Standalone doubt/homework repositories die with their parent's strategy.** Toppr Answr: 50L+ downloads, frozen 14 Dec 2023. BYJU'S main app: 10Cr+, frozen 11 Jun 2024. Toppr-developed Aakash app: 1Cr+, frozen 30 Dec 2023, still carrying 2022-exam copy — while a replacement Aakash app (5L+) ships separately. Lesson: store scale persists long after maintenance stops; "downloads" in this market are a lagging, not leading, indicator.
2. **Rename-and-absorb churn.** Quizlet Go → Quizlet Plus; Slader absorbed into Plus; "Anki Pro" clone relaunched as "Noji (formerly Anki Pro)" (iTunes IN). Premium-suite branding is disposable; the underlying paywall persists.
3. **Standalone formula sheets never scale.** Best-documented NEET/JEE formula apps: 100+ downloads each (jeemate pair, Oct 2026 updates), 1K+ for a gamified variant. Formula content survives only as a free tab inside coaching/classroom apps.
4. **Standalone mistake notebooks are pre-scale graveyard-adjacent.** 100+ and 1+ downloads for the two purpose-built Play IN products (both updated Dec 2026 — too new to declare dead, but the category has no scaled example). The feature survives inside ALLEN-scale apps, not alone.
5. **Generic Pomodoro/blocker clones flood and fragment.** Dozens of Forest/StudyLock lookalikes in Play search with no evidenced breakout beyond Forest/one sec/Freedom; StudyLock itself sits at 5K+. Timers are a commodity; blocking+privacy (one sec) or cross-device+locked (Freedom) are the only evidenced escapes.
6. **"Memorize"-type single-purpose research apps vanish from stores.** The brief's Memorize could not be found in IN/US stores or on its guessed domain in Dec 2026 (§1.4) — research-app half-life is short; do not build a roadmap on a competitor you cannot fetch.
7. **Feature claims outlive features.** Quizlet's "300+ million students" (current store text) vs 60M MAU (2021, Wikipedia); Forest's "157 countries" (website) vs "136 countries" (iTunes text); Unacademy's "10M+ learners" vs 10Cr+ download band. Marketing numbers in this category inflate and drift — treat every uncited scale claim as advertising, and re-verify before you cite internally.
8. **What does *not* die:** spaced repetition with sync (Anki, 2006→2026, FSRS added 2023), free-at-scale learning (Khan), flat-rate unlimited mocks (Testbook Pass model), and camera OMR grading for teachers (EvalBee). Longevity correlates with a funding model (open-source patronage, nonprofit, B2B, cheap subscription) — not with feature novelty.

---

## Appendix — principal sources (all accessed 10 Dec 2026)

- Anki official: https://apps.ankiweb.net/ · AnkiMobile: https://apps.apple.com/us/app/ankimobile-flashcards/id373493387 · iTunes Lookup IN/US id 373493387: https://itunes.apple.com/lookup?id=373493387&country=in
- AnkiDroid: https://play.google.com/store/apps/details?id=com.ichi2.anki&hl=en_IN · manual: https://docs.ankidroid.org/
- Quizlet: https://play.google.com/store/apps/details?id=com.quizlet.quizletandroid&hl=en_IN · https://en.wikipedia.org/wiki/Quizlet · iTunes Search API: https://itunes.apple.com/search?term=Quizlet+flashcards+study&country=in
- Anki (wiki): https://en.wikipedia.org/wiki/Anki
- PW: https://play.google.com/store/apps/details?id=xyz.penpencil.physicswala&hl=en_IN · https://www.pw.live/neet/batches · https://www.pw.live/neet/class-12/batches/lakshya-neet-2027-018988 · https://www.pw.live/neet/dropper/batches/yakeen-neet-2027-177201
- Vedantu: https://play.google.com/store/apps/details?id=com.vedantu.app&hl=en_IN · https://www.vedantu.com/neet/neet-courses · https://www.vedantu.com/
- Testbook: https://play.google.com/store/apps/details?id=com.testbook.tbapp&hl=en_IN · https://testbook.com/pass
- Embibe: https://play.google.com/store/apps/details?id=com.embibe.student&hl=en_IN · https://www.embibe.com/exams/neet
- Toppr/BYJU'S/Aakash: https://play.google.com/store/apps/details?id=com.toppr.toppr_ask&hl=en_IN · …id=com.byjus.thelearningapp… · …id=com.byjus.aakash.thelearningapp… · …id=com.aakash.jee.neet.app…
- Unacademy: https://play.google.com/store/apps/details?id=com.unacademyapp&hl=en_IN
- Khan Academy: https://play.google.com/store/apps/details?id=org.khanacademy.android&hl=en_IN · https://en.wikipedia.org/api/rest_v1/page/summary/Khan_Academy
- ALLEN: https://play.google.com/store/apps/details?id=digital.allen.study&hl=en_IN
- Forest: https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN · https://www.forestapp.cc/ · iTunes id 866450515
- one sec: https://play.google.com/store/apps/details?id=wtf.riedel.onesec&hl=en_IN · https://one-sec.app/ · https://one-sec.app/platforms/ · https://riedel.wtf/one-sec/
- Freedom: https://play.google.com/store/apps/details?id=to.freedom.android2&hl=en_IN · https://freedom.to/pricing
- StudyLock: https://play.google.com/store/apps/details?id=com.sophossoft.studylock&hl=en_IN
- OMR: https://play.google.com/store/apps/details?id=com.ekodroid.omrevaluator&hl=en_IN · …id=in.rankguard.mcqmarker… · …id=com.omrgrader… · …id=com.famesun.omr… · Play searches q=NEET+OMR+sheet+checker, q=OMR+sheet+practice+NEET (hl=en_IN)
- Mistake log: …id=com.wallex.yanlisdefterim… · …id=com.mony.mistakevault… · Play search q=mistake+diary+error+notebook+study
- Formulas: …id=com.jeemate.neetformulas… · …id=com.jeemate.jeeformulas… · …id=com.physicswithrakesh.formularacing… · Play search q=NEET+JEE+formulas+revision
- Wikipedia REST summaries: Physics_Wallah, Vedantu, Unacademy, Toppr (redirects to BYJU'S), Khan_Academy, Forest_(app) via https://en.wikipedia.org/api/rest_v1/page/summary/<Title>
- iTunes Search API (IN/US): terms "Memorize spaced repetition", "Memorize", "Quizlet flashcards study", "Forest focus", "one sec app blocker", and brand terms for PW/Vedantu/Testbook/Unacademy/Embibe/Khan Academy (country=in)
- Play Store search pages (hl=en_IN unless noted): Physics Wallah; Vedantu NEET JEE; Testbook NEET mock test; Embibe NEET JEE; Unacademy NEET JEE; Khan Academy; Toppr app; Forest focus study timer; one sec app blocker; Study Lock focus lock phone; Memorize spaced repetition; Memorize vocabulary UCL; Memorize UCL flashcards (hl=en_US)

*End of report. Unknowns are stated as unknown throughout; no download/user figure appears above without its source and as-displayed band or dated claim.*
