// Builds content/adhkar/<name>.json from <name>.src.json. Items that are
// Quran give references only; their text is copied verbatim from the
// verified Tanzil file in packages/quran-data, never typed by hand.
//
//   dart run tool/build_content.dart
import 'dart:convert';
import 'dart:io';

import 'package:athar_api/src/content.dart';

void main() {
  final quran = TanzilText.load(File('../../packages/quran-data/source/tanzil/quran-uthmani.txt'));
  for (final src in Directory('content/adhkar').listSync().whereType<File>().where((f) => f.path.endsWith('.src.json'))) {
    final out = File(src.path.replaceFirst('.src.json', '.json'));
    final built = buildCollection(jsonDecode(src.readAsStringSync()) as Map<String, Object?>, quran);
    out.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(built)}\n');
    stdout.writeln('${out.path}: ${(built['items'] as List).length} items');
  }
}
