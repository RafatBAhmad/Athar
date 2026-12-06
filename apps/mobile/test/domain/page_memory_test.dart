import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/memorization/mushaf.dart';
import 'package:athar/domain/memorization/page_memory.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 9, 1, 5);
var _n = 0;
ActEvent ev(EventPayload p, DateTime at) => ActEvent(
    id: '${_n++}', payload: p, occurredAt: at, recordedAt: at,
    localDate: LocalDate.fromDateTime(at), deviceId: 'a');

void main() {
  const model = MemoryModel();

  test('mushaf layout covers 604 pages in 30 ajza', () {
    final all = [for (var j = 1; j <= 30; j++) ...Mushaf.pagesOf(j)];
    expect(all.length, 604);
    expect(all.toSet().length, 604);
    expect(Mushaf.juzOf(1), 1);
    expect(Mushaf.juzOf(254), 13);
    expect(Mushaf.juzOf(604), 30);
  });

  test('recall is 90% exactly one stability interval after review', () {
    final m = PageMemory(page: 1, stabilityDays: 4, lastReviewed: t0, memorizedAt: t0);
    expect(m.retrievability(t0), 1.0);
    expect(m.retrievability(t0.add(const Duration(days: 4))), closeTo(0.9, 1e-9));
    expect(m.dueAt, t0.add(const Duration(days: 4)));
  });

  test('good reviews grow stability; a failed one shrinks it', () {
    var m = PageMemory(page: 1, stabilityDays: 1, lastReviewed: t0, memorizedAt: t0);
    m = model.review(m, ReviewGrade.good, t0.add(const Duration(days: 1)));
    expect(m.stabilityDays, greaterThan(1.8));
    final before = m.stabilityDays;
    m = model.review(m, ReviewGrade.again, t0.add(const Duration(days: 3)));
    expect(m.stabilityDays, lessThan(before));
    expect(m.lapses, 1);
  });

  test('reviewing later (more forgotten) earns a bigger gain', () {
    final m = PageMemory(page: 1, stabilityDays: 5, lastReviewed: t0, memorizedAt: t0);
    final early = model.review(m, ReviewGrade.good, t0.add(const Duration(days: 1)));
    final late = model.review(m, ReviewGrade.good, t0.add(const Duration(days: 12)));
    expect(late.stabilityDays, greaterThan(early.stabilityDays));
  });

  test('replay ignores reviews of pages never memorized', () {
    final pages = model.replay([
      ev(const PageReviewed(page: 2, grade: ReviewGrade.good), t0),
      ev(const PageMemorized(page: 604), t0),
      ev(const PageReviewed(page: 604, grade: ReviewGrade.easy), t0.add(const Duration(days: 1))),
    ]);
    expect(pages.keys, [604]);
    expect(pages[604]!.reviews, 1);
  });

  test('the repetitions counted when memorizing stay with the page after reviews', () {
    final pages = model.replay([
      ev(const PageMemorized(page: 604, repetitions: 25), t0),
      ev(const PageReviewed(page: 604, grade: ReviewGrade.good), t0.add(const Duration(days: 1))),
      ev(const PageMemorized(page: 603), t0),
    ]);
    expect(pages[604]!.repetitions, 25);
    expect(pages[603]!.repetitions, isNull);
  });

  test('plan splits due pages into near and far review, weakest far first', () {
    final now = t0.add(const Duration(days: 60));
    final memory = {
      10: PageMemory(page: 10, stabilityDays: 2, lastReviewed: t0, memorizedAt: t0),
      11: PageMemory(page: 11, stabilityDays: 20, lastReviewed: t0, memorizedAt: t0),
      300: PageMemory(page: 300, stabilityDays: 1,
          lastReviewed: now.subtract(const Duration(days: 2)),
          memorizedAt: now.subtract(const Duration(days: 5))),
      400: PageMemory(page: 400, stabilityDays: 30,
          lastReviewed: now.subtract(const Duration(days: 1)), memorizedAt: t0),
    };
    final plan = const ReviewPlanner().plan(memory, now);
    expect(plan.near, [300]);
    expect(plan.far, [10, 11]);
    expect(plan.newPages, [604]);
  });

  test('pages known before the app start with the given stability', () {
    final pages = model.replay([
      ev(const PageMemorized(page: 600, stabilityDays: 30), t0),
      ev(const PageMemorized(page: 1), t0),
    ]);
    expect(pages[600]!.stabilityDays, 30);
    expect(pages[600]!.isDue(t0.add(const Duration(days: 29))), isFalse);
    expect(pages[1]!.stabilityDays, 1);
  });

  test('pages known before the app go to far review, not near review', () {
    final pages = model.replay([
      for (var p = 582; p <= 604; p++) ev(PageMemorized(page: p, stabilityDays: 3), t0),
      ev(const PageMemorized(page: 581), t0),
    ]);
    final plan = const ReviewPlanner(farCapacity: 10)
        .plan(pages, t0.add(const Duration(days: 5)));
    expect(plan.near, [581]);
    expect(plan.far.length, 10);
    expect(plan.far.every((p) => p >= 582), isTrue);
  });

  PageMemory known(int p) =>
      PageMemory(page: p, stabilityDays: 99, lastReviewed: t0, memorizedAt: t0);

  test('new pages start from An-Nas going back and skip memorized ones', () {
    final memory = {604: known(604), 603: known(603), 601: known(601)};
    final plan = const ReviewPlanner(newPerDay: 2).plan(memory, t0, direction: -1);
    expect(plan.newPages, [602, 600]);
    expect(nextNewPage(memory, -1), 602);
  });

  test('new pages start from Al-Fatiha going forward', () {
    final memory = {for (final p in Mushaf.pagesOf(30)) p: known(p), 1: known(1)};
    final plan = const ReviewPlanner(newPerDay: 3).plan(memory, t0, direction: 1);
    expect(plan.newPages, [2, 3, 4]);
    expect(nextNewPage(memory, 1), 2);
  });

  test('a pre-known juz in the chosen direction moves the start past it', () {
    final amma = {for (final p in Mushaf.pagesOf(30)) p: known(p)};
    expect(nextNewPage(amma, -1), Mushaf.juzStartPages[29] - 1);
    final first = {for (final p in Mushaf.pagesOf(1)) p: known(p)};
    expect(nextNewPage(first, 1), Mushaf.juzStartPages[1]);
    expect(nextNewPage(first, -1), 604);
  });

  test('nothing new once the whole mushaf is memorized', () {
    final all = {for (var p = 1; p <= Mushaf.pageCount; p++) p: known(p)};
    expect(nextNewPage(all, -1), isNull);
    expect(nextNewPage(all, 1), isNull);
    expect(const ReviewPlanner().plan(all, t0).newPages, isEmpty);
  });

  test('grades follow recitation mistakes', () {
    expect(MemoryModel.gradeFromMistakes(0), ReviewGrade.easy);
    expect(MemoryModel.gradeFromMistakes(0, hesitations: 1), ReviewGrade.good);
    expect(MemoryModel.gradeFromMistakes(2), ReviewGrade.hard);
    expect(MemoryModel.gradeFromMistakes(4), ReviewGrade.again);
  });

  test('grades in one sitting replace each other instead of stacking', () {
    const model = MemoryModel();
    final m = PageMemory(page: 5, stabilityDays: 10, lastReviewed: t0, memorizedAt: t0);
    final at = t0.add(const Duration(days: 10));
    final once = model.review(m, ReviewGrade.easy, at);
    var tapped = model.review(m, ReviewGrade.good, at);
    for (var i = 0; i < 4; i++) {
      tapped = model.review(tapped, ReviewGrade.good, at.add(Duration(minutes: i)));
    }
    tapped = model.review(tapped, ReviewGrade.easy, at.add(const Duration(minutes: 5)));
    expect(tapped.stabilityDays, closeTo(once.stabilityDays, 0.01));
    expect(tapped.reviews, 1);
    expect(tapped.gradeInSitting(at.add(const Duration(hours: 1))), ReviewGrade.easy);
    expect(tapped.gradeInSitting(at.add(const Duration(hours: 13))), isNull);

    // The next day is a new review that builds on it.
    final later = model.review(tapped, ReviewGrade.good, at.add(const Duration(days: 1)));
    expect(later.stabilityDays, greaterThan(tapped.stabilityDays));
    expect(later.reviews, 2);
  });

  test('the same holds when replaying events', () {
    final day = t0.add(const Duration(days: 3));
    final pages = const MemoryModel().replay([
      ev(const PageMemorized(page: 9, stabilityDays: 10), t0),
      for (var i = 0; i < 5; i++) ev(const PageReviewed(page: 9, grade: ReviewGrade.good), day.add(Duration(seconds: i))),
    ]);
    final single = const MemoryModel()
        .review(PageMemory(page: 9, stabilityDays: 10, lastReviewed: t0, memorizedAt: t0, knownBefore: true), ReviewGrade.good, day);
    expect(pages[9]!.stabilityDays, closeTo(single.stabilityDays, 0.01));
  });

  test('no page goes more than sixty days between reviews', () {
    const model = MemoryModel();
    var m = PageMemory(page: 5, stabilityDays: 30, lastReviewed: t0, memorizedAt: t0);
    for (var i = 1; i <= 6; i++) {
      m = model.review(m, ReviewGrade.easy, m.dueAt);
    }
    expect(m.stabilityDays, 60);
  });

  test('firmness tells a hard review from an easy one, unlike recall', () {
    const model = MemoryModel();
    final m = PageMemory(page: 5, stabilityDays: 10, lastReviewed: t0, memorizedAt: t0, knownBefore: true);
    final at = t0.add(const Duration(days: 10));
    final hard = model.review(m, ReviewGrade.hard, at);
    final easy = model.review(m, ReviewGrade.easy, at);
    // Both are recalled for certain right after the review...
    expect(hard.retrievability(at), 1);
    expect(easy.retrievability(at), 1);
    // ...but the hard one is weaker and comes back sooner.
    expect(hard.firmness(at), lessThan(0.7));
    expect(easy.firmness(at), greaterThan(0.85));
    expect(hard.dueAt.isBefore(m.dueAt.add(const Duration(days: 10))), isTrue);
    expect(hard.stabilityDays, lessThan(m.stabilityDays));
    // A page fades as its review falls due.
    expect(easy.firmness(easy.dueAt.add(const Duration(days: 30))), lessThan(easy.firmness(at)));
  });
}
