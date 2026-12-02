import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/awrad_repository.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/data/repositories/settings_repository.dart';
import 'package:athar/data/sync/sync_service.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

/// One phone: its own database, preferences and clock.
class Phone {
  Phone._(this.db, this.store, this.awrad, this.settings, this.sync);
  final AppDatabase db;
  final EventStore store;
  final AwradRepository awrad;
  final SettingsRepository settings;
  final SyncService sync;
  static var _now = DateTime.utc(2026, 12, 1, 6);

  static Future<Phone> create(FakeRemoteApi server, String deviceId) async {
    // Each phone keeps its own cached preferences instance.
    SharedPreferences.setMockInitialValues({'device.id': deviceId});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    DateTime clock() => _now = _now.add(const Duration(minutes: 1));
    final store = EventStore(db, deviceId: deviceId, clock: clock);
    final awrad = AwradRepository(db);
    await awrad.seedIfEmpty();
    final settings = SettingsRepository(prefs);
    return Phone._(db, store, awrad, settings,
        SyncService(api: server, events: store, awrad: awrad, settings: settings, prefs: prefs, clock: clock));
  }

  Future<List<String>> eventIds() async => [for (final e in await store.all()) e.id];
}

void main() {
  const day = LocalDate(2026, 12, 1);
  late FakeRemoteApi server;
  late String token;

  setUp(() async {
    server = FakeRemoteApi();
    (token, _) = await server.signInWithGoogle('rafat.b.ahmad@gmail.com');
  });

  test('events recorded on either phone reach the other', () async {
    final a = await Phone.create(server, 'phone-a');
    await a.store.append(const WirdCompleted(wirdId: 'duha'), day: day);
    await a.store.append(const PageMemorized(page: 604), day: day);
    expect((await a.sync.sync(token)).uploaded, 2);
    expect(await a.store.pendingCount(), 0);

    final b = await Phone.create(server, 'phone-b');
    expect((await b.sync.sync(token)).downloaded, 2);
    expect(await b.eventIds(), await a.eventIds());
    // Downloaded events are not sent back.
    expect(await b.store.pendingCount(), 0);

    await b.store.append(const WirdCompleted(wirdId: 'qiyam'), day: day);
    await b.sync.sync(token);
    await a.sync.sync(token);
    expect((await a.eventIds()).toSet(), (await b.eventIds()).toSet());
    expect(await a.eventIds(), hasLength(3));

    // Syncing again changes nothing.
    final quiet = await a.sync.sync(token);
    expect((quiet.uploaded, quiet.downloaded, quiet.profileChanged), (0, 0, false));
    await a.db.close();
    await b.db.close();
  });

  test('a new phone takes the account\'s awrad and settings, not its defaults', () async {
    final a = await Phone.create(server, 'phone-a');
    final duha = (await a.awrad.all()).firstWhere((w) => w.id == 'duha');
    await a.awrad.save(duha.copyWith(title: 'الضحى أربعاً', alarm: AlarmStyle.call));
    await a.settings.setUserName('رأفت');
    await a.sync.sync(token);

    final b = await Phone.create(server, 'phone-b');
    expect((await b.sync.sync(token)).profileChanged, isTrue);
    final onB = (await b.awrad.all()).firstWhere((w) => w.id == 'duha');
    expect(onB.title, 'الضحى أربعاً');
    expect(onB.alarm, AlarmStyle.call);
    expect(b.settings.userName, 'رأفت');

    // An edit on B reaches A.
    await b.awrad.save(onB.copyWith(title: 'الضحى ركعتين'));
    await b.sync.sync(token);
    expect((await a.sync.sync(token)).profileChanged, isTrue);
    expect((await a.awrad.all()).firstWhere((w) => w.id == 'duha').title, 'الضحى ركعتين');
    await a.db.close();
    await b.db.close();
  });

  test('the first phone of an account sends its own profile', () async {
    final a = await Phone.create(server, 'phone-a');
    expect((await a.sync.sync(token)).profileChanged, isFalse);
    expect(server.profiles['rafat.b.ahmad@gmail.com']!.doc!['awrad'], hasLength(defaultAwrad.length));
    await a.db.close();
  });

  test('events restored from a backup are queued for upload', () async {
    final a = await Phone.create(server, 'phone-a');
    final old = ActEvent(
      id: 'from-backup',
      payload: const WirdCompleted(wirdId: 'duha'),
      occurredAt: DateTime.utc(2026, 1, 1),
      recordedAt: DateTime.utc(2026, 1, 1),
      localDate: const LocalDate(2026, 1, 1),
      deviceId: 'old-phone',
    );
    await a.store.importAll([old], upload: true);
    await a.store.importAll([old]); // a second import does not queue it twice
    expect(await a.store.pendingCount(), 1);
    await a.sync.sync(token);
    expect(server.events['rafat.b.ahmad@gmail.com']!.single['id'], 'from-backup');
    await a.db.close();
  });
}
