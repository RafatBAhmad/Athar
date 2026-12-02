import '../awrad/wird.dart';
import '../prayer/prayer_times.dart';
import '../shared/local_date.dart';

/// One reminder to schedule with the operating system.
class PlannedAlarm {
  const PlannedAlarm({
    required this.id,
    required this.wird,
    required this.day,
    required this.at,
  });

  /// Stable per (day, wird), so rescheduling replaces rather than duplicates.
  final int id;
  final Wird wird;
  final LocalDate day;
  final DateTime at;

  AlarmStyle get style => wird.alarm;
}

/// iOS keeps at most 64 pending notifications; stay well under it.
const maxPendingAlarms = 48;

/// The reminders to schedule for the given worship [days], in time order.
///
/// Skips archived awrad, awrad without an alarm, times already past, and
/// awrad the user has already done that day.
List<PlannedAlarm> planAlarms({
  required List<Wird> awrad,
  required List<PrayerDay> days,
  required DateTime now,
  Map<LocalDate, Set<String>> done = const {},
}) {
  final out = <PlannedAlarm>[];
  for (final day in days) {
    for (var i = 0; i < awrad.length; i++) {
      final w = awrad[i];
      if (w.archived || w.alarm == AlarmStyle.none) continue;
      if (done[day.date]?.contains(w.id) ?? false) continue;
      final at = w.anchor.resolve(day);
      if (!at.isAfter(now)) continue;
      out.add(PlannedAlarm(id: alarmId(day.date, i), wird: w, day: day.date, at: at));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(maxPendingAlarms).toList();
}

/// A positive 31-bit id from the day and the wird's position.
int alarmId(LocalDate day, int wirdIndex) {
  final dayNumber = day.daysSince(const LocalDate(2020, 1, 1));
  return (dayNumber % 100000) * 100 + (wirdIndex % 100);
}

/// The snoozed copy of an alarm gets an id outside the planned range.
int snoozeId(int alarmId) => 900000000 + alarmId % 100000000;

/// Minutes after each prayer's time that the after-prayer reminder comes:
/// about when the prayer in congregation has ended.
const afterPrayerMinutes = 15;

const _afterPrayerPrefix = 'after-prayer-';

/// Reminders for the adhkar after each of the five prayers, shaped as awrad
/// so the plan can schedule them. They never appear in the user's awrad.
List<Wird> afterPrayerReminders(String title) => [
      for (final p in const [PrayerName.fajr, PrayerName.dhuhr, PrayerName.asr, PrayerName.maghrib, PrayerName.isha])
        Wird(
          id: '$_afterPrayerPrefix${p.name}',
          title: title,
          anchor: PrayerAnchor(p, afterPrayerMinutes),
          kind: WirdKind.adhkar,
          alarm: AlarmStyle.notification,
          order: 100,
        ),
    ];

bool isAfterPrayerReminder(String wirdId) => wirdId.startsWith(_afterPrayerPrefix);
