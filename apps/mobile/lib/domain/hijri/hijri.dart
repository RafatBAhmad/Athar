import 'package:hijri/hijri_calendar.dart';

import '../shared/local_date.dart';

/// A day in the Hijri calendar.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is HijriDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

/// Converts between Gregorian days and the Umm al-Qura Hijri calendar.
///
/// [offset] shifts the Hijri date by whole days, so a user whose country
/// follows the local moon sighting can match it: +1 makes today's Hijri date
/// one day later.
class HijriCalendarModel {
  const HijriCalendarModel({this.offset = 0});
  final int offset;

  HijriDate of(LocalDate d) {
    final shifted = d.addDays(offset);
    final h = HijriCalendar.fromDate(DateTime(shifted.year, shifted.month, shifted.day));
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  /// The Gregorian day of [h].
  LocalDate dayOf(HijriDate h) {
    final g = HijriCalendar().hijriToGregorian(h.year, h.month, h.day);
    return LocalDate(g.year, g.month, g.day).addDays(-offset);
  }

  int daysInMonth(int year, int month) => HijriCalendar().getDaysInMonth(year, month);

  /// The month after (or, with a negative [n], before) [year]/[month].
  (int, int) addMonths(int year, int month, int n) {
    final index = year * 12 + (month - 1) + n;
    return (index ~/ 12, index % 12 + 1);
  }
}

/// Days of the Hijri year with their own worship. Only well-established
/// ones: fasting, the last ten nights, the Eids and the days of Hajj.
enum Occasion {
  hijriNewYear(1, 1),
  tasua(1, 9),
  ashura(1, 10),
  ramadan(9, 1),
  lastTen(9, 21, days: 10),
  eidFitr(10, 1),
  dhulHijjahTen(12, 1, days: 9),
  arafah(12, 9),
  eidAdha(12, 10),
  tashreeq(12, 11, days: 3);

  const Occasion(this.month, this.day, {this.days = 1});
  final int month;
  final int day;

  /// How many days it lasts. The last ten nights and the first nine days of
  /// Dhul Hijjah run on; Ramadan itself is marked by its first day.
  final int days;

  bool covers(HijriDate h) => h.month == month && h.day >= day && h.day < day + days;
}

/// The occasions on [h], plus the white days (13–15) of every month.
List<Occasion> occasionsOn(HijriDate h) => [for (final o in Occasion.values) if (o.covers(h)) o];

/// The 13th, 14th and 15th of each Hijri month, when fasting is recommended.
bool isWhiteDay(HijriDate h) => h.day >= 13 && h.day <= 15;

/// The next occasion that starts after [today] (or on it), within a year.
({Occasion occasion, LocalDate date})? nextOccasion(LocalDate today, HijriCalendarModel cal) {
  for (var i = 0; i <= 360; i++) {
    final d = today.addDays(i);
    final h = cal.of(d);
    for (final o in Occasion.values) {
      if (h.month == o.month && h.day == o.day) return (occasion: o, date: d);
    }
  }
  return null;
}
