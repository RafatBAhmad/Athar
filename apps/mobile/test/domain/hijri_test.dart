import 'package:athar/domain/hijri/hijri.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cal = HijriCalendarModel();

  test('a Gregorian day maps to its Umm al-Qura date and back', () {
    const day = LocalDate(2026, 12, 2);
    expect(cal.of(day), const HijriDate(1448, 6, 22));
    expect(cal.dayOf(const HijriDate(1448, 6, 22)), day);
    // Months have 29 or 30 days.
    expect(cal.daysInMonth(1448, 6), anyOf(29, 30));
  });

  test('the offset follows the local sighting by whole days', () {
    const day = LocalDate(2026, 12, 2);
    expect(const HijriCalendarModel(offset: 1).of(day), const HijriDate(1448, 6, 23));
    expect(const HijriCalendarModel(offset: -1).of(day), const HijriDate(1448, 6, 21));
    const later = HijriCalendarModel(offset: 1);
    expect(later.dayOf(later.of(day)), day);
  });

  test('months add across years', () {
    expect(cal.addMonths(1448, 12, 1), (1449, 1));
    expect(cal.addMonths(1448, 1, -1), (1447, 12));
    expect(cal.addMonths(1448, 6, 0), (1448, 6));
  });

  test('occasions cover their days, white days are each month', () {
    expect(occasionsOn(const HijriDate(1448, 9, 25)), [Occasion.lastTen]);
    expect(occasionsOn(const HijriDate(1448, 12, 9)), [Occasion.dhulHijjahTen, Occasion.arafah]);
    expect(occasionsOn(const HijriDate(1448, 12, 13)), [Occasion.tashreeq]);
    expect(occasionsOn(const HijriDate(1448, 6, 22)), isEmpty);
    expect(isWhiteDay(const HijriDate(1448, 6, 14)), isTrue);
    expect(isWhiteDay(const HijriDate(1448, 6, 16)), isFalse);
  });

  test('the next occasion after mid Jumada al-Akhirah is Ramadan', () {
    final next = nextOccasion(const LocalDate(2026, 12, 2), cal)!;
    expect(next.occasion, Occasion.ramadan);
    expect(cal.of(next.date), const HijriDate(1448, 9, 1));
    // On the day itself, it is that occasion.
    expect(nextOccasion(next.date, cal)!.date, next.date);
  });
}
