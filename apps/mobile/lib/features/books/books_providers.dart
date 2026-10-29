import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/books/books.dart';
import '../../domain/events/act_event.dart';

final _bookEventsProvider = StreamProvider<List<ActEvent>>((ref) => ref
    .watch(eventStoreProvider)
    .watchTypes({BookAdded.kType, BookArchived.kType, ReadingLogged.kType}));

/// The shelf: current books, then finished, then set aside.
final booksProvider = Provider<AsyncValue<List<Book>>>(
    (ref) => ref.watch(_bookEventsProvider).whenData(replayBooks));

/// Reading over the last days, counted by worship day.
final readingStatsProvider = Provider<ReadingStats>((ref) {
  final events = ref.watch(_bookEventsProvider).value ?? const <ActEvent>[];
  return readingStats(pagesByDay(events), ref.watch(worshipDayProvider).date);
});

/// Every benefit card, newest first.
final benefitsProvider = StreamProvider<List<Benefit>>((ref) => ref
    .watch(eventStoreProvider)
    .watchTypes({BenefitAdded.kType, BenefitReviewed.kType})
    .map(replayBenefits));

final dueBenefitsProvider = Provider<List<Benefit>>((ref) {
  final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
  return dueBenefits(ref.watch(benefitsProvider).value ?? const [], now);
});

/// Writes the user's reading as events.
class BookActions {
  BookActions(this._ref);
  final Ref _ref;
  static const _uuid = Uuid();

  Future<void> _append(EventPayload p) =>
      _ref.read(eventStoreProvider).append(p, day: _ref.read(worshipDayProvider).date);

  Future<String> add({required String title, required String author, required int totalPages}) async {
    final id = _uuid.v7();
    await _append(BookAdded(bookId: id, title: title.trim(), author: author.trim(), totalPages: totalPages));
    return id;
  }

  /// Logs [pages] read today and completes today's reading awrad, so the
  /// user does not have to tick them twice.
  Future<void> logReading(String bookId, int pages) async {
    await _append(ReadingLogged(bookId: bookId, pages: pages));
    final today = _ref.read(worshipDayProvider).date;
    final events = _ref.read(recentEventsProvider).value ?? const <ActEvent>[];
    final done = completedByDay(events)[today] ?? const <String>{};
    final awrad = _ref.read(awradProvider).value ?? const <Wird>[];
    for (final id in readingAwradToComplete(awrad, done)) {
      await _append(WirdCompleted(wirdId: id));
    }
  }

  Future<void> archive(String bookId) => _append(BookArchived(bookId: bookId));

  Future<void> addBenefit(String bookId, {required String text, String? question, int? page}) => _append(
        BenefitAdded(
          benefitId: _uuid.v7(),
          bookId: bookId,
          text: text.trim(),
          question: (question?.trim().isEmpty ?? true) ? null : question!.trim(),
          page: page,
        ),
      );

  Future<void> reviewBenefit(String benefitId, {required bool remembered}) =>
      _append(BenefitReviewed(benefitId: benefitId, remembered: remembered));
}

final bookActionsProvider = Provider(BookActions.new);
