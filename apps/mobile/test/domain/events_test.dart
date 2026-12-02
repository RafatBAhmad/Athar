import 'dart:convert';

import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

ActEvent _event(EventPayload p) => ActEvent(
      id: '0190-test',
      payload: p,
      occurredAt: DateTime.utc(2026, 10, 26, 4, 30),
      recordedAt: DateTime.utc(2026, 10, 26, 4, 31),
      localDate: const LocalDate(2026, 10, 26),
      deviceId: 'device-a',
    );

void main() {
  test('every payload survives a JSON round trip', () {
    final payloads = <EventPayload>[
      const WirdCompleted(wirdId: 'adhkar-sabah'),
      const WirdUncompleted(wirdId: 'adhkar-sabah'),
      const PageMemorized(page: 604),
      const PageMemorized(page: 582, stabilityDays: 30),
      const PageMemorized(page: 603, repetitions: 20),
      const PageReviewed(page: 604, grade: ReviewGrade.good, mistakes: 1),
      const DhikrSessionCompleted(setId: 'masa', count: 106),
      const ReadingLogged(bookId: 'riyad', pages: 10),
      const IntentionSet(text: 'قيام 3 ليالٍ'),
    ];
    for (final p in payloads) {
      final back = ActEvent.fromJson(
          jsonDecode(_event(p).encode()) as Map<String, Object?>);
      expect(back.type, p.type);
      expect(back.payload.toJson(), p.toJson());
      expect(back.localDate, const LocalDate(2026, 10, 26));
      expect(back.occurredAt, DateTime.utc(2026, 10, 26, 4, 30));
    }
  });

  test('events from a newer app version are kept, not dropped', () {
    final json = _event(const WirdCompleted(wirdId: 'x')).toJson()
      ..['type'] = 'future.thing'
      ..['payload'] = {'a': 1};
    final e = ActEvent.fromJson(json);
    expect(e.payload, isA<UnknownPayload>());
    expect(e.toJson()['payload'], {'a': 1});
    expect(e.type, 'future.thing');
  });
}
