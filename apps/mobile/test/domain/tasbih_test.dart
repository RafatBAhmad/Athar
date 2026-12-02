import 'package:athar/domain/adhkar/tasbih.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/insights/insights.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = LocalDate(2026, 12, 2);
  var n = 0;
  ActEvent ev(EventPayload p, LocalDate d) => ActEvent(
        id: 'e${n++}',
        payload: p,
        occurredAt: d.startOfDay,
        recordedAt: d.startOfDay,
        localDate: d,
        deviceId: 't',
      );

  test('a round completes at its target and starts again', () {
    final c = TasbihCounter(target: 3);
    expect([c.tap(), c.tap(), c.tap()], [false, false, true]);
    expect((c.count, c.rounds), (0, 1));
    c.tap();
    c.undo();
    c.undo(); // never below zero
    expect(c.count, 0);
  });

  test('an open count never completes; what is left is taken once', () {
    final c = TasbihCounter(target: null);
    for (var i = 0; i < 250; i++) {
      expect(c.tap(), isFalse);
    }
    expect(c.take(), 250);
    expect(c.take(), 0);
  });

  test('a smaller target clears a count past it', () {
    final c = TasbihCounter(target: 100);
    for (var i = 0; i < 40; i++) {
      c.tap();
    }
    c.setTarget(33);
    expect(c.count, 0);
  });

  test('tasbih is summed per day, apart from other adhkar', () {
    final events = [
      ev(DhikrSessionCompleted(setId: tasbihSetId(TasbihPhrase.subhanallah), count: 33), today),
      ev(DhikrSessionCompleted(setId: tasbihSetId(TasbihPhrase.istighfar), count: 100), today),
      ev(const DhikrSessionCompleted(setId: 'masa', count: 40), today),
      ev(DhikrSessionCompleted(setId: tasbihSetId(TasbihPhrase.free), count: 7), today.addDays(-1)),
    ];
    expect(tasbihOn(events, today), 133);
    expect(tasbihOn(events, today.addDays(-1)), 7);
  });

  test('a day with only dhikr is kept, and the week counts its tasbih', () {
    final events = [
      for (var age = 0; age < 10; age++)
        ev(DhikrSessionCompleted(setId: tasbihSetId(TasbihPhrase.subhanallah), count: 33), today.addDays(-age)),
    ];
    final r = const InsightsModel().build(events: events, awrad: defaultAwrad, today: today);
    expect(r.consistency.streak, greaterThanOrEqualTo(9));
    expect(WeekReview.build(events: events, awrad: defaultAwrad, today: today).tasbih, 7 * 33);
  });
}
