import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/awrad_repository.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EventStore store;
  const day = LocalDate(2026, 10, 20);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = EventStore(db, deviceId: 'test-device',
        clock: () => DateTime.utc(2026, 10, 20, 6));
  });
  tearDown(() => db.close());

  test('appended events stream back with their payloads', () async {
    await store.append(const WirdCompleted(wirdId: 'duha'), day: day);
    await store.append(const PageReviewed(page: 604, grade: ReviewGrade.good), day: day);
    final events = await store.watchSince(day).first;
    expect(events.map((e) => e.type), [WirdCompleted.kType, PageReviewed.kType]);
    expect((events.last.payload as PageReviewed).page, 604);
    expect(events.first.deviceId, 'test-device');
    expect(await store.firstDay(), day);
  });

  test('importing the same events twice keeps one copy', () async {
    final e = await store.append(const WirdCompleted(wirdId: 'duha'), day: day);
    await store.importAll([e, e]);
    expect((await store.watchSince(day).first).length, 1);
  });

  test('older days are outside watchSince', () async {
    await store.append(const WirdCompleted(wirdId: 'a'), day: day.addDays(-100));
    await store.append(const WirdCompleted(wirdId: 'b'), day: day);
    final recent = await store.watchSince(day.addDays(-90)).first;
    expect(recent.map((e) => (e.payload as WirdCompleted).wirdId), ['b']);
  });

  test('starter awrad are seeded once', () async {
    final repo = AwradRepository(db);
    await repo.seedIfEmpty();
    await repo.seedIfEmpty();
    final list = await repo.watchActive().first;
    expect(list.length, defaultAwrad.length);
    expect(list.first.anchor, defaultAwrad.first.anchor);
  });
}
