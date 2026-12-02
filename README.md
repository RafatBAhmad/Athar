# أثر · Athar

تطبيق لحياة المسلم: الأوراد المرتبطة بأوقات الصلاة، وحفظ القرآن ومراجعته، والتدبر، والقراءة، وتحليلات تقيس **الثبات** لا الكثرة.

> «أحبُّ الأعمال إلى الله أدومُها وإن قلّ»

A Muslim life companion: prayer‑anchored daily devotions (awrad), Quran memorization with spaced review, a reflection journal, reading tracking, and analytics that measure **consistency**, not volume. Offline‑first.

## Repository layout

```
athar/
├── apps/
│   ├── mobile/          Flutter app (Android + iOS), package id com.daad.athar
│   └── api/             Dart server on Railway: Google sign-in, shared adhkar content
├── packages/
│   └── quran-data/      Verified Quran text (Tanzil Uthmani 1.1) and mushaf metadata
├── docs/
│   ├── ARCHITECTURE.md  System design: event log, projections, sync
│   └── adr/             Architecture decision records
└── .github/workflows/   CI: analyze + test on every push; APK/AAB builds on demand (docs/RELEASE.md)
```

The app runs entirely on the device. The server (`apps/api`, see [docs/SERVER.md](docs/SERVER.md)) adds optional accounts and shared content.

## Getting started (mobile)

Requirements: Flutter 3.47.x (stable), Dart 3.12+.

```bash
cd apps/mobile
flutter pub get
flutter test          # domain + widget tests
flutter run           # on a connected device or emulator
```

Drift generates database code. After changing a table in `lib/data/db/`, regenerate it:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Generated `*.g.dart` files are committed, so a fresh clone builds without this step.

## Status

| Phase | Scope | State |
|---|---|---|
| 1 · Foundation | Event log, prayer times, awrad, consistency score, Today screen | done |
| 1 · Mushaf | Mushaf map, reader with verified text, memorize/review logging, plan | done |
| 1 · My trace | Year map, daily rhythm, lapse and re-entry plan, notes, Friday review | done |
| 1 · Launch | Onboarding, reminders and call-style alarms, app icon and splash | done |
| 2 · Tadabbur | Reflection journal tied to ayat, themes map, search, entry from the reader | done |
| 2 · Books | Shelf, daily pages and pace, benefit cards with spaced review | done |
| 2 · Recitation | Ayah-by-ayah self-test with hints, weak ayat flagged next time | done |
| 2 · Backup | Save the whole trace to a file, restore it on a new phone (merged, never duplicated) | done |
| 2 | iOS AlarmKit | planned |
| 3 · Server | Google and Apple sign-in, adhkar edited in-app by the developer account, reader with counter | done |
| 3 · Sync | Your record, awrad and settings follow your account to any phone; delete account in-app | done |
| 3 | Companions, halaqa dashboard, watch | planned |

## Screens

<img src="docs/screenshots/today.png" width="240" alt="Today"> <img src="docs/screenshots/mushaf-map.png" width="240" alt="Mushaf map"> <img src="docs/screenshots/mushaf-page.png" width="240" alt="Mushaf page"> <img src="docs/screenshots/insights.png" width="240" alt="My trace"> <img src="docs/screenshots/friday-review.png" width="240" alt="Friday review"> <img src="docs/screenshots/onboarding-awrad.png" width="240" alt="Onboarding"> <img src="docs/screenshots/call-alarm.png" width="240" alt="Call-style alarm"> <img src="docs/screenshots/onboarding-memorization.png" width="240" alt="Where memorization starts"> <img src="docs/screenshots/tadabbur.png" width="240" alt="Tadabbur journal"> <img src="docs/screenshots/tadabbur-note.png" width="240" alt="A reflection"> <img src="docs/screenshots/tadabbur-compose.png" width="240" alt="Writing a reflection"> <img src="docs/screenshots/books.png" width="240" alt="Books"> <img src="docs/screenshots/books-sheet.png" width="240" alt="A book"> <img src="docs/screenshots/benefit-card.png" width="240" alt="Benefit review"> <img src="docs/screenshots/recite.png" width="240" alt="Recitation"> <img src="docs/screenshots/recite-done.png" width="240" alt="Recitation done">

## Content integrity

Quran text and adhkar must come from verified sources (King Fahd Glorious Quran Printing Complex / Tanzil) with checksums, and be reviewed by a qualified reviewer before any release. Nothing in this repository generates or paraphrases Quran text or tafsir.

Quran text: [Tanzil Project](https://tanzil.net), Uthmani v1.1, CC BY 3.0, used verbatim. See `packages/quran-data`.

Places: Palestinian localities and coordinates from [countries-states-cities-database](https://github.com/dr5hn/countries-states-cities-database) (ODbL 1.0), with Arabic names added; see `apps/mobile/tool/places`.
