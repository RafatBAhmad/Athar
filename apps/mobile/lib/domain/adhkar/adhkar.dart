/// A group of adhkar read together, such as the morning adhkar.
class AdhkarCollection {
  const AdhkarCollection({required this.id, required this.title, this.sort = 0});
  final String id;
  final String title;
  final int sort;

  factory AdhkarCollection.fromJson(Map<String, Object?> j) =>
      AdhkarCollection(id: j['id']! as String, title: j['title']! as String, sort: (j['sort'] as int?) ?? 0);

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'sort': sort};
}

/// One dhikr as the content editor entered it, with where it comes from.
class Dhikr {
  const Dhikr({
    required this.id,
    required this.collection,
    required this.text,
    required this.source,
    this.repeat = 1,
    this.sort = 0,
    this.note = '',
  });

  final String id;
  final String collection;
  final String text;

  /// How many times it is said.
  final int repeat;

  /// The reference it was taken from. Always shown with the text.
  final String source;

  /// An optional word on its meaning or virtue, from the same source.
  final String note;
  final int sort;

  factory Dhikr.fromJson(Map<String, Object?> j) => Dhikr(
        id: j['id']! as String,
        collection: j['collection']! as String,
        text: j['text']! as String,
        source: j['source']! as String,
        repeat: (j['repeat'] as int?) ?? 1,
        sort: (j['sort'] as int?) ?? 0,
        note: (j['note'] as String?) ?? '',
      );

  Map<String, Object?> toJson() =>
      {'id': id, 'collection': collection, 'text': text, 'source': source, 'repeat': repeat, 'sort': sort, 'note': note};
}

/// All shared adhkar content at one version.
class AdhkarContent {
  const AdhkarContent({required this.version, required this.collections, required this.items});
  static const empty = AdhkarContent(version: 0, collections: [], items: []);

  final int version;
  final List<AdhkarCollection> collections;
  final List<Dhikr> items;

  factory AdhkarContent.fromJson(Map<String, Object?> j) => AdhkarContent(
        version: (j['version'] as int?) ?? 0,
        collections: [
          for (final c in (j['collections'] as List? ?? const [])) AdhkarCollection.fromJson((c as Map).cast())
        ]..sort((a, b) => a.sort.compareTo(b.sort)),
        items: [for (final i in (j['items'] as List? ?? const [])) Dhikr.fromJson((i as Map).cast())],
      );

  Map<String, Object?> toJson() => {
        'version': version,
        'collections': [for (final c in collections) c.toJson()],
        'items': [for (final i in items) i.toJson()],
      };

  AdhkarCollection? collection(String id) => collections.where((c) => c.id == id).firstOrNull;

  /// The adhkar with [ids], in that order, skipping any no longer published.
  List<Dhikr> byIds(List<String> ids) {
    final byId = {for (final i in items) i.id: i};
    return [for (final id in ids) ?byId[id]];
  }

  /// The adhkar of [collection] in reading order.
  List<Dhikr> itemsOf(String collection) =>
      [for (final i in items) if (i.collection == collection) i]..sort((a, b) => a.sort.compareTo(b.sort));
}

/// The reader's id for the user's starred adhkar, read like a collection.
const favoritesCollection = 'favorites';

/// Which collection a wird reads, if any.
String? adhkarCollectionFor(String wirdId) => const {
      'adhkar-sabah': 'sabah',
      'adhkar-masa': 'masa',
      'adhkar-nawm': 'sleep',
      'adhkar-istiqaz': 'wake',
    }[wirdId];

/// Reading a collection with a counter: each tap counts one repetition of
/// the current dhikr and moves on when its count is reached.
class AdhkarSession {
  AdhkarSession(this.items) : _left = [for (final d in items) d.repeat];

  final List<Dhikr> items;
  final List<int> _left;
  int _index = 0;

  int get index => _index;
  bool get done => _index >= items.length;

  /// Repetitions still to say for dhikr [i].
  int leftOf(int i) => _left[i];

  /// Repetitions said across the whole collection.
  int get said => [for (var i = 0; i < items.length; i++) items[i].repeat - _left[i]].fold(0, (a, b) => a + b);

  /// Counts one repetition. Returns true when this finished the collection.
  bool tap() {
    if (done) return false;
    if (_left[_index] > 0) _left[_index]--;
    if (_left[_index] == 0) _index++;
    return done;
  }

  /// Moves to dhikr [i], for readers who skip back or ahead.
  void jumpTo(int i) {
    if (i >= 0 && i < items.length) _index = i;
  }
}
