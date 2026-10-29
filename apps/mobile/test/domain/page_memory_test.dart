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
    final plan = const ReviewPlanner().plan(memory, now, nextNewPage: 299);
    expect(plan.near, [300]);
    expect(plan.far, [10, 11]);
    expect(plan.newPages, [299]);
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

  test('new pages follow the chosen direction and skip memorized ones', () {
    final memory = {
      603: PageMemory(page: 603, stabilityDays: 99, lastReviewed: t0, memorizedAt: t0),
    };
    final plan = const ReviewPlanner(newPerDay: 2)
        .plan(memory, t0, nextNewPage: 604, direction: -1);
    expect(plan.newPages, [604, 602]);
  });

  test('grades follow recitation mistakes', () {
    expect(MemoryModel.gradeFromMistakes(0), ReviewGrade.easy);
    expect(MemoryModel.gradeFromMistakes(0, hesitations: 1), ReviewGrade.good);
    expect(MemoryModel.gradeFromMistakes(2), ReviewGrade.hard);
    expect(MemoryModel.gradeFromMistakes(4), ReviewGrade.again);
  });
}
