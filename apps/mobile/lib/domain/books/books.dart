import 'dart:math' as math;

import '../awrad/wird.dart';
import '../events/act_event.dart';
import '../shared/local_date.dart';

/// A book on the user's shelf, with how far they have read.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.totalPages,
    required this.pagesRead,
    required this.addedAt,
    this.lastReadOn,
    this.archived = false,
  });

  final String id;
  final String title;
  final String author;
  final int totalPages;

  /// Never more than [totalPages].
  final int pagesRead;
  final DateTime addedAt;
  final LocalDate? lastReadOn;
  final bool archived;

  bool get finished => pagesRead >= totalPages;
  bool get current => !finished && !archived;
  double get progress => totalPages == 0 ? 0 : pagesRead / totalPages;
  int get remaining => totalPages - pagesRead;

  Book _with({int? pagesRead, LocalDate? lastReadOn, bool? archived}) => Book(
        id: id,
        title: title,
        author: author,
        totalPages: totalPages,
        pagesRead: pagesRead ?? this.pagesRead,
        addedAt: addedAt,
        lastReadOn: lastReadOn ?? this.lastReadOn,
        archived: archived ?? this.archived,
      );
}

/// Folds book events into the shelf: current books first (most recently
/// read first), then finished, then set aside.
List<Book> replayBooks(Iterable<ActEvent> events) {
  final sorted = events.toList()..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  final books = <String, Book>{};
  for (final e in sorted) {
    switch (e.payload) {
      case BookAdded(:final bookId, :final title, :final author, :final totalPages) when totalPages > 0:
        books[bookId] = Book(
          id: bookId,
          title: title,
          author: author,
          totalPages: totalPages,
          pagesRead: 0,
          addedAt: e.occurredAt,
        );
      case ReadingLogged(:final bookId, :final pages):
        final b = books[bookId];
        if (b != null) {
          books[bookId] = b._with(
            pagesRead: (b.pagesRead + pages).clamp(0, b.totalPages),
            lastReadOn: e.localDate,
            // Reading a set-aside book brings it back.
            archived: false,
          );
        }
      case BookArchived(:final bookId):
        final b = books[bookId];
        if (b != null) books[bookId] = b._with(archived: true);
      default:
        break;
    }
  }
  int rank(Book b) => b.current ? 0 : (b.finished ? 1 : 2);
  DateTime touched(Book b) => b.lastReadOn?.startOfDay ?? b.addedAt;
  return books.values.toList()
    ..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : touched(b).compareTo(touched(a));
    });
}

/// Pages read on each worship day.
Map<LocalDate, int> pagesByDay(Iterable<ActEvent> events) {
  final out = <LocalDate, int>{};
  for (final e in events) {
    if (e.payload case ReadingLogged(:final pages)) {
      out[e.localDate] = (out[e.localDate] ?? 0) + pages;
    }
  }
  return out;
}

/// The user's reading over recent days.
class ReadingStats {
  const ReadingStats({
    required this.week,
    required this.weekPages,
    required this.monthPages,
    required this.dailyPace,
  });

  /// Pages read on each of the last seven days, oldest first, today last.
  final List<int> week;
  final int weekPages;

  /// Pages read in the last 30 days.
  final int monthPages;

  /// Average pages per day over the last 14 days, counting days without
  /// reading, so the estimate stays honest.
  final double dailyPace;

  int get daysReadThisWeek => week.where((p) => p > 0).length;

  /// Days until [book] is finished at the current pace, or null without one.
  int? daysToFinish(Book book) =>
      dailyPace <= 0 || book.finished ? null : (book.remaining / dailyPace).ceil();
}

ReadingStats readingStats(Map<LocalDate, int> byDay, LocalDate today) {
  int sum(int days) => [for (var i = 0; i < days; i++) byDay[today.addDays(-i)] ?? 0].fold(0, (a, b) => a + b);
  final week = [for (var i = 6; i >= 0; i--) byDay[today.addDays(-i)] ?? 0];
  return ReadingStats(
    week: week,
    weekPages: sum(7),
    monthPages: sum(30),
    dailyPace: sum(14) / 14,
  );
}

/// Reading awrad still open today, which logging any reading completes.
List<String> readingAwradToComplete(List<Wird> awrad, Set<String> doneToday) => [
      for (final w in awrad)
        if (w.kind == WirdKind.reading && !w.archived && !doneToday.contains(w.id)) w.id
    ];

/// A benefit card and where it stands in its review schedule.
class Benefit {
  const Benefit({
    required this.id,
    required this.bookId,
    required this.text,
    required this.addedAt,
    required this.dueAt,
    this.question,
    this.page,
    this.box = 0,
    this.reviews = 0,
  });

  final String id;
  final String bookId;
  final String text;
  final String? question;
  final int? page;
  final DateTime addedAt;
  final DateTime dueAt;

  /// Leitner box: how many times in a row it was remembered.
  final int box;
  final int reviews;

  bool isDue(DateTime now) => !now.isBefore(dueAt);
}

/// Days until the next review for each box. Remembering moves a benefit up
/// one box; forgetting sends it back to the first.
const benefitIntervals = [1, 3, 7, 16, 35, 80, 180];

/// Folds benefit events into cards, newest first.
List<Benefit> replayBenefits(Iterable<ActEvent> events) {
  final sorted = events.toList()..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  final cards = <String, Benefit>{};
  for (final e in sorted) {
    switch (e.payload) {
      case BenefitAdded(:final benefitId, :final bookId, :final text, :final question, :final page):
        cards[benefitId] = Benefit(
          id: benefitId,
          bookId: bookId,
          text: text,
          question: question,
          page: page,
          addedAt: e.occurredAt,
          dueAt: e.occurredAt.add(Duration(days: benefitIntervals.first)),
        );
      case BenefitReviewed(:final benefitId, :final remembered):
        final c = cards[benefitId];
        if (c == null) break;
        final box = remembered ? math.min(c.box + 1, benefitIntervals.length - 1) : 0;
        cards[benefitId] = Benefit(
          id: c.id,
          bookId: c.bookId,
          text: c.text,
          question: c.question,
          page: c.page,
          addedAt: c.addedAt,
          dueAt: e.occurredAt.add(Duration(days: benefitIntervals[box])),
          box: box,
          reviews: c.reviews + 1,
        );
      default:
        break;
    }
  }
  return cards.values.toList()..sort((a, b) => b.addedAt.compareTo(a.addedAt));
}

/// Benefits due at [now], most overdue first.
List<Benefit> dueBenefits(List<Benefit> all, DateTime now) =>
    [for (final b in all) if (b.isDue(now)) b]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
