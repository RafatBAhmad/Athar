import 'package:athar/domain/alarms/alarm_plan.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = PrayerCalculator(PrayerSettings(latitude: 31.7683, longitude: 35.2137));
  const offset = Duration(hours: 2);
  const today = LocalDate(2026, 11, 2);
  final days = [calc.compute(today, utcOffset: offset), calc.compute(today.addDays(1), utcOffset: offset)];
  final awrad = [
    for (final w in defaultAwrad)
      w.id == 'adhkar-masa'
          ? w.copyWith(alarm: AlarmStyle.call)
          : w.id == 'adhkar-sabah'
              ? w.copyWith(alarm: AlarmStyle.notification)
              : w,
  ];

  test('only awrad with an alarm are planned, in time order', () {
    final noon = DateTime(2026, 11, 2, 12);
    final plan = planAlarms(awrad: awrad, days: days, now: noon);
    expect(plan.map((a) => (a.wird.id, a.day)), [
      ('adhkar-masa', today),
      ('adhkar-sabah', today.addDays(1)),
      ('adhkar-masa', today.addDays(1)),
    ]);
    expect(plan.first.style, AlarmStyle.call);
    expect(plan.first.at, days.first[PrayerName.asr].add(const Duration(minutes: 30)));
  });

  test('past times and awrad already done are skipped', () {
    final evening = DateTime(2026, 11, 2, 20);
    final plan = planAlarms(
      awrad: awrad,
      days: days,
      now: evening,
      done: {today.addDays(1): {'adhkar-sabah'}},
    );
    expect(plan.map((a) => a.wird.id), ['adhkar-masa']);
    expect(plan.single.day, today.addDays(1));
  });

  test('ids are stable per day and wird, and distinct', () {
    final a = planAlarms(awrad: awrad, days: days, now: DateTime(2026, 11, 2, 1));
    final b = planAlarms(awrad: awrad, days: days, now: DateTime(2026, 11, 2, 1));
    expect(a.map((x) => x.id), b.map((x) => x.id));
    expect(a.map((x) => x.id).toSet().length, a.length);
    expect(alarmId(today, 3), isNot(alarmId(today.addDays(1), 3)));
    expect(snoozeId(alarmId(today, 3)), isNot(alarmId(today, 3)));
  });

  test('never more than the platform limit', () {
    final many = [for (var i = 0; i < 40; i++) defaultAwrad.first.copyWith(alarm: AlarmStyle.notification)];
    final week = [for (var d = 0; d < 7; d++) calc.compute(today.addDays(d), utcOffset: offset)];
    expect(planAlarms(awrad: many, days: week, now: DateTime(2026, 11, 1)).length, maxPendingAlarms);
  });

  test('after-prayer reminders come a quarter hour after each remaining prayer', () {
    final noon = DateTime(2026, 11, 2, 12);
    final extra = afterPrayerReminders('أذكار بعد الصلاة');
    final plan = planAlarms(awrad: extra, days: [days.first], now: noon);
    // Dhuhr's reminder (about 11:45 in Jerusalem in November) has passed.
    expect(plan.map((a) => a.wird.anchor.prayer), [PrayerName.asr, PrayerName.maghrib, PrayerName.isha]);
    expect(plan.first.at, days.first[PrayerName.asr].add(const Duration(minutes: afterPrayerMinutes)));
    expect(plan.every((a) => isAfterPrayerReminder(a.wird.id)), isTrue);
    expect(awrad.any((w) => isAfterPrayerReminder(w.id)), isFalse);
    // Alongside the user's awrad, ids stay distinct.
    final all = planAlarms(awrad: [...awrad, ...extra], days: days, now: noon);
    expect(all.map((a) => a.id).toSet(), hasLength(all.length));
  });

  test('prayer alarms ring at the adhan or the chosen minutes before, only when on', () {
    final alarms = parsePrayerAlarms(['fajr:call:15', 'maghrib:notification:0', 'isha:none:5', 'nonsense', 'dhuhr:call:999']);
    expect(alarms[PrayerName.fajr], const PrayerAlarm(PrayerName.fajr, style: AlarmStyle.call, minutesBefore: 15));
    expect(alarms[PrayerName.dhuhr]!.style, AlarmStyle.none); // out of range is ignored
    expect(parsePrayerAlarms([for (final a in alarms.values) a.encode()]), alarms);

    final awrad = prayerAlarmAwrad(alarms.values, (p) => 'صلاة ${p.name}');
    expect(awrad.map((w) => w.id), ['prayer-alarm-fajr', 'prayer-alarm-maghrib']);
    expect(awrad.every((w) => isPrayerAlarm(w.id) && !isAfterPrayerReminder(w.id)), isTrue);

    // Early morning: tomorrow's Fajr alarm rings a quarter hour before its adhan.
    final plan = planAlarms(awrad: awrad, days: days, now: DateTime(2026, 11, 2, 12));
    final fajr = plan.firstWhere((a) => a.wird.id == 'prayer-alarm-fajr');
    expect(fajr.day, today.addDays(1));
    expect(fajr.at, days[1][PrayerName.fajr].subtract(const Duration(minutes: 15)));
    expect(fajr.style, AlarmStyle.call);
    expect(plan.firstWhere((a) => a.wird.id == 'prayer-alarm-maghrib').at, days.first[PrayerName.maghrib]);
  });
}
