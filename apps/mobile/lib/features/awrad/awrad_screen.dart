import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../l10n/gen/app_localizations.dart';
import '../alarms/alarm_providers.dart';
import '../alarms/alarm_sheet.dart';
import '../today/today_screen.dart';

/// Every wird, hidden ones too.
final allAwradProvider = StreamProvider<List<Wird>>((ref) async* {
  final repo = ref.watch(awradRepositoryProvider);
  await repo.seedIfEmpty();
  yield* repo.watchAll();
});

String _hm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}';
}

/// The prayers a wird can be tied to, in the order of the day.
const _anchors = [
  PrayerName.fajr,
  PrayerName.sunrise,
  PrayerName.dhuhr,
  PrayerName.asr,
  PrayerName.maghrib,
  PrayerName.isha,
  PrayerName.nextFajr,
];

String _anchorName(AppLocalizations l, PrayerName p) =>
    p == PrayerName.nextFajr ? l.prayerNextFajr : prayerLabel(l, p);

/// Adding awrad, and changing or hiding any of them.
class AwradScreen extends ConsumerWidget {
  const AwradScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(allAwradProvider).value ?? const <Wird>[];
    final day = ref.watch(worshipDayProvider);
    int byTime(Wird a, Wird b) {
      final c = a.anchor.resolve(day).compareTo(b.anchor.resolve(day));
      return c != 0 ? c : a.order.compareTo(b.order);
    }

    final active = [for (final w in all) if (!w.archived) w]..sort(byTime);
    final hidden = [for (final w in all) if (w.archived) w]..sort(byTime);
    Widget tile(Wird w) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(w.title, style: AppText.body(15, w: FontWeight.w500, color: w.archived ? AppColors.muted : null)),
          subtitle: Text('${slotLabel(l, w.anchor)} · ${_hm(w.anchor.resolve(day))}', style: AppText.muted(12.5)),
          trailing: Icon(alarmIcon(w.alarm), size: 19, color: w.alarm == AlarmStyle.none ? AppColors.line : AppColors.dawn),
          onTap: () => showWirdEditor(context, wird: w),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.manageAwrad)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showWirdEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newWird),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(l.manageAwradHint, style: AppText.muted(13)),
          ),
          for (final w in active) tile(w),
          if (hidden.isNotEmpty) ...[
            const Divider(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(l.hiddenAwrad, style: AppText.display(15)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
              child: Text(l.hiddenAwradHint, style: AppText.muted(12.5)),
            ),
            for (final w in hidden) tile(w),
          ],
        ],
      ),
    );
  }
}

/// Opens the editor for [wird], or for a new one.
Future<void> showWirdEditor(BuildContext context, {Wird? wird}) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _WirdEditor(wird: wird),
    );

/// Before, at or after the prayer.
enum _When { before, at, after }

class _WirdEditor extends ConsumerStatefulWidget {
  const _WirdEditor({this.wird});
  final Wird? wird;

  @override
  ConsumerState<_WirdEditor> createState() => _WirdEditorState();
}

class _WirdEditorState extends ConsumerState<_WirdEditor> {
  late final _title = TextEditingController(text: widget.wird?.title ?? '');
  late final _detail = TextEditingController(text: widget.wird?.detail ?? '');
  late var _prayer = widget.wird?.anchor.prayer ?? PrayerName.isha;
  late var _when = switch (widget.wird?.anchor.offsetMinutes ?? 30) {
    < 0 => _When.before,
    0 => _When.at,
    _ => _When.after,
  };
  late var _minutes = (widget.wird?.anchor.offsetMinutes ?? 30).abs().clamp(5, 180);
  late var _alarm = widget.wird?.alarm ?? AlarmStyle.none;

  PrayerAnchor get _anchor => PrayerAnchor(_prayer, switch (_when) {
        _When.before => -_minutes,
        _When.at => 0,
        _When.after => _minutes,
      });

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _save({bool? archived}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final old = widget.wird;
    if (_alarm != AlarmStyle.none && _alarm != old?.alarm) {
      if (!await ref.read(alarmSchedulerProvider).requestPermissions(_alarm)) {
        messenger.showSnackBar(SnackBar(content: Text(l.alarmDenied)));
        return;
      }
    }
    final repo = ref.read(awradRepositoryProvider);
    final w = old == null
        ? Wird(
            id: const Uuid().v4(),
            title: _title.text.trim(),
            detail: _detail.text.trim(),
            anchor: _anchor,
            kind: WirdKind.custom,
            order: nextWirdOrder(await repo.all()),
            alarm: _alarm,
          )
        : old.copyWith(
            title: _title.text.trim(),
            detail: _detail.text.trim(),
            anchor: _anchor,
            alarm: _alarm,
            archived: archived,
          );
    await repo.save(w);
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(archived == true ? l.wirdHidden : l.wirdSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final day = ref.watch(worshipDayProvider);
    final old = widget.wird;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(old == null ? l.newWird : l.editWird, style: AppText.display(19)),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: old == null,
              decoration: InputDecoration(labelText: l.wirdTitle),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _detail,
              decoration: InputDecoration(labelText: l.wirdDetail, hintText: l.wirdDetailHint),
            ),
            const SizedBox(height: 16),
            Text(l.wirdPrayer, style: AppText.body(14, w: FontWeight.w500)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in _anchors)
                ChoiceChip(
                  label: Text(_anchorName(l, p)),
                  selected: _prayer == p,
                  onSelected: (_) => setState(() => _prayer = p),
                ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Text(l.wirdWhen, style: AppText.body(14, w: FontWeight.w500))),
              Text('${slotLabel(l, _anchor)} · ${_hm(_anchor.resolve(day))}', style: AppText.body(13, color: AppColors.dawn)),
            ]),
            const SizedBox(height: 6),
            SegmentedButton<_When>(
              segments: [
                ButtonSegment(value: _When.before, label: Text(l.wirdBeforeBy(_minutes))),
                ButtonSegment(value: _When.at, label: Text(l.wirdAtTime)),
                ButtonSegment(value: _When.after, label: Text(l.wirdAfterBy(_minutes))),
              ],
              selected: {_when},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _when = s.single),
            ),
            if (_when != _When.at)
              Slider(
                value: _minutes.toDouble(),
                min: 5,
                max: 180,
                divisions: 35,
                label: '$_minutes',
                onChanged: (v) => setState(() => _minutes = v.round()),
              ),
            const SizedBox(height: 8),
            Text(l.alarmTitle, style: AppText.body(14, w: FontWeight.w500)),
            const SizedBox(height: 6),
            SegmentedButton<AlarmStyle>(
              segments: [
                for (final s in AlarmStyle.values)
                  ButtonSegment(
                    value: s,
                    icon: Icon(alarmIcon(s)),
                    label: Text(switch (s) {
                      AlarmStyle.none => l.alarmNone,
                      AlarmStyle.notification => l.alarmNotification,
                      AlarmStyle.call => l.alarmCall,
                    }),
                  ),
              ],
              selected: {_alarm},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _alarm = s.single),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _title.text.trim().isEmpty ? null : () => _save(archived: old?.archived == true ? false : null),
              child: Text(old?.archived == true ? '${l.save} · ${l.showWird}' : l.save),
            ),
            if (old != null && !old.archived)
              TextButton.icon(
                icon: const Icon(Icons.visibility_off_outlined),
                label: Text(l.hideWird),
                style: TextButton.styleFrom(foregroundColor: AppColors.rose),
                onPressed: () => _save(archived: true),
              ),
          ]),
        ),
      ),
    );
  }
}
