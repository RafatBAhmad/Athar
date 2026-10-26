import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/app_database.dart';
import '../data/repositories/awrad_repository.dart';
import '../data/repositories/event_store.dart';
import '../data/repositories/places.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/awrad/wird.dart';
import '../domain/events/act_event.dart';
import '../domain/memorization/page_memory.dart';
import '../domain/prayer/prayer_times.dart';
import '../domain/shared/local_date.dart';

/// Overridden in `main` once SharedPreferences has loaded.
final sharedPreferencesProvider =
    Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));

/// The time source. Tests override it to freeze time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)));

final eventStoreProvider = Provider((ref) => EventStore(
      ref.watch(databaseProvider),
      deviceId: ref.watch(settingsRepositoryProvider).deviceId,
      clock: ref.watch(clockProvider),
    ));

final awradRepositoryProvider =
    Provider((ref) => AwradRepository(ref.watch(databaseProvider)));

/// Prayer settings, editable from the settings screen.
class PrayerSettingsNotifier extends Notifier<PrayerSettings> {
  @override
  PrayerSettings build() => ref.watch(settingsRepositoryProvider).prayerSettings;

  Future<void> setPlace(Place p) async {
    await ref.read(settingsRepositoryProvider).setPlace(p);
    state = ref.read(settingsRepositoryProvider).prayerSettings;
  }

  Future<void> setMethod(CalcMethod m) async {
    await ref.read(settingsRepositoryProvider).setMethod(m);
    state = state.copyWith(method: m);
  }

  Future<void> setMadhab(AsrMadhab m) async {
    await ref.read(settingsRepositoryProvider).setMadhab(m);
    state = state.copyWith(madhab: m);
  }
}

final prayerSettingsProvider =
    NotifierProvider<PrayerSettingsNotifier, PrayerSettings>(PrayerSettingsNotifier.new);

/// Ticks every 30 seconds so countdowns and the worship day stay current.
final nowProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<DateTime>();
  controller.add(clock());
  final timer = Timer.periodic(const Duration(seconds: 30), (_) => controller.add(clock()));
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// The worship day (Fajr to next Fajr) the user is living in now.
final worshipDayProvider = Provider<PrayerDay>((ref) {
  final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
  return PrayerCalculator(ref.watch(prayerSettingsProvider)).worshipDayAt(now);
});

final awradProvider = StreamProvider<List<Wird>>((ref) async* {
  final repo = ref.watch(awradRepositoryProvider);
  await repo.seedIfEmpty();
  yield* repo.watchActive();
});

/// Events of the last 90 worship days: enough for the 30-day score and lapses.
final recentEventsProvider = StreamProvider<List<ActEvent>>((ref) {
  final day = ref.watch(worshipDayProvider.select((d) => d.date));
  return ref.watch(eventStoreProvider).watchSince(day.addDays(-90));
});

final firstDayProvider = FutureProvider<LocalDate?>((ref) {
  ref.watch(recentEventsProvider);
  return ref.watch(eventStoreProvider).firstDay();
});

/// Every memorized page's current memory state.
final pageMemoryProvider = StreamProvider<Map<int, PageMemory>>((ref) => ref
    .watch(eventStoreProvider)
    .watchTypes({PageMemorized.kType, PageReviewed.kType})
    .map(const MemoryModel().replay));
