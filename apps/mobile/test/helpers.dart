import 'dart:convert';
import 'dart:io';

import 'package:athar/app/app.dart';
import 'package:athar/app/providers.dart';
import 'package:athar/app/router.dart';
import 'package:athar/data/alarms/alarm_service.dart';
import 'package:athar/data/backup/backup_files.dart';
import 'package:athar/data/location/location_service.dart';
import 'package:athar/data/remote/apple_identity.dart';
import 'package:athar/data/remote/google_identity.dart';
import 'package:athar/data/remote/remote_api.dart';
import 'package:athar/data/remote/remote_config.dart';
import 'package:athar/data/remote/token_store.dart';
import 'package:athar/domain/adhkar/adhkar.dart';
import 'package:athar/domain/books/circles.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/alarms/alarm_plan.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/features/account/account_providers.dart';
import 'package:athar/features/alarms/alarm_providers.dart';
import 'package:athar/features/backup/backup_actions.dart';
import 'package:athar/features/location/place_picker.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_data/quran_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the app asks the OS to schedule.
class FakeAlarmScheduler implements AlarmScheduler {
  final List<List<PlannedAlarm>> replaced = [];
  final List<AlarmPayload> snoozed = [];
  final List<AlarmPayload> previews = [];
  final List<AlarmStyle> permissionRequests = [];
  bool grant = true;

  List<PlannedAlarm> get current => replaced.isEmpty ? const [] : replaced.last;

  @override
  Future<(AlarmPayload, AlarmAction)?> init(AlarmResponseHandler onResponse) async => null;

  @override
  Future<bool> requestPermissions(AlarmStyle style) async {
    permissionRequests.add(style);
    return grant;
  }

  /// Whether call alarms may fill the screen (Android 14 asks the user).
  bool fullScreen = true;
  int fullScreenSettingsOpened = 0;

  @override
  Future<bool> canRingFullScreen() async => fullScreen;

  /// Interval timer cues currently set.
  List<({DateTime at, String title, String body})> cues = const [];

  @override
  Future<void> scheduleCues(List<({DateTime at, String title, String body})> c) async => cues = c;

  @override
  Future<void> cancelCues() async => cues = const [];

  @override
  Future<void> openFullScreenSettings() async => fullScreenSettingsOpened++;

  @override
  Future<void> replaceAll(List<PlannedAlarm> alarms, String Function(PlannedAlarm) bodyFor) async =>
      replaced.add(alarms);

  @override
  Future<void> snooze(AlarmPayload payload, {Duration delay = const Duration(minutes: 10)}) async =>
      snoozed.add(payload);

  @override
  Future<void> preview(AlarmPayload payload) async => previews.add(payload);

  int dismissed = 0;

  @override
  Future<void> dismissShown() async => dismissed++;
}

/// Keeps "saved" backups in memory and hands back whatever [toPick] holds.
class FakeBackupFiles implements BackupFiles {
  final List<(String, String)> saved = [];
  String? toPick;

  @override
  Future<void> save(String name, String contents) async => saved.add((name, contents));

  @override
  Future<String?> pick() async => toPick;
}

/// A phone that is at [position], or fails with [failure].
class FakeLocationService implements LocationService {
  ({double lat, double lon})? position;
  LocationFailure failure = LocationFailure.denied;

  @override
  Future<({double lat, double lon})> current() async => position ?? (throw failure);
}

/// An in-memory Athar server: accounts by email, and adhkar content.
class FakeRemoteApi implements RemoteApi {
  FakeRemoteApi({this.admins = const {'rafat.b.ahmad@gmail.com'}});
  final Set<String> admins;
  final collections = <AdhkarCollection>[
    const AdhkarCollection(id: 'sabah', title: 'أذكار الصباح', sort: 1),
    const AdhkarCollection(id: 'masa', title: 'أذكار المساء', sort: 2),
    const AdhkarCollection(id: 'prayer', title: 'أذكار بعد الصلاة', sort: 3),
  ];
  final items = <String, Dhikr>{};
  int version = 1;
  final tokens = <String, Account>{};

  AdhkarContent get content => AdhkarContent(version: version, collections: collections, items: items.values.toList());

  Account _account(String token) => tokens[token] ?? (throw const RemoteException(401, 'sign in required'));
  void _admin(String token) {
    if (!_account(token).isAdmin) throw const RemoteException(403, 'admins only');
    version++;
  }

  /// The "ID token" is the email the user picks in the fake Google dialog.
  @override
  Future<(String, Account)> signInWithGoogle(String idToken) async {
    final account = Account(id: tokens.length + 1, email: idToken, name: '', isAdmin: admins.contains(idToken));
    final token = 'session-$idToken';
    tokens[token] = account;
    return (token, account);
  }

  /// The fake Apple "identity token" is the email, as with Google.
  @override
  Future<(String, Account)> signInWithApple(String identityToken, String rawNonce, String name) =>
      signInWithGoogle(identityToken);

  @override
  Future<Account> me(String token) async => _account(token);

