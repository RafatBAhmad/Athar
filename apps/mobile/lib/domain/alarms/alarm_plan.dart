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

/// The five prayers an alarm can be set for.
const alarmPrayers = [PrayerName.fajr, PrayerName.dhuhr, PrayerName.asr, PrayerName.maghrib, PrayerName.isha];

/// Minutes before the adhan the user may choose; 0 rings at the adhan.
const prayerAlarmLeads = [0, 5, 10, 15, 20, 30, 45, 60];

/// An alarm for a prayer itself, at its time or some minutes before.
class PrayerAlarm {
  const PrayerAlarm(this.prayer, {this.style = AlarmStyle.none, this.minutesBefore = 0});
  final PrayerName prayer;
  final AlarmStyle style;
  final int minutesBefore;

  PrayerAlarm copyWith({AlarmStyle? style, int? minutesBefore}) =>
      PrayerAlarm(prayer, style: style ?? this.style, minutesBefore: minutesBefore ?? this.minutesBefore);

  /// Stored as `prayer:style:minutes`.
  String encode() => '${prayer.name}:${style.name}:$minutesBefore';

  @override
  bool operator ==(Object other) =>
      other is PrayerAlarm && other.prayer == prayer && other.style == style && other.minutesBefore == minutesBefore;
  @override
  int get hashCode => Object.hash(prayer, style, minutesBefore);
}

/// One alarm per prayer, off unless stored otherwise. Bad entries are skipped.
Map<PrayerName, PrayerAlarm> parsePrayerAlarms(List<String> raw) {
  final out = {for (final p in alarmPrayers) p: PrayerAlarm(p)};
  for (final s in raw) {
    final parts = s.split(':');
    if (parts.length != 3) continue;
    final p = PrayerName.values.asNameMap()[parts[0]];
    final style = AlarmStyle.values.asNameMap()[parts[1]];
    final minutes = int.tryParse(parts[2]);
    if (p == null || !alarmPrayers.contains(p) || style == null || minutes == null || minutes < 0 || minutes > 120) continue;
    out[p] = PrayerAlarm(p, style: style, minutesBefore: minutes);
  }
  return out;
}

const _prayerAlarmPrefix = 'prayer-alarm-';

/// The prayer alarms that are on, shaped as awrad so the plan schedules
/// them. [title] names the prayer ("صلاة الفجر").
List<Wird> prayerAlarmAwrad(Iterable<PrayerAlarm> alarms, String Function(PrayerName) title) => [
      for (final a in alarms)
        if (a.style != AlarmStyle.none)
          Wird(
            id: '$_prayerAlarmPrefix${a.prayer.name}',
            title: title(a.prayer),
            anchor: PrayerAnchor(a.prayer, -a.minutesBefore),
            kind: WirdKind.custom,
            alarm: a.style,
            order: 101,
          ),
    ];

bool isPrayerAlarm(String wirdId) => wirdId.startsWith(_prayerAlarmPrefix);
