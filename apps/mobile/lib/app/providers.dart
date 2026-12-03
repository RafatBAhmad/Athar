import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:quran_data/quran_assets.dart';
import 'package:quran_data/quran_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/app_database.dart';
import '../data/repositories/awrad_repository.dart';
import '../data/repositories/event_store.dart';
import '../data/repositories/places.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/alarms/alarm_plan.dart';
import '../domain/alarms/clock.dart';
import '../domain/awrad/wird.dart';
import '../domain/events/act_event.dart';
import '../domain/memorization/page_memory.dart';
import '../domain/memorization/recitation.dart';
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

  Future<void> setGpsLocation(double lat, double lon, Place nearest) async {
    await ref.read(settingsRepositoryProvider).setGpsLocation(lat, lon, nearest);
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

/// Ayat each page was weak on in its latest recitation.
final weakAyatProvider = StreamProvider<Map<int, Set<int>>>((ref) => ref
    .watch(eventStoreProvider)
    .watchTypes({PageReviewed.kType})
    .map(weakAyatByPage));

/// The verified Quran text, parsed off the UI thread once per launch.
final quranTextProvider = FutureProvider<QuranText>((ref) async {
  final raw = await rootBundle.loadString(QuranAssets.uthmani);
  return Isolate.run(() => QuranText.parse(raw));
});

class MemorizationSettingsNotifier extends Notifier<MemorizationSettings> {
  @override
  MemorizationSettings build() => ref.watch(settingsRepositoryProvider).memorization;

  Future<void> update(MemorizationSettings m) async {
    await ref.read(settingsRepositoryProvider).setMemorization(m);
    state = m;
  }
}

final memorizationSettingsProvider =
    NotifierProvider<MemorizationSettingsNotifier, MemorizationSettings>(
        MemorizationSettingsNotifier.new);

/// How strongly the user already knows pages they record in bulk.
enum PriorStrength {
  strong(30),
  medium(10),
  weak(3);

  const PriorStrength(this.stabilityDays);
  final double stabilityDays;
}

/// Records memorization and reviews as events.
class MemorizationActions {
  MemorizationActions(this._ref);
  final Ref _ref;

  LocalDate get _day => _ref.read(worshipDayProvider).date;
  EventStore get _store => _ref.read(eventStoreProvider);

  /// A page memorized today. The plan moves on by itself, because the next
  /// page is the first unmemorized one from An-Nas or Al-Fatiha.
  Future<void> memorizeNew(int page, {int? repetitions}) => _store.append(
      PageMemorized(page: page, repetitions: repetitions == null || repetitions <= 0 ? null : repetitions), day: _day);

  /// Pages the user knew before the app (for example a whole juz).
  Future<void> recordKnown(Iterable<int> pages, PriorStrength strength) async {
    final memory = _ref.read(pageMemoryProvider).value ?? const {};
    for (final p in pages) {
      if (memory.containsKey(p)) continue;
      await _store.append(
          PageMemorized(page: p, stabilityDays: strength.stabilityDays), day: _day);
    }
  }

  Future<void> review(int page, ReviewGrade grade) =>
      _store.append(PageReviewed(page: page, grade: grade), day: _day);

  /// A finished recitation of one page, with the ayat it stumbled on.
  Future<void> recited(PageRecitation r) => _store.append(r.toEvent(), day: _day);
}

final memorizationActionsProvider = Provider(MemorizationActions.new);

/// About a year of events, for the analytics on the "My trace" screen.
final yearEventsProvider = StreamProvider<List<ActEvent>>((ref) {
  final day = ref.watch(worshipDayProvider.select((d) => d.date));
  return ref.watch(eventStoreProvider).watchSince(day.addDays(-400));
});

/// Records the user's intention for the coming week.
final intentionActionProvider = Provider((ref) => (String text) => ref
    .read(eventStoreProvider)
    .append(IntentionSet(text: text), day: ref.read(worshipDayProvider).date));

/// Theme, text size, line spacing and diacritics for reading adhkar.
class ReadingSettingsNotifier extends Notifier<ReadingSettings> {
  @override
  ReadingSettings build() => ref.watch(settingsRepositoryProvider).reading;

  Future<void> update(ReadingSettings r) async {
    state = r;
    await ref.read(settingsRepositoryProvider).setReading(r);
  }
}

final readingSettingsProvider =
    NotifierProvider<ReadingSettingsNotifier, ReadingSettings>(ReadingSettingsNotifier.new);

/// The adhkar the user starred, most recent first.
class FavoriteAdhkarNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(settingsRepositoryProvider).favoriteAdhkar;

  Future<void> toggle(String id) async {
    state = state.contains(id) ? [for (final x in state) if (x != id) x] : [id, ...state];
    await ref.read(settingsRepositoryProvider).setFavoriteAdhkar(state);
  }
}

final favoriteAdhkarProvider =
    NotifierProvider<FavoriteAdhkarNotifier, List<String>>(FavoriteAdhkarNotifier.new);

/// Days added to the calculated Hijri date to follow the local sighting.
class HijriOffsetNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(settingsRepositoryProvider).hijriOffset;

  Future<void> set(int days) async {
    await ref.read(settingsRepositoryProvider).setHijriOffset(days);
    state = ref.read(settingsRepositoryProvider).hijriOffset;
  }
}

final hijriOffsetProvider = NotifierProvider<HijriOffsetNotifier, int>(HijriOffsetNotifier.new);

/// The alarm set for each of the five prayers.
class PrayerAlarmsNotifier extends Notifier<Map<PrayerName, PrayerAlarm>> {
  @override
  Map<PrayerName, PrayerAlarm> build() => parsePrayerAlarms(ref.watch(settingsRepositoryProvider).prayerAlarms);

  Future<void> set(PrayerAlarm a) async {
    state = {...state, a.prayer: a};
    await ref.read(settingsRepositoryProvider).setPrayerAlarms([for (final x in state.values) x.encode()]);
  }
}

final prayerAlarmsProvider =
    NotifierProvider<PrayerAlarmsNotifier, Map<PrayerName, PrayerAlarm>>(PrayerAlarmsNotifier.new);

/// Alarms at times the user chose.
class ClockAlarmsNotifier extends Notifier<List<ClockAlarm>> {
  @override
  List<ClockAlarm> build() => [
        for (final s in ref.watch(settingsRepositoryProvider).clockAlarms) ?_decode(s),
      ];

  static ClockAlarm? _decode(String s) {
    try {
      return ClockAlarm.fromJson((jsonDecode(s) as Map).cast());
    } on Object {
      return null;
    }
  }

  Future<void> save(ClockAlarm a) => _store([
        for (final x in state) x.id == a.id ? a : x,
        if (!state.any((x) => x.id == a.id)) a,
      ]);

  Future<void> remove(String id) => _store([for (final x in state) if (x.id != id) x]);

  Future<void> _store(List<ClockAlarm> list) async {
    state = list;
    await ref.read(settingsRepositoryProvider).setClockAlarms([for (final a in list) jsonEncode(a.toJson())]);
  }
}

final clockAlarmsProvider = NotifierProvider<ClockAlarmsNotifier, List<ClockAlarm>>(ClockAlarmsNotifier.new);

/// Whether a reminder for the adhkar comes after each prayer.
class AfterPrayerReminderNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsRepositoryProvider).afterPrayerReminder;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(settingsRepositoryProvider).setAfterPrayerReminder(on);
  }
}

final afterPrayerReminderProvider =
    NotifierProvider<AfterPrayerReminderNotifier, bool>(AfterPrayerReminderNotifier.new);
