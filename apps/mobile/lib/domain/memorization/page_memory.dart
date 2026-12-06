import 'dart:math' as math;

import '../events/act_event.dart';
import 'mushaf.dart';

/// Memory state of one mushaf page, inspired by the FSRS model.
class PageMemory {
  const PageMemory({
    required this.page,
    required this.stabilityDays,
    required this.lastReviewed,
    required this.memorizedAt,
    this.reviews = 0,
    this.lapses = 0,
    this.knownBefore = false,
    this.repetitions,
    this.lastGrade,
    this.beforeLastReview,
  });

  final int page;

  /// Days until recall falls to 90%. Grows with each successful review.
  final double stabilityDays;
  final DateTime lastReviewed;
  final DateTime memorizedAt;
  final int reviews;
  final int lapses;

  /// Recorded as already known when the user started (e.g. a whole juz),
  /// so it belongs to far review from day one.
  final bool knownBefore;

  /// Times the page was repeated while it was memorized, if counted.
  final int? repetitions;

  /// The grade of the latest review, and the state just before it, so a
  /// second grade in the same sitting replaces the first instead of
  /// stacking on it.
  final ReviewGrade? lastGrade;
  final PageMemory? beforeLastReview;

  /// The grade given in the current sitting, if any.
  ReviewGrade? gradeInSitting(DateTime now) =>
      lastGrade != null && now.difference(lastReviewed) < MemoryModel.sitting ? lastGrade : null;

  static const _factor = 19 / 81;
  static const _decay = -0.5;

  /// Probability of recalling the page at [now]: 1 right after a review,
  /// exactly 0.9 after [stabilityDays].
  double retrievability(DateTime now) {
    final days = math.max(0, now.difference(lastReviewed).inMinutes / 1440);
    return math.pow(1 + _factor * days / stabilityDays, _decay).toDouble();
  }

  /// When recall is expected to drop to 90%.
  DateTime get dueAt =>
      lastReviewed.add(Duration(minutes: (stabilityDays * 1440).round()));

  bool isDue(DateTime now) => !now.isBefore(dueAt);

  /// How firm the page is, 0–1, as shown to the user: the interval it has
  /// earned (on a log scale up to the longest, sixty days), weighted by the
  /// last grade, and fading as recall drops. Unlike [retrievability], it
  /// does not jump to 100% after every review: a page recited with
  /// difficulty stays visibly weaker than one recited perfectly.
  double firmness(DateTime now) {
    final span = math.log(1 + math.min(stabilityDays, firmDays)) / math.log(1 + firmDays);
    final grade = switch (lastGrade) {
      ReviewGrade.again => 0.4,
      ReviewGrade.hard => 0.7,
      ReviewGrade.good => 0.9,
      ReviewGrade.easy => 1.0,
      null => knownBefore ? 0.85 : 0.8,
    };
    return (grade * (0.35 + 0.65 * span) * retrievability(now)).clamp(0.0, 1.0);
  }

  /// The interval at which a page counts as fully firm.
  static const firmDays = 60.0;

  /// Pages memorized within [days] are in near review (مراجعة قريبة).
  bool isRecent(DateTime now, {int days = 30}) =>
      !knownBefore && now.difference(memorizedAt).inDays < days;
}

/// Turns page events into memory states. Pure: same events, same result.
class MemoryModel {
  const MemoryModel({this.initialStabilityDays = 1, this.minStabilityDays = 0.5, this.maxStabilityDays = 60});

  final double initialStabilityDays;
  final double minStabilityDays;

  /// No page goes longer than this between reviews, however firm.
  final double maxStabilityDays;

  /// Grades of one page this close together are one review: the last
  /// grade stands, as if the user changed their mind.
  static const sitting = Duration(hours: 12);

