# Publishing on Google Play and the App Store

Texts to paste are in `apps/mobile/store/listing.md`; images are in
`apps/mobile/store/screenshots/`. Builds are made only on request (see
CLAUDE.md): `build-aab` for Play, `build-ios` for TestFlight.

## Before either store

- [ ] `CONTACT_EMAIL` on Railway (athar-api): the public support address. Both
      stores show it, and the privacy page uses it for deletion requests.
- [ ] Version: `version:` in `apps/mobile/pubspec.yaml` (1.0.0 for the first
      release). Build numbers come from the workflow run number.

## Google Play

1. **Create the app** (Play Console → Create app): name «أثر - ورد وحفظ»,
   default language Arabic, App, Free.
2. **Testing first.** A *personal* developer account created after
   13 November 2023 must run a **closed test with at least 12 testers for 14
   days** before it can publish to production. An *organization* account
   can go straight to production. Internal testing (up to 100 people, no
   review wait) is the quickest way to try the AAB.
3. **Upload** `app-release.aab` from the `build-aab` run. Accept **Play App
   Signing** (Google keeps the signing key; ours stays the upload key).
4. **After the first upload**, Play Console → Test and release → App
   integrity → App signing key certificate:
   - SHA-1 → Google Cloud (Shi5iApp) → Google Auth Platform → Clients →
     new **Android** client `athar-android-play`, package `com.daad.athar`.
     Without it, Google sign-in fails in the Play build.
   - SHA-256 → Railway variable `ANDROID_CERT_SHA256`, so circle links open
     the Play build.
5. **App content** (Policy → App content):
   - Privacy policy: `https://athar-api-production-d305f6d8.up.railway.app/privacy`
   - Ads: **No ads**.
   - App access: **All functionality is available without special access**
     (sign-in is optional; the content tools appear only for the developer
     account and are not part of the public app).
   - Content rating (IARC questionnaire): category *Reference, News or
     Educational*; no violence, sexuality, language, drugs, gambling. Users
     can interact: **Yes**, limited: reading circle members see each other's
     chosen name and pages read; no chat or messaging. Expected: Everyone / 3+.
   - Target audience: **13 and over** (accounts and Google sign-in; not
     designed for children).
   - News app: No. Government app: No. Financial features: None. Health: No.
   - **Full-screen intent**: Yes, *alarm* functionality: user-set alarms for
     awrad, the five prayers and the alarm clock ring full screen.
   - **Exact alarms**: the app uses `SCHEDULE_EXACT_ALARM` (asked from the
     user), not `USE_EXACT_ALARM`; no declaration needed.
   - **Data safety**:
     | Data | Collected | Shared | Purpose | Optional |
     |---|---|---|---|---|
     | Email address | Yes | No | Account management, App functionality | Yes (only with an account) |
     | Name | Yes | No | Account management | Yes |
     | User IDs | Yes | No | Account management | Yes |
     | Other user-generated content (awrad record, memorization, reflections, books, settings) | Yes | No | App functionality (sync) | Yes |
     | Location | **No** (read on the phone for prayer times, never sent) | | | |
     Encrypted in transit: **Yes**. Users can request deletion: **Yes**, in
     the app (Settings → Account → Delete account) and through the privacy
     page. Reading circles show a member's chosen name and pages read to the
     circle's other members: describe it in the form's notes; it is not
     shared with third parties.
6. **Store listing**: from `listing.md` (Arabic, then add English), icon
   `icon-512.png`, feature graphic `feature-graphic.png`, phone screenshots
   `01…08.png`. Category Lifestyle. Contact email = `CONTACT_EMAIL`.
7. Countries: all, or choose. Then send the release for review.

## App Store

1. **Apple Developer → Identifiers → `com.daad.athar`**: enable
   **Associated Domains** (circle links) next to Sign in with Apple. The app
   requests it, so a build fails until it is on.
2. **Build**: `build-ios` uploads to TestFlight. Try it there first.
3. **App Store Connect → the app «أثر - ورد وحفظ»**:
   - App Information: subtitle, categories (Lifestyle, Education), content
     rights: does not contain third-party content requiring rights (Quran
     text is Tanzil, under its terms; adhkar are hadith texts with their
     references).
   - Age rating questionnaire: none of the content categories; unrestricted
     web access No; user-generated content: reading circles show chosen
     names only, no free text → expected **4+**.
   - **App Privacy**: Data linked to the user, not used for tracking:
     Contact Info → Email Address, Name (App Functionality); Identifiers →
     User ID (App Functionality); User Content → Other User Content (App
     Functionality). Location: **not collected**.
   - Pricing: Free. Availability: all countries or chosen ones.
   - Version 1.0: screenshots `iphone-6.3/01…08.png` (1206×2622) in the
     **iPhone with Dynamic Island (medium display)** slot, or `01…08.png`
     (1290×2796) in the 6.9" slot; header `app-store-header.png`
     (3840×1646, optional; `feature-graphic.png` is for Play only). The iPad
     tab is not needed: the app is iPhone only. Promotional text, description, keywords, support URL
     `https://athar-api-production-d305f6d8.up.railway.app/`, privacy URL
     `…/privacy`.
   - App Review information: no sign-in is needed to review the app; Sign in
     with Apple and Google are optional and only sync data. Mention that
     alarms are local notifications.
4. Select the TestFlight build and **Submit for Review**.

## After release

- Keep `version:` rising with each release (1.0.1, 1.1.0 …).
- Play's app signing key SHA-1 and SHA-256 never change, so steps 4 above
  are once only.
