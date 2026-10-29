# quran_data

Verified Quran text and Madani mushaf structure for Athar.

## Source

| File | What it is |
|---|---|
| `source/tanzil/quran-uthmani.txt` | Tanzil Quran Text, **Uthmani, version 1.1**, format `surah\|ayah\|text` |
| `source/tanzil/quran-data.xml` | Tanzil metadata: surahs, 604 pages, 30 ajza', 240 hizb quarters, sajdas |
| `source/tanzil/LICENSE-tanzil.txt` | Tanzil's terms of use |

Downloaded from [tanzil.net](https://tanzil.net) on 2026-10-29. Licensed CC BY 3.0. **Changing the text is not allowed.** The app must credit the Tanzil Project and link to tanzil.net.

## Integrity

- `checksums.sha256` pins every source file. CI fails if a single byte changes.
- `.gitattributes` stops Git from converting line endings in `source/`.
- `QuranText.parse` refuses a file with a missing, extra or out-of-order ayah.
- Tests check 114 surahs, 6236 ayat, 604 contiguous pages, 30 contiguous ajza', and known page boundaries.

To update the source (only from tanzil.net, never by hand):

```bash
# replace the files in source/tanzil/, then
sha256sum source/tanzil/* > checksums.sha256
dart run tool/generate_index.dart
flutter test
```

A qualified reviewer signs off on any source update before release.

## Usage

```dart
import 'package:quran_data/quran_data.dart';
import 'package:quran_data/quran_assets.dart';

QuranIndex.pageOf((2, 255));          // 42
QuranIndex.surahsOnPage(604);         // al-Ikhlas, al-Falaq, an-Nas
final text = await QuranAssets.load(); // validated, verbatim
text.ayah((1, 1));
```

`lib/quran_data.dart` is pure Dart. `lib/quran_assets.dart` loads the bundled text in Flutter.
