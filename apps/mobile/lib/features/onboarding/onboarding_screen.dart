import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/places.dart';
import '../location/place_picker.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/memorization/mushaf.dart';
import '../../l10n/gen/app_localizations.dart';
import '../alarms/alarm_providers.dart';
import '../alarms/alarm_sheet.dart';
import '../backup/backup_actions.dart';
import '../today/today_screen.dart';

enum _MemoStart { none, firstJuz, more }

/// First launch: who you are, where you pray, which awrad, and where your
/// memorization stands. Everything here can be changed later.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  final _name = TextEditingController();
  int _step = 0;
  LocationChoice _location = LocationChoice(defaultPlace);
  final _chosen = {for (final w in defaultAwrad) w.id};
  final _alarms = {
    for (final w in defaultAwrad) w.id: w.id.startsWith('adhkar') ? AlarmStyle.notification : AlarmStyle.none,
  };
  _MemoStart _memo = _MemoStart.none;

  /// -1 from An-Nas, +1 from Al-Fatiha.
  int _direction = -1;
  bool _saving = false;

  static const _steps = 4;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _step = step);
    _pages.animateToPage(step, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final settings = ref.read(settingsRepositoryProvider);
    if (_name.text.trim().isNotEmpty) await settings.setUserName(_name.text.trim());
    await applyLocation(ref, _location);

    final repo = ref.read(awradRepositoryProvider);
    await repo.seedIfEmpty();
    final wantsAlarm = <AlarmStyle>{};
    for (final w in defaultAwrad) {
      final style = _chosen.contains(w.id) ? _alarms[w.id]! : AlarmStyle.none;
      if (style != AlarmStyle.none) wantsAlarm.add(style);
      await repo.save(w.copyWith(archived: !_chosen.contains(w.id), alarm: style));
    }
    if (wantsAlarm.isNotEmpty) {
      await ref.read(alarmSchedulerProvider).requestPermissions(
          wantsAlarm.contains(AlarmStyle.call) ? AlarmStyle.call : AlarmStyle.notification);
    }

    await ref.read(memorizationSettingsProvider.notifier)
        .update(ref.read(memorizationSettingsProvider).copyWith(direction: _direction));
    if (_memo == _MemoStart.firstJuz) {
      await ref.read(memorizationActionsProvider)
          .recordKnown(Mushaf.pagesOf(_direction < 0 ? 30 : 1), PriorStrength.strong);
    }
    await settings.setOnboarded();
    if (mounted) context.go(_memo == _MemoStart.more ? '/mushaf' : '/today');
  }

  /// A returning user brings their trace from another phone and skips setup.
  Future<void> _restore() async {
    if (await restoreBackup(context, ref) && mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(children: [
              for (var i = 0; i < _steps; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i <= _step ? AppColors.dawn : AppColors.panel2,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _WelcomeStep(onRestore: _restore),
                _AboutStep(name: _name, location: _location, onLocation: (c) => setState(() => _location = c)),
                _AwradStep(
                  chosen: _chosen,
                  alarms: _alarms,
                  onToggle: (id) => setState(() => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id)),
                  onAlarm: (id, s) => setState(() => _alarms[id] = s),
                ),
                _MemoStep(
                  value: _memo,
                  direction: _direction,
                  onChanged: (m) => setState(() => _memo = m),
                  onDirection: (d) => setState(() => _direction = d),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Row(children: [
              if (_step > 0)
                TextButton(onPressed: _saving ? null : () => _go(_step - 1), child: Text(l.back)),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(140, 50)),
                onPressed: _saving || (_step == 2 && _chosen.isEmpty)
                    ? null
                    : () => _step < _steps - 1 ? _go(_step + 1) : _finish(),
                child: Text(_step == 0 ? l.welcomeStart : _step == _steps - 1 ? l.onbFinish : l.next),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onRestore});
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget point(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: AppColors.dawn.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: AppColors.dawn),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: AppText.body(14.5))),
          ]),
        );
    return ListView(padding: const EdgeInsets.fromLTRB(28, 32, 28, 16), children: [
      Center(child: Image.asset('assets/branding/splash.png', width: 170, height: 170)),
      Text(l.appName, textAlign: TextAlign.center, style: AppText.display(46, w: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(l.welcomeTagline, textAlign: TextAlign.center, style: AppText.body(16, color: AppColors.dawn)),
      const SizedBox(height: 28),
      point(Icons.wb_twilight_rounded, l.welcomePoint1),
      point(Icons.menu_book_rounded, l.welcomePoint2),
      point(Icons.insights_rounded, l.welcomePoint3),
      const SizedBox(height: 12),
      Center(
        child: TextButton.icon(
          icon: const Icon(Icons.settings_backup_restore_rounded, size: 18),
          label: Text(l.haveBackup),
          onPressed: onRestore,
        ),
      ),
    ]);
  }
}

