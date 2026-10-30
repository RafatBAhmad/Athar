import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/consistency/consistency.dart';
import '../../domain/events/act_event.dart';
import '../../domain/memorization/page_memory.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../domain/shared/local_date.dart';

/// Everything the Today screen shows, derived from the event log.
class TodayState {
  const TodayState({
    required this.now,
    required this.day,
    required this.schedule,
    required this.report,
    required this.plan,
    this.daysTracked = 1,
  });

  final DateTime now;
  final PrayerDay day;
  final List<ScheduledWird> schedule;
  final ConsistencyReport report;
  final ReviewPlan plan;

  /// Worship days since the user started, today included.
  final int daysTracked;

  /// A score over a day or two says little, so it waits for a week.
  static const daysForScore = 7;
  bool get hasScore => daysTracked >= daysForScore;

  int get doneCount => schedule.where((s) => s.done).length;
}

final todayStateProvider = Provider<AsyncValue<TodayState>>((ref) {
  final awrad = ref.watch(awradProvider);
  final events = ref.watch(recentEventsProvider);
  final memory = ref.watch(pageMemoryProvider);
  final firstDay = ref.watch(firstDayProvider);
  if (awrad is AsyncError) return AsyncError(awrad.error!, awrad.stackTrace!);
  if (events is AsyncError) return AsyncError(events.error!, events.stackTrace!);
  if (!awrad.hasValue || !events.hasValue) return const AsyncLoading();

  final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
  final day = ref.watch(worshipDayProvider);
  return AsyncData(buildTodayState(
    now: now,
    day: day,
    awrad: awrad.requireValue,
    events: events.requireValue,
    memory: memory.value ?? const {},
    memorization: ref.watch(memorizationSettingsProvider),
    firstDay: firstDay.value,
  ));
});

/// Pure assembly of [TodayState]; tested without Flutter.
TodayState buildTodayState({
  required DateTime now,
  required PrayerDay day,
  required List<Wird> awrad,
  required List<ActEvent> events,
  required Map<int, PageMemory> memory,
  MemorizationSettings memorization = const MemorizationSettings(),
  LocalDate? firstDay,
}) {
  final done = completedByDay(events);
  final activeIds = {for (final w in awrad) w.id};
  final history = {
    for (final MapEntry(:key, :value) in done.entries)
      key: DayActivity(
        date: key,
        done: value.where(activeIds.contains).length,
        planned: awrad.length,
      ),
  };
  final report = const ConsistencyModel().evaluate(
    history: history,
    today: day.date,
    plannedPerDay: awrad.length,
    firstDay: firstDay ?? day.date,
  );
  return TodayState(
    daysTracked: firstDay == null ? 1 : day.date.daysSince(firstDay) + 1,
    now: now,
    day: day,
    schedule: scheduleDay(awrad, day, done[day.date] ?? const {}),
    report: report,
    plan: ReviewPlanner(newPerDay: memorization.pagesPerDay)
        .plan(memory, now, direction: memorization.direction),
  );
}

/// Writes the user's actions on the Today screen as events.
class TodayActions {
  TodayActions(this._ref);
  final Ref _ref;

  Future<void> setDone(Wird wird, bool done) {
    final day = _ref.read(worshipDayProvider).date;
    return _ref.read(eventStoreProvider).append(
          done ? WirdCompleted(wirdId: wird.id) : WirdUncompleted(wirdId: wird.id),
          day: day,
        );
  }
}

final todayActionsProvider = Provider(TodayActions.new);
