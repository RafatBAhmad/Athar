import 'package:athar/domain/alarms/alarm_plan.dart';
import 'package:athar/domain/alarms/clock.dart';
import 'package:athar/domain/alarms/interval_timer.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Wednesday 2 December 2026, 22:00.
  final now = DateTime(2026, 12, 2, 22);
  Wird wirdOf(ClockAlarm a) => clockAlarmWird(a, title: 'منبّه', time: '${a.hour}:${a.minute}');

  test('a one-time alarm rings today if its time is ahead, otherwise tomorrow', () {
    expect(nextOnceDate(23, 0, now), const LocalDate(2026, 12, 2));
    expect(nextOnceDate(5, 30, now), const LocalDate(2026, 12, 3));
  });

  test('repeating alarms ring on their weekdays; empty means every day', () {
    const daily = ClockAlarm(id: 'a', hour: 5, minute: 0);
    const fridays = ClockAlarm(id: 'b', hour: 9, minute: 0, weekdays: {5});
    expect(nextRing(daily, now), DateTime(2026, 12, 3, 5));
    expect(nextRing(fridays, now), DateTime(2026, 12, 4, 9));
    expect(nextRing(daily.copyWith(enabled: false), now), isNull);
    final once = ClockAlarm(id: 'c', hour: 5, minute: 30, once: nextOnceDate(5, 30, now));
    expect(nextRing(once, now), DateTime(2026, 12, 3, 5, 30));
    // Once its day has passed it never rings again.
    expect(nextRing(once, DateTime(2026, 12, 3, 6)), isNull);
  });

  test('alarms survive storage and bad entries are refused', () {
    const a = ClockAlarm(id: 'x', hour: 6, minute: 15, label: 'رياضة', weekdays: {1, 3}, style: AlarmStyle.notification);
    final back = ClockAlarm.fromJson(a.toJson())!;
    expect((back.hour, back.minute, back.label, back.style, back.once), (6, 15, 'رياضة', AlarmStyle.notification, null));
    expect(back.weekdays, {1, 3});
    expect(ClockAlarm.fromJson({'id': 'y', 'h': 25, 'm': 0}), isNull);
  });

  test('planned rings use their own ids and carry the label and time', () {
    final plan = planClockAlarms(const [
      ClockAlarm(id: 'a', hour: 5, minute: 0),
      ClockAlarm(id: 'b', hour: 23, minute: 30, label: 'نوم', style: AlarmStyle.notification),
      ClockAlarm(id: 'c', hour: 7, minute: 0, enabled: false),
    ], now, wirdOf: wirdOf);
    expect(plan.first.wird.title, 'نوم');
    expect(plan.first.at, DateTime(2026, 12, 2, 23, 30));
    expect(plan.where((p) => p.wird.id == 'clock-a'), hasLength(2)); // tomorrow and the day after
    expect(plan.every((p) => isClockAlarm(p.wird.id) && !isPrayerAlarm(p.wird.id)), isTrue);
    expect(plan.map((p) => p.id).toSet(), hasLength(plan.length));
    expect(plan.first.wird.detail, '23:30');
  });

  group('interval timer', () {
    const plan = IntervalPlan(work: Duration(minutes: 1), rest: Duration(seconds: 10), rounds: 3);

    test('runs work and rest in turn, with no rest after the last round', () {
      expect(plan.total, const Duration(minutes: 3, seconds: 20));
      expect(plan.at(Duration.zero), (phase: IntervalPhase.work, round: 1, left: const Duration(minutes: 1)));
      expect(plan.at(const Duration(seconds: 65)), (phase: IntervalPhase.rest, round: 1, left: const Duration(seconds: 5)));
      expect(plan.at(const Duration(seconds: 70)), (phase: IntervalPhase.work, round: 2, left: const Duration(minutes: 1)));
      expect(plan.at(const Duration(seconds: 199)).phase, IntervalPhase.work);
      expect(plan.at(const Duration(seconds: 199)).round, 3);
      expect(plan.at(const Duration(seconds: 200)).phase, IntervalPhase.done);
    });

    test('lists every change of phase for the cues', () {
      expect(plan.changes().map((c) => (c.at.inSeconds, c.phase, c.round)), [
        (60, IntervalPhase.rest, 1),
        (70, IntervalPhase.work, 2),
        (130, IntervalPhase.rest, 2),
        (140, IntervalPhase.work, 3),
        (200, IntervalPhase.done, 3),
      ]);
    });
  });
}
