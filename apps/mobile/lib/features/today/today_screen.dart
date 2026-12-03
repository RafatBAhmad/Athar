import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/adhkar/adhkar.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/prayer/prayer_times.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';
import '../alarms/alarm_sheet.dart';
import '../alarms/full_screen_warning.dart';
import '../awrad/awrad_screen.dart';
import '../hijri/hijri_labels.dart';
import 'today_state.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayStateProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state) {
          AsyncData(:final value) => _TodayBody(state: value),
          AsyncError(:final error) => Center(
            child: Text('$error', style: AppText.muted(13)),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _TodayBody extends ConsumerWidget {
  const _TodayBody({required this.state});
  final TodayState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final name = ref.watch(settingsRepositoryProvider).userName;
    final greeting = state.now.hour < 12
        ? l.greetingMorning
        : l.greetingEvening;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => context.push('/hijri'),
                    borderRadius: BorderRadius.circular(8),
                    child: Text(hijriDateLabel(l, ref.watch(hijriTodayProvider)), style: AppText.muted(12)),
                  ),
                  Text(
                    name == null || name.isEmpty
                        ? greeting
                        : l.greetingWithName(greeting, name),
                    style: AppText.display(22),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: l.settings,
              onPressed: () => context.push('/settings'),
              style: IconButton.styleFrom(backgroundColor: AppColors.panel2),
              icon: Icon(
                Icons.tune_rounded,
                color: AppColors.text,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _PrayerStrip(day: state.day, now: state.now),
        const SizedBox(height: 12),
        const _QuickAccess(),
        const SizedBox(height: 12),
        const FullScreenWarning(),
        _ConsistencyCard(state: state),
        const SizedBox(height: 12),
        _PlanCard(state: state),
        const SizedBox(height: 12),
        _AwradCard(state: state),
      ],
    );
  }
}

/// Round shortcuts to what is used at any time of day.
class _QuickAccess extends StatelessWidget {
  const _QuickAccess();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget item(IconData icon, String label, String route) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push(route),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.panel,
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Icon(icon, color: AppColors.dawn),
                ),
                const SizedBox(height: 6),
                Text(label, style: AppText.body(12.5)),
              ]),
            ),
          ),
        );
    return Semantics(
      container: true,
      label: l.quickAccess,
      child: Row(children: [
        item(Icons.auto_stories_outlined, l.adhkarLibrary, '/adhkar'),
        item(Icons.radio_button_checked_rounded, l.tasbih, '/tasbih'),
        item(Icons.calendar_month_outlined, l.hijriCalendar, '/hijri'),
        item(Icons.alarm_rounded, l.clockTools, '/clock'),
      ]),
    );
  }
}

String prayerLabel(AppLocalizations l, PrayerName p) => switch (p) {
  PrayerName.fajr || PrayerName.nextFajr => l.prayerFajr,
  PrayerName.sunrise => l.prayerSunrise,
  PrayerName.dhuhr => l.prayerDhuhr,
  PrayerName.asr => l.prayerAsr,
  PrayerName.maghrib => l.prayerMaghrib,
  PrayerName.isha => l.prayerIsha,
};

String _hm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}';
}

String _countdown(Duration d) {
  final m = math.max(0, d.inMinutes + 1);
  return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
}

