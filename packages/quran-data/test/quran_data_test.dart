import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_data/quran_data.dart';

void main() {
  final text = QuranText.parse(File('source/tanzil/quran-uthmani.txt').readAsStringSync());

  test('metadata covers the whole mushaf', () {
    expect(QuranIndex.surahs.length, 114);
    expect(QuranIndex.surahs.fold<int>(0, (n, s) => n + s.ayahCount), 6236);
    for (var i = 1; i < 114; i++) {
      final prev = QuranIndex.surahs[i - 1];
      expect(QuranIndex.surahs[i].firstAyahIndex, prev.firstAyahIndex + prev.ayahCount);
    }
  });

  test('pages are contiguous, non-empty and cover every ayah', () {
    var next = 0;
    for (var p = 1; p <= 604; p++) {
      final (first, last) = QuranIndex.pageRange(p);
      expect(first, next, reason: 'page $p');
      expect(last, greaterThanOrEqualTo(first), reason: 'page $p');
      next = last + 1;
    }
    expect(next, 6236);
  });

  test('well-known page boundaries of the Madani mushaf', () {
    expect(QuranIndex.pageOf((1, 1)), 1);
    expect(QuranIndex.pageOf((2, 1)), 2);
    expect(QuranIndex.pageOf((2, 255)), 42);
    expect(QuranIndex.pageOf((18, 1)), 293);
    expect(QuranIndex.pageOf((36, 1)), 440);
    expect(QuranIndex.pageOf((67, 1)), 562);
    expect(QuranIndex.pageOf((114, 6)), 604);
    expect(QuranIndex.surahsOnPage(604).map((s) => s.number), [112, 113, 114]);
  });

  test('juz boundaries', () {
    expect(QuranIndex.juzPages(1), (1, 21));
    expect(QuranIndex.juzPages(30), (582, 604));
    expect(QuranIndex.juzOfPage(254), 13);
    var next = 1;
    for (var j = 1; j <= 30; j++) {
      final (a, b) = QuranIndex.juzPages(j);
      expect(a, next, reason: 'juz $j');
      next = b + 1;
    }
    expect(next, 605);
  });

  test('global index and ref round-trip', () {
    for (final i in [0, 6, 7, 292, 293, 6235]) {
      expect(QuranIndex.globalIndex(QuranIndex.refAt(i)), i);
    }
    expect(() => QuranIndex.globalIndex((1, 8)), throwsRangeError);
  });

  test('the source text parses completely, every ayah non-empty', () {
    for (var i = 0; i < 6236; i++) {
      expect(text.atIndex(i).trim(), isNotEmpty, reason: 'ayah index $i');
    }
    // Tanzil Uthmani opens with the basmala as al-Fatiha 1.
    expect(text.ayah((1, 1)).startsWith('بِسْمِ'), isTrue);
  });

  test('the basmala splits off the first ayah of 112 surahs', () {
    String bare(String x) => x.replaceAll('\u0651', '');
    final reference = bare(text.ayah((1, 1)));
    var split = 0;
    for (var s = 1; s <= 114; s++) {
      final parts = text.splitBasmala((s, 1));
      if (s == 1 || s == 9) {
        expect(parts, isNull, reason: 'surah $s');
        continue;
      }
      expect(parts, isNotNull, reason: 'surah $s');
      expect(bare(parts!.$1), reference, reason: 'surah $s');
      expect('${parts.$1} ${parts.$2}', text.ayah((s, 1)), reason: 'verbatim, surah $s');
      expect(parts.$2, isNotEmpty);
      split++;
    }
    expect(split, 112);
  });

  test('a damaged file is rejected', () {
    final raw = File('source/tanzil/quran-uthmani.txt').readAsStringSync();
    final missing = raw.replaceFirst(RegExp(r'^2\|255\|.*\n', multiLine: true), '');
    expect(() => QuranText.parse(missing), throwsFormatException);
  });
}
