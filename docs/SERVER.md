# Server setup: Railway and Google sign-in

The app works fully offline. The server (`apps/api`) adds accounts (Google
sign-in) and shared content that the developer account edits from inside the
app, starting with the adhkar. These steps are done once.

## 1. Upload key first

Google sign-in on Android checks the app's signing certificate. Builds without
the upload key are signed with a throwaway key that changes on every CI run,
so sign-in would fail. Set up the upload key and its four secrets as described
in [RELEASE.md](RELEASE.md) before continuing, then get its SHA-1:

```bash
keytool -list -v -keystore athar-upload.jks -alias upload | grep SHA1
```

## 2. Google Cloud: two OAuth clients

At <https://console.cloud.google.com>:

1. Create a project named `Athar`.
2. **APIs & Services → OAuth consent screen**: External; app name أثر; your
   email as support and developer contact. Scopes: only the defaults (email,
   profile, openid). Publish the app (status "In production") so any Google
   account can sign in.
3. **Credentials → Create credentials → OAuth client ID → Web application**,
   name `athar-server`. No redirect URIs. Copy its **client ID**: this is
   `GOOGLE_SERVER_CLIENT_ID` for the app and goes into `GOOGLE_CLIENT_IDS` on
   the server.
4. **Create credentials → OAuth client ID → Android**: package `com.daad.athar`,
   SHA-1 from step 1. Nothing to copy; Google matches the app by package and
   certificate. When the app is on Google Play, add a second Android client
   with the SHA-1 of Play's **app signing key** (Play Console → Setup → App
   signing).

## 3. Railway: database and server

At <https://railway.com>:

1. **New project → Deploy from GitHub repo** → `RafatBAhmad/Athar`.
2. In the service's **Settings**: Root directory `apps/api`. Railway reads
   `apps/api/railway.json` and builds the Dockerfile.
3. **New → Database → PostgreSQL** in the same project.
4. In the server service's **Variables**:

   | Variable | Value |
   |---|---|
   | `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` (reference the database) |
   | `SESSION_SECRET` | 48+ random characters, e.g. from `openssl rand -base64 48` |
   | `GOOGLE_CLIENT_IDS` | the Web client ID from step 2 |
   | `ADMIN_EMAILS` | `rafat.b.ahmad@gmail.com` |

5. **Settings → Networking → Generate domain**. Open
   `https://<domain>/health`; it answers `ok`. The server creates its tables on
   first start.

## 4. Tell the app builds where the server is

GitHub → repository **Settings → Secrets and variables → Actions → Variables**:

| Variable | Value |
|---|---|
| `ATHAR_API_URL` | `https://<domain>` from Railway |
| `GOOGLE_SERVER_CLIENT_ID` | the Web client ID |

Run **build-apk**. In the installed app: Settings → الحساب → سجّل الدخول بحساب
Google. Signed in as an admin email, **إدارة الأذكار** appears.

Locally: `flutter run --dart-define=ATHAR_API_URL=… --dart-define=GOOGLE_SERVER_CLIENT_ID=…`.

## Who is an admin

Any account whose verified Google email is listed in `ADMIN_EMAILS`
(comma-separated). The server checks it on every request, so removing an email
there revokes access at once. Every content change is recorded in the
`content_audit` table with the account and time.

## iOS

Sign in with Apple and the iOS Google client come with the iOS release; they
need an Apple Developer account.