class _AboutStep extends StatelessWidget {
  const _AboutStep({required this.name, required this.location, required this.onLocation});
  final TextEditingController name;
  final LocationChoice location;
  final ValueChanged<LocationChoice> onLocation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(24, 28, 24, 16), children: [
      Text(l.onbAboutYou, style: AppText.display(26)),
      const SizedBox(height: 16),
      TextField(
        controller: name,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: l.onbNameHint,
          filled: true,
          fillColor: AppColors.panel2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 22),
      Text(l.onbCity, style: AppText.muted(13.5)),
      const SizedBox(height: 10),
      Material(
        color: AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.dawn),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(location.gps ? Icons.my_location_rounded : Icons.place_outlined, color: AppColors.dawn),
          title: Text(locationLabel(l, location.place, gps: location.gps), style: AppText.body(15.5, w: FontWeight.w500)),
          subtitle: Text(l.changeLocation, style: AppText.muted(12.5)),
          onTap: () async {
            final c = await pickLocation(context);
            if (c != null) onLocation(c);
          },
        ),
      ),
    ]);
  }
}

class _AwradStep extends StatelessWidget {
  const _AwradStep({required this.chosen, required this.alarms, required this.onToggle, required this.onAlarm});
  final Set<String> chosen;
  final Map<String, AlarmStyle> alarms;
  final ValueChanged<String> onToggle;
  final void Function(String id, AlarmStyle style) onAlarm;

  static AlarmStyle _nextStyle(AlarmStyle s) => AlarmStyle.values[(s.index + 1) % AlarmStyle.values.length];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String styleName(AlarmStyle s) => switch (s) {
          AlarmStyle.none => l.alarmNone,
          AlarmStyle.notification => l.alarmNotification,
          AlarmStyle.call => l.alarmCall,
        };
    return ListView(padding: const EdgeInsets.fromLTRB(16, 28, 16, 16), children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.onbAwradTitle, style: AppText.display(26)),
          const SizedBox(height: 6),
          Text(l.onbAwradBody, style: AppText.muted(13.5)),
        ]),
      ),
      const SizedBox(height: 10),
      for (final w in defaultAwrad)
        CheckboxListTile(
          value: chosen.contains(w.id),
          onChanged: (_) => onToggle(w.id),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(w.title),
          subtitle: Text(slotLabel(l, w.anchor), style: AppText.muted(12)),
          secondary: chosen.contains(w.id)
              ? IconButton(
                  tooltip: styleName(alarms[w.id]!),
                  onPressed: () => onAlarm(w.id, _nextStyle(alarms[w.id]!)),
                  icon: Icon(
                    alarmIcon(alarms[w.id]!),
                    color: switch (alarms[w.id]!) {
                      AlarmStyle.none => AppColors.line,
                      AlarmStyle.notification => AppColors.dawn,
                      AlarmStyle.call => AppColors.sage,
                    },
                  ),
                )
              : null,
        ),
    ]);
  }
}

class _MemoStep extends StatelessWidget {
  const _MemoStep({
    required this.value,
    required this.direction,
    required this.onChanged,
    required this.onDirection,
  });
  final _MemoStart value;
  final int direction;
  final ValueChanged<_MemoStart> onChanged;
  final ValueChanged<int> onDirection;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget option(bool selected, VoidCallback onTap, String title, String hint) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: selected ? AppColors.dawn.withValues(alpha: 0.10) : AppColors.panel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: selected ? AppColors.dawn : AppColors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: selected ? AppColors.dawn : AppColors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: AppText.body(15.5, w: FontWeight.w500)),
                    Text(hint, style: AppText.muted(12.5)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    Widget start(_MemoStart v, String title, String hint) =>
        option(v == value, () => onChanged(v), title, hint);
    final back = direction < 0;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 28, 24, 16), children: [
      Text(l.onbMemoDirTitle, style: AppText.display(26)),
      const SizedBox(height: 16),
      option(back, () => onDirection(-1), l.onbFromNas, l.onbFromNasHint),
      option(!back, () => onDirection(1), l.onbFromFatiha, l.onbFromFatihaHint),
      const SizedBox(height: 14),
      Text(l.onbMemoTitle, style: AppText.display(20)),
      const SizedBox(height: 12),
      start(_MemoStart.none, l.onbMemoNone, back ? l.onbMemoNoneHint : l.onbMemoNoneHintFwd),
      back
          ? start(_MemoStart.firstJuz, l.onbMemoAmma, l.onbMemoAmmaHint)
          : start(_MemoStart.firstJuz, l.onbMemoJuz1, l.onbMemoJuz1Hint),
      start(_MemoStart.more, l.onbMemoMore, l.onbMemoMoreHint),
    ]);
  }
}
