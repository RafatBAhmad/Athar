import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/awrad_repository.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('a schema 1 database upgrades, keeps its awrad, gains the sleep and wake adhkar and queues its events for sync', () async {
    // Build the schema 1 tables by hand, as the first release created them.
    final raw = sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE events (id TEXT NOT NULL PRIMARY KEY, type TEXT NOT NULL, version INTEGER NOT NULL DEFAULT 1,
        payload TEXT NOT NULL, occurred_at INTEGER NOT NULL, recorded_at INTEGER NOT NULL,
        local_date TEXT NOT NULL, device_id TEXT NOT NULL);
      CREATE TABLE awrad (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, detail TEXT NOT NULL DEFAULT '',
        anchor_prayer TEXT NOT NULL, anchor_offset INTEGER NOT NULL DEFAULT 0, kind TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0, archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)));
      INSERT INTO awrad (id, title, anchor_prayer, kind) VALUES ('duha', 'صلاة الضحى', 'sunrise', 'prayer');
      INSERT INTO events VALUES ('e1', 'wird.completed', 1, '{"wirdId":"duha"}', 1, 1, '2026-10-20', 'phone');
      PRAGMA user_version = 1;
    ''');
    final db = AppDatabase(NativeDatabase.opened(raw));
    final repo = AwradRepository(db);
    final list = await repo.all();
    // The user's own wird is kept, and the wake (schema 5) and sleep (schema 4)
    // adhkar join it, silent.
    expect(list.map((w) => w.id).toSet(), {'duha', 'adhkar-nawm', 'adhkar-istiqaz'});
    expect(list.map((w) => w.alarm).toSet(), {AlarmStyle.none});
    expect(list.firstWhere((w) => w.id == 'adhkar-nawm').anchor, sleepAdhkar.anchor);
    expect(list.firstWhere((w) => w.id == 'adhkar-istiqaz').anchor, wakeAdhkar.anchor);
    final duha = list.firstWhere((w) => w.id == 'duha');
    await repo.save(duha.copyWith(alarm: AlarmStyle.call));
    expect((await repo.all()).firstWhere((w) => w.id == 'duha').alarm, AlarmStyle.call);
    expect(await db.customSelect('PRAGMA user_version').map((r) => r.read<int>('user_version')).getSingle(), 5);
    expect((await db.select(db.pendingUploads).get()).map((r) => r.id), ['e1']);
    await db.close();
  });
}
