import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/insights/insights.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

const today = LocalDate(2026, 10, 29); // a Thursday
const model = InsightsModel();
final awrad = defaultAwrad; // the starter set

var _n = 0;
ActEvent ev(EventPayload p, LocalDate d) {
  final t = DateTime.utc(d.year, d.month, d.day, 6, 0, _n % 60);
  return ActEvent(id: '${_n++}', payload: p, occurredAt: t, recordedAt: t, localDate: d, deviceId: 'a');
}

/// Days back from today (0 = today) → ids done that day.
List<ActEvent> history(int days, Set<String> Function(LocalDate d, int age) ids) => [
      for (var age = days - 1; age >= 0; age--)
        for (final id in ids(today.addDays(-age), age)) ev(WirdCompleted(wirdId: id), today.addDays(-age)),
    ];

void main() {
  test('windows follow the prayer each wird is anchored to', () {
    expect(windowOf(const PrayerAnchor(PrayerName.fajr, 10)), DayWindow.afterFajr);
    expect(windowOf(const PrayerAnchor(PrayerName.sunrise, 20)), DayWindow.duha);
    expect(windowOf(const PrayerAnchor(PrayerName.nextFajr, -60)), DayWindow.suhoor);
    expect(windowOf(const PrayerAnchor(PrayerName.fajr, -30)), DayWindow.suhoor);
  });

  test('rhythm shows which part of the day is kept', () {
    // Morning awrad every day, evening adhkar never.
    final r = model.build(
        events: history(30, (_, _) => {'adhkar-istiqaz', 'adhkar-sabah', 'quran-daily'}), awrad: awrad, today: today);
    expect(r.rhythm[DayWindow.afterFajr], 1.0);
    expect(r.rhythm[DayWindow.afterAsr], 0.0);
    expect(r.hasEnoughData, isTrue);
  });

  test('the year map has 52 Saturday-to-Friday weeks with levels 0–4', () {
    final r = model.build(
        events: history(10, (_, age) => age.isEven ? awrad.map((w) => w.id).toSet() : {'duha'}),
        awrad: awrad,
        today: today);
    expect(r.year.first.$1.weekday, DateTime.saturday);
    expect(r.year.last.$1, today);
    expect(r.year.length, 52 * 7 - 1); // the current week ends tomorrow, Friday
    expect(r.year.last.$2, 4);
    expect(r.year[r.year.length - 2].$2, 1);
  });

  test('a weekday that is clearly weaker is named', () {
    final r = model.build(
        events: history(56, (d, _) => d.weekday == DateTime.thursday ? {} : {'adhkar-sabah', 'quran-daily', 'duha'}),
        awrad: awrad,
        today: today);
    expect(r.weakWeekday, DateTime.thursday);
  });

  test('an even week has no weak weekday', () {
    final r = model.build(events: history(56, (_, _) => {'duha'}), awrad: awrad, today: today);
    expect(r.weakWeekday, isNull);
  });

  test('a recent lapse that ended is reported as recovered', () {
    // 20 kept, 9 missed, then 10 kept up to today.
    final r = model.build(
        events: history(39, (_, age) => age >= 10 && age < 19 ? {} : {'adhkar-sabah'}),
        awrad: awrad,
        today: today);
    expect(r.ongoingLapse, isNull);
    expect(r.recoveredLapse!.days, 9);
    expect(r.bestStreak, 20);
  });

  test('an ongoing lapse is reported so the app can offer a way back', () {
    final r = model.build(
        events: history(20, (_, age) => age <= 4 ? {} : {'adhkar-sabah'}), awrad: awrad, today: today);
    expect(r.ongoingLapse, isNotNull);
    expect(r.ongoingLapse!.days, 4);
  });

  test('memorization work alone keeps the day', () {
    final r = model.build(events: [ev(const PageMemorized(page: 604), today.addDays(-1))], awrad: awrad, today: today);
    expect(r.year.firstWhere((e) => e.$1 == today.addDays(-1)).$2, greaterThan(0));
  });

  test('Ramadan carry-over compares Ramadan with the weeks after it', () {
    // Ramadan 1447 ≈ 18 Feb – 19 Mar 2026. Full awrad in Ramadan, two after.
    const start = LocalDate(2026, 2, 10);
    final events = <ActEvent>[];
    for (var d = start; d.isBefore(const LocalDate(2026, 4, 30)); d = d.addDays(1)) {
      final inRamadan = !d.isBefore(const LocalDate(2026, 2, 19)) && d.isBefore(const LocalDate(2026, 3, 19));
      for (final w in inRamadan ? awrad.map((w) => w.id) : ['qiyam', 'adhkar-sabah']) {
        events.add(ev(WirdCompleted(wirdId: w), d));
      }
    }
    final r = model.build(events: events, awrad: awrad, today: const LocalDate(2026, 4, 30));
    expect(r.ramadan, isNotNull);
    expect(r.ramadan!.ramadanRate, greaterThan(0.9));
    expect(r.ramadan!.carried, closeTo(2 / awrad.length, 0.05));
    expect(['qiyam', 'adhkar-sabah'], contains(r.ramadan!.keptWirdId));
  });

  test('the Friday review sums the last seven days and recalls the last intention', () {
    final events = [
      ev(const IntentionSet(text: 'قيام 3 ليالٍ'), today.addDays(-7)),
      ...history(7, (_, age) => age == 0 ? {} : {'adhkar-sabah', 'qiyam'}),
      ev(const PageMemorized(page: 561), today.addDays(-2)),
      ev(const PageReviewed(page: 600, grade: ReviewGrade.good), today.addDays(-1)),
      ev(const PageReviewed(page: 601, grade: ReviewGrade.hard), today),
    ];
    final w = WeekReview.build(events: events, awrad: awrad, today: today);
    expect(w.awradDone, 12);
    expect(w.awradPlanned, 7 * defaultAwrad.length);
    expect(w.pagesMemorized, 1);
    expect(w.pagesReviewed, 2);
    expect(w.mostMissedCount, 7);
    expect(w.lastIntention, 'قيام 3 ليالٍ');
  });
}
