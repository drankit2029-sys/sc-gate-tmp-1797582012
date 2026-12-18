# M1 spike — iOS FamilyControls readiness note

**Date accessed (all web sources):** 2026-12-10 · **Repo:** `study-companion-v2` ·
**Status:** documentation only; no code changed by this note. Baseline checked
2026-12-10: `ios/Runner.xcodeproj/project.pbxproj` sets
`IPHONEOS_DEPLOYMENT_TARGET = 15.0` (3 configs) and `ios/` contains **no**
FamilyControls / DeviceActivity / ManagedSettings / App Group references
(local grep, 2026-12-10). Internal plan references are to `FEATURE_SET.md`
§5.3 / §8.3 / §9 (R6, O1) and `research/04-platform-feasibility.md` §3.2.

**Rule used throughout:** every external factual claim carries a URL to a
source fetched 2026-12-10. Anything a fetched source does not state is marked
**UNVERIFIED** — not guessed. No prices and no Apple review timelines are
stated anywhere in this note.

---

## 1. What Apple actually reviews for the distribution Family Controls entitlement

**The documented core, in full.** "Before you distribute an app that uses
Family Controls, your Apple Developer Account Holder must request permission
to use the `com.apple.developer.family-controls` entitlement"; "If your app
includes a Screen Time API app extension such as Device Activity Monitor,
Device Activity Report, Shield Action, or Shield Configuration, submit the
same request for the extension"; and, on outcome, "Apple reviews your app,
and if it's approved, adds the entitlement to your developer account using
managed capabilities" — with status then shown in Certificates, Identifiers
& Profiles, where the info dialog must show the distribution methods you
need under Provisioning Support.
https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement
That page's abstract frames the filing as: "Register your app and its Screen
Time API app extensions to use Family Controls." (same URL).

**Two filing routes, both documented** (same page as above):

1. The contact request form:
   https://developer.apple.com/contact/request/family-controls-distribution