  /// The state after a review graded [grade] at [at].
  PageMemory review(PageMemory m, ReviewGrade grade, DateTime at) {
    final prior = m.beforeLastReview;
    if (m.gradeInSitting(at) != null && prior != null) m = prior;
    final r = m.retrievability(at);
    // Reviewing a page that was closer to forgotten strengthens it more.
    final s = switch (grade) {
      ReviewGrade.again => math.max(minStabilityDays, m.stabilityDays * 0.3),
      // A hard review means the page was weaker than thought: it comes back
      // sooner, though not as soon as a forgotten one.
      ReviewGrade.hard => math.max(minStabilityDays, m.stabilityDays * 0.7),
      ReviewGrade.good => m.stabilityDays * (1.8 + 1.2 * (1 - r)),
      ReviewGrade.easy => m.stabilityDays * (2.5 + 1.5 * (1 - r)),
    };
    return PageMemory(
      page: m.page,
      stabilityDays: math.min(s, math.max(maxStabilityDays, m.stabilityDays)),
      lastReviewed: at,
      memorizedAt: m.memorizedAt,
      reviews: m.reviews + 1,
      lapses: m.lapses + (grade == ReviewGrade.again ? 1 : 0),
      knownBefore: m.knownBefore,
      repetitions: m.repetitions,
      lastGrade: grade,
      beforeLastReview: m,
    );
  }

  /// Maps a recitation result to a grade.
  static ReviewGrade gradeFromMistakes(int mistakes, {int hesitations = 0}) {
    if (mistakes >= 3) return ReviewGrade.again;
    if (mistakes >= 1) return ReviewGrade.hard;
    return hesitations == 0 ? ReviewGrade.easy : ReviewGrade.good;
  }

  /// Folds [events] (any order) into the current state of every page.
  Map<int, PageMemory> replay(Iterable<ActEvent> events) {
    final sorted = events.toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final pages = <int, PageMemory>{};
    for (final e in sorted) {
      switch (e.payload) {
        case PageMemorized(:final page, :final stabilityDays, :final repetitions) when Mushaf.isValidPage(page):
          pages[page] = PageMemory(
            page: page,
            stabilityDays: stabilityDays ?? initialStabilityDays,
            lastReviewed: e.occurredAt,
            memorizedAt: e.occurredAt,
            knownBefore: stabilityDays != null,
            repetitions: repetitions,
          );
        case PageReviewed(:final page, :final grade):
          final m = pages[page];
          if (m != null) pages[page] = review(m, grade, e.occurredAt);
        default:
          break;
      }
    }
    return pages;
  }
}

/// Today's memorization work, built like a traditional halaqa:
/// new memorization, near review and far review.
class ReviewPlan {
  const ReviewPlan({required this.newPages, required this.near, required this.far});
  final List<int> newPages;
  final List<int> near;
  final List<int> far;
  int get total => newPages.length + near.length + far.length;
}

class ReviewPlanner {
  const ReviewPlanner({this.newPerDay = 1, this.farCapacity = 10, this.nearWindowDays = 30});

  final int newPerDay;

  /// Most far-review pages to schedule in one day.
  final int farCapacity;
  final int nearWindowDays;

  /// New pages continue from the first unmemorized page in [direction]:
  /// -1 starts at An-Nas and moves towards Al-Fatiha, +1 the reverse.
  ReviewPlan plan(Map<int, PageMemory> memory, DateTime now, {int direction = -1}) {
    final due = memory.values.where((m) => m.isDue(now)).toList()
      ..sort((a, b) => a.retrievability(now).compareTo(b.retrievability(now)));
    final near = [
      for (final m in due)
        if (m.isRecent(now, days: nearWindowDays)) m.page
    ]..sort();
    final far = [
      for (final m in due)
        if (!m.isRecent(now, days: nearWindowDays)) m.page
    ].take(farCapacity).toList();
    final newPages = <int>[];
    for (var p = memorizationStart(direction);
        newPages.length < newPerDay && Mushaf.isValidPage(p);
        p += direction) {
      if (!memory.containsKey(p)) newPages.add(p);
    }
    return ReviewPlan(newPages: newPages, near: near, far: far);
  }
}

/// Memorization starts from one end of the mushaf only: An-Nas (page 604)
/// going back, or Al-Fatiha (page 1) going forward.
int memorizationStart(int direction) => direction < 0 ? Mushaf.pageCount : 1;

/// The next page to memorize: the first page not yet memorized, counting
/// from the start of [direction]. Null once the whole mushaf is memorized.
int? nextNewPage(Map<int, PageMemory> memory, int direction) {
  for (var p = memorizationStart(direction); Mushaf.isValidPage(p); p += direction) {
    if (!memory.containsKey(p)) return p;
  }
  return null;
}