  /// Synced data per account email: events in arrival order, and the profile.
  final events = <String, List<Map<String, Object?>>>{};
  final profiles = <String, ({Map<String, Object?>? doc, int updatedAt})>{};

  @override
  Future<void> deleteAccount(String token) async {
    final email = _account(token).email;
    events.remove(email);
    profiles.remove(email);
    tokens.removeWhere((_, a) => a.email == email);
  }

  @override
  Future<int> uploadEvents(String token, List<Map<String, Object?>> batch) async {
    final list = events.putIfAbsent(_account(token).email, () => []);
    var added = 0;
    for (final e in batch) {
      if (list.any((x) => x['id'] == e['id'])) continue;
      list.add(jsonDecode(jsonEncode(e)) as Map<String, Object?>);
      added++;
    }
    return added;
  }

  @override
  Future<({List<Map<String, Object?>> events, int cursor, bool more})> downloadEvents(String token, int cursor) async {
    final list = events[_account(token).email] ?? const [];
    return (events: list.skip(cursor).toList(), cursor: list.length, more: false);
  }

  @override
  Future<({Map<String, Object?>? doc, int updatedAt})> profile(String token) async =>
      profiles[_account(token).email] ?? (doc: null, updatedAt: 0);

  @override
  Future<({Map<String, Object?>? doc, int updatedAt})> putProfile(
      String token, Map<String, Object?> doc, int updatedAt) async {
    final email = _account(token).email;
    final current = profiles[email];
    if (current == null || current.updatedAt < updatedAt) {
      profiles[email] = (doc: jsonDecode(jsonEncode(doc)) as Map<String, Object?>, updatedAt: updatedAt);
    }
    return profiles[email]!;
  }

  @override
  Future<(AdhkarContent, String)?> adhkar({String? etag}) async =>
      etag == '"$version"' ? null : (content, '"$version"');

  @override
  Future<void> putCollection(String token, AdhkarCollection c) async {
    _admin(token);
    collections
      ..removeWhere((x) => x.id == c.id)
      ..add(c);
  }

  @override
  Future<void> putDhikr(String token, Dhikr d) async {
    _admin(token);
    items[d.id] = d;
  }

  @override
  Future<void> deleteDhikr(String token, String id) async {
    _admin(token);
    items.remove(id);
  }

  @override
  Future<void> reorder(String token, String collection, List<String> ids) async {
    _admin(token);
    for (final (i, id) in ids.indexed) {
      final d = items[id]!;
      items[id] = Dhikr(id: d.id, collection: d.collection, text: d.text, source: d.source, repeat: d.repeat, note: d.note, sort: i);
    }
  }

  /// Reading circles by id, with members by account id.
  final circleStore = <int, FakeCircle>{};

  ReadingCircle _circleFor(FakeCircle c, Account me) => ReadingCircle(
        id: c.id,
        code: c.code,
        name: c.name,
        bookTitle: c.bookTitle,
        bookAuthor: c.bookAuthor,
        totalPages: c.totalPages,
        isLeader: c.leader == me.id,
        members: [
          for (final MapEntry(:key, :value) in c.members.entries)
            CircleMember(
              userId: key,
              name: value.$1,
              pagesRead: value.$2,
              updatedAt: DateTime.utc(2026, 12, 1),
              isLeader: key == c.leader,
              isMe: key == me.id,
            ),
        ]..sort((a, b) => b.pagesRead.compareTo(a.pagesRead)),
      );

  FakeCircle _member(String token, int id) {
    final c = circleStore[id];
    if (c == null || !c.members.containsKey(_account(token).id)) throw const RemoteException(404, 'not found');
    return c;
  }

  @override
  Future<List<ReadingCircle>> circles(String token) async {
    final me = _account(token);
    return [for (final c in circleStore.values) if (c.members.containsKey(me.id)) _circleFor(c, me)];
  }

  @override
  Future<ReadingCircle> createCircle(String token,
      {required String name,
      required String bookTitle,
      required String bookAuthor,
      required int totalPages,
      required String displayName}) async {
    final me = _account(token);
    final id = circleStore.length + 1;
    final c = FakeCircle(id, 'K7P2Q${String.fromCharCode(64 + id)}', name, bookTitle, bookAuthor, totalPages, me.id)
      ..members[me.id] = (displayName, 0);
    circleStore[id] = c;
    return _circleFor(c, me);
  }

  @override
  Future<ReadingCircle> joinCircle(String token, String code, String displayName) async {
    final me = _account(token);
    final c = circleStore.values.where((c) => c.code == code).firstOrNull ?? (throw const RemoteException(404, 'no circle'));
    c.members[me.id] = (displayName, c.members[me.id]?.$2 ?? 0);
    return _circleFor(c, me);
  }

  @override
  Future<ReadingCircle> setCircleProgress(String token, int circleId, int pagesRead) async {
    final c = _member(token, circleId);
    final me = _account(token);
    c.members[me.id] = (c.members[me.id]!.$1, pagesRead.clamp(0, c.totalPages));
    return _circleFor(c, me);
  }