2. The Capability Requests tab in Certificates, Identifiers & Profiles
   (https://developer.apple.com/account/resources/), per the note on the
   requesting page and the Account help page
   https://developer.apple.com/help/account/capabilities/capability-requests/

**Eligibility — what is documented.** Managed capabilities are "app services
that need an entitlement assigned to your account by Apple before you can
enable them. To access these capabilities, your app must meet specific
criteria and follow defined terms and conditions." The required role is
**Account Holder**; for organisation enrolments the Account Holder submits
on behalf of the team, and after assignment "the managed capability can be
added to your Xcode targets by program members with access to Certificates,
Identifiers & Profiles." The documented flow is: Identifiers → click the App
ID → Capability Requests tab → Request → "Submit the request form for the
capability. Be sure to read the criteria used to validate each request to
confirm that your app meets the requirements."
https://developer.apple.com/help/account/capabilities/capability-requests/

**Development vs distribution.** Apple states the entitlement can be
accessed "through the Apple Developer Program during development," while
"To distribute your app, you need an entitlement that enables distribution.
When you submit your app to TestFlight and the App Store, request permission
to use the [`com.apple.developer.family-controls`] entitlement. This
entitlement supports provisioning profiles for development, Ad Hoc, and App
Store distribution," with the same request submitted for any Screen Time API
extension.
https://developer.apple.com/documentation/xcode/configuring-family-controls
Managed-capability provisioning mechanics (assigned capability → enable in
Xcode, automatic signing creates profiles including the entitlement):
https://developer.apple.com/help/account/reference/provisioning-with-managed-capabilities

**Typical review content / timeline — the honest answer is "not published."**

- **No SLA is stated** in the requesting page, the configuring page, or the
  Capability Requests help page fetched 2026-12-10 (same URLs above). The
  absence of a timeline is itself the documented fact; no duration is
  asserted here, and none should be planned around.
- **Exact request-form fields/content: UNVERIFIED.** The contact URL above,
  fetched unauthenticated on 2026-12-10, redirects (HTTP 200) to Apple
  sign-in (`idmsa.apple.com/IDMSWebAuth/signin.html?…path=%2Fcontact%2Frequest%2Ffamily-controls-distribution`);
  the form is behind an Account Holder sign-in session, so its fields could
  not be read in this spike. The only form facts visible publicly are the
  documented flow steps (per-App-ID selection in the Capability Requests tab,
  then a request form, then criteria to read before submitting — Capability
  Requests help URL above). Any list of specific questions (use-case
  justification, demo, screenshots, etc.) would be invented at this point;
  capturing the verbatim fields is trial exit criterion E6 (§4).
- **FamilyControls-specific eligibility criteria: UNVERIFIED.** The generic
  "specific criteria" wording and "read the criteria used to validate each
  request" (Capability Requests help URL above) are all the fetched public
  pages state; no criteria list for Family Controls appears in the
  requesting or configuring pages fetched 2026-12-10 (URLs above).
- **Whether a working app artefact is required at filing: UNVERIFIED.**
  "Apple reviews your app" and "Register your app and its Screen Time API app
  extensions" (requesting page above) imply a registered app/extensions exist,
  and the Capability Requests flow is per-App-ID — but no fetched page states
  that an uploaded binary, TestFlight build, or demo is required at filing,
  and none states the opposite. This unknown is exactly what the §4 filing
  rule is derived to handle conservatively.

## 2. Extension targets a Flutter app must hand-build

Apple's Xcode configuring doc lists the Screen Time API extension templates
explicitly: "If you add a new target in your Xcode project using a Screen
Time API extension template such as Device Activity Monitor, Device Activity
Report, Shield Action, or Shield Configuration, Xcode enables Family
Controls automatically," and the capability must be configured "for the App
ID of your app and its Screen Time API app extensions."
https://developer.apple.com/documentation/xcode/configuring-family-controls

| Target (hand-built Swift) | Principal class / framework | Required for shield-on-block-attempt? |
|---|---|---|
| **DeviceActivityMonitor** extension | Subclass `DeviceActivityMonitor`; "provides the entry point into a device activity monitor extension… designate your subclass as the principal class" https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor | **Required for scheduled/threshold shielding.** Receives `intervalDidStart`/`intervalDidEnd`, `eventDidReachThreshold` and warnings https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor — the callbacks at which the design applies/removes shields. Note the system limitation: methods fire only "when the device is in use" https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter |
| **ShieldConfiguration** extension | Subclass `ShieldConfigurationDataSource` (ManagedSettingsUI) https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource | **Required for any custom shield.** This is the extension that returns the shield's appearance (title/icon/button) when a shielded app is opened; the system falls back to a default appearance only for methods not overridden or if overridden methods take too long (same URL). Runs sandboxed: "prevents your extension from making network requests" (same URL). |
| **ShieldAction** extension | Subclass `ShieldActionDelegate` (ManagedSettings) https://developer.apple.com/documentation/managedsettings/shieldactiondelegate ; actions include `primaryButtonPressed`, `secondaryButtonPressed` https://developer.apple.com/documentation/managedsettings/shieldaction | **Required for custom shield-button behaviour** (e.g. primary button opens the app / dismisses). "Subclass … to allow client extensions to respond to user actions on a shield"; the system identifies shielded content by token, not name, for privacy (same delegate URL). |
| **DeviceActivityReport** extension | `DeviceActivityReportExtension` https://developer.apple.com/documentation/deviceactivity/deviceactivityreportextension rendering a `DeviceActivityReport` view https://developer.apple.com/documentation/deviceactivity/deviceactivityreport | **Not required for shielding.** Required only to surface usage reports in-app, because raw usage is provided to the report extension, not the main app (same URLs). Deferrable; also the only target with an iOS 16.0 floor (§5). |
| Main app target (Flutter Runner) | `AuthorizationCenter`, `FamilyActivityPicker`, `DeviceActivityCenter`, `ManagedSettingsStore` (all cited below) | **Required.** Hosts authorisation, the picker, monitoring start, and shield settings. In Flutter these must be reached from a hand-written Swift platform channel hosting native views/controllers — the extensions themselves cannot be written in Dart. |

**Shield mechanics.** `ManagedSettingsStore.shield` is "Settings that affect
what activities the system covers with a shielding view on this device"
https://developer.apple.com/documentation/managedsettings/shield and the
store page warns the system "doesn't guarantee that the settings you specify
govern the device's behavior" (effective state is system's, influenced by all
settings) https://developer.apple.com/documentation/managedsettings/managedsettingsstore

