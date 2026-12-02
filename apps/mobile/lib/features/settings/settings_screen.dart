import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_data/quran_assets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/hijri/hijri.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_section.dart';
import '../alarms/alarm_providers.dart';
import '../backup/backup_actions.dart';
import '../hijri/hijri_labels.dart';
import '../location/place_picker.dart';
import '../mushaf/strength_colors.dart';

const _methodNames = {
  CalcMethod.muslimWorldLeague: 'رابطة العالم الإسلامي',
  CalcMethod.egyptian: 'الهيئة المصرية العامة للمساحة',
  CalcMethod.karachi: 'جامعة العلوم الإسلامية، كراتشي',
  CalcMethod.ummAlQura: 'أم القرى، مكة المكرمة',
  CalcMethod.jordan: 'وزارة الأوقاف الأردنية',
  CalcMethod.gulfRegion: 'منطقة الخليج',
  CalcMethod.kuwait: 'الكويت',
  CalcMethod.qatar: 'قطر',
  CalcMethod.dubai: 'الإمارات',
  CalcMethod.turkiye: 'رئاسة الشؤون الدينية التركية',
  CalcMethod.moonsightingCommittee: 'لجنة رؤية الهلال',
  CalcMethod.northAmerica: 'أمريكا الشمالية (ISNA)',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final repo = ref.watch(settingsRepositoryProvider);
    final notifier = ref.read(prayerSettingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text(l.settingsName),
            subtitle: Text(repo.userName ?? '—', style: AppText.muted(13)),
            onTap: () async {
              final name = await _askName(context, repo.userName ?? '');
              if (name != null) {
                await repo.setUserName(name);
                ref.invalidate(settingsRepositoryProvider);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(l.settingsLocation),
            subtitle: Text(currentLocationLabel(l, repo), style: AppText.muted(13)),
            onTap: () async {
              final c = await pickLocation(context);
              if (c == null) return;
              await applyLocation(ref, c);
              ref.invalidate(settingsRepositoryProvider);
            },
          ),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l.settingsMethod),
            subtitle: Text(_methodNames[settings.method]!, style: AppText.muted(13)),
            onTap: () async {
              final m = await _pick<CalcMethod>(context, l.settingsMethod, CalcMethod.values,
                  (m) => _methodNames[m]!, settings.method);
              if (m != null) await notifier.setMethod(m);
            },
          ),
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(l.settingsMadhab),
            subtitle: Text(settings.madhab == AsrMadhab.hanafi ? l.madhabHanafi : l.madhabShafi,
                style: AppText.muted(13)),
            onTap: () async {
              final m = await _pick<AsrMadhab>(context, l.settingsMadhab, AsrMadhab.values,
                  (m) => m == AsrMadhab.hanafi ? l.madhabHanafi : l.madhabShafi, settings.madhab);
              if (m != null) await notifier.setMadhab(m);
            },
          ),
          ListTile(
            leading: const Icon(Icons.alarm_rounded),
            title: Text(l.prayerAlarms),
            subtitle: Text(
              switch (ref.watch(prayerAlarmsProvider).values.where((a) => a.style != AlarmStyle.none).length) {
                0 => l.prayerAlarmsHint,
                final n => l.prayerAlarmsOn(n),
              },
              style: AppText.muted(13),
            ),
            onTap: () => context.push('/settings/prayer-alarms'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l.afterPrayerReminder),
            subtitle: Text(l.afterPrayerReminderHint, style: AppText.muted(13)),
            value: ref.watch(afterPrayerReminderProvider),
            onChanged: (v) => setAfterPrayerReminder(ref, v),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(l.hijriAdjust),
            subtitle: Text('${_offsetLabel(l, ref.watch(hijriOffsetProvider))} · ${hijriDateLabel(l, ref.watch(hijriTodayProvider))}',
                style: AppText.muted(13)),
            onTap: () async {
              final today = LocalDate.fromDateTime(ref.read(clockProvider)());
              final n = await _pick<int>(context, '${l.hijriAdjust}\n${l.hijriAdjustHint}', const [-2, -1, 0, 1, 2],
                  (n) => '${_offsetLabel(l, n)} · ${hijriDateLabel(l, HijriCalendarModel(offset: n).of(today))}',
                  ref.read(hijriOffsetProvider));
              if (n != null) await ref.read(hijriOffsetProvider.notifier).set(n);
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.settingsAppearance),
            subtitle: Text(l.settingsAppearanceHint, style: AppText.muted(13)),
            onTap: () => context.push('/settings/reading'),
          ),
          const Divider(height: 24),
          const AccountSection(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(l.yourData, style: AppText.muted(12.5)),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: Text(l.saveBackup),
            subtitle: Text(
              switch (repo.lastBackup) {
                final t? => l.lastBackup(agoDays(l, t, ref.read(clockProvider)())),
                null => l.noBackupYet,
              },
              style: AppText.muted(13),
            ),
            onTap: () => saveBackup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore_rounded),
            title: Text(l.restoreBackup),
            subtitle: Text(l.restoreBackupHint, style: AppText.muted(13)),
            onTap: () => restoreBackup(context, ref),
          ),
          const Divider(height: 24),
          ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: Text(l.aboutSources),
            subtitle: Text('${l.tanzilCredit}\n${l.placesCredit}', style: AppText.muted(12.5)),
            isThreeLine: true,
            onTap: () => _showLicense(context),
          ),
        ],
      ),
    );
  }

  String _offsetLabel(AppLocalizations l, int n) => n == 0
      ? l.hijriNoAdjust
      : l.hijriAdjustDays(n.abs(), n > 0 ? l.hijriLater : l.hijriEarlier);

  Future<void> _showLicense(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final license = await rootBundle.loadString(QuranAssets.license);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(l.aboutSources),
        content: SingleChildScrollView(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(license.trim(), style: AppText.body(12)),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l.close))],
      ),
    );
  }

  Future<T?> _pick<T>(BuildContext context, String title, List<T> items, String Function(T) label, T current) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(title, style: AppText.display(17)),
              ),
              for (final item in items)
                ListTile(
                  title: Text(label(item)),
                  trailing: item == current ? Icon(Icons.check_rounded, color: AppColors.dawn) : null,
                  onTap: () => Navigator.pop(context, item),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _askName(BuildContext context, String initial) {
    final controller = TextEditingController(text: initial);
    final l = AppLocalizations.of(context);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(l.settingsName),
        content: TextField(controller: controller, autofocus: true, textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.pop(context, v.trim())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('حفظ')),
        ],
      ),
    );
  }
}
