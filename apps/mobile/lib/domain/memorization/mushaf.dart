import 'package:quran_data/quran_data.dart';

/// Page layout of the Madani mushaf (604 pages, 30 ajza'), from the
/// verified Tanzil metadata in `packages/quran-data`.
abstract final class Mushaf {
  static const pageCount = QuranIndex.pageCount;
  static const juzCount = QuranIndex.juzCount;

  /// First page of each juz, 1-based. Index 0 is juz 1.
  static final List<int> juzStartPages = [
    for (var j = 1; j <= juzCount; j++) QuranIndex.juzPages(j).$1,
  ];

  static bool isValidPage(int page) => page >= 1 && page <= pageCount;

  /// The juz (1–30) that [page] belongs to.
  static int juzOf(int page) => QuranIndex.juzOfPage(page);

  /// Pages of [juz] (1–30), inclusive.
  static List<int> pagesOf(int juz) {
    final (first, last) = QuranIndex.juzPages(juz);
    return [for (var p = first; p <= last; p++) p];
  }

  /// Names of the surahs printed on [page].
  static List<String> surahNamesOn(int page) =>
      [for (final s in QuranIndex.surahsOnPage(page)) s.name];
}
