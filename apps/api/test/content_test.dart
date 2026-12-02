import 'dart:convert';
import 'dart:io';

import 'package:athar_api/athar_api.dart';
import 'package:test/test.dart';

final tanzil = File('../../packages/quran-data/source/tanzil/quran-uthmani.txt');

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  final quran = TanzilText.load(tanzil);

  void expectQuls(String text) {
    for (final s in [112, 113, 114]) {
      for (var a = 1; a <= quran.ayahCount(s); a++) {
        expect(text, contains(quran.ayah(s, a)));
      }
    }
  }

  for (final (name, count) in [('masa', 22), ('sabah', 24), ('sleep', 15), ('wake', 4), ('prayer', 8)]) {
    group(name, () {
      final src = _read('content/adhkar/$name.src.json');
      final built = _read('content/adhkar/$name.json');
      final items = (built['items']! as List).cast<Map<String, Object?>>();

      test('the built file is exactly what the source and Tanzil produce', () {
        // Catches hand edits to the built file, including to Quran text.
        expect(built, buildCollection(src, quran));
        expect(built['collection'], name);
      });

      test('Quran items are Tanzil verbatim, with ayah numbers', () {
        String text(String id) => items.firstWhere((i) => i['id'] == '$name-$id')['text']! as String;
        if (name == 'prayer') {
          // The book's own words follow the Quls and Ayat al-Kursi.
          expectQuls(text('05'));
          expect(text('05'), endsWith('\n\nبَعْدَ كُلِّ صَلاَةٍ'));
          expect(text('06'), startsWith('${quran.ayah(2, 255)} ﴿٢٥٥﴾'));
          return;
        }
        if (name == 'wake') {
          final imran = text('04');
          expect(imran, startsWith(quran.ayah(3, 190)));
          expect(imran, endsWith('${quran.ayah(3, 200)} ﴿٢٠٠﴾'));
          expect(RegExp('﴿').allMatches(imran), hasLength(11));
          return;
        }
        // The other collections have Ayat al-Kursi as item 02.
        expect(text('02'), '${quran.ayah(2, 255)} ﴿٢٥٥﴾');
        if (name == 'sleep') {
          // The book's words before and after the three Quls stay around them.
          final first = text('01').split('\n\n');
          expect(first, hasLength(5));
          expect(first.first, startsWith('يَجْمَعُ كَفَّيْهِ'));
          expect(first.last, startsWith('ثُمَّ يَمْسَحُ'));
          expectQuls(text('01'));
          expect(text('03'), '${quran.ayah(2, 285)} ﴿٢٨٥﴾ ${quran.ayah(2, 286)} ﴿٢٨٦﴾');
        } else {
          expectQuls(text('03'));
          expect(text('03').split('\n\n'), hasLength(3));
        }
      });

      test('every dhikr has text, a source and a sane count', () {
        expect(items, hasLength(count));
        expect(items.map((i) => i['id']).toSet(), hasLength(count));
        for (final i in items) {
          expect(i['id'], startsWith('$name-'));
          expect((i['text']! as String).trim(), isNotEmpty, reason: '${i['id']}');
          expect((i['source']! as String).trim(), isNotEmpty, reason: '${i['id']}');
          expect(i['repeat'], allOf(greaterThanOrEqualTo(1), lessThanOrEqualTo(1000)));
          expect((i['text']! as String).length, lessThanOrEqualTo(5000));
        }
      });
    });
  }
}
