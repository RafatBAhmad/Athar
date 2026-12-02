import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/consistency/consistency.dart';
import '../../domain/insights/insights.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';
import 'friday_sheet.dart';
import 'insights_state.dart';
import 'year_map.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final report = ref.watch(insightsProvider);
    final awrad = ref.watch(awradProvider).value ?? const <Wird>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.insightsTitle),
        actions: [
          IconButton(
            tooltip: l.fridayTitle,
            icon: const Icon(Icons.event_available_rounded),
            onPressed: () => showFridaySheet(context),
          ),
        ],
      ),
      body: switch (report) {
        AsyncData(:final value) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(l.last30Days, style: AppText.muted(12)),
              const SizedBox(height: 10),
              // Like Today, no score until there is a week to judge.
              if (value.hasEnoughData)
                _ScoreCard(r: value)
              else
                Panel(
                  child: Row(children: [
                    Text('—', style: AppText.display(54, w: FontWeight.w700, color: AppColors.muted)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.scoreAfter(7 - value.daysTracked), style: AppText.display(16)),
                        const SizedBox(height: 2),
                        Text(l.notEnoughData(7 - value.daysTracked), style: AppText.muted(12.5)),
                      ]),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              Panel(
                title: l.yearTitle,
                trailing: Text(l.yearSubtitle, style: AppText.muted(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  YearMap(days: value.year),
                  const SizedBox(height: 8),
                  Row(children: [
                    Text(l.less, style: AppText.muted(11)),
                    const SizedBox(width: 6),
                    for (final c in yearLevelColors)
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
                      ),
                    const SizedBox(width: 6),
                    Text(l.more, style: AppText.muted(11)),
                  ]),
                ]),
              ),
              if (value.ongoingLapse case final lapse?) ...[
                const SizedBox(height: 12),
                _ReentryCard(lapse: lapse, awrad: awrad),
              ] else if (value.recoveredLapse case final lapse?) ...[
                const SizedBox(height: 12),
                _RecoveredCard(lapse: lapse),
              ],
              if (value.rhythm.isNotEmpty) ...[
                const SizedBox(height: 12),
                _RhythmCard(rhythm: value.rhythm),
              ],
              const SizedBox(height: 12),
              _NotesCard(r: value, awrad: awrad),
            ],
          ),
        AsyncError(:final error) => Center(child: Text('$error', style: AppText.muted(13))),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

String windowLabel(AppLocalizations l, DayWindow w) => switch (w) {
      DayWindow.afterFajr => l.windowAfterFajr,
      DayWindow.duha => l.windowDuha,
      DayWindow.afterDhuhr => l.windowAfterDhuhr,
      DayWindow.afterAsr => l.windowAfterAsr,
      DayWindow.afterMaghrib => l.windowAfterMaghrib,
      DayWindow.afterIsha => l.windowAfterIsha,
      DayWindow.suhoor => l.windowSuhoor,
    };

const _weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

String _shortDate(LocalDate d) => '${d.day}/${d.month}';

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.r});
  final InsightsReport r;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final score = r.consistency.score;
    final label = score >= 80 ? l.scoreStrong : score >= 50 ? l.scoreMedium : l.scoreStarting;
    final prev = r.previousScore;
    final trend = prev == null
        ? null
        : score > prev
            ? l.trendUp(score - prev)
            : score < prev
                ? l.trendDown(prev - score)
                : l.trendSame;
    return Panel(
      child: Row(children: [
        Text('$score', style: AppText.display(54, w: FontWeight.w700, color: AppColors.glow)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppText.display(16)),
            const SizedBox(height: 2),
            Text([l.scoreMeaning, ?trend].join(' '), style: AppText.muted(12.5)),
          ]),
        ),
      ]),
    );
  }
}

