import '../awrad/wird.dart';
import '../prayer/prayer_times.dart';
import '../shared/local_date.dart';
import 'alarm_plan.dart';

/// An alarm at a time of the user's choosing: once on [once], or on the
/// chosen [weekdays] (Monday = 1 … Sunday = 7; empty means every day).
class ClockAlarm {
  const ClockAlarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    this.weekdays = const {},
    this.once,
    this.style = AlarmStyle.call,
    this.enabled = true,
  });

  final String id;
  final int hour;
  final int minute;
  final String label;
  final Set<int> weekdays;

  /// The single day a one-time alarm rings; null for a repeating one.
  final LocalDate? once;
  final AlarmStyle style;
  final bool enabled;

  bool get repeats => once == null;

  /// Whether it would ring on [d].
  bool ringsOn(LocalDate d) => once != null ? once == d : weekdays.isEmpty || weekdays.contains(d.weekday);

  ClockAlarm copyWith({int? hour, int? minute, String? label, Set<int>? weekdays, LocalDate? once, bool clearOnce = false,
          AlarmStyle? style, bool? enabled}) =>
      ClockAlarm(
        id: id,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        label: label ?? this.label,
        weekdays: weekdays ?? this.weekdays,
        once: clearOnce ? null : once ?? this.once,
        style: style ?? this.style,
        enabled: enabled ?? this.enabled,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'h': hour,
        'm': minute,
        'label': label,
        'days': weekdays.toList()..sort(),
        if (once != null) 'once': once.toString(),
        'style': style.name,
        'on': enabled,
      };

  static ClockAlarm? fromJson(Map<String, Object?> j) {
    final h = j['h'], m = j['m'], id = j['id'];
    if (id is! String || h is! int || m is! int || h < 0 || h > 23 || m < 0 || m > 59) return null;
    final once = j['once'];
    return ClockAlarm(
      id: id,
      hour: h,
      minute: m,
      label: (j['label'] as String?) ?? '',
      weekdays: {for (final d in (j['days'] as List? ?? const [])) if (d is int && d >= 1 && d <= 7) d},
      once: once is String ? LocalDate.parse(once) : null,
      style: AlarmStyle.values.asNameMap()[j['style']] ?? AlarmStyle.call,
      enabled: (j['on'] as bool?) ?? true,
    );
  }
}

/// The day a one-time alarm at [hour]:[minute] rings: today if that time is
/// still ahead, otherwise tomorrow.
LocalDate nextOnceDate(int hour, int minute, DateTime now) {
  final today = LocalDate.fromDateTime(now);
  return DateTime(now.year, now.month, now.day, hour, minute).isAfter(now) ? today : today.addDays(1);
}

/// When [a] rings next after [now], within a week, or null.
DateTime? nextRing(ClockAlarm a, DateTime now) {
  if (!a.enabled) return null;
  for (var i = 0; i <= 7; i++) {
    final d = LocalDate.fromDateTime(now).addDays(i);
    final at = DateTime(d.year, d.month, d.day, a.hour, a.minute);
    if (a.ringsOn(d) && at.isAfter(now)) return at;
  }
  return null;
}

const _clockPrefix = 'clock-';

bool isClockAlarm(String wirdId) => wirdId.startsWith(_clockPrefix);

/// [a] shaped as a wird, so reminders and the call screen can carry it.
/// Its detail is the time it rings, as [time] writes it.
Wird clockAlarmWird(ClockAlarm a, {required String title, required String time}) => Wird(
      id: '$_clockPrefix${a.id}',
      title: a.label.trim().isEmpty ? title : a.label.trim(),
      detail: time,
      anchor: const PrayerAnchor(PrayerName.fajr),
      kind: WirdKind.custom,
      alarm: a.style,
      order: 200,
    );

/// Clock alarms take wird positions from here in the alarm ids, clear of
/// the awrad and the reminders shaped as awrad.
const clockAlarmFirstIndex = 60;
const maxClockAlarms = 40;

/// Each enabled alarm's rings over the next [days] days after [now].
List<PlannedAlarm> planClockAlarms(
  List<ClockAlarm> alarms,
  DateTime now, {
  required Wird Function(ClockAlarm) wirdOf,
  int days = 3,
}) {
  final out = <PlannedAlarm>[];
  for (final (i, a) in alarms.take(maxClockAlarms).indexed) {
    if (!a.enabled) continue;
    for (var d = 0; d < days; d++) {
      final day = LocalDate.fromDateTime(now).addDays(d);
      final at = DateTime(day.year, day.month, day.day, a.hour, a.minute);
      if (!a.ringsOn(day) || !at.isAfter(now)) continue;
      out.add(PlannedAlarm(id: alarmId(day, clockAlarmFirstIndex + i), wird: wirdOf(a), day: day, at: at));
    }
  }
  return out..sort((a, b) => a.at.compareTo(b.at));
}
