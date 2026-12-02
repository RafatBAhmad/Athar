import 'dart:convert';
import 'dart:io';

import 'package:athar/domain/shared/arabic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The real adhkar: each source item says whether it is Quran (filled from
  // Tanzil) or the book's own text.
  final dir = Directory('../api/content/adhkar');
  final collections = [
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.src.json')))
      (
        src: jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
        built: jsonDecode(File(f.path.replaceAll('.src.json', '.json')).readAsStringSync()) as Map<String, Object?>,
      ),
  ];

  test('every Quran item is recognised, and no other item is', () {
    expect(collections, isNotEmpty);
    for (final c in collections) {
      final src = (c.src['items']! as List).cast<Map<String, Object?>>();
      final built = (c.built['items']! as List).cast<Map<String, Object?>>();
      for (var i = 0; i < src.length; i++) {
        expect(hasQuranScript(built[i]['text']! as String), src[i].containsKey('quran'), reason: '${src[i]['id']}');
      }
    }
  });

  test('hiding diacritics never changes an item that holds Quran', () {
    for (final c in collections) {
      for (final item in (c.built['items']! as List).cast<Map<String, Object?>>()) {
        final text = item['text']! as String;
        final plain = withoutTashkeel(text);
        if (hasQuranScript(text)) {
          expect(plain, text, reason: '${item['id']}');
        } else {
          // Only marks are removed: the letters stay, in order.
          expect(plain.length, lessThan(text.length), reason: '${item['id']}');
          expect(foldArabic(plain), foldArabic(text), reason: '${item['id']}');
        }
      }
    }
  });
}
