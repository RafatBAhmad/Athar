# Building the iPhone app without a Mac

`build-ios` (Actions → build-ios → Run workflow) builds on a GitHub Mac runner
and uploads to TestFlight. Signing is cloud-managed: with an App Store Connect
API key, Xcode creates the distribution certificate and provisioning profile
itself, so no certificate is made by hand.

App: **أثر - ورد وحفظ**, bundle id `com.daad.athar`, team `8NUQAGMTWT`.

## One-time setup

1. App Store Connect → **Users and Access → Integrations → App Store Connect
   API → Team Keys → Generate API Key**. Name `athar-ci`, access **Admin**
   (cloud-managed distribution certificates need Admin). Download the `.p8`
   file: Apple lets you download it only once. Note the **Key ID** and the
   **Issuer ID** shown above the list.
2. Turn the key into text (PowerShell, in its folder):
   `[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\AuthKey_XXXX.p8")) | Set-Content asc.b64`
3. GitHub → Settings → Secrets and variables → Actions → **Secrets**:
   `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` (contents of `asc.b64`).
4. Keep the `.p8` with the upload key's emergency copies; delete `asc.b64`.

## After a build

The build appears in App Store Connect → the app → **TestFlight** after Apple
processes it (10–30 minutes). Add yourself under **Internal Testing** and
install it with the TestFlight app on the iPhone. `Info.plist` declares that
the app uses only standard encryption, so there is no export question.