**Authorisation flow.** The Family Controls capability must be added before
calling authorization APIs; for a child, a parent/guardian in the same Family
Sharing group approves via an authentication sheet; for an individual, the
device owner approves with biometric (Face ID / Touch ID) authentication; a
child authorised by a parent/guardian cannot delete the controlling app or
sign out of iCloud while authorised.
https://developer.apple.com/documentation/familycontrols ·
https://developer.apple.com/documentation/familycontrols/authorizationcenter
(The newer `requestAuthorization(for:)` API is iOS 16.0+:
https://developer.apple.com/documentation/familycontrols/authorizationcenter/requestauthorization(for:))

**Picker → token flow (never bundle IDs).** `FamilyActivityPicker` lets users
"specify applications, web domains, and categories without revealing their
choices to the app"; confirmed selections update a `FamilyActivitySelection`
binding immediately, and "the system uses opaque values to represent the
selections. Your app passes the selected values to the appropriate instances
and methods from the [ManagedSettings] and [DeviceActivity] frameworks."
https://developer.apple.com/documentation/familycontrols/familyactivitypicker
`FamilyActivitySelection` "holds opaque values that represent categories,
applications, and web domains selected by the user" and — load-bearing risk —
"if a user, parent, or guardian revokes authorization of your app, any tokens
that [it] provided while your app was authorized are voided."
https://developer.apple.com/documentation/familycontrols/familyactivityselection
`ApplicationToken` is likewise a privacy-preserving representation usable "to
restrict and filter device applications without access to personal user data"
https://developer.apple.com/documentation/managedsettings/applicationtoken —
there is no path in these frameworks from a user-chosen app to a bundle-ID
string the developer supplies. How tokens are encoded for persistence across
launches was not stated in the pages fetched for this spike: **UNVERIFIED**
(trial must prove it, §4 E4).

**App Group sharing.** An app group "allows multiple apps developed by the
same team to access one or more shared containers" and "share data between an
app extension … and its host app," including the shared UserDefaults database
and the group's container directory; container IDs begin with `group.`
https://developer.apple.com/documentation/xcode/configuring-app-groups
This is the documented bridge the main app and the hand-built extensions use
to exchange state (e.g. "due cards finished ⇒ focus earned" must be readable
by extension processes, which cannot call into Dart).

**Minimal required set for shield-on-block-attempt:** DeviceActivityMonitor +
ShieldConfiguration + ShieldAction + App Group + main-app
auth/picker/store/channel. DeviceActivityReport is the only deferrable target.

## 3. Flutter integration reality: `screen_time_kit` vs hand-built

**Live pub.dev state, fetched 2026-12-10**
https://pub.dev/packages/screen_time_kit : version **0.1.0**, published
**2 Jul 2026**, **0 likes**, **140 pub points**, **26 downloads** as displayed
(volatile; the page does not label a period in the fetched text), publisher
**unverified uploader**, MIT licence, platforms Android + iOS.

**Its own README limits** (same URL): on iOS, `getAppUsage()` returns
`PlatformNotSupportedException` "until you add [a DeviceActivityReportExtension
target]" plus an App Group in Xcode; iOS requires deployment target 16.0 per
its setup steps; blocking "targets apps the user picks via Apple's
`FamilyActivityPicker` (opaque `ApplicationToken`s), not bundle-id strings";
App Store distribution needs the Family Controls (Distribution) entitlement,
without which its calls raise `EntitlementMissingException`; on Android limits
are soft (no OS block API).

**Recommendation: hand-built native extensions + own thin platform channel;
do not depend on `screen_time_kit` for the Tier-2 iOS build.** Reasons:

