/// Page layout of the standard Madani mushaf (604 pages, 30 ajza').
abstract final class Mushaf {
  static const pageCount = 604;
  static const juzCount = 30;

  /// First page of each juz, 1-based. Index 0 is juz 1.
  static const juzStartPages = <int>[
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static bool isValidPage(int page) => page >= 1 && page <= pageCount;

  /// The juz (1–30) that [page] belongs to.
  static int juzOf(int page) {
    assert(isValidPage(page));
    for (var j = juzCount - 1; j >= 0; j--) {
      if (page >= juzStartPages[j]) return j + 1;
    }
    return 1;
  }

  /// Pages of [juz] (1–30), inclusive.
  static List<int> pagesOf(int juz) {
    final first = juzStartPages[juz - 1];
    final last = juz == juzCount ? pageCount : juzStartPages[juz] - 1;
    return [for (var p = first; p <= last; p++) p];
  }
}
