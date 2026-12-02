import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/alarms/alarm_plan.dart';
import '../../domain/awrad/wird.dart';
import '../../l10n/gen/app_localizations.dart';
import '../today/today_screen.dart';
import 'alarm_providers.dart';
import 'alarm_sheet.dart';
import 'full_screen_warning.dart';

String _hm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}';
}

/// An alarm for each of the five prayers: off, a notification or a call,
/// at the adhan or some minutes before it.
class PrayerAlarmsScreen extends ConsumerWidget {
  const PrayerAlarmsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final alarms = ref.watch(prayerAlarmsProvider);
    final day = ref.watch(worshipDayProvider);

    Future<void> set(PrayerAlarm a) async {
      if (a.style != AlarmStyle.none && !await ref.read(alarmSchedulerProvider).requestPermissions(a.style)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.alarmDenied)));
        }
        return;
      }
      await ref.read(prayerAlarmsProvider.notifier).set(a);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.prayerAlarms)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(l.prayerAlarmsBody, style: AppText.muted(13)),
          const SizedBox(height: 12),
          const FullScreenWarning(),
          for (final p in alarmPrayers) ...[
            _PrayerAlarmCard(alarm: alarms[p]!, adhan: day[p], onChanged: set),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _PrayerAlarmCard extends StatelessWidget {
  const _PrayerAlarmCard({required this.alarm, required this.adhan, required this.onChanged});
  final PrayerAlarm alarm;
  final DateTime adhan;
  final ValueChanged<PrayerAlarm> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final on = alarm.style != AlarmStyle.none;
    final rings = adhan.subtract(Duration(minutes: alarm.minutesBefore));
    return Panel(
      title: prayerLabel(l, alarm.prayer),
      trailing: Text(on ? l.ringsAt(_hm(rings)) : _hm(adhan), style: AppText.muted(12.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SegmentedButton<AlarmStyle>(
          segments: [
            ButtonSegment(value: AlarmStyle.none, label: Text(l.alarmNone), icon: Icon(alarmIcon(AlarmStyle.none))),
            ButtonSegment(
                value: AlarmStyle.notification,
                label: Text(l.alarmNotification),
                icon: Icon(alarmIcon(AlarmStyle.notification))),
            ButtonSegment(value: AlarmStyle.call, label: Text(l.alarmCall), icon: Icon(alarmIcon(AlarmStyle.call))),
          ],
          selected: {alarm.style},
          showSelectedIcon: false,
          onSelectionChanged: (s) => onChanged(alarm.copyWith(style: s.single)),
        ),
        if (on) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in prayerAlarmLeads)
              ChoiceChip(
                label: Text(m == 0 ? l.atAdhan : l.beforeAdhan(m)),
                selected: alarm.minutesBefore == m,
                onSelected: (_) => onChanged(alarm.copyWith(minutesBefore: m)),
              ),
          ]),
        ],
      ]),
    );
  }
}
