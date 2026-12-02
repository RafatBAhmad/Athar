import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = LocalDate(2026, 10, 20);
  final day = const PrayerCalculator(
          PrayerSettings(latitude: 31.7683, longitude: 35.2137))
      .compute(today, utcOffset: const Duration(hours: 3));

  test('the day runs from the waking adhkar to night prayer', () {
    final s = scheduleDay(defaultAwrad, day, {'duha'});
    expect(s.first.wird.id, 'adhkar-istiqaz');
    expect(s[1].wird.id, 'adhkar-sabah');
    expect(s.last.wird.id, 'qiyam');
    expect(s.firstWhere((x) => x.wird.id == 'duha').done, isTrue);
  });

  test('archived awrad are left off the schedule', () {
    final list = [defaultAwrad.first.copyWith(archived: true), ...defaultAwrad.skip(1)];
    expect(scheduleDay(list, day, {}).length, defaultAwrad.length - 1);
  });

  test('an undo cancels the completion it follows', () {
    var t = DateTime.utc(2026, 10, 20, 5);
    var n = 0;
    ActEvent e(EventPayload p, LocalDate d) {
      t = t.add(const Duration(minutes: 1));
      return ActEvent(
          id: '${n++}', payload: p, occurredAt: t, recordedAt: t,
          localDate: d, deviceId: 'a');
    }

    final events = [
      e(const WirdCompleted(wirdId: 'duha'), today),
      e(const WirdCompleted(wirdId: 'qiyam'), today),
      e(const WirdUncompleted(wirdId: 'duha'), today),
      e(const WirdCompleted(wirdId: 'duha'), today.addDays(-1)),
    ];
    final done = completedByDay(events.reversed);
    expect(done[today], {'qiyam'});
    expect(done[today.addDays(-1)], {'duha'});
  });

  test('a new wird goes after every other', () {
    expect(nextWirdOrder(defaultAwrad), defaultAwrad.map((w) => w.order).reduce((a, b) => a > b ? a : b) + 1);
    expect(nextWirdOrder(const []), 0);
  });
}