  @override
  Future<void> removeCircleMember(String token, int circleId, {int? userId}) async {
    final c = _member(token, circleId);
    c.members.remove(userId ?? _account(token).id);
  }

  @override
  Future<void> deleteCircle(String token, int circleId) async {
    final c = _member(token, circleId);
    if (c.leader != _account(token).id) throw const RemoteException(404, 'not found');
    circleStore.remove(circleId);
  }
}

class FakeCircle {
  FakeCircle(this.id, this.code, this.name, this.bookTitle, this.bookAuthor, this.totalPages, this.leader);
  final int id;
  final String code;
  final String name;
  final String bookTitle;
  final String bookAuthor;
  final int totalPages;
  final int leader;

  /// Account id → (name shown, pages read).
  final members = <int, (String, int)>{};
}

/// Google that signs in whoever [email] says, or cancels when it is null.
class FakeGoogleIdentity implements GoogleIdentity {
  String? email;
  @override
  Future<String?> idToken() async => email;
  @override
  Future<void> signOut() async {}
}

/// Apple that signs in whoever [email] says, or cancels when it is null.
class FakeAppleIdentity implements AppleIdentity {
  String? email;
  @override
  Future<AppleCredential?> signIn() async =>
      email == null ? null : AppleCredential(identityToken: email!, rawNonce: 'n');
}

class MemoryTokenStore implements TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String? t) async => token = t;
}

QuranText? _quran;
QuranText loadQuran() => _quran ??= QuranText.parse(
    File('../../packages/quran-data/source/tanzil/quran-uthmani.txt').readAsStringSync());

class TestApp {
  TestApp(this.db, this.alarms, this.files, this.location, this.google, this.apple);
  final AppDatabase db;
  final FakeAlarmScheduler alarms;
  final FakeBackupFiles files;
  final FakeLocationService location;
  final FakeGoogleIdentity google;

  /// Set only when the test asked for an iPhone ([iPhone] in pumpAthar).
  final FakeAppleIdentity? apple;

  /// Every event in the log, decoded. Call from `tester.runAsync`.
  Future<List<ActEvent>> events() => EventStore(db, deviceId: 'test').all();

  Future<List<String>> eventTypes(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.events).get()))!.map((r) => r.type).toList();

  /// Disposes the tree (cancelling drift streams), then closes the database
  /// on the real event loop: drift's close does not finish under fake time.
  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }
}

/// Pumps the whole app on a phone-sized screen with an in-memory database,
/// frozen time and fake reminders.
Future<TestApp> pumpAthar(
  WidgetTester tester, {
  required DateTime now,
  Map<String, Object> prefs = const {},
  bool onboarded = true,
  Future<void> Function(AppDatabase db)? seed,
  String? initialLocation,
  FakeRemoteApi? server,
  bool iPhone = false,
  Size physicalSize = const Size(1170, 2532),
  Widget Function(Widget app)? frame,
}) async {
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({...prefs, if (onboarded) 'app.onboarded': true});
  final sp = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  if (seed != null) await tester.runAsync(() => seed(db));
  final alarms = FakeAlarmScheduler();
  final files = FakeBackupFiles();
  final location = FakeLocationService();
  final google = FakeGoogleIdentity();
  final apple = iPhone && server != null ? FakeAppleIdentity() : null;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => now),
      nowProvider.overrideWith((ref) => Stream.value(now)),
      quranTextProvider.overrideWith((ref) async => loadQuran()),
      alarmSchedulerProvider.overrideWithValue(alarms),
      backupFilesProvider.overrideWithValue(files),
      locationServiceProvider.overrideWithValue(location),
      // With a server, the build behaves as one made with ATHAR_API_URL set.
      remoteConfigProvider.overrideWithValue(server == null
          ? const RemoteConfig(apiUrl: '', googleServerClientId: '')
          : const RemoteConfig(apiUrl: 'https://api.test', googleServerClientId: 'client')),
      remoteApiProvider.overrideWithValue(server),
      googleIdentityProvider.overrideWithValue(server == null ? null : google),
      appleIdentityProvider.overrideWithValue(apple),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      if (initialLocation != null) initialLocationProvider.overrideWithValue(initialLocation),
    ],
    child: frame == null ? const AtharApp() : frame(const AtharApp()),
  ));
  if (initialLocation?.startsWith('/call/') ?? false) {
    // The ringing animation never settles.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  } else {
    await tester.pumpAndSettle();
  }
  return TestApp(db, alarms, files, location, google, apple);
}

Wird wirdById(String id) => defaultAwrad.firstWhere((w) => w.id == id);

extension TapInList on WidgetTester {
  /// Scrolls the screen's list until [f] is in view, then taps it.
  Future<void> tapInList(Finder f) async {
    await scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).first);
    await ensureVisible(f);
    await pumpAndSettle();
    await tap(f);
    await pumpAndSettle();
  }
}
