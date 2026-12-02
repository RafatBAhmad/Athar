import 'package:athar/domain/books/circles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a circle from the server lists the furthest reader first', () {
    final c = ReadingCircle.fromJson({
      'id': 7,
      'code': 'K7P2QX',
      'name': 'حلقة الفجر',
      'bookTitle': 'كتاب',
      'totalPages': 200,
      'isLeader': false,
      'members': [
        {'userId': 1, 'name': 'أ', 'pagesRead': 40, 'updatedAt': '2026-12-01T10:00:00Z', 'isLeader': true},
        {'userId': 2, 'name': 'ب', 'pagesRead': 150, 'updatedAt': '2026-12-02T10:00:00Z', 'isMe': true},
        {'userId': 3, 'name': 'ج', 'pagesRead': 0, 'updatedAt': '2026-12-02T10:00:00Z'},
      ],
    });
    expect(c.members.map((m) => m.name), ['ب', 'أ', 'ج']);
    expect(c.me!.userId, 2);
    expect(c.progressOf(c.me!), 0.75);
    expect(c.averagePages, 63);
    expect(c.bookAuthor, '');
  });

  test('codes forgive case, spaces and dashes', () {
    expect(normaliseCircleCode('k7p 2qx'), 'K7P2QX');
    expect(isCircleCode('k7p-2qx'), isTrue);
    expect(isCircleCode('K7P2Q'), isFalse);
    expect(isCircleCode('K7P2Q0'), isFalse); // 0 and 1 are never used
  });

  test('links between circles and books survive storage, bad entries are skipped', () {
    final links = {7: 'book-a', 12: 'book-b'};
    expect(parseCircleLinks(encodeCircleLinks(links)), links);
    expect(parseCircleLinks(['x:y', '3:', '4:book']), {4: 'book'});
  });
}
