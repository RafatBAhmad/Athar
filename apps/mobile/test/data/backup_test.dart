import 'package:athar/data/backup/backup.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/awrad_repository.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/data/repositories/settings_repository.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One install: its own database and preferences.
class Device {
  Device._(this.db, this.service, this.settings);
  final AppDatabase db;
  final BackupService service;
  final SettingsRepository settings;

  static Future<Device> create(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final settings = SettingsRepository(await SharedPreferences.getInstance());
    final db = AppDatabase(NativeDatabase.memory());
    final events = EventStore(db, deviceId: settings.deviceId, clock: () => DateTime.utc(2026, 10, 20, 6));
    final awrad = AwradRepository(db);
    await awrad.seedIfEmpty();
    return Device._(db, BackupService(events: events, awrad: awrad, settings: settings), settings);
  }
}

void main() {
  const day = LocalDate(2026, 10, 20);
  final now = DateTime.utc(2026, 10, 20, 8);

  test('a backup restores events, awrad and settings on a new phone', () async {
    final old = await Device.create({
      'device.id': 'old-phone',
      'user.name': 'مريم',
      'prayer.place': 'nablus',
      'prayer.lat': 32.22,
      'prayer.lon': 35.26,
      'memo.direction': 1,
    });
    await old.service.events.append(const WirdCompleted(wirdId: 'duha'), day: day);
    await old.service.events.append(const PageMemorized(page: 1), day: day);
    final duha = (await old.service.awrad.all()).firstWhere((w) => w.id == 'duha');
    await old.service.awrad.save(duha.copyWith(title: 'الضحى أربعاً', alarm: AlarmStyle.call));
    final file = (await old.service.create(now)).encode();
    await old.db.close();

    final fresh = await Device.create({'device.id': 'new-phone'});
    final result = await fresh.service.restore(Backup.decode(file));
    expect(result.newEvents, 2);
    expect(fresh.settings.userName, 'مريم');
    expect(fresh.settings.placeId, 'nablus');
    expect(fresh.settings.prayerSettings.latitude, 32.22);
    expect(fresh.settings.memorization.direction, 1);
    expect(fresh.settings.onboarded, isTrue);
    // The new phone keeps its own id; the events keep the old one.
    expect(fresh.settings.deviceId, 'new-phone');
    final events = await fresh.service.events.all();
    expect(events.map((e) => e.deviceId).toSet(), {'old-phone'});
    final restored = (await fresh.service.awrad.all()).firstWhere((w) => w.id == 'duha');
    expect(restored.title, 'الضحى أربعاً');
    expect(restored.alarm, AlarmStyle.call);

    // Restoring again adds nothing.
    expect((await fresh.service.restore(Backup.decode(file))).newEvents, 0);
    await fresh.db.close();
  });

  test('restoring merges with what is already on the phone', () async {
    final a = await Device.create({'device.id': 'a'});
    await a.service.events.append(const WirdCompleted(wirdId: 'duha'), day: day);
    final file = (await a.service.create(now)).encode();

    final b = await Device.create({'device.id': 'b'});
    await b.service.events.append(const WirdCompleted(wirdId: 'qiyam'), day: day);
    await b.service.restore(Backup.decode(file));
    expect((await b.service.events.all()).length, 2);
    await a.db.close();
    await b.db.close();
  });

  test('files that are not backups are refused whole', () {
    expect(() => Backup.decode('hello'), throwsA(isA<BackupFormatException>()));
    expect(() => Backup.decode('{"format":"other"}'), throwsA(isA<BackupFormatException>()));
    expect(() => Backup.decode('{"format":"athar-backup","version":99}'), throwsA(isA<BackupFormatException>()));
    expect(
        () => Backup.decode('{"format":"athar-backup","version":1,"createdAt":"2026-10-20T00:00:00Z",'
            '"awrad":[],"events":[{"id":"x"}]}'),
        throwsA(isA<BackupFormatException>()));
  });

  test('settings from a backup are type-checked', () async {
    final d = await Device.create({});
    await d.settings.importFromBackup({'user.name': 5, 'memo.perDay': 'x', 'device.id': 'evil', 'prayer.lat': 31});
    expect(d.settings.userName, isNull);
    expect(d.settings.memorization.pagesPerDay, 1);
    expect(d.settings.deviceId, isNot('evil'));
    expect(d.settings.prayerSettings.latitude, 31.0);
    await d.db.close();
  });

  test('backup files are named by date', () {
    expect(BackupService.fileName(DateTime(2026, 3, 7)), 'athar-backup-2026-03-07.json');
  });
}
