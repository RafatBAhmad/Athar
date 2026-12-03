import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/alarms/alarm_service.dart';
import '../../domain/alarms/alarm_plan.dart';
import '../../domain/alarms/clock.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../l10n/gen/app_localizations.dart';

/// The OS scheduler. Tests override this with a fake.
final alarmSchedulerProvider = Provider<AlarmScheduler>((ref) => LocalNotificationsScheduler());

String _prayerName(AppLocalizations l, PrayerName p) => switch (p) {
      PrayerName.fajr || PrayerName.nextFajr => l.prayerFajr,
      PrayerName.sunrise => l.prayerSunrise,
      PrayerName.dhuhr => l.prayerDhuhr,
      PrayerName.asr => l.prayerAsr,
      PrayerName.maghrib => l.prayerMaghrib,
      PrayerName.isha => l.prayerIsha,
    };

/// Everything that can ring: the user's awrad, the after-prayer reminders
/// and the prayer alarms that are on.
final alarmAwradProvider = Provider<List<Wird>?>((ref) {
  final awrad = ref.watch(awradProvider).value;
  if (awrad == null) return null;
  final l = lookupAppLocalizations(const Locale('ar'));
  return [
    ...awrad,
    if (ref.watch(afterPrayerReminderProvider)) ...afterPrayerReminders(l.afterPrayerAdhkar),
    ...prayerAlarmAwrad(ref.watch(prayerAlarmsProvider).values, (p) => l.prayerAlarmTitle(_prayerName(l, p))),
  ];
});

/// e.g. "5:30", or "17:05" past noon: alarms set by the clock show 24 hours.
String clockTime(int hour, int minute) => '$hour:${minute.toString().padLeft(2, '0')}';

/// The user's clock alarms, shaped as awrad for reminders and the call screen.
final clockAlarmWirdsProvider = Provider<Map<String, Wird>>((ref) {
  final l = lookupAppLocalizations(const Locale('ar'));
  return {
    for (final a in ref.watch(clockAlarmsProvider))
      a.id: clockAlarmWird(a, title: l.clockAlarmDefault, time: clockTime(a.hour, a.minute)),
  };
});

/// Anything that can ring, by id: for the call screen.
final ringableProvider = Provider<List<Wird>>((ref) => [
      ...?ref.watch(alarmAwradProvider),
      ...ref.watch(clockAlarmWirdsProvider).values,
    ]);

/// What a reminder says: a prayer alarm set before the adhan says how long
/// is left; a clock alarm says the time.
String alarmBodyFor(AppLocalizations l, Wird w) => isClockAlarm(w.id)
    ? l.clockAlarmBody(w.detail)
    : isPrayerAlarm(w.id) && w.anchor.offsetMinutes < 0
        ? l.prayerAlarmSoon(-w.anchor.offsetMinutes, w.title)
        : l.alarmBody(w.title);

/// Keeps the scheduled reminders in step with the awrad, the prayer
/// settings and what has already been done. Watched by the home shell.
final alarmSyncProvider = Provider<void>((ref) {
  final awrad = ref.watch(alarmAwradProvider);
  final events = ref.watch(recentEventsProvider).value;
  if (awrad == null || events == null) return;
  final settings = ref.watch(prayerSettingsProvider);
  final today = ref.watch(worshipDayProvider);
  final now = ref.read(clockProvider)();
  final calc = PrayerCalculator(settings);
  final l = lookupAppLocalizations(const Locale('ar'));
  final clocks = ref.watch(clockAlarmWirdsProvider);
  final clockPlan = planClockAlarms(ref.watch(clockAlarmsProvider), now, wirdOf: (a) => clocks[a.id]!);
  final awradPlan = planAlarms(
    awrad: awrad,
    days: [today, calc.compute(today.date.addDays(1)), calc.compute(today.date.addDays(2))],
    now: now,
    done: completedByDay(events),
  );
  final plan = ([...awradPlan, ...clockPlan]..sort((a, b) => a.at.compareTo(b.at))).take(maxPendingAlarms).toList();
  final signature = plan.map((a) => '${a.id}@${a.at.millisecondsSinceEpoch}:${a.style.name}:${a.wird.title}').join(',');
  final last = ref.read(_lastSignature);
  if (signature == last.value) return;
  last.value = signature;
  unawaited(ref.read(alarmSchedulerProvider).replaceAll(plan, (a) => alarmBodyFor(l, a.wird)));
});

/// The last plan handed to the OS, so unchanged plans are not rescheduled.
final _lastSignature = Provider((ref) => _Box());

class _Box {
  String? value;
}

/// Changes a wird's reminder, asking for permission first when needed.
Future<bool> setWirdAlarm(WidgetRef ref, Wird wird, AlarmStyle style) async {
  final ok = await ref.read(alarmSchedulerProvider).requestPermissions(style);
  if (!ok) return false;
  await ref.read(awradRepositoryProvider).save(wird.copyWith(alarm: style));
  return true;
}

/// Turns the after-prayer reminders on or off, asking for permission first.
Future<bool> setAfterPrayerReminder(WidgetRef ref, bool on) async {
  if (on && !await ref.read(alarmSchedulerProvider).requestPermissions(AlarmStyle.notification)) return false;
  await ref.read(afterPrayerReminderProvider.notifier).set(on);
  return true;
}

/// Where a reminder leads: the incoming-call screen first for call-style
/// alarms opened from the lock screen, otherwise the wird itself. An
/// after-prayer reminder opens the adhkar after the prayer.
String routeForAlarm(AlarmPayload p, AlarmAction action) {
  if (isAfterPrayerReminder(p.wirdId)) return '/adhkar/prayer';
  if (p.style == AlarmStyle.call && action == AlarmAction.opened) return '/call/${p.wirdId}';
  // A prayer or clock alarm has no wird to open: it leads to the day.
  return isPrayerAlarm(p.wirdId) || isClockAlarm(p.wirdId) ? '/today' : '/wird/${p.wirdId}';
}
