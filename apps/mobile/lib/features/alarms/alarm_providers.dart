import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/alarms/alarm_service.dart';
import '../../domain/alarms/alarm_plan.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../l10n/gen/app_localizations.dart';

/// The OS scheduler. Tests override this with a fake.
final alarmSchedulerProvider = Provider<AlarmScheduler>((ref) => LocalNotificationsScheduler());

/// Keeps the scheduled reminders in step with the awrad, the prayer
/// settings and what has already been done. Watched by the home shell.
final alarmSyncProvider = Provider<void>((ref) {
  final awrad = ref.watch(awradProvider).value;
  final events = ref.watch(recentEventsProvider).value;
  if (awrad == null || events == null) return;
  final settings = ref.watch(prayerSettingsProvider);
  final today = ref.watch(worshipDayProvider);
  final now = ref.read(clockProvider)();
  final calc = PrayerCalculator(settings);
  final plan = planAlarms(
    awrad: awrad,
    days: [today, calc.compute(today.date.addDays(1)), calc.compute(today.date.addDays(2))],
    now: now,
    done: completedByDay(events),
  );
  final signature = plan.map((a) => '${a.id}@${a.at.millisecondsSinceEpoch}:${a.style.name}').join(',');
  final last = ref.read(_lastSignature);
  if (signature == last.value) return;
  last.value = signature;
  final l = lookupAppLocalizations(const Locale('ar'));
  unawaited(ref.read(alarmSchedulerProvider).replaceAll(plan, (a) => l.alarmBody(a.wird.title)));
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

/// Where a reminder leads: the incoming-call screen first for call-style
/// alarms opened from the lock screen, otherwise the wird itself.
String routeForAlarm(AlarmPayload p, AlarmAction action) =>
    p.style == AlarmStyle.call && action == AlarmAction.opened ? '/call/${p.wirdId}' : '/wird/${p.wirdId}';