1. It does not remove the hard part: the README itself requires the same
   hand-added Xcode extension targets + App Group (§2 above), so the
   schedule saving is confined to the thin main-app wrapper — consistent with
   `FEATURE_SET.md` §5.3 ("at best a thin wrapper; hand-built extensions
   budgeted regardless") and `research/04-platform-feasibility.md` §3.2.
2. Adoption/maintenance signal is minimal today (0.1.0, 0 likes, 26
   downloads displayed, unverified publisher — pub.dev URL above), which is
   the wrong risk profile for the one feature that is entitlement-gated.
3. API-shape tension to audit before any reliance: its quick-start calls
   `setAppLimit('com.instagram.android', …)` with bundle-id-like strings,
   while its own iOS notes say shielding targets picker-issued tokens
   (pub.dev URL above). How (or whether) its Dart API converts between the
   two on iOS is **UNVERIFIED** from the fetched page. Revisit only if a
   later maintained release proves a token-native shield API in the §4 trial.

**`home_widget` relevance: none for shielding** — it bridges Dart data to
WidgetKit/Glance home-screen widgets and provides no DeviceActivity /
ManagedSettings shield API. https://pub.dev/packages/home_widget

## 4. M1 trial-slot plan (T0+4–7 wks, ≤2 focused days)

Plan constraints are internal, from `FEATURE_SET.md`: M1 spans cumulative
T0+4–7 wks including this spike (≤2-day macOS trial) (§8.1); the trial is
"a dating artefact, **not** Tier-2 spend pulled forward" (§5.3); a dated
named-provider quote must be on file **before** the slot opens, and the
owner-set ₹ runner envelope in §9-O1 is currently a deliberate blank to be
filled before any runner slot opens (§8.3, §9-O1). **Gate before opening the
slot:** (i) dated quote from ≥1 named provider on file, (ii) owner ₹ envelope
recorded in §9-O1; cheapest compliant quote over envelope ⇒ slot slips until
written raise or cheaper quote — no silent over-envelope start (§8.3). If the
envelope is still blank at T0+4, the slot does not open.

**Named providers — existence re-fetched 2026-12-10 (HTTP 200), no prices
quoted here by design; re-fetch at quote time, pages are volatile:**

- GitHub Actions — https://github.com/pricing ·
  https://docs.github.com/en/billing/concepts/product-billing/github-actions
- Codemagic — https://codemagic.io/pricing/
- Bitrise — https://bitrise.io/pricing

(All three pages fetched live 2026-12-10; `FEATURE_SET.md` §8.3 cites the
same providers for exactly this existence-only purpose.)

**Checklist.**

*Pre-slot (Linux VM, no runner spend):*

- [ ] Record dated quote(s) + owner ₹ envelope (§9-O1) — gate above.
- [ ] Confirm the **Account Holder** (required role:
  https://developer.apple.com/help/account/capabilities/capability-requests/)
  is available at trial exit to read/file the real form (E6).
- [ ] Freeze trial scope to §2's minimal required set; DeviceActivityReport
  is explicitly optional/compile-probe only.
- [ ] Decide the deployment-target question (§5): current project is 15.0;
  required shield targets are all 15.0, Report is 16.0.

*On the macOS CI runner (≤2 focused days):*

- [ ] Day 1: add DeviceActivityMonitor, ShieldConfiguration, ShieldAction
  targets from Xcode templates (Family Controls auto-enabled per template:
  https://developer.apple.com/documentation/xcode/configuring-family-controls);
  register/enable one App Group on app + all extension targets
  (https://developer.apple.com/documentation/xcode/configuring-app-groups);
  enable Family Controls capability per target; stub
  `intervalDidStart`/`eventDidReachThreshold`, shield configuration, and
  shield-action handlers; wire a minimal Flutter→Swift channel
  (request authorization §2, present picker, start monitoring, apply/clear
  `ManagedSettingsStore.shield`).
- [ ] Day 2: fix build/signing (dev profiles only — distribution profiles
  await entitlement assignment, §1); run token round-trip and, if a physical
  device is available to the trial, the live shield checks (E3–E5); archive
  CI logs/screenshots; Account Holder captures the real request-form fields
  and criteria verbatim (E6) or records why not.

**Exit criteria (PASS / PARTIAL / FAIL recorded per item in the M1 gate note):**

| # | Criterion | PASS evidence |
|---|---|---|
| E1 | **Scaffold builds** | `flutter build ios` + all extension targets compile green on the macOS runner; Xcode project opens with no manual fixes beyond this checklist |
| E2 | Entitlement plumbing (dev) | Family Controls capability on app + every extension target; App Group enabled everywhere; dev provisioning resolves (distribution explicitly **not** expected pre-approval, §1) |
| E3 | Auth + picker | `AuthorizationCenter` request handled (granted/denied) and `FamilyActivityPicker` presents from Flutter via the native host, yielding a `FamilyActivitySelection` with ≥1 token — **live-device PASS only**; CI/simulator-only evidence is PARTIAL (simulator behaviour for these APIs is **UNVERIFIED** in this spike) |
| E4 | **Picker token round-trips** | Selection persisted via App Group, reloaded after relaunch, reapplied to `ManagedSettingsStore.shield` without re-picking; revocation-voiding handled (https://developer.apple.com/documentation/familycontrols/familyactivityselection) |
| E5 | **Shield fires on simulated schedule** | Short trial `DeviceActivitySchedule` (https://developer.apple.com/documentation/deviceactivity/deviceactivityschedule): monitor start ⇒ shield applied; opening shielded app shows the custom `ShieldConfiguration`; primary button reaches `ShieldActionDelegate`; shield cleared at interval end. **Live PASS requires a physical device** — callbacks fire only when the device is in use (https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter); a CI-only build is PARTIAL, not PASS |
| E6 | Form captured | Account-Holder session records the exact request-form fields + validation criteria verbatim as an addendum (closes §1 UNVERIFIED items), or records the blocker |

**Derived filing-date rule (from §1 unknowns + E1–E6):**

> **File at trial exit iff** E1+E2 PASS **and** (E3–E5 live-device PASS **or**
> E6 shows from the actual form/criteria that no working-build artefact/demo
> is required at filing). **Otherwise defer filing to scaffold-complete
> (M7b)** and record the deferral + accepted delay risk (R6) in the M1 gate
> note. Never file pre-scaffold on the assumption that early filing absorbs
> Apple's timeline — `FEATURE_SET.md` §5.3: "No sentence in r4 implies early
> filing absorbs Apple's timeline," and §1 above: no SLA exists. Even an
> M1 filing derives **no release date**.

## 5. Risks

- **Entitlement denial — specific grounds UNVERIFIED; documented exposure
  points:** the capability requires meeting "specific criteria" read in the
  request flow (https://developer.apple.com/help/account/capabilities/capability-requests/),
  but the FamilyControls criteria themselves are not published in the fetched
  pages (§1). Residual risk areas identified *by inference from documented
  mechanics* (labelled inference, not Apple policy): (a) **use-case fit** —
  the frameworks are framed as parental controls ("Authorize your app to
  provide parental controls on a device":
  https://developer.apple.com/documentation/familycontrols) while Study
  Companion's use is student self-authorisation (the individual-authorisation
  path is API-documented, same URL — but whether entitlement criteria accept
  a focus/study use case is **UNVERIFIED** until E6); (b) filing without a
  reviewable build if the real form/reviewer expects one (**UNVERIFIED**,
  §1 — mitigated by the §4 filing rule); (c) wrong/missing App ID or
  extension registration (same request must cover extensions:
  https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement);
  (d) non-Account-Holder filing (required role, Capability Requests URL above).
- **Review order.** Documented sequence is entitlement-assignment *before*
  distribution use: request → Apple reviews → entitlement appears as
  **Assigned** via managed capabilities → enable in Xcode/profiles
  (https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement ·
  https://developer.apple.com/help/account/reference/provisioning-with-managed-capabilities).
  The configuring doc ties the distribution entitlement to submitting "to
  TestFlight and the App Store"
  (https://developer.apple.com/documentation/xcode/configuring-family-controls),
  so **plan on entitlement approval preceding any TestFlight build that uses
  shielding**; App Store App Review is a downstream submission step whose
  interaction with the entitlement review (and any first-submission
  behaviour) is **UNVERIFIED** in the sources fetched here. A build submitted
  to App Review without the entitlement must not be assumed to acquire it
  through that review.
- **TestFlight/internal constraints.** Same configuring-doc sentence as
  above: internal testing of shield behaviour should be assumed blocked
  until the distribution entitlement is assigned (conservative reading of
  "When you submit your app to TestFlight and the App Store, request
  permission…"). Any internal/external TestFlight distinction is
  **UNVERIFIED** in this spike's sources. Development entitlement is
  documented as accessible during development (same URL), which is what the
  M1 trial (E2) relies on.
- **iOS version floors (introducedAt, fetched JSON metadata 2026-12-10):**
  FamilyControls / AuthorizationCenter / FamilyActivityPicker /
  ManagedSettings / DeviceActivity / DeviceActivityMonitor /
  ShieldConfigurationDataSource / ShieldActionDelegate — **iOS 15.0**
  (https://developer.apple.com/documentation/familycontrols ·
  https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor ·
  https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource ·
  https://developer.apple.com/documentation/managedsettings/shieldactiondelegate);
  **DeviceActivityReport + DeviceActivityReportExtension — iOS 16.0**
  (https://developer.apple.com/documentation/deviceactivity/deviceactivityreportextension),
  as is `requestAuthorization(for:)`
  (https://developer.apple.com/documentation/familycontrols/authorizationcenter/requestauthorization(for:)).
  Current project target is 15.0 (local baseline above): a 15.0 floor covers
  the full shield path but excludes the Report target; raising to 16.0
  includes it. Trial must record this decision explicitly (§4).
- **Revocation voids tokens** (FamilyActivitySelection URL in §2): a user
  revoking authorisation strands prior selections; UX must re-run
  auth+picker rather than assume persistence.
- **Extension sandbox:** shield/report extensions run sandboxed with no
  network requests (https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource ·
  https://developer.apple.com/documentation/deviceactivity/deviceactivityreport),
  so any "solve-to-unlock" decision inside an extension can only read local
  App Group state — server-checked unlock is structurally impossible.
- **No timeline anywhere:** R6 (`FEATURE_SET.md` §9.1) — Apple states no SLA
  (§1); iOS release dating remains "submission-ready + Apple review, no SLA"
  (§8.3). The M1 trial dates the *scaffold*, not Apple's decision.

---

### Sources fetched 2026-12-10 (access log)

Apple (human-readable URLs cited above; JSON renditions via
`developer.apple.com/tutorials/data/documentation/…` used for platform
metadata): requesting-the-family-controls-entitlement · familycontrols ·
authorizationcenter (+requestauthorization(for:)) · familyactivitypicker ·
familyactivityselection · deviceactivity · deviceactivitymonitor (+callbacks) ·
deviceactivitycenter · deviceactivityschedule · deviceactivityreport ·
deviceactivityreportextension · managedsettings · managedsettingsstore ·
managedsettings/applicationtoken · managedsettings/shieldaction ·
managedsettings/shieldactiondelegate · managedsettingsui ·
shieldconfigurationdatasource · xcode/configuring-family-controls ·
xcode/configuring-app-groups · help/account/capabilities/capability-requests ·
help/account/reference/provisioning-with-managed-capabilities ·
contact/request/family-controls-distribution (sign-in redirect, §1).
Pub.dev: packages/screen_time_kit · packages/home_widget.
Providers (existence only): github.com/pricing (200) ·
docs.github.com/en/billing/concepts/product-billing/github-actions (200) ·
codemagic.io/pricing/ (200) · bitrise.io/pricing (200).
Internal: `FEATURE_SET.md` §5.3/§8.1/§8.3/§9; `research/04-platform-feasibility.md` §3.2.
