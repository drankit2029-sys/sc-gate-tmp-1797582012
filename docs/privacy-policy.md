# Privacy Policy – Study Companion

<!--
OWNER ACTION REQUIRED before submission:
- Contact: noxedus2008@gmail.com (section 16).
- Hosting: published at
  https://drankit2029-sys.github.io/study-companion-policy/privacy-policy.html
  (GitHub Pages on drankit2029-sys/study-companion-policy). Regenerate the
  HTML with `python3 docs/render_privacy_html.py` and push it to that repo
  whenever this file changes; use the hosted URL in the store listing and
  in-app summary.
- Data Safety: the Google Play Data Safety declaration must mirror this
  policy (AdMob data, Google Play purchase data, study content not
  collected). Update both together when the SDK, its configuration or the
  billing surface changes.
-->

**Last updated: 2026-12-16**

Study Companion is a study app for competitive-exam preparation (NEET and
JEE), published for Android, iOS and the web, with desktop builds available
as local previews. It is **local-first**: your
study data stays on your device and is not sent to us.

## 1. Summary

- No account, sign-in, server or cloud sync.
- Your study data is stored on your device. Your phone's own backup
  (iCloud on iOS) may copy it - Android's platform backup is disabled for
  this app, and the app never uploads it.
- Android builds show ads from Google AdMob and may offer an optional
  one-time purchase through Google Play Billing. Those Google services
  process limited data as described in sections 7 and 8. The current web
  build has neither.
- On iOS, no ads are shown and no purchases are offered.
- The app itself has no analytics or crash-reporting SDK; AdMob is the only
  third-party advertising SDK, and it runs only where ads are enabled.
- In phone and desktop builds you can export and import your own backup at
  any time (the web build has no backup yet), and uninstalling the app
  removes your data.

## 2. What is stored on your device

The app stores the following in its private application storage (a local
SQLite database plus files for images):

- **Mistake cards** – front/back text, card type (mistake, formula or custom),
  an optional cause code, tags, an optional mistake image, and spaced-
  repetition scheduling state (stability, difficulty, due date).
- **Review history** – one row per review you grade, including the grade and
  the scheduling state after it.
- **Syllabus progress** – chapter/subject ids and the stage you reached.
- **Attempts** – imported paper/CBT attempts, quick-log tallies, scores and
  per-question results.
- **Settings** – preferences such as your desired retention target.
- **Entitlement record** – first install date, v1.0 cohort flag and whether
  the optional one-time unlock is owned. The unlock SKU exists in Android
  builds, but premium extras are not shipped in v1.0 (the purchase is a
  thank-you).

This data is not transmitted to us. It is readable by you through the app and
through the backups you export. On the web build the storage belongs to the
browser: it can evict the database at any time, and the app shows a warning
when the browser is not promising to keep it. Use a phone or desktop build for
lasting data and backups.

## 3. What the app itself does not collect

The app does not collect or request your name, email address, phone number,
contacts, precise location, health data, or your study content. It has no
analytics or crash-reporting library, and it never uploads your cards,
reviews, attempts or progress.

Android builds include the Google AdMob SDK, which processes ad data as
described in section 7. That data is handled by Google, is not stored by
the app, and never includes your study content.

## 4. Camera, photos and notifications

The current build uses these features. Each permission is requested only when
you use the feature that needs it:

- **Camera** – when you photograph a mistake to add it to your vault, the app
  asks for camera access, and the image is stored on your device. It is never
  uploaded. The iOS app declares `NSCameraUsageDescription` for this.
- **Photos** – when you import a mistake image, the app uses the operating
  system's photo picker to let you choose one. It does not request broad
  access to your photo library (the picker runs outside the app and returns
  only what you choose), and the chosen image is copied into the app's own
  storage on your device. The iOS app declares
  `NSPhotoLibraryUsageDescription` because App Store policy requires the
  purpose string for apps that use the picker; the system picker itself asks
  for no library permission.
- **Notifications** – reminders are opt-in. If you enable them, the app asks
  for notification permission and schedules the reminders locally on your
  device. You can turn them off in the app or in system settings.

## 5. Permissions

The app asks for a permission only when the corresponding feature needs it.
Denying a permission disables that feature; the rest of the app keeps working.

## 6. Focus blocker (Android)

On Android, the optional Focus block feature helps you stay off distracting
apps while you study. It uses:

- **Usage access** (`PACKAGE_USAGE_STATS`) to see which app is in the
  foreground. This is a special access you grant in system settings and can
  revoke there at any time.
- **Display over other apps** (overlay) to draw the block screen on top of an
  app you chose to block.
- A **foreground service** while a block session runs, so the block keeps
  working when you switch apps or turn the screen off. Its notification
  carries the Stop action.