class _ReentryCard extends StatelessWidget {
  const _ReentryCard({required this.lapse, required this.awrad});
  final Lapse lapse;
  final List<Wird> awrad;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final first = awrad.isNotEmpty ? awrad.first.title : '';
    final second = awrad.length > 1 ? awrad[1].title : first;
    return _TintedPanel(
      color: AppColors.sage,
      title: l.lapseOngoingTitle,
      children: [
        Text(l.lapseOngoingBody(lapse.days), style: AppText.muted(12.5)),
        const SizedBox(height: 8),
        _Step(l.reentryStep1(first)),
        _Step(l.reentryStep2(second)),
        _Step(l.reentryStep3),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.sage, foregroundColor: AppColors.surface),
            onPressed: () => context.go('/today'),
            child: Text(l.reentryStart),
          ),
        ),
      ],
    );
  }
}

class _RecoveredCard extends StatelessWidget {
  const _RecoveredCard({required this.lapse});
  final Lapse lapse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _TintedPanel(
      color: AppColors.sage,
      title: l.lapseRecoveredTitle,
      children: [
        Text(l.lapseRecoveredBody(lapse.days, _shortDate(lapse.start), _shortDate(lapse.end)),
            style: AppText.muted(12.5)),
      ],
    );
  }
}

class _TintedPanel extends StatelessWidget {
  const _TintedPanel({required this.color, required this.title, required this.children});
  final Color color;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.4)),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [color.withValues(alpha: 0.13), color.withValues(alpha: 0.03)],
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: AppText.display(15, color: color)),
          const SizedBox(height: 6),
          ...children,
        ]),
      );
}

class _Step extends StatelessWidget {
  const _Step(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: AppColors.sage),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppText.body(13))),
        ]),
      );
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.rhythm});
  final Map<DayWindow, double> rhythm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final windows = DayWindow.values.where(rhythm.containsKey);
    return Panel(
      title: l.rhythmTitle,
      trailing: Text(l.rhythmSubtitle, style: AppText.muted(11.5)),
      child: Column(children: [
        for (final w in windows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              SizedBox(width: 78, child: Text(windowLabel(l, w), style: AppText.muted(12))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: rhythm[w],
                    minHeight: 7,
                    backgroundColor: AppColors.panel2,
                    color: AppColors.dawn,
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text('${(rhythm[w]! * 100).round()}%',
                    textAlign: TextAlign.end, style: AppText.muted(12)),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.r, required this.awrad});
  final InsightsReport r;
  final List<Wird> awrad;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notes = <(IconData, String)>[];
    if (r.hasEnoughData && r.rhythm.isNotEmpty) {
      final sorted = r.rhythm.entries.toList()
        ..sort((a, b) {
          final c = b.value.compareTo(a.value);
          return c != 0 ? c : a.key.index.compareTo(b.key.index); // earlier in the day wins ties
        });
      final best = sorted.first, worst = sorted.last;
      if (best.value > 0) {
        notes.add((Icons.wb_twilight_rounded, l.noteBestWindow(windowLabel(l, best.key), (best.value * 100).round())));
      }
      if (sorted.length > 1 && worst.value < 0.5 && best.value - worst.value >= 0.25) {
        notes.add((Icons.swap_vert_rounded, l.noteWeakWindow(windowLabel(l, worst.key))));
      }
    }
    if (r.weakWeekday case final d?) {
      notes.add((Icons.calendar_today_rounded, l.noteWeakDay(_weekdays[d - 1])));
    }
    if (r.ramadan case final ram?) {
      final kept = awrad.where((w) => w.id == ram.keptWirdId).map((w) => w.title).firstOrNull ?? '';
      notes.add((Icons.nightlight_round, l.noteRamadan((ram.carried * 100).round(), kept)));
    }
    if (r.bestStreak >= 3) {
      notes.add((Icons.local_fire_department_rounded, l.noteBestStreak(r.bestStreak)));
    }
    return Panel(
      title: l.notesTitle,
      child: notes.isEmpty
          ? Text(l.noNotesYet, style: AppText.muted(13))
          : Column(children: [
              for (final (icon, text) in notes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.dawn.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 16, color: AppColors.dawn),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(text, style: AppText.body(13))),
                  ]),
                ),
            ]),
    );
  }
}
