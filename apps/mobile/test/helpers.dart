import 'dart:io';

import 'package:athar/app/app.dart';
import 'package:athar/app/providers.dart';
import 'package:athar/app/router.dart';
import 'package:athar/data/alarms/alarm_service.dart';
import 'package:athar/data/backup/backup_files.dart';
import 'package:athar/data/location/location_service.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/domain/alarms/alarm_plan.dart';
import 'package:athar/domain/awrad/wird.dart';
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

QuranText? _quran;
QuranText loadQuran() => _quran ??= QuranText.parse(
    File('../../packages/quran-data/source/tanzil/quran-uthmani.txt').readAsStringSync());

class TestApp {
  TestApp(this.db, this.alarms, this.files, this.location);
  final AppDatabase db;
  final FakeAlarmScheduler alarms;
  final FakeBackupFiles files;
  final FakeLocationService location;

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
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({...prefs, if (onboarded) 'app.onboarded': true});
  final sp = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  if (seed != null) await tester.runAsync(() => seed(db));
  final alarms = FakeAlarmScheduler();
  final files = FakeBackupFiles();
  final location = FakeLocationService();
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
      if (initialLocation != null) initialLocationProvider.overrideWithValue(initialLocation),
    ],
    child: const AtharApp(),
  ));
  if (initialLocation?.startsWith('/call/') ?? false) {
    // The ringing animation never settles.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  } else {
    await tester.pumpAndSettle();
  }
  return TestApp(db, alarms, files, location);
}

Wird wirdById(String id) => defaultAwrad.firstWhere((w) => w.id == id);