class _PrayerStrip extends StatelessWidget {
  const _PrayerStrip({required this.day, required this.now});
  final PrayerDay day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final next = day.nextPrayer(now);
    const five = [
      PrayerName.fajr,
      PrayerName.dhuhr,
      PrayerName.asr,
      PrayerName.maghrib,
      PrayerName.isha,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final p in five)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: p == next
                        ? AppColors.dawn.withValues(alpha: 0.12)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        prayerLabel(l, p),
                        style: AppText.body(
                          11.5,
                          color: p == next ? AppColors.dawn : AppColors.muted,
                        ),
                      ),
                      Text(
                        _hm(day[p]),
                        style: AppText.body(
                          12.5,
                          w: FontWeight.w500,
                          color: p == next
                              ? AppColors.dawn
                              : now.isAfter(day[p])
                              ? AppColors.muted
                              : AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l.nextPrayerIn(
            prayerLabel(l, next),
            _countdown(day[next].difference(now)),
          ),
          textAlign: TextAlign.center,
          style: AppText.body(12.5, color: AppColors.dawn),
        ),
      ],
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.state});
  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = state.report;
    final planned = state.schedule.length;
    // Until there is a week to judge, the ring shows today's progress.
    final (value, big, small) = state.hasScore
        ? (r.score / 100, '${r.score}', l.consistency)
        : (
            planned == 0 ? 0.0 : state.doneCount / planned,
            '${state.doneCount}',
            l.ofPlannedToday(planned),
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _explain(context),
      child: Panel(
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: value),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => CustomPaint(
                  painter: _RingPainter(v),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          big,
                          style: AppText.display(28, w: FontWeight.w700),
                        ),
                        Text(small, style: AppText.muted(10)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.streakDays(r.streak), style: AppText.display(16)),
                  const SizedBox(height: 4),
                  Text(
                    state.hasScore
                        ? l.doneOfPlanned(state.doneCount, planned)
                        : l.scoreAfter(
                            TodayState.daysForScore - state.daysTracked,
                          ),
                    style: AppText.muted(13),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }

  void _explain(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.consistencyWhatTitle, style: AppText.display(19)),
              const SizedBox(height: 10),
              Text(l.consistencyWhatBody, style: AppText.body(14.5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = 8.0;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.panel2,
    );
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = AppColors.dawn,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.state});
  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = state.plan;
    if (p.total == 0) {
      return Panel(
        title: l.memorizationPlan,
        child: Row(
          children: [
            Expanded(child: Text(l.planEmpty, style: AppText.muted(13))),
            TextButton(
              onPressed: () => context.go('/mushaf'),
              child: Text(l.planStart),
            ),
          ],
        ),
      );
    }
    // New pages open in the reader to memorize; review pages are recited.
    Widget cell(String label, List<int> pages, {bool recite = true}) =>
        Expanded(
          child: Material(
            color: AppColors.panel2,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: pages.isEmpty
                  ? null
                  : () => context.push(
                      recite
                          ? '/recite/${pages.join(',')}'
                          : '/page/${pages.first}',
                    ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(label, style: AppText.muted(11)),
                    Text(
                      pages.isEmpty
                          ? '—'
                          : pages.length == 1
                          ? 'ص ${pages.first}'
                          : l.pagesCount(pages.length),
                      style: AppText.display(15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Panel(
      title: l.memorizationPlan,
      child: Row(
        children: [
          cell(l.planNew, p.newPages, recite: false),
          const SizedBox(width: 8),
          cell(l.planNear, p.near),
          const SizedBox(width: 8),
          cell(l.planFar, p.far),
        ],
      ),
    );
  }
}

String slotLabel(AppLocalizations l, PrayerAnchor a) {
  if (a.prayer == PrayerName.nextFajr ||
      (a.prayer == PrayerName.fajr && a.offsetMinutes < 0)) {
    return l.slotBeforeFajr;
  }
  if (a.prayer == PrayerName.sunrise) return l.slotDuha;
  return l.slotAfter(prayerLabel(l, a.prayer));
}

class _AwradCard extends ConsumerWidget {
  const _AwradCard({required this.state});
  final TodayState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rows = <Widget>[];
    String? slot;
    for (final s in state.schedule) {
      final label = slotLabel(l, s.wird.anchor);
      if (label != slot) {
        slot = label;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 2),
            child: Row(
              children: [
                Text(label, style: AppText.muted(11.5)),
                const SizedBox(width: 8),
                const Expanded(child: Divider(height: 1)),
              ],
            ),
          ),
        );
      }
      rows.add(_WirdTile(item: s));
    }
    return Panel(
      title: l.todayAwrad,
      trailing: Text(
        '${state.doneCount}/${state.schedule.length}',
        style: AppText.muted(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...rows,
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(l.manageAwrad),
              onPressed: () => context.push('/awrad'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WirdTile extends ConsumerWidget {
  const _WirdTile({required this.item});
  final ScheduledWird item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final done = item.done;
    // Adhkar with content open in the reader; the circle still ticks them.
    final collection = adhkarCollectionFor(item.wird.id);
    final readable =
        collection != null &&
        (ref.watch(adhkarProvider).value?.itemsOf(collection).isNotEmpty ??
            false);
    Future<void> toggle() async {
      HapticFeedback.lightImpact();
      final messenger = ScaffoldMessenger.of(context);
      await ref.read(todayActionsProvider).setDone(item.wird, !done);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            // With an action, a SnackBar stays until tapped unless told not to.
            persist: false,
            content: Text(done ? l.wirdUndone : l.wirdDoneToast),
            action: SnackBarAction(
              label: l.undo,
              onPressed: () =>
                  ref.read(todayActionsProvider).setDone(item.wird, done),
            ),
          ),
        );
    }

    return Semantics(
      checked: done,
      button: true,
      label: item.wird.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: readable
            ? () => context.push('/adhkar/$collection?wird=${item.wird.id}')
            : toggle,
        onLongPress: () => showWirdEditor(context, wird: item.wird),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Row(
            children: [
              GestureDetector(
                onTap: readable ? toggle : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.sage : Colors.transparent,
                    border: Border.all(
                      color: done ? AppColors.sage : AppColors.line,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppColors.surface,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.wird.title,
                      style:
                          AppText.body(
                            14.5,
                            w: FontWeight.w500,
                            color: done ? AppColors.muted : AppColors.text,
                          ).copyWith(
                            decoration: done
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: AppColors.muted,
                          ),
                    ),
                    if (item.wird.detail.isNotEmpty)
                      Text(item.wird.detail, style: AppText.muted(12)),
                  ],
                ),
              ),
              Text(_hm(item.at), style: AppText.muted(12)),
              IconButton(
                tooltip: l.alarmTitle,
                visualDensity: VisualDensity.compact,
                onPressed: () => showAlarmSheet(context, item.wird),
                icon: Icon(
                  alarmIcon(item.wird.alarm),
                  size: 19,
                  color: switch (item.wird.alarm) {
                    AlarmStyle.none => AppColors.line,
                    AlarmStyle.notification => AppColors.dawn,
                    AlarmStyle.call => AppColors.sage,
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
