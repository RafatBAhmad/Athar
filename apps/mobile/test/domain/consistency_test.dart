import 'package:athar/domain/consistency/consistency.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

const today = LocalDate(2026, 10, 26);
const model = ConsistencyModel();

Map<LocalDate, DayActivity> days(int count, int Function(int age) done, {int planned = 7}) => {
      for (var age = 0; age < count; age++)
        today.addDays(-age): DayActivity(
            date: today.addDays(-age), done: done(age), planned: planned),
    };

void main() {
  test('a small wird every day beats a full wird every other day', () {
    final small = model.evaluate(
        history: days(30, (_) => 1), today: today, plannedPerDay: 7);
    final bursty = model.evaluate(
        history: days(30, (age) => age.isEven ? 7 : 0), today: today, plannedPerDay: 7);
    expect(small.score, greaterThan(bursty.score));
    expect(small.streak, 30);
  });

  test('perfect month scores 100', () {
    final r = model.evaluate(history: days(30, (_) => 7), today: today, plannedPerDay: 7);
    expect(r.score, 100);
    expect(r.keptDays, 30);
  });

  test('an unfinished today does not break the streak or the score', () {
    final h = days(30, (age) => age == 0 ? 0 : 3);
    final r = model.evaluate(history: h, today: today, plannedPerDay: 7);
    expect(r.streak, 29);
    expect(r.windowDays, 29);
  });

  test('days before the user started are not counted against them', () {
    final h = days(5, (_) => 7);
    final r = model.evaluate(
        history: h, today: today, plannedPerDay: 7, firstDay: today.addDays(-4));
    expect(r.score, 100);
  });

  test('detects a lapse after a kept period, ignores short gaps', () {
    // Oldest → newest: 10 kept, 4 missed, 5 kept, 2 missed, 3 kept.
    final pattern = [...List.filled(10, 1), ...List.filled(4, 0), ...List.filled(5, 1),
        ...List.filled(2, 0), ...List.filled(3, 1)];
    final start = today.addDays(-(pattern.length - 1));
    final h = {
      for (var i = 0; i < pattern.length; i++)
        start.addDays(i): DayActivity(date: start.addDays(i), done: pattern[i], planned: 7)
    };
    final lapses = model.findLapses(history: h, from: start, to: today);
    expect(lapses.length, 1);
    expect(lapses.single.start, start.addDays(10));
    expect(lapses.single.days, 4);
  });
}
