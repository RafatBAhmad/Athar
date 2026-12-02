# Athar: working notes

- Mobile app lives in `apps/mobile` (Flutter 3.47, Dart 3.13). Package id `com.daad.athar`.
- Read `docs/ARCHITECTURE.md` before changing data flow. The event log is append-only: never update or delete events; write a compensating event.
- `lib/domain` is pure Dart (no Flutter imports, no I/O). Every rule there gets a unit test in `test/domain`.
- Events carry the **worship day** (Fajr to next Fajr) as `localDate`, not the calendar day.
- After editing a Drift table run `dart run build_runner build --delete-conflicting-outputs`; after editing `lib/l10n/*.arb` run `flutter gen-l10n`. Commit the generated files.
- UI strings go in `lib/l10n/app_ar.arb` (template) and `app_en.arb`. Arabic is the default locale.
- Never write or paraphrase Quran text, hadith or tafsir in code. Content comes from verified sources in `packages/quran-data`.
- Adhkar content lives in `apps/api/content/adhkar/*.src.json`, transcribed only from sources the developer supplies and marked for their review. Quran items there are references (the book's words around them go in `before`/`after`); `dart run tool/build_content.dart` (in `apps/api`) fills them verbatim from Tanzil, and a test fails if the built file is edited by hand. The server seeds a collection from it only while that collection has never had items.
- Widget tests that use Drift: dispose the tree, `pump(Duration.zero)`, then `tester.runAsync(db.close)`.
- Quran text and mushaf boundaries come from `packages/quran-data` (Tanzil). Never edit files in `source/`; CI checks their SHA-256. Regenerate the index with `dart run tool/generate_index.dart`.
- Never run the build-apk, build-aab or build-ios workflows (or build an APK/AAB/IPA any other way) unless the user asks for that build. Verify changes with analyze and tests instead.
