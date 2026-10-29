# Building and releasing Android

Builds are manual. On GitHub: **Actions → build-apk** or **build-aab → Run workflow**.

| Workflow | Output | Use |
|---|---|---|
| `build-apk` | `app-release.apk` (or `app-debug.apk`) | Install directly on a phone for testing. |
| `build-aab` | `app-release.aab` | Upload to Google Play. |

Both run the tests first and use the run number as the version code, so every upload to Play is newer than the last. The version name comes from `version:` in `apps/mobile/pubspec.yaml`.

## Upload key (once)

Google Play only accepts a bundle signed with your upload key. Create it on your own machine and keep a backup: losing it means asking Google to reset it.

```bash
keytool -genkey -v -keystore athar-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
base64 -w0 athar-upload.jks > athar-upload.b64   # macOS: base64 -i athar-upload.jks
```

Then in the repository: **Settings → Secrets and variables → Actions → New repository secret**:

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | contents of `athar-upload.b64` |
| `ANDROID_KEYSTORE_PASSWORD` | the keystore password |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | the key password |

Without these secrets `build-apk` still works (signed with a debug key, fine for testing), and `build-aab` stops with an explanation.

For a local release build, put the same values in `apps/mobile/android/key.properties` (never committed):

```properties
storeFile=/absolute/path/to/athar-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```
