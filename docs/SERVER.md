# Server setup: Railway, Google and Apple sign-in

The app works fully offline. The server (`apps/api`) adds optional accounts
(Google, and Apple on iPhone) and shared content that the developer account
edits from inside the app, starting with the adhkar.

App id on both platforms: `com.daad.athar`.

## Google: OAuth clients in the Shi5iApp project

Athar shares the **Shi5iApp** Google Cloud / Firebase project, but does **not**
use Firebase Authentication. Shi5iApp's Firestore and Storage rules treat every
Firebase-authenticated user as one of its own (`request.auth != null`), so
enabling Firebase sign-in providers for Athar would let any Google account reach
Shi5iApp's chats. Athar's server verifies Google and Apple tokens itself instead;
no Firebase user is ever created for Athar.

In Google Cloud → Google Auth Platform (project Shi5iApp):

- **Branding**: app name أثر; home page
  `https://athar-api-production-d305f6d8.up.railway.app/`; privacy policy
  `…/privacy`. **Audience**: External, In production. Only the basic scopes
  (openid, email, profile) are requested, so there is no user cap and no review.
- **Clients**:
  - Web application `athar-server`: its client id is `GOOGLE_SERVER_CLIENT_ID`
    for the app and goes into `GOOGLE_CLIENT_IDS` on the server.
  - Android `athar-android-daad`: package `com.daad.athar`, SHA-1 of the upload
    key (see [RELEASE.md](RELEASE.md)). When the app is on Google Play, add a
    second Android client with the SHA-1 of Play's app signing key.
  - iOS (for Google sign-in on iPhone): bundle id `com.daad.athar`, team
    `8NUQAGMTWT`. Add its client id to `GOOGLE_CLIENT_IDS` too, and to the iOS
    app's `Info.plist` (`GIDClientID` and the reversed id as a URL scheme).

## Apple

In Certificates, IDs & Profiles, the App ID `com.daad.athar` has **Sign In with
Apple** (primary App ID) and **Push Notifications**. The app's
`ios/Runner/Runner.entitlements` requests Sign in with Apple. The server checks
Apple's signature, that the token was issued for `com.daad.athar`, and a nonce,
so a captured token cannot be replayed.

A verified email used with both Google and Apple is one account. Apple's private
relay addresses (`…@privaterelay.appleid.com`) are not matched to anything.

## Railway

Project **Athar**: a service `athar-api` from this repository (root directory
`/apps/api`, watch paths `/apps/api/**`) and a PostgreSQL database. Variables
on `athar-api` (never on the database):

| Variable | Value |
|---|---|
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` |
| `SESSION_SECRET` | 48+ random characters; changing it signs everyone out |
| `GOOGLE_CLIENT_IDS` | web client id, and the iOS client id, comma-separated |
| `APPLE_CLIENT_IDS` | `com.daad.athar` (leave unset to turn Apple sign-in off) |
| `ADMIN_EMAILS` | accounts that may edit shared content, comma-separated |
| `CONTACT_EMAIL` | shown on the privacy page for questions and deletion |
| `PORT` | `8080` |
| `ANDROID_CERT_SHA256` | Google Play's app signing key SHA-256, once on Play (the upload key's is built in) |

The server creates and migrates its tables on start, and keeps a connection
pool, so a database restart does not break it. `GET /health` answers `ok`.

## App builds

GitHub → Settings → Secrets and variables → Actions → **Variables**:
`ATHAR_API_URL` and `GOOGLE_SERVER_CLIENT_ID`. Without them the app builds fully
offline with account features hidden.

Locally: `flutter run --dart-define=ATHAR_API_URL=… --dart-define=GOOGLE_SERVER_CLIENT_ID=…`.

## Circle links open the app

`/c/<code>` links open Athar when it is installed. The server proves the
links are the app's at `/.well-known/assetlinks.json` (package
`com.daad.athar`, the upload key's SHA-256, plus `ANDROID_CERT_SHA256`) and
`/.well-known/apple-app-site-association` (`8NUQAGMTWT.com.daad.athar`). The
app's host is set in `android/app/build.gradle.kts` (`linkHost`) and
`ios/Runner/Runner.entitlements` (`applinks:`); change both if the server's
domain changes. On iPhone the App ID needs the **Associated Domains**
capability.

## Who is an admin

Accounts whose email is in `ADMIN_EMAILS`, checked on every request, so removing
an email revokes access at once. Every content change is recorded in
`content_audit` with the account and time.
