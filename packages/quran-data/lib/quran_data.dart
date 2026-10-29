/// Verified Quran text and Madani mushaf structure for Athar.
///
/// Source: Tanzil Project (https://tanzil.net), Uthmani text v1.1 and
/// metadata, CC BY 3.0. The text is used verbatim; changing it is not allowed.
library;

import 'src/mushaf_index.g.dart';
import 'src/types.dart';

export 'src/types.dart';

/// Where an ayah sits: surah number (1–114) and ayah number within it.
typedef AyahRef = (int surah, int ayah);

/// Structural index of the 604-page Madani mushaf. Pure, no I/O.
abstract final class QuranIndex {
  static const ayahCount = 6236;
  static const surahCount = 114;
  static const pageCount = 604;
  static const juzCount = 30;

  static const List<SurahInfo> surahs = surasData;

  static SurahInfo surah(int number) => surasData[number - 1];

  /// 0-based global index of an ayah among all 6236.
  static int globalIndex(AyahRef ref) {
    final (s, a) = ref;
    final info = surah(s);
    if (a < 1 || a > info.ayahCount) {
      throw RangeError('Ayah $a out of range for surah $s');
    }
    return info.firstAyahIndex + a - 1;
  }

  /// The ayah at a 0-based global index.
  static AyahRef refAt(int index) {
    RangeError.checkValidIndex(index, null, 'index', ayahCount);
    var lo = 0, hi = surahCount - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (surasData[mid].firstAyahIndex <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    final s = surasData[lo];
    return (s.number, index - s.firstAyahIndex + 1);
  }

  /// First ayah (global index) of [page] (1–604).
  static int pageStart(int page) => globalIndex(pageStartsData[page - 1]);

  /// Global ayah indices on [page], inclusive range [first, last].
  static (int, int) pageRange(int page) {
    RangeError.checkValueInInterval(page, 1, pageCount, 'page');
    final first = pageStart(page);
    final last = page == pageCount ? ayahCount - 1 : pageStart(page + 1) - 1;
    return (first, last);
  }

  /// The page an ayah is printed on.
  static int pageOf(AyahRef ref) => _upperBound(_pageStarts, globalIndex(ref));

  /// The juz (1–30) an ayah belongs to.
  static int juzOfAyah(AyahRef ref) => _upperBound(_juzStarts, globalIndex(ref));

  /// The juz a page belongs to (the juz of its first ayah).
  static int juzOfPage(int page) => juzOfAyah(pageStartsData[page - 1]);

  /// Surahs with at least one ayah on [page], in order.
  static List<SurahInfo> surahsOnPage(int page) {
    final (first, last) = pageRange(page);
    final a = refAt(first).$1, b = refAt(last).$1;
    return [for (var s = a; s <= b; s++) surah(s)];
  }

  /// Pages of [juz], inclusive.
  static (int, int) juzPages(int juz) {
    RangeError.checkValueInInterval(juz, 1, juzCount, 'juz');
    final first = pageOf(juzStartsData[juz - 1]);
    final last = juz == juzCount ? pageCount : pageOf(juzStartsData[juz]) - 1;
    return (first, last);
  }

  static final _pageStarts = [for (final p in pageStartsData) globalIndex(p)];
  static final _juzStarts = [for (final j in juzStartsData) globalIndex(j)];

  /// 1-based position of the last start <= x.
  static int _upperBound(List<int> starts, int x) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (starts[mid] <= x) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }
}

/// The 6236 ayat of the Quran, exactly as published by Tanzil.
class QuranText {
  QuranText._(this._ayat);

  final List<String> _ayat;

  /// Text of one ayah, verbatim.
  String ayah(AyahRef ref) => _ayat[QuranIndex.globalIndex(ref)];

  String atIndex(int globalIndex) => _ayat[globalIndex];

  /// Tanzil prefixes the basmala to the first ayah of every surah except
  /// al-Fatiha (where it is ayah 1) and at-Tawba (which has none). For
  /// display on its own line, this returns that prefix and the rest of the
  /// ayah, both taken verbatim from the source string. Returns null when the
  /// ayah carries no separate basmala.
  (String basmala, String body)? splitBasmala(AyahRef ref) {
    final (s, a) = ref;
    if (a != 1 || s == 1 || s == 9) return null;
    final t = ayah(ref);
    var spaces = 0;
    for (var i = 0; i < t.length; i++) {
      if (t.codeUnitAt(i) == 0x20 && ++spaces == 4) {
        return (t.substring(0, i), t.substring(i + 1));
      }
    }
    return null;
  }

  /// Parses Tanzil's "Text (with aya numbers)" format: `surah|ayah|text`,
  /// with `#` comment lines. Throws if anything is missing or out of order,
  /// so a damaged file never reaches the screen.
  factory QuranText.parse(String raw) {
    final ayat = List<String?>.filled(QuranIndex.ayahCount, null);
    var expected = 0;
    for (final line in raw.split('\n')) {
      final l = line.endsWith('\r') ? line.substring(0, line.length - 1) : line;
      if (l.isEmpty || l.startsWith('#')) continue;
      final p1 = l.indexOf('|'), p2 = l.indexOf('|', p1 + 1);
      if (p1 < 0 || p2 < 0) throw FormatException('Malformed line', l);
      final ref = (int.parse(l.substring(0, p1)), int.parse(l.substring(p1 + 1, p2)));
      final i = QuranIndex.globalIndex(ref);
      if (i != expected) throw FormatException('Ayah out of order at $ref');
      ayat[i] = l.substring(p2 + 1);
      expected++;
    }
    if (expected != QuranIndex.ayahCount) {
      throw FormatException('Expected ${QuranIndex.ayahCount} ayat, found $expected');
    }
    return QuranText._(List.unmodifiable(ayat.cast<String>()));
  }
}
