import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

const _jerusalem = PrayerSettings(latitude: 31.7683, longitude: 35.2137);
const _plus3 = Duration(hours: 3);

void main() {
  final calc = const PrayerCalculator(_jerusalem);

  test('prayers come in order within one worship day', () {
    final day = calc.compute(const LocalDate(2026, 10, 20), utcOffset: _plus3);
    final order = [
      PrayerName.fajr, PrayerName.sunrise, PrayerName.dhuhr, PrayerName.asr,
      PrayerName.maghrib, PrayerName.isha, PrayerName.nextFajr,
    ].map((p) => day[p]).toList();
    for (var i = 1; i < order.length; i++) {
      expect(order[i].isAfter(order[i - 1]), isTrue, reason: 'index $i');
    }
    expect(day[PrayerName.nextFajr].day, 21);
  });

  test('Dhuhr lands at solar noon for Jerusalem in late October', () {
    // Solar noon at 35.2°E with the October equation of time is ~09:24 UTC.
    final day = calc.compute(const LocalDate(2026, 10, 20), utcOffset: _plus3);
    final dhuhr = day[PrayerName.dhuhr];
    final minutes = dhuhr.hour * 60 + dhuhr.minute;
    expect(minutes, inInclusiveRange(12 * 60 + 15, 12 * 60 + 35));
  });

  test('before Fajr still belongs to the previous worship day', () {
    final at3am = DateTime(2026, 10, 21, 3, 0);
    final day = calc.worshipDayAt(at3am, utcOffset: _plus3);
    expect(day.date, const LocalDate(2026, 10, 20));
    final afterFajr = DateTime(2026, 10, 21, 7, 0);
    expect(calc.worshipDayAt(afterFajr, utcOffset: _plus3).date,
        const LocalDate(2026, 10, 21));
  });

  test('anchors resolve relative to their prayer', () {
    final day = calc.compute(const LocalDate(2026, 10, 20), utcOffset: _plus3);
    const beforeFajr = PrayerAnchor(PrayerName.nextFajr, -60);
    expect(beforeFajr.resolve(day),
        day[PrayerName.nextFajr].subtract(const Duration(hours: 1)));
    expect(PrayerAnchor.fromJson(beforeFajr.toJson()), beforeFajr);
  });

  test('current and next prayer', () {
    final day = calc.compute(const LocalDate(2026, 10, 20), utcOffset: _plus3);
    final afterAsr = day[PrayerName.asr].add(const Duration(minutes: 5));
    expect(day.currentPrayer(afterAsr), PrayerName.asr);
    expect(day.nextPrayer(afterAsr), PrayerName.maghrib);
  });
}