The blocker only reads the foreground app's package name; it does not read what
you type or the content of other apps. Foreground-app information is processed
**locally on your device only**. It is never sent to us or to any third party,
is not used for advertising or profiling, and is not stored on a server. The list of apps you choose to block
and the last focus settings stay on your device until you change them, clear
the app's data or uninstall the app; foreground-app information itself is
never stored. An unlock you granted lasts until it expires, even if you stop
the session.

## 7. Advertising (Android)

Ads are served by **Google AdMob** on Android builds only. The current build
loads the banner on Android only (the AdMob Flutter SDK has no web
implementation yet), shows it on home surfaces only (Dashboard and Vault) and
never during an attempt, review, capture or grading flow.

What the AdMob SDK may collect or share (as described by Google for AdMob):

- your device or advertising identifier and similar device signals;
- your IP address, and approximate (coarse, IP-derived) location;
- ad impressions, clicks and other ad interactions;
- diagnostic data about SDK performance and crashes.

What the app stores: **nothing from the ad SDK in its database**. No ad
identifier or ad interaction is written into the app's database, and your
study content is never shared with the ad SDK. The Google consent SDK (UMP)
does keep your consent choice in the app's on-device storage (outside the
database) so it survives a restart; it is not sent to us, and "Delete all my
data" resets it.

Google and its ad partners use this data to serve, measure and limit ads under
Google's own policies:

- Google Privacy Policy: https://policies.google.com/privacy
- How Google uses data in partner apps: https://policies.google.com/technologies/partner-sites

Where required by law (for example in the EEA or UK), a consent prompt is
shown before ads are requested, and you can change your choice in the app or
your device settings. The banner requests non-personalised ads. If the build
you use shows no ads, this section does not apply. There is no ad monetization
on iOS.

## 8. Purchases and billing (Google Play, Android)

On Android the app can offer an optional one-time unlock, handled by **Google
Play Billing**. Google processes the payment; we never see or store your card
or payment details, and no receipt is persisted in the app. We only learn
whether the entitlement is owned, and the app stores that single yes/no flag
locally so it works offline. Refunds and payment disputes are handled by
Google Play.

Web, desktop and iOS builds have no billing in this release: on iOS no ads
are shown and no purchases are offered, so the AdMob and Play Billing
sections above describe the Android build only.

## 9. Children and age

Study Companion is intended for an audience aged **13 and over** and is not
directed at children under 13. We do not knowingly collect information from
children under 13. If a parent or guardian believes a child has provided
information, contact us and we will help you delete it (uninstalling the app
removes the local data).

## 10. Backup, export and deletion

- **Export/backup** – in the Android, iOS and desktop builds you can export
  your database and images as a zip file from within the app (Settings →
  Data). You choose where it goes; it is not sent to us. Backups are not
  encrypted, so store them somewhere safe. The web build currently has no
  backup export or import; use a phone or desktop build for that.
- **Import** – you can restore a backup zip you picked. The app asks you to
  confirm first, because import replaces the study data currently on the
  device.
- **Device backups** – your phone's own backup (iCloud on iOS, Google on
  Android) may keep a copy of app data until it is replaced; the app itself
  never uploads one, and Android's platform backup is disabled for it.
- **Deletion** – you can delete individual cards in the app. Settings →
  "Delete all my data" removes every mistake, review, attempt, syllabus tick,
  setting and saved photo from the device, and stops any focus block; your
  install record (used for the v1.0 cohort) is kept. Uninstalling the app or
  clearing its data deletes the rest. Because we hold no copy, we cannot
  recover your data for you after deletion.

## 11. Retention

We retain no server-side copy of your study data, so there is nothing for us
to retain or delete. Data on your device stays until you delete it or
uninstall the app. Ad and purchase records held by Google are retained under
Google's policies.

## 12. Security

Your data is kept in the app's private sandbox, protected by your device's
operating-system permissions. No method of storage is perfectly secure, so
keep your device and your exported backups protected.

## 13. International users

Your study data is processed on your own device. Where Google handles ad or
payment data, it does so under its own terms and policies, including
cross-border transfers described there.

## 14. Google Play Data Safety

The Data Safety section of the Google Play listing describes the same data
handling as this policy: the data the AdMob SDK processes (device or other
IDs, approximate location, app interactions and diagnostics, for advertising),
the purchase data handled by Google Play, and the fact that study content is
not collected. If the SDK, its configuration or the billing surface changes,
that section is updated together with this policy.

## 15. Changes to this policy

We may update this policy as features ship. The current version is always in
this file in the app's source repository, with the "Last updated" date above.
The same file is the canonical policy referenced from the in-app summary.

## 16. Contact

Questions or requests about privacy: **noxedus2008@gmail.com**.
