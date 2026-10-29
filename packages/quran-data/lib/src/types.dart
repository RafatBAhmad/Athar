/// One surah as described by the Tanzil metadata.
class SurahInfo {
  const SurahInfo(this.number, this.ayahCount, this.firstAyahIndex, this.name,
      this.transliteration, this.isMeccan, this.revelationOrder);

  final int number;
  final int ayahCount;

  /// 0-based index of this surah's first ayah among all 6236.
  final int firstAyahIndex;
  final String name;
  final String transliteration;
  final bool isMeccan;
  final int revelationOrder;
}
