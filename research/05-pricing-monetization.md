# Study Companion v2 — Pricing & Monetization Research (Stage 1, Agent 5/5)

**Question under test:** Provisional hypothesis — *offline-first, no accounts, no ads,
no billing, no analytics* — for a Flutter app for NEET/JEE aspirants in India (all
devices), solo/small team. Challenged/defended below with live marketplace evidence.

**Accessed:** Dec 2026 (all sources below fetched Dec 2026 unless a review's own
date is quoted). **Method:** built-in web search failed (HTTP 402 on every query,
as warned); all evidence is from direct `webfetch`/curl of vendor pricing pages,
Google Play (India locale, `hl=en_IN`), Apple App Store (IN/US) pages and the
iTunes Search API, and official Google/Apple policy pages. Play Store review
counts and ratings vary slightly between fetches of the same page on the same
day (dynamic page); ranges are reported where seen. PW batch prices come from
the `fee` object embedded in pw.live page data (list `price` vs discounted
`total` field, which carries paise decimals from the discount computation —
e.g. `total: 3499.2`); displayed rounded prices were not separately visible in
fetched text. Apple pages intermittently returned HTTP 429; successful fetches
are cited. NPCI (UPI) pages returned 403/empty to the fetcher — **no UPI volume
figure is cited anywhere in this report**; UPI evidence rests on vendor-stated
payment methods only. Quizlet's own site (quizlet.com/plus) returned 403;
Quizlet prices rest on App Store listings instead.

**Key to verdicts:** Every price below is a *fetched listing price*, tagged
list vs promotional where both were seen. "Not publicly listed / gated, found
none" is used where a vendor hides price behind login/enquiry.

---

## 1. Price table — comparable apps (live listings, Dec 2026)

### 1a. Indian NEET/JEE & exam platforms (all free-to-install apps; courses sold as bundles/passes)

