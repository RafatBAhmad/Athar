import 'package:athar/domain/adhkar/adhkar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const a = Dhikr(id: 'a', collection: 'sabah', text: 'a', source: 's', repeat: 1, sort: 1);
  const b = Dhikr(id: 'b', collection: 'sabah', text: 'b', source: 's', repeat: 3, sort: 0);
  const c = Dhikr(id: 'c', collection: 'masa', text: 'c', source: 's');

  test('content round-trips and lists a collection in reading order', () {
    const content = AdhkarContent(
      version: 7,
      collections: [AdhkarCollection(id: 'masa', title: 'م', sort: 2), AdhkarCollection(id: 'sabah', title: 'ص', sort: 1)],
      items: [a, b, c],
    );
    final back = AdhkarContent.fromJson(content.toJson());
    expect(back.version, 7);
    expect(back.collections.map((c) => c.id), ['sabah', 'masa']);
    expect(back.itemsOf('sabah').map((d) => d.id), ['b', 'a']);
    expect(back.collection('masa')!.title, 'م');
    expect(AdhkarContent.fromJson(const {}).items, isEmpty);
  });

  test('favourites come back in the order starred, without removed adhkar', () {
    const content = AdhkarContent(version: 1, collections: [], items: [a, b, c]);
    expect(content.byIds(['c', 'gone', 'a']).map((d) => d.id), ['c', 'a']);
  });

  test('the morning and evening awrad read their collections', () {
    expect(adhkarCollectionFor('adhkar-sabah'), 'sabah');
    expect(adhkarCollectionFor('adhkar-masa'), 'masa');
    expect(adhkarCollectionFor('adhkar-nawm'), 'sleep');
    expect(adhkarCollectionFor('adhkar-istiqaz'), 'wake');
    expect(adhkarCollectionFor('duha'), isNull);
  });

  test('the counter moves on when a dhikr is said its number of times', () {
    final s = AdhkarSession([b, a]);
    expect(s.tap(), isFalse);
    expect(s.leftOf(0), 2);
    s
      ..tap()
      ..tap();
    expect(s.index, 1);
    expect(s.tap(), isTrue);
    expect(s.done, isTrue);
    expect(s.said, 4);
    expect(s.tap(), isFalse);
  });

  test('jumping skips around without losing counts', () {
    final s = AdhkarSession([b, a])..tap();
    s.jumpTo(1);
    expect(s.tap(), isTrue); // the last one was finished; earlier ones may be skipped
    expect(s.leftOf(0), 2);
  });
}
