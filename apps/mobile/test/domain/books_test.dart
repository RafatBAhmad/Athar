import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/books/books.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 10, 1, 5);
var _n = 0;
ActEvent ev(EventPayload p, {int days = 0, int minutes = 0}) {
  final at = t0.add(Duration(days: days, minutes: minutes));
  return ActEvent(
      id: '${_n++}', payload: p, occurredAt: at, recordedAt: at,
      localDate: LocalDate.fromDateTime(at), deviceId: 'a');
}

const riyad = BookAdded(bookId: 'r', title: 'كتاب', author: 'مؤلف', totalPages: 100);

void main() {
  test('book events round-trip through JSON', () {
    for (final p in <EventPayload>[
      riyad,
      const BookArchived(bookId: 'r'),
      const BenefitAdded(benefitId: 'b', bookId: 'r', text: 'فائدة', question: 'سؤال', page: 12),
      const BenefitAdded(benefitId: 'b2', bookId: 'r', text: 'فائدة'),
      const BenefitReviewed(benefitId: 'b', remembered: true),
    ]) {
      final back = ActEvent.fromJson(ev(p).toJson()).payload;
      expect(back.runtimeType, p.runtimeType);
      expect(back.toJson(), p.toJson());
    }
  });

  test('reading moves a book forward and never past its last page', () {
    final books = replayBooks([
      ev(riyad),
      ev(const ReadingLogged(bookId: 'r', pages: 30), days: 1),
      ev(const ReadingLogged(bookId: 'r', pages: 90), days: 2),
      ev(const ReadingLogged(bookId: 'ghost', pages: 5), days: 2),
    ]);
    expect(books.single.pagesRead, 100);
    expect(books.single.finished, isTrue);
    expect(books.single.lastReadOn, LocalDate.fromDateTime(t0.add(const Duration(days: 2))));
  });

  test('the shelf lists current books first, then finished, then set aside', () {
    final books = replayBooks([
      ev(riyad),
      ev(const BookAdded(bookId: 'done', title: 'b', totalPages: 10), minutes: 1),
      ev(const BookAdded(bookId: 'aside', title: 'c', totalPages: 10), minutes: 2),
      ev(const BookAdded(bookId: 'new', title: 'd', totalPages: 10), minutes: 3),
      ev(const ReadingLogged(bookId: 'done', pages: 10), days: 1),
      ev(const BookArchived(bookId: 'aside'), days: 1),
      ev(const ReadingLogged(bookId: 'r', pages: 5), days: 3),
    ]);
    expect(books.map((b) => b.id), ['r', 'new', 'done', 'aside']);
  });

  test('reading a set-aside book brings it back', () {
    final books = replayBooks([
      ev(riyad),
      ev(const BookArchived(bookId: 'r'), days: 1),
      ev(const ReadingLogged(bookId: 'r', pages: 3), days: 2),
    ]);
    expect(books.single.current, isTrue);
  });

  test('weekly and monthly pages, and an honest daily pace', () {
    final today = LocalDate.fromDateTime(t0.add(const Duration(days: 20)));
    final stats = readingStats({
      today: 10,
      today.addDays(-1): 4,
      today.addDays(-6): 6,
      today.addDays(-7): 8, // outside the week, inside the fortnight
      today.addDays(-20): 50, // outside the fortnight, inside the month
    }, today);
    expect(stats.week, [6, 0, 0, 0, 0, 4, 10]);
    expect(stats.weekPages, 20);
    expect(stats.daysReadThisWeek, 3);
    expect(stats.monthPages, 78);
    expect(stats.dailyPace, 2);
    final book = replayBooks([ev(riyad), ev(const ReadingLogged(bookId: 'r', pages: 60))]).single;
    expect(stats.daysToFinish(book), 20);
    expect(readingStats(const {}, today).daysToFinish(book), isNull);
  });

  test('logging reading completes the reading awrad still open today', () {
    const reading = Wird(id: 'reading', title: 'r', anchor: PrayerAnchor(PrayerName.isha, 0), kind: WirdKind.reading);
    const other = Wird(id: 'q', title: 'q', anchor: PrayerAnchor(PrayerName.fajr, 0), kind: WirdKind.quran);
    expect(readingAwradToComplete([reading, other], {}), ['reading']);
    expect(readingAwradToComplete([reading, other], {'reading'}), isEmpty);
  });

  test('remembered benefits are spaced out; forgotten ones come back tomorrow', () {
    const add = BenefitAdded(benefitId: 'b', bookId: 'r', text: 'x');
    var cards = replayBenefits([ev(add)]);
    expect(cards.single.dueAt, t0.add(const Duration(days: 1)));
    expect(dueBenefits(cards, t0), isEmpty);
    expect(dueBenefits(cards, t0.add(const Duration(days: 1))), hasLength(1));

    cards = replayBenefits([
      ev(add),
      ev(const BenefitReviewed(benefitId: 'b', remembered: true), days: 1),
      ev(const BenefitReviewed(benefitId: 'b', remembered: true), days: 4),
    ]);
    expect(cards.single.box, 2);
    expect(cards.single.dueAt, t0.add(const Duration(days: 4 + 7)));

    cards = replayBenefits([
      ev(add),
      ev(const BenefitReviewed(benefitId: 'b', remembered: true), days: 1),
      ev(const BenefitReviewed(benefitId: 'b', remembered: false), days: 4),
    ]);
    expect(cards.single.box, 0);
    expect(cards.single.reviews, 2);
    expect(cards.single.dueAt, t0.add(const Duration(days: 5)));
  });

  test('the most overdue benefit comes first', () {
    final cards = replayBenefits([
      ev(const BenefitAdded(benefitId: 'new', bookId: 'r', text: 'x'), days: 2),
      ev(const BenefitAdded(benefitId: 'old', bookId: 'r', text: 'y')),
    ]);
    expect(dueBenefits(cards, t0.add(const Duration(days: 5))).map((b) => b.id), ['old', 'new']);
  });
}
