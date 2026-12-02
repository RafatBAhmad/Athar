import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';

/// The Quran as Tanzil publishes it: `surah|ayah|text` lines.
class TanzilText {
  TanzilText(this._ayat);
  final Map<(int, int), String> _ayat;

  factory TanzilText.load(File f) => TanzilText({
        for (final line in f.readAsLinesSync())
          if (line.isNotEmpty && !line.startsWith('#'))
            (int.parse(line.split('|')[0]), int.parse(line.split('|')[1])): line.split('|').skip(2).join('|'),
      });

  String ayah(int s, int a) => _ayat[(s, a)] ?? (throw ArgumentError('no ayah $s:$a'));
  int ayahCount(int s) => _ayat.keys.where((k) => k.$1 == s).length;
}

String _digits(int n) => n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

/// The verbatim text of [refs]: `[surah]` for a whole surah, or
/// `[surah, from, to]`. Each ayah is followed by its number; surahs are
/// separated by a blank line. A surah's first ayah carries its basmala, as
/// Tanzil writes it.
String quranText(List<Object?> refs, TanzilText quran) => [
      for (final r in refs.cast<List<Object?>>())
        [
          for (var a = r.length > 1 ? r[1]! as int : 1; a <= (r.length > 2 ? r[2]! as int : quran.ayahCount(r[0]! as int)); a++)
            '${quran.ayah(r[0]! as int, a)} ﴿${_digits(a)}﴾'
        ].join(' ')
    ].join('\n\n');

/// The text of a source item: its `text`, or its `quran` references, with an
/// optional `before` and `after` (the book's own words around the ayat),
/// each separated by a blank line.
String _itemText(Map<String, Object?> i, TanzilText quran) {
  if (!i.containsKey('quran')) return i['text']! as String;
  return [i['before'], quranText(i['quran']! as List, quran), i['after']]
      .whereType<String>()
      .where((t) => t.isNotEmpty)
      .join('\n\n');
}

/// Resolves Quran references in a source collection into text.
Map<String, Object?> buildCollection(Map<String, Object?> src, TanzilText quran) => {
      ...src,
      'items': [
        for (final i in (src['items']! as List).cast<Map<String, Object?>>())
          {
            'id': i['id'],
            'text': _itemText(i, quran),
            'repeat': i['repeat'] ?? 1,
            'note': i['note'] ?? '',
            'source': i['source'],
          }
      ],
    };

/// Fills a collection from a built content file, but only if it has never
/// had any items, so edits made in the app are never overwritten. Returns
/// how many items were added.
Future<int> seedCollection(Pool<void> db, Map<String, Object?> doc) => db.runTx((tx) async {
      final collection = doc['collection']! as String;
      await tx.execute(
        Sql.named('INSERT INTO adhkar_collections (id, title, sort) VALUES (@id, @title, @sort) ON CONFLICT (id) DO NOTHING'),
        parameters: {'id': collection, 'title': doc['title'], 'sort': doc['sort'] ?? 0},
      );
      final existing = await tx.execute(Sql.named('SELECT 1 FROM adhkar_items WHERE collection_id = @c LIMIT 1'),
          parameters: {'c': collection});
      if (existing.isNotEmpty) return 0;
      final items = (doc['items']! as List).cast<Map<String, Object?>>();
      for (final (sort, i) in items.indexed) {
        await tx.execute(
          Sql.named('INSERT INTO adhkar_items (id, collection_id, sort, body, repeat, source, note) '
              'VALUES (@id, @c, @sort, @text, @repeat, @source, @note)'),
          parameters: {...i, 'c': collection, 'sort': sort},
        );
      }
      await tx.execute('UPDATE content_version SET version = version + 1 WHERE id = 1');
      await tx.execute(
        Sql.named("INSERT INTO content_audit (user_id, action, entity, entity_id, after) VALUES (NULL, 'seed', 'collection', @c, @after)"),
        parameters: {'c': collection, 'after': TypedValue(Type.jsonb, {'items': items.length})},
      );
      return items.length;
    });

/// Seeds every built content file in [dir] (`*.json`, not `*.src.json`).
Future<void> seedContent(Pool<void> db, Directory dir) async {
  if (!dir.existsSync()) return;
  for (final f in dir.listSync().whereType<File>()) {
    if (!f.path.endsWith('.json') || f.path.endsWith('.src.json')) continue;
    final added = await seedCollection(db, jsonDecode(f.readAsStringSync()) as Map<String, Object?>);
    if (added > 0) stdout.writeln('seeded ${f.path}: $added items');
  }
}