| App / offer | Free tier (as listed) | Paid price (INR, as listed) | Type | Source (accessed Dec 2026) |
|---|---|---|---|---|
| **Physics Wallah — Yakeen NEET 2.0 2027** (dropper batch) | Free batches + YouTube funnel (see below) | List **₹6,000**; page-data discounted total **₹3,499.20** (42% discount in data) | One-time course fee for exam-cycle batch (live+recorded, DPPs, tests) | https://www.pw.live/neet/dropper/batches/yakeen-neet-2-0-2027-321850 |
| **PW — NEET 360** (Class 12 + dropper) | as above | List **₹5,300**; total **₹1,999.20** (62%) | Course fee | https://www.pw.live/neet/class-12/batches/neet-360--for-class-12th-and-dropper--138750 |
| **PW — Arjuna NEET 2027** (Class 11) | as above | List **₹6,000**; total **₹2,199.20** (63%) | Course fee | https://www.pw.live/neet/class-11/batches/arjuna-neet-2027-014187 |
| **PW — Lakshya NEET 2027** (Class 12) | as above | List **₹6,000**; total **₹1,499.20** (75%) | Course fee | https://www.pw.live/neet/class-12/batches/lakshya-neet-2027-018988 |
| **PW — Lakshya JEE 2.0 2027** (Class 12) | as above | List **₹5,500**; total **₹1,499.20** (73%) | Course fee | https://www.pw.live/iit-jee/class-12/batches/lakshya-jee-2-0-2027-804341 |
| **PW — Lakshya JEE in English 2027** | as above | List **₹6,300**; total **₹999.20** (84%) | Course fee | https://www.pw.live/iit-jee/class-12/batches/lakshya-jee-in-english-2027-348091 |
| **PW — Manzil JEE 2027** (Class 12) | Plan price **₹0** in page data (a free batch) | ₹0 | Free batch | https://www.pw.live/iit-jee/class-12/batches/manzil-2027-535524 |
| **PW app** (Play IN / App Store IN) | Free install; free YouTube + listed free NEET batches (e.g. UMMEED, NCERT Line-by-Line on https://www.pw.live/neet) | In-app purchases labelled on Play; per-item range **not reliably attributable** from fetched Play page data (see §1c note) — do not cite a range for PW | Course fees via web/app | Play: https://play.google.com/store/apps/details?id=xyz.penpencil.physicswala&hl=en_IN (4.7★, 13.5L–14.4L reviews across fetches, 5Cr+ downloads as displayed) |
| **PW NSAT scholarship** | Registration free; "Win up to 100% Scholarship" on Vidyapeeth offline batches + cash prizes (page claim) | — | Scholarship funnel | https://www.pw.live/scholarship/vidyapeeth/nsat |
| **Testbook Pass** (yearly) | Free live classes/tests on website; paywalled test series otherwise | List **₹1,199**, promotional **₹799** ("33% OFF"), valid **365 days**. Covers 1,50,000+ mock tests incl. IIT-JEE/NEET per FAQ. Non-refundable; no account sharing | Subscription (annual pass) | https://testbook.com/pass |
| **Vedantu** (NEET/JEE courses) | Free NCERT/study material on website (extensive nav-indexed material listed) | **No course fee publicly listed** on fetched pages (gated). Only figures found: courses "Starting @ **₹1,350**" (unit not stated in fetched snippet) and 1-teacher-1-student classes "start from **₹800 per hour**" | Course fee / per-hour tutoring | https://www.vedantu.com/neet ; Play: https://play.google.com/store/apps/details?id=com.vedantu.app&hl=en_IN (4.4★, ~3.8–4.0L reviews, downloads band displayed as 5Cr+, "In-app purchases" label, no "Contains ads" label string found) |
| **Embibe** | Free registration; content increasingly subscription-gated (review evidence §3) | **₹799/month** for "6 apps and unlimited learning" — stated by Embibe support in a reply on its Play listing (13 Jul 2026). No vendor pricing page found (embibe.com is JS-only to fetcher; /pricing, /plans, /subscription returned 404) | Subscription (monthly) | Play: https://play.google.com/store/apps/details?id=com.embibe.student&hl=en_IN (3.9★, ~13–14K reviews, 50L+ downloads; neither "Contains ads" nor "In-app purchases" label string in fetched text) |
| **Unacademy** (NEET/JEE goals) | Free classes/content on web; subscription for structured courses ("One subscription gets you access to all live and recorded classes" — homepage) | **No ₹ price found** on fetched goal/pricing pages (https://unacademy.com/goal/neet-ug/YOTUH and /pricing returned no price strings — gated). Play page data main-segment per-item range: **₹4.00–₹18,000.00 per item**. A reviewer states they spent ₹24,999 on a CA Intermediate subscription (22 Nov 2026 review — anecdotal spend, NOT a list price) | Subscription (course bundles) | Play: https://play.google.com/store/apps/details?id=com.unacademyapp&hl=en_IN (4.1★, ~12.1–12.6L reviews, 10Cr+ / 100M+ downloads, "In-app purchases" label) |
| **ALLEN** app | Free install companion | **No ₹ price and no ads/IAP label string found** in fetched Play text | Coaching-bundled companion (price gated to institute enrolment — none found publicly) | Play: https://play.google.com/store/apps/details?id=digital.allen.study&hl=en_IN (4.6★, 47.8K reviews, 1Cr+ downloads) |
| **Aakash** app (JEE/NEET) | Free install | **No ₹ price and no ads/IAP label string found** in fetched Play text | Coaching-bundled companion | Play: https://play.google.com/store/apps/details?id=com.aakash.jee.neet.app&hl=en_IN (3.8★, 1.04K reviews, 5L+ downloads) |

### 1b. Study tools — FSRS/flashcards & focus blockers (the direct category for Study Companion)

| App | Free tier limits (as listed) | Paid price (as listed) | Type | Source (accessed Dec 2026) |
|---|---|---|---|---|
| **AnkiMobile** (iOS) | No free tier on iOS; sync free, "no subscription, no sync fees" | **₹2,499 (IN) / $24.99 (US)**, one-time; "Buy once… Family Sharing"; purchase "directly supports the open-source project that keeps Anki desktop free" | **Paid upfront, one-time** | https://apps.apple.com/in/app/ankimobile-flashcards/id373493387 ; iTunes lookup id 373493387 (IN ₹2,499; US $24.99) |
| **AnkiDroid** (Android) | Fully free, open source; 1Cr+ downloads | ₹0 (no IAP/ads labels found) | Free (community) | https://play.google.com/store/apps/details?id=com.ichi2.anki&hl=en_IN (1.55L–1.69L reviews across fetches) |
| **Quizlet** | Free with ads (Play "Contains ads"); Learn/Test modes become subscription-gated mid-use (review evidence §3) | App Store IN IAP: **Plus ₹699**, **Plus ₹2,999**, Teacher ₹2,299, Go ₹2,999 (durations **not labelled** in fetched listing text). App Store US: Plus **$9.99** and **$44.99**, Plus Unlimited $44.99, Teacher $35.99 (durations likewise unlabelled). Play IN main-segment range ₹7.00–₹3,150 per item (₹7 minimum unexplained in listing — reported as displayed, not interpreted) | Subscription (multi-SKU) + ads on free | https://apps.apple.com/in/app/quizlet-more-than-flashcards/id546473125 ; https://apps.apple.com/us/app/quizlet-more-than-flashcards/id546473125 ; Play: https://play.google.com/store/apps/details?id=com.quizlet.quizletandroid&hl=en_IN (4.3★, ~8.6–9.3L reviews, 5Cr+ downloads, "Contains ads" + "In-app purchases") |
| **Forest** | Free forever, no card/expiry: focus timer, Deep Focus app-blocking, Plant Together, Time Guard for **1** app/site, **1** Mindful soundscape, classic trees | Plus subscription (price **deferred to stores by vendor**: "Plus pricing varies by region and platform. Please check the App Store or Google Play"). App Store US IAP: **Monthly (Early Bird) $5.99**, **Annual (Early Bird) $35.99**, consumable coins $0.99–$21.99. Play IN main-segment range **₹90.00–₹2,499.00 per item**. Historical **Pro one-time purchase discontinued** for new users; existing Pro holders keep it permanently ("status does not expire") | Freemium → subscription; legacy one-time grandfathered; coin consumables | https://www.forestapp.cc/ (plans + FAQ JSON-LD); App Store US id 866450515; Play: https://play.google.com/store/apps/details?id=cc.forestapp&hl=en_IN (4.5★, ~7.7–8.2L reviews, 50M+ downloads, "Contains ads" + IAP; vendor claims 60M+ downloads) |
| **one sec** | Free: breathing interruption for **one app**. FAQ: "Essentials are free"; "no investor pressure to push ads or analytics into the app" | Pro (1-week free trial): App Store US IAP **1 Month $6.99, 1 Year $19.99, Lifetime $99.99**; Family $9.99/mo, $29.99/yr, Lifetime $149.00. Play IN main-segment range **₹85.00–₹9,999.00 per item**. "If cost is a barrier, just reach out to customer support" (FAQ) | Freemium subscription **+ lifetime one-time option** | https://one-sec.app/ (FAQ) ; https://one-sec.app/faq/ ; App Store US id 1532875441; Play: https://play.google.com/store/apps/details?id=wtf.riedel.onesec&hl=en_IN (4.5★, ~46K reviews, 10L+ downloads, IAP label, no ads label) |
| **Freedom** | Free $0: block apps/websites/entire internet, sync sessions, **unlimited devices**, custom blocklists, Mac/Win/iOS/Android/Chrome (sessions limited — Premium's "Unlimited Sessions (2+ hours)" implies a free session cap) | Premium **$8.99/month**; yearly displayed as **$3.33/month** (implies ~$39.96/yr billed yearly); **Forever list $199, promotional $99.50** ("50% OFF"); 7-day free trial on yearly. Play IN main-segment range ₹329.00–₹19,500 per item (≈$199 list at top end) | Freemium subscription **+ lifetime one-time option** | https://freedom.to/pricing ; Play: https://play.google.com/store/apps/details?id=to.freedom.android2&hl=en_IN (4.5★, 8.42K reviews, 10L+ downloads, IAP label, no ads label) |

### 1c. Method note on Play "per item" ranges

Google Play pages embed a price range ("₹X – ₹Y per item") in page data for the
main app **and** for every similar-app carousel entry. Ranges were only cited
above where the range token sits in the main app's own data segment (immediately
after its downloads token / developer name). Where attribution was ambiguous
(PW, Vedantu, Embibe, Testbook, ALLEN, Aakash), **no range is cited** — a
recurring ₹299–₹999 range in fetched pages belongs to a similar-app entry
(Filo/BYJU'S-Aakash cluster), not to the apps above. This is precisely why
vendor-page prices (PW batches, Testbook Pass) are the load-bearing numbers.

**Cross-cutting price observations (all from table above):**

1. **Every Indian platform app is free-to-install** on both stores (iTunes IN
   lookup: PW, Vedantu, Embibe, Unacademy, Testbook all "Free"). Nobody in the
   Indian set charges upfront. The only paid-upfront app found is AnkiMobile
   (₹2,499 IN), aimed at a global, largely iOS/professional audience.
2. **Transacted prices are promo prices.** PW page data shows 42–84% discounts
   off list on every paid batch fetched; Testbook advertises ₹799 against
   ₹1,199 list; Freedom's Forever is $99.50 against $199 list; Forest's US
   SKUs are labelled "Early Bird". List prices function as anchors.
3. **Indian student price points cluster at ₹799–₹3,499 per exam-cycle/year**
   (Testbook ₹799/yr promo, Embibe ₹799/**month** as the outlier-expensive
   model, PW promo totals ₹999–₹3,499 per batch, Vedantu from ₹800/**hour**
   for 1:1). A study *tool* (no teacher content) cannot command course prices;
   the relevant anchors are Testbook's ₹799/yr all-tests pass and the
   ₹85–₹90 entry IAPs on Play IN for one sec/Forest.
4. **Lifetime one-time options persist in the focus-tool category** (one sec
   $99.99, Freedom $99.50 promo/$199 list) alongside subscriptions — and
   Forest's abandoned one-time Pro is grandfathered, showing vendors treat
   one-time promises as permanent liabilities.

---

## 2. Monetization models — what actually sustains what

**Content platforms (PW, Vedantu, Unacademy, Testbook, Embibe): freemium funnel
into course/pass sales; none carried a Play "Contains ads" label in fetched
text.** Their revenue unit is the teacher/test-series bundle, sold mostly via
web (Testbook Pass FAQ lists cards/net-banking/wallets and **UPI Autopay**
— "manage or cancel it anytime via your UPI app" — and states sales are final/
non-refundable; PW sells batches on pw.live). Free tiers are marketing:
PW's YouTube channels + free batches, PW NSAT scholarships up to 100% (free
registration), Testbook free live tests, Vedantu's free NCERT material.
This model requires continuous content production (teachers, test series,
doubt support) — it does **not** transfer to a solo-built offline tool, and
its prices (₹999–₹3,499 promo per batch) pay for human teaching, not software.

**Coaching-bundled companions (ALLEN, Aakash): the app is a free retention
surface for classroom fees;** no public in-app price was found in fetched Play
text for either. This model is unavailable to an independent app without an
institute partner.

**Study/focus tools (Quizlet, Forest, one sec, Freedom, Anki): freemium with a
genuinely usable free core, monetised on the margins.** Observed mechanics:
- *Ads on free tier*: Quizlet and Forest (Android) carry Play "Contains ads".
  Users notice and resent promo/upsell intrusion even where no ad label exists
  (Testbook's promo-banner complaint, Unascademy's "many ads during live
  classes" review — §3). For a focus/anti-distraction tool, ads are
  product-contradicting; one sec explicitly markets the opposite ("no investor
  pressure to push ads or analytics into the app", FAQ).
- *Subscription for advanced features*: Forest Plus (analytics, allowlists,
  exclusive trees), one sec Pro (unlimited apps vs free=1 app), Freedom
  Premium (scheduling, locked mode, unlimited sessions), Quizlet Plus
  (Test/Learn modes). **Every one of these keeps the core loop free** — even
  Quizlet's most-complained-about paywall sits on practice modes, not on
  basic flashcards.
- *One-time unlock/lifetime*: AnkiMobile (₹2,499 upfront, funds free desktop/
  Android), Freedom Forever, one sec Lifetime, Forest's legacy Pro.
- *Consumables*: Forest coins (₹90 entry on Play IN; $0.99–$21.99 US) fund
  trees/real-tree planting — a cosmetic sink, not a study feature.

**Which models sustain FSRS/study tools specifically?** The evidence says
freemium-with-free-core sustains them (Forest: free tier for 60M+ claimed
downloads; AnkiDroid free at 1Cr+ downloads subsidised by iOS paid app;
Freedom/one sec thriving on free+Premium). What does **not** appear in this
category: charging for the core spaced-repetition loop, ads as primary
revenue at indie scale, or course-style bundling. The failures documented in
reviews (§3) are all *retrospective* paywalling — features that were free
become paid (Embibe, Quizlet, one sec complaints) — suggesting growth relies
on the free core being trusted as permanent.

---

## 3. Willingness-to-pay & backlash evidence (actual reviews, Play India locale unless noted)

Reviews are anecdotes, not surveys — but they are the only primary-source WTP
evidence obtainable, several with large "helpful" counts. All fetched Dec 2026.

**Paywall backlash (study tools):**
- **Quizlet** — Samantha Uy, 16 Jul 2025 (952 found helpful): thought the Test
  option was free, then hit a subscription wall: *"In America, the payment
  might be a little cheap, but as a Filipino, it's very expensive. This pisses
  me, and not just me, but other broke students too. Why do we need to pay a
  dumb subscription, just to get good grades?"* Direct evidence that a
  US-priced subscription ($9.99/$44.99 SKUs, App Store US) fails low-income
  students — the India SKU structure (₹699/₹2,999) is Quizlet's own answer.
- **Quizlet** — Arthur Alexander Matveychuk, 13 Sep 2026: *"Paid for
  subscription yet all premium features are unavailable on the mobile app…
  I have decided to migrate to another app."* Entitlement-servicing failures
  drive churn to free alternatives.
- **one sec** — Jamie Volle, 3 Jul 2025 (32 helpful): *"They stuck basic
  features behind a paywall which sucks… we are on the hunt for a new one."*
  Developer reply (8 Sep 2025): *"we never took away free features – everything
  that used to be free is still free… if you can't afford it we will find a
  solution."* Both the complaint and the remedy are instructive.
- **Embibe** — Meet Bafna, 6 Jul 2026: *"I gave this app 5 stars in 2022
  because it offered free access… Now almost everything requires a
  subscription… If a subscription is mandatory, don't advertise coins as a
  way to unlock content."* Developer reply states the ₹799/month price (§1a).

**Promo/ads intrusion backlash (Indian platforms):**
- **Testbook** — snehil harsh, 4 Aug 2024 (85 helpful): opening the app brings
  *"promotional banner… two and three promotional ads for their own course…
  This app is all about marketing."* (Note: Testbook's fetched Play text
  carried neither "Contains ads" nor "In-app purchases" label strings, yet
  users experience house promotion as ads.)
- **Unacademy** — Anu Kushwah, 9 Oct 2026: *"It also contains many ads during
  live classes."* — in-class ads pollute the study session itself.
- **Unacademy** — nupur chaudhari, 21 Sep 2026 (25 helpful): telemarketing —
  *"Even if you just download their app, they'll call you 10 times a day…
  no clear option to unsubscribe."* Monetisation-by-harassment destroys trust
  with exactly the parent/student buyer.

**Price-value backlash (Indian platforms):**
- **Unacademy** — Kajal Kumari, 22 Nov 2026: *"I regret spending ₹24,999 on
  Unacademy's CA Intermediate subscription… I have switched to PW now, and I
  find their teaching quality and facilities far better."* (Reviewer-stated
  spend, not a list price.) At ₹24,999 the buyer compares against PW's
  promo-priced batches (₹999–₹3,499 in §1a) and defects.
- **Vedantu** — Sabitha Karri, 4 Dec 2026 (parent): *"They are doing just
  business, attracting a middle class crowd showing a minimal amount of fee…
  once the fee paid they disappeared."* Parents are the payers; "minimal fee"
  anchoring followed by poor support reads as bait-and-switch.
- **one sec** (App Store US review text): *"I would probably pay $15 maximum
  for a lifetime license, not $50"* — US users themselves anchor lifetime
  value far below the $99.99 list price (§1b). Lifetime pricing needs a
  permanently discounted street price.

**Grandfathering / migration risk:**
- **Forest** — Tiffany King, 26 Feb 2025 (279 helpful): bought Pro long ago;
  after an update *"I can't even log in and get all my stuff, despite having
  purchased the pro version ages ago."* Forest's own FAQ promises Pro holders
  keep status permanently (§1b) — the review shows users don't trust this
  during a Pro→Plus migration. Any one-time promise is a forever liability.

**Scholarship / free expectations:**
- PW NSAT: free registration, "up to 100% scholarship" (pw.live/scholarship —
  §1a). Indian aspirants are trained by the market to expect free entry and
  merit discounts, not list-price payment.
- one sec (FAQ + developer reply, above): cost-barrier users are invited to
  contact support for a solution — an indie-viable waiver norm in this
  category. Forest's free tier ("no credit card, no expiration", vendor site)
  sets the same expectation.

**UPI / micro-payment reality:** Testbook Pass (testbook.com/pass FAQ, Dec
2026) sells via Debit/ATM/Credit Card, Net Banking, wallets (Amazon Pay),
and **UPI Autopay** with cancellation via the UPI app — direct vendor evidence
that Indian student subscriptions transact over UPI rails, at ₹799/yr price
points, sold on the web rather than through store billing. (NPCI's own pages
were unreachable to the fetcher — 403/empty Dec 2026 — so no national UPI
volume is claimed here.)

---

## 4. Platform policy constraints (small indie, sourced)

**Google Play — service fees (India today).** Google's Service fees page
(fetched Dec 2026) splits the world: for Australia/EEA/Japan/UK/US, a new
model rolled out 30 Jun 2026 (EEA/UK/US) and 30 Sep 2026 (AU/Japan) —
subscriptions 10% + 5% billing fee (=15% effective) on the first $1M,
other transactions higher (20% + 5% new installs; 25% + 5% existing, or 20%
via external web links). **For "all remaining markets until the updated fees
roll out globally" — the table India falls in as fetched — the fee is 15%
on the first $1M USD/yr (30% above), and 15% flat for auto-renewing
subscriptions regardless of earnings.** Source:
https://support.google.com/googleplay/android-developer/answer/112622

**Google Play — alternative/web billing in India.** Developers serving India
may offer an alternative billing system **alongside** (not instead of) Google
Play Billing; the Play service fee for those transactions is "reduced by 4%"
(Google's wording) — but enrolment requires Play Console onboarding, PCI DSS
certification, fraud-reporting provisions, API integration, and reporting
every authorised transaction within 24 hours. Source:
https://support.google.com/googleplay/android-developer/answer/13306652
For a solo offline app, that compliance surface dwarfs a 4-point saving;
at indie volumes it is not worth it for v1. (Testbook's web/UPI sales model
works because it has a payments team — and even then, see §3 promo backlash.)

**Google Play — target API treadmill.** From 31 Aug 2026, new apps/updates
must target Android 16 (API 36); existing apps must target API 35+ to remain
available to new users on newer Android versions (apps targeting ≤34 become
invisible on newer devices); a one-time extension to 1 Nov 2026 was offered.
Source: https://developer.android.com/google/play/requirements/target-sdk
Implication: *any* Play presence — free or paid — imposes an annual
target-API maintenance tax on a solo maintainer. This is the real recurring
cost of the "remain free" path, not hosting (offline-first has ~zero marginal
server cost).

**Apple — Small Business Program.** 15% commission on paid apps and IAP for
developers with ≤$1M USD proceeds in the prior calendar year (new developers
qualify automatically criteria-wise; must enrol, accept Paid Apps agreement,
list Associated Developer Accounts; re-qualify yearly). Source:
https://developer.apple.com/app-store/small-business-program/
For a sub-$1M indie, Apple and Google (India table) both land at **15%** —
store choice does not change the take rate at this scale. (Apple's standard
(non-programme) rate does not appear in the fetched page text and is not
asserted here.) Apple also means an iOS paid-upfront SKU (the AnkiMobile
model) is administratively trivial — one price, no entitlement server — but
it only monetises iOS users.

**Net policy picture for a small offline indie:** fees are not the binding
constraint (15% either store under thresholds); the binding constraints are
(a) API-target/compile treadmill, (b) alternative-billing compliance burden
if you try to dodge the 15%, and (c) entitlement support load if you sell
subscriptions (Quizlet review, §3).

---

## 5. Verdict — what the evidence supports for v1

**Defend the hypothesis's core (offline-first, no accounts, no ads, no
analytics), amend one word: no *subscription* billing in v1 — but do build an
optional one-time unlock. Fully-free-forever is defensible only as an
explicitly subsidised project, not as a default.**

### Recommended v1 model: free core forever + optional one-time "Lifetime/Supporter" unlock

- **Core loop free forever, offline, no account:** FSRS reviews, own decks,
  basic stats, import/export. This matches every sustained tool in §1b
  (Forest free core, one sec free=1 app but core intervention free, Freedom
  free blocking, AnkiDroid fully free) and sidesteps every backlash pattern
  in §3 (all five paywall complaints target *core features moved behind
  payment*, never optional extras).
- **One-time unlock for non-core extras only** (e.g. advanced analytics,
  themes/icon packs, extra focus-tool depth, priority deck packs) — sold via
  Play/Apple billing at 15% (India table / Apple Small Business, §4), as a
  **device/store entitlement with no account and no server check** — the
  only paid model compatible with the no-accounts/offline hypothesis.
  *Price anchor (recommendation, derived from §1):* in India stores,
  **₹499–₹999 one-time** sits below Testbook's ₹799/**year** pass and PW's
  ₹999+ promo batches (a tool must undercut content), above the ₹85–₹90
  coin-entry IAPs, and far below AnkiMobile's ₹2,499 (a global-pro price
  Indian students demonstrably resist — §3). Ship the entitlement flag in
  v1.0 architecture; enable the store purchase once core retention is
  proven, so v1.0 users are never retro-paywalled.
- **Waiver path:** publish "if cost is a barrier, mail us" (one sec precedent,
  §3) — near-zero cost, converts backlash into trust, fits the scholarship
  expectations PW NSAT trains (§3).

### Trade-offs, model by model

| Model | Evidence for | Evidence against / cost | Fit for offline solo v1 |
|---|---|---|---|
| **Remain fully free / no-ads** (hypothesis as-is) | Max adoption & trust (AnkiDroid 1Cr+ free; Forest free-core scale); zero billing surface; one sec's no-ads/no-analytics positioning is a selling point | Sustainability = maintainer's unpaid time + annual target-API treadmill (§4). Anki sustains free desktop/Android via paid iOS app (₹2,499) — a subsidy this report cannot verify transfers to India (no primary-source NEET/JEE iOS-share figure was found; do not assume it). Forest/Freedom/one sec all *added* paid tiers | ✅ Viable **only if owner explicitly budgets it as subsidised/OSS labour** with a maintenance cadence; dishonest as a silent default |
| **Free core + one-time unlock** (recommended) | Proven in-category: Freedom Forever (₹19,500 Play cap ≈ $199 list, $99.50 promo), one sec Lifetime $99.99, AnkiMobile ₹2,499, Forest legacy Pro. Matches 1–3yr exam lifecycle (students exit; subscriptions churn). No account/server needed. Grandfathering is honoured by Forest's own FAQ | One-time revenue doesn't compound; entitlement promises are permanent (Forest Pro migration complaint, 279 helpful); Indian street price must sit at promo levels (one sec review: "$15 maximum for lifetime") | ✅ Best evidence fit; simple to implement honestly if core/premium line is drawn *before* launch |
| **Freemium subscription** | Highest LTV for global/pro tools (Freedom $8.99/mo, Forest Plus $5.99/mo US) | Worst backlash fit for Indian students: Embibe ₹799/mo + free→paid revolt, Quizlet paywall fury (952 helpful), one sec paywall churn. Forces accounts/entitlement servicing (Quizlet paid-but-broken review). Exam-cycle churn kills renewals | ❌ Defer/reject for v1; revisit only if a server-dependent feature (sync/AI) creates ongoing cost users value |
| **Ads (AdMob)** | Quizlet/Forest Android carry "Contains ads"; zero user payment friction | No primary-source India student-app eCPM was found in this pass — **do not budget ad revenue on assumed rates**. Observed backlash to promo/ads intrusion (Testbook 85 helpful, Unacademy in-class ads) is strong; ads inside a focus/study tool contradict the product. Ads also break the offline/no-analytics stance (ad SDKs phone home) | ❌ Reject for v1 on product grounds; revenue case is unevidenced |
| **Paid upfront (AnkiMobile-style)** | Simplest billing; ₹2,499 IN proven for a beloved global tool; funds free tiers elsewhere | Every Indian comparator is free-to-install (§1 obs.1); Android-first aspirants meet a paywall at install with free substitutes one tap away (AnkiDroid). Works only with iOS-heavy/global audience | ❌ Reject for India-first v1; keep as iOS-only fallback if owner later targets iOS diaspora |
| **Coaching-bundled (B2B)** | ALLEN/Aakash/PW prove institutes bundle apps | Requires an institute partner; app becomes their retention surface, pricing power lost | ⚪ Future partnership option, not a v1 model |

### What would change this verdict

1. **A server-cost feature** (cross-device sync, AI doubt-solving, leaderboards):
   marginal cost/user becomes real → subscription or bundled pricing returns
   to the table (this is Testbook/PW's world). Offline-first v1 deliberately
   avoids creating that cost.
2. **Retention data from v1.0 free launch:** if D30 retention is high but
   one-time conversion <1%, the unlock extras are mis-drawn — fix the
   premium line, don't paywall the core.
3. **A verified India iOS-share figure** for NEET/JEE aspirants (none found
   from a primary source in this pass): if iOS share among the target cohort
   proved large, an AnkiMobile-style iOS-paid SKU becomes worth modelling.
4. **Play's new fee model reaching India** (10%+5% structure, §4): changes
   subscription-vs-one-time math marginally (15% either way at indie scale) —
   not decisive.

**Bottom line:** The marketplace already ran this experiment. Indian students
pay ₹999–₹3,499 (promo) for *teachers*, ₹799/yr for *test series*, and resist
paying monthly for *tools* — while tools that keep the core free and sell
optional extras (Forest, one sec, Freedom, Anki) sustain for years. Study
Companion v2 should keep the hypothesis's spine — offline, no accounts, no
ads, no analytics — replace "no billing" with "no *subscription* billing:
one optional one-time unlock, premium line fixed at launch, core never
paywalled, waivers on request." If the owner prefers zero billing forever,
the honest framing is a subsidised free project with a funded maintenance
budget for the annual Play target-API cycle — not a monetization strategy.

---

## Source index (all accessed Dec 2026)

**Vendor pricing/product pages**
- PW batches: https://www.pw.live/neet/dropper/batches/yakeen-neet-2-0-2027-321850 · https://www.pw.live/neet/class-12/batches/neet-360--for-class-12th-and-dropper--138750 · https://www.pw.live/neet/class-11/batches/arjuna-neet-2027-014187 · https://www.pw.live/neet/class-12/batches/lakshya-neet-2027-018988 · https://www.pw.live/iit-jee/class-12/batches/lakshya-jee-2-0-2027-804341 · https://www.pw.live/iit-jee/class-12/batches/lakshya-jee-in-english-2027-348091 · https://www.pw.live/iit-jee/class-12/batches/manzil-2027-535524 · https://www.pw.live/neet · https://www.pw.live/scholarship/vidyapeeth/nsat
- Testbook Pass: https://testbook.com/pass
- Vedantu: https://www.vedantu.com/neet
- Unacademy: https://unacademy.com/ · https://unacademy.com/goal/neet-ug/YOTUH · https://unacademy.com/pricing (no prices in fetched text)
- Forest: https://www.forestapp.cc/
- one sec: https://one-sec.app/ · https://one-sec.app/faq/
- Freedom: https://freedom.to/pricing

**Store listings (fetched Dec 2026; counts vary slightly between fetches)**
- Play IN (`hl=en_IN`): xyz.penpencil.physicswala · com.testbook.tbapp · com.vedantu.app · com.embibe.student · com.unacademyapp · digital.allen.study · com.aakash.jee.neet.app · com.ichi2.anki · com.quizlet.quizletandroid · cc.forestapp · wtf.riedel.onesec · to.freedom.android2 — all at https://play.google.com/store/apps/details?id=<pkg>&hl=en_IN
- App Store: AnkiMobile IN id373493387 (₹2,499) · Quizlet IN/US id546473125 · Forest US id866450515 · one sec US id1532875441 — https://apps.apple.com/{in,us}/app/… ; iTunes Search/Lookup API (country=in/us) for upfront prices

**Official policy pages**
- Google Play service fees: https://support.google.com/googleplay/android-developer/answer/112622
- India alternative billing: https://support.google.com/googleplay/android-developer/answer/13306652
- Target API requirements: https://developer.android.com/google/play/requirements/target-sdk
- Apple Small Business Program: https://developer.apple.com/app-store/small-business-program/

**Not obtained (recorded as non-findings):** NPCI UPI statistics (403/empty to fetcher); Quizlet web pricing (403); Embibe/Unacademy/Vedantu list-price pages (JS-only/gated — Embibe price rests on its Play-listing developer reply); any primary-source India student-app ad eCPM; any primary-source NEET/JEE iOS device-share figure.
