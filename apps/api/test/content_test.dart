import 'dart:convert';
import 'dart:io';

import 'package:athar_api/athar_api.dart';
import 'package:test/test.dart';

final tanzil = File('../../packages/quran-data/source/tanzil/quran-uthmani.txt');

void main() {
  final quran = TanzilText.load(tanzil);
  final src = jsonDecode(File('content/adhkar/masa.src.json').readAsStringSync()) as Map<String, Object?>;
  final built = jsonDecode(File('content/adhkar/masa.json').readAsStringSync()) as Map<String, Object?>;

  test('the built file is exactly what the source and Tanzil produce', () {
    // Catches hand edits to the built file, including to Quran text.
    expect(built, buildCollection(src, quran));
  });

  test('Quran items are Tanzil verbatim, with ayah numbers', () {
    final items = (built['items']! as List).cast<Map<String, Object?>>();
    final kursi = items.firstWhere((i) => i['id'] == 'masa-02')['text']! as String;
    expect(kursi, '${quran.ayah(2, 255)} ﴿٢٥٥﴾');
    final quls = items.firstWhere((i) => i['id'] == 'masa-03')['text']! as String;
    for (final s in [112, 113, 114]) {
      for (var a = 1; a <= quran.ayahCount(s); a++) {
        expect(quls, contains(quran.ayah(s, a)));
      }
    }
    expect(quls.split('\n\n'), hasLength(3));
  });

  test('every dhikr has text, a source and a sane count', () {
    final items = (built['items']! as List).cast<Map<String, Object?>>();
    expect(items, hasLength(22));
    expect(items.map((i) => i['id']).toSet(), hasLength(22));
    for (final i in items) {
      expect((i['text']! as String).trim(), isNotEmpty, reason: '${i['id']}');
      expect((i['source']! as String).trim(), isNotEmpty, reason: '${i['id']}');
      expect(i['repeat'], allOf(greaterThanOrEqualTo(1), lessThanOrEqualTo(1000)));
      expect((i['text']! as String).length, lessThanOrEqualTo(5000));
    }
  });
}
