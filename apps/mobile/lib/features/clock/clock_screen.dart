import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/alarms/clock.dart';
import '../../domain/alarms/interval_timer.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';
import '../alarms/alarm_providers.dart';
import '../alarms/alarm_sheet.dart';
import '../alarms/full_screen_warning.dart';

/// "1:05" or "12:00:30"; tenths for the stopwatch.
String _clock(Duration d, {bool hundredths = false}) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  final base = h > 0
      ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
      : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  return hundredths ? '$base.${(d.inMilliseconds % 1000 ~/ 10).toString().padLeft(2, '0')}' : base;
}

/// Alarms at any time, a stopwatch and an interval timer.
class ClockScreen extends StatelessWidget {
  const ClockScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.clockTools),
          bottom: TabBar(tabs: [Tab(text: l.tabAlarms), Tab(text: l.tabStopwatch), Tab(text: l.tabIntervals)]),
        ),
        body: const TabBarView(children: [_AlarmsTab(), _StopwatchTab(), _IntervalTab()]),
      ),
    );
  }
}

// ── Alarms ────────────────────────────────────────────────────────────────

class _AlarmsTab extends ConsumerWidget {
  const _AlarmsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final alarms = ref.watch(clockAlarmsProvider);
    final now = ref.watch(clockProvider)();
    final sorted = [...alarms]..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showClockAlarmEditor(context),
        icon: const Icon(Icons.add_alarm_rounded),
        label: Text(l.newAlarm),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          const FullScreenWarning(),
          if (sorted.isEmpty) Panel(child: Text(l.noClockAlarms, style: AppText.muted(13.5))),
          for (final a in sorted) ...[_AlarmCard(alarm: a, now: now), const SizedBox(height: 10)],
        ],
      ),
    );
  }
}

String _repeatLabel(AppLocalizations l, ClockAlarm a) {
  if (!a.repeats) return l.alarmOnce;
  if (a.weekdays.isEmpty || a.weekdays.length == 7) return l.everyDay;
  final names = l.weekdaysFromSaturday.split('|');
  // Saturday first, as the week is read here.
  final order = [6, 7, 1, 2, 3, 4, 5];
  return [for (final d in order) if (a.weekdays.contains(d)) names[(d + 1) % 7]].join('، ');
}

String _nextLabel(AppLocalizations l, ClockAlarm a, DateTime now) {
  final at = nextRing(a, now);
  if (at == null) return l.alarmOffLabel;
  final days = LocalDate.fromDateTime(at).daysSince(LocalDate.fromDateTime(now));
  final when = days == 0
      ? l.ringsToday
      : days == 1
          ? l.ringsTomorrow
          : l.weekdaysFromSaturday.split('|')[(at.weekday + 1) % 7];
  return l.ringsAt('$when ${clockTime(at.hour, at.minute)}');
}

class _AlarmCard extends ConsumerWidget {
  const _AlarmCard({required this.alarm, required this.now});
  final ClockAlarm alarm;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final a = alarm;
    final live = nextRing(a, now) != null;
    return Material(
      color: AppColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showClockAlarmEditor(context, alarm: a),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(clockTime(a.hour, a.minute),
                    textDirection: TextDirection.ltr,
                    style: AppText.display(34, w: FontWeight.w700, color: live ? AppColors.text : AppColors.muted)),
                Text([if (a.label.isNotEmpty) a.label, _repeatLabel(l, a)].join(' · '), style: AppText.body(13.5)),
                Row(children: [
                  Icon(alarmIcon(a.style), size: 15, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(_nextLabel(l, a, now), style: AppText.muted(12.5)),
                ]),
              ]),
            ),
            Switch(
              value: a.enabled && live,
              onChanged: (on) async {
                // A one-time alarm whose day has passed is set again for its next time.
                final next = on && !a.repeats && !live ? a.copyWith(once: nextOnceDate(a.hour, a.minute, now)) : a;
                if (on && !await ref.read(alarmSchedulerProvider).requestPermissions(a.style)) return;
                await ref.read(clockAlarmsProvider.notifier).save(next.copyWith(enabled: on));
              },
            ),
          ]),
        ),
      ),
    );
  }
}

/// Opens the editor for [alarm], or for a new one.
Future<void> showClockAlarmEditor(BuildContext context, {ClockAlarm? alarm}) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _AlarmEditor(alarm: alarm),
    );

class _AlarmEditor extends ConsumerStatefulWidget {
  const _AlarmEditor({this.alarm});
  final ClockAlarm? alarm;

  @override
  ConsumerState<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends ConsumerState<_AlarmEditor> {
  late var _time = TimeOfDay(hour: widget.alarm?.hour ?? 5, minute: widget.alarm?.minute ?? 0);
  late final _label = TextEditingController(text: widget.alarm?.label ?? '');
  late var _repeats = widget.alarm?.repeats ?? false;
  late final _days = {...?widget.alarm?.weekdays};
  late var _style = widget.alarm?.style ?? AlarmStyle.call;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await ref.read(alarmSchedulerProvider).requestPermissions(_style)) {
      messenger.showSnackBar(SnackBar(content: Text(l.alarmDenied)));
      return;
    }
    final now = ref.read(clockProvider)();
    final a = ClockAlarm(
      id: widget.alarm?.id ?? const Uuid().v4(),
      hour: _time.hour,
      minute: _time.minute,
      label: _label.text.trim(),
      weekdays: _repeats && _days.length < 7 ? _days : const {},
      once: _repeats ? null : nextOnceDate(_time.hour, _time.minute, now),
      style: _style,
    );
    await ref.read(clockAlarmsProvider.notifier).save(a);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = l.weekdaysFromSaturday.split('|');
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.alarm == null ? l.newAlarm : l.editAlarm, style: AppText.display(19)),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: _time);
                  if (t != null) setState(() => _time = t);
                },
                child: Text(clockTime(_time.hour, _time.minute),
                    textDirection: TextDirection.ltr,
                    style: AppText.display(56, w: FontWeight.w700, color: AppColors.dawn)),
              ),
            ),
            TextField(controller: _label, decoration: InputDecoration(labelText: l.alarmLabel)),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l.alarmOnce)),
                ButtonSegment(value: true, label: Text(l.alarmRepeats)),
              ],
              selected: {_repeats},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _repeats = s.single),
            ),
            if (_repeats) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
                for (final d in const [6, 7, 1, 2, 3, 4, 5])
                  FilterChip(
                    label: Text(names[(d + 1) % 7]),
                    selected: _days.contains(d),
                    onSelected: (on) => setState(() => on ? _days.add(d) : _days.remove(d)),
                  ),
              ]),
              const SizedBox(height: 4),
              Text(_days.isEmpty || _days.length == 7 ? l.everyDay : '', textAlign: TextAlign.center, style: AppText.muted(12)),
            ],
            const SizedBox(height: 10),
            SegmentedButton<AlarmStyle>(
              segments: [
                ButtonSegment(value: AlarmStyle.notification, icon: Icon(alarmIcon(AlarmStyle.notification)), label: Text(l.alarmNotification)),
                ButtonSegment(value: AlarmStyle.call, icon: Icon(alarmIcon(AlarmStyle.call)), label: Text(l.alarmCall)),
              ],
              selected: {_style},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _style = s.single),
            ),
            const SizedBox(height: 18),
            FilledButton(onPressed: _save, child: Text(l.save)),
            if (widget.alarm != null)
              TextButton.icon(
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l.deleteAlarm),
                style: TextButton.styleFrom(foregroundColor: AppColors.rose),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await ref.read(clockAlarmsProvider.notifier).remove(widget.alarm!.id);
                  nav.pop();
                },
              ),
          ]),
        ),
      ),
    );
  }
}

// ── Stopwatch ─────────────────────────────────────────────────────────────

/// A stopwatch that keeps running while the user leaves the screen.
class StopwatchState {
  const StopwatchState({this.startedAt, this.banked = Duration.zero, this.laps = const []});

  /// When the current run began, or null while stopped.
  final DateTime? startedAt;

  /// Time from earlier runs.
  final Duration banked;
  final List<Duration> laps;

  bool get running => startedAt != null;
  Duration elapsed(DateTime now) => banked + (startedAt == null ? Duration.zero : now.difference(startedAt!));
}

class StopwatchNotifier extends Notifier<StopwatchState> {
  @override
  StopwatchState build() => const StopwatchState();

  DateTime get _now => ref.read(clockProvider)();

  void start() => state = StopwatchState(startedAt: _now, banked: state.banked, laps: state.laps);
  void pause() => state = StopwatchState(banked: state.elapsed(_now), laps: state.laps);
  void lap() => state = StopwatchState(startedAt: state.startedAt, banked: state.banked, laps: [state.elapsed(_now), ...state.laps]);
  void reset() => state = const StopwatchState();
}

final stopwatchProvider = NotifierProvider<StopwatchNotifier, StopwatchState>(StopwatchNotifier.new);

/// Redraws its child often while [active], for running clocks.
class _Ticking extends StatefulWidget {
  const _Ticking({required this.active, required this.builder});
  final bool active;
  final WidgetBuilder builder;

  @override
  State<_Ticking> createState() => _TickingState();
}

class _TickingState extends State<_Ticking> {
  Timer? _timer;

  void _sync() {
    _timer?.cancel();
    _timer = widget.active ? Timer.periodic(const Duration(milliseconds: 50), (_) => setState(() {})) : null;
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Ticking old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

class _StopwatchTab extends ConsumerWidget {
  const _StopwatchTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sw = ref.watch(stopwatchProvider);
    final n = ref.read(stopwatchProvider.notifier);
    final clock = ref.watch(clockProvider);
    return _Ticking(
      active: sw.running,
      builder: (context) {
        final elapsed = sw.elapsed(clock());
        return Column(children: [
          const SizedBox(height: 40),
          Text(_clock(elapsed, hundredths: true),
              textDirection: TextDirection.ltr,
              style: AppText.display(60, w: FontWeight.w700).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton(
              onPressed: sw.running ? n.lap : (elapsed > Duration.zero || sw.laps.isNotEmpty ? n.reset : null),
              child: Text(sw.running ? l.swLap : l.swReset),
            ),
            const SizedBox(width: 16),
            FilledButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                sw.running ? n.pause() : n.start();
              },
              child: Text(sw.running ? l.swPause : elapsed > Duration.zero ? l.swResume : l.swStart),
            ),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 24), children: [
              for (final (i, lap) in sw.laps.indexed)
                ListTile(
                  dense: true,
                  title: Text(l.swLapN(sw.laps.length - i)),
                  trailing: Text(
                    '+${_clock(lap - (i + 1 < sw.laps.length ? sw.laps[i + 1] : Duration.zero), hundredths: true)}   ${_clock(lap, hundredths: true)}',
                    textDirection: TextDirection.ltr,
                    style: AppText.body(14).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
            ]),
          ),
        ]);
      },
    );
  }
}

// ── Interval timer ────────────────────────────────────────────────────────

/// A running interval timer. It lives above the screen, so it keeps going
/// when the user leaves; its cues sound with the screen off.
class IntervalRun {
  const IntervalRun({required this.plan, this.startedAt, this.banked = Duration.zero});
  final IntervalPlan plan;
  final DateTime? startedAt;
  final Duration banked;

  bool get running => startedAt != null;
  Duration elapsed(DateTime now) => banked + (startedAt == null ? Duration.zero : now.difference(startedAt!));
}

class IntervalNotifier extends Notifier<IntervalRun?> {
  @override
  IntervalRun? build() => null;

  static const _kPlan = 'timer.plan';

  /// The last plan used, or a minute of work and ten seconds of rest, five times.
  IntervalPlan get savedPlan {
    final parts = (ref.read(sharedPreferencesProvider).getString(_kPlan) ?? '').split(':').map(int.tryParse).toList();
    if (parts.length == 3 && parts.every((p) => p != null)) {
      return IntervalPlan(work: Duration(seconds: parts[0]!), rest: Duration(seconds: parts[1]!), rounds: parts[2]!);
    }
    return const IntervalPlan(work: Duration(minutes: 1), rest: Duration(seconds: 10), rounds: 5);
  }

  DateTime get _now => ref.read(clockProvider)();

  Future<void> start(IntervalPlan plan, AppLocalizations l) async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kPlan, '${plan.work.inSeconds}:${plan.rest.inSeconds}:${plan.rounds}');
    state = IntervalRun(plan: plan, startedAt: _now);
    await _cue(l);
  }

  Future<void> pause() async {
    final r = state;
    if (r == null || !r.running) return;
    state = IntervalRun(plan: r.plan, banked: r.elapsed(_now));
    await ref.read(alarmSchedulerProvider).cancelCues();
  }

  Future<void> resume(AppLocalizations l) async {
    final r = state;
    if (r == null || r.running) return;
    state = IntervalRun(plan: r.plan, startedAt: _now, banked: r.banked);
    await _cue(l);
  }

  Future<void> stop() async {
    state = null;
    await ref.read(alarmSchedulerProvider).cancelCues();
  }

  /// Schedules a sound for every change still ahead.
  Future<void> _cue(AppLocalizations l) async {
    final r = state!;
    final now = _now;
    final done = r.elapsed(now);
    final start = now.subtract(done);
    await ref.read(alarmSchedulerProvider).scheduleCues([
      for (final c in r.plan.changes())
        if (c.at > done)
          switch (c.phase) {
            IntervalPhase.rest => (at: start.add(c.at), title: l.ivCueRest, body: l.ivCueRestBody(_clock(r.plan.rest), c.round + 1)),
            IntervalPhase.work => (at: start.add(c.at), title: l.ivCueWork(c.round), body: l.ivCueWorkBody(_clock(r.plan.work))),
            IntervalPhase.done => (at: start.add(c.at), title: l.ivDone, body: l.ivCueDoneBody(r.plan.rounds)),
          },
    ]);
  }
}

final intervalProvider = NotifierProvider<IntervalNotifier, IntervalRun?>(IntervalNotifier.new);

class _IntervalTab extends ConsumerStatefulWidget {
  const _IntervalTab();

  @override
  ConsumerState<_IntervalTab> createState() => _IntervalTabState();
}

class _IntervalTabState extends ConsumerState<_IntervalTab> {
  late IntervalPlan _plan = ref.read(intervalProvider.notifier).savedPlan;
  IntervalPhase? _lastPhase;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final run = ref.watch(intervalProvider);
    return run == null ? _setup(l) : _running(l, run);
  }

  Widget _stepper(String label, String value, VoidCallback? less, VoidCallback? more) => Panel(
        child: Row(children: [
          Expanded(child: Text(label, style: AppText.display(16))),
          IconButton.filledTonal(tooltip: l10n.less, onPressed: less, icon: const Icon(Icons.remove_rounded)),
          SizedBox(
            width: 84,
            child: Text(value,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: AppText.display(22, w: FontWeight.w700, color: AppColors.dawn)),
          ),
          IconButton.filledTonal(tooltip: l10n.more, onPressed: more, icon: const Icon(Icons.add_rounded)),
        ]),
      );

  AppLocalizations get l10n => AppLocalizations.of(context);

  Widget _setup(AppLocalizations l) {
    final p = _plan;
    IntervalPlan withWork(int s) => IntervalPlan(work: Duration(seconds: s), rest: p.rest, rounds: p.rounds);
    IntervalPlan withRest(int s) => IntervalPlan(work: p.work, rest: Duration(seconds: s), rounds: p.rounds);
    IntervalPlan withRounds(int r) => IntervalPlan(work: p.work, rest: p.rest, rounds: r);
    // Small steps for short spans, larger ones past a minute.
    int step(Duration d) => d.inSeconds >= 60 ? 15 : 5;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      _stepper(
        l.ivWork,
        _clock(p.work),
        p.work.inSeconds > 5 ? () => setState(() => _plan = withWork(p.work.inSeconds - step(p.work - const Duration(seconds: 1)))) : null,
        p.work.inSeconds < 3600 ? () => setState(() => _plan = withWork(p.work.inSeconds + step(p.work))) : null,
      ),
      const SizedBox(height: 10),
      _stepper(
        l.ivRest,
        _clock(p.rest),
        p.rest.inSeconds > 0 ? () => setState(() => _plan = withRest(p.rest.inSeconds - step(p.rest - const Duration(seconds: 1)))) : null,
        p.rest.inSeconds < 1800 ? () => setState(() => _plan = withRest(p.rest.inSeconds + step(p.rest))) : null,
      ),
      const SizedBox(height: 10),
      _stepper(
        l.ivRounds,
        '${p.rounds}',
        p.rounds > 1 ? () => setState(() => _plan = withRounds(p.rounds - 1)) : null,
        p.rounds < 99 ? () => setState(() => _plan = withRounds(p.rounds + 1)) : null,
      ),
      const SizedBox(height: 14),
      Text(l.ivTotal(_clock(p.total)), textAlign: TextAlign.center, style: AppText.muted(13.5)),
      const SizedBox(height: 14),
      FilledButton.icon(
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(l.swStart),
        onPressed: () async {
          await ref.read(alarmSchedulerProvider).requestPermissions(AlarmStyle.notification);
          _lastPhase = IntervalPhase.work;
          await ref.read(intervalProvider.notifier).start(_plan, l);
        },
      ),
      const SizedBox(height: 8),
      Text(l.ivScreenOffHint, textAlign: TextAlign.center, style: AppText.muted(12)),
    ]);
  }

  Widget _running(AppLocalizations l, IntervalRun run) {
    final clock = ref.watch(clockProvider);
    final n = ref.read(intervalProvider.notifier);
    return _Ticking(
      active: run.running,
      builder: (context) {
        final now = run.plan.at(run.elapsed(clock()));
        if (now.phase != _lastPhase) {
          _lastPhase = now.phase;
          HapticFeedback.heavyImpact();
          if (now.phase == IntervalPhase.done) {
            // Leave the finished state on screen; the cues are already spent.
            WidgetsBinding.instance.addPostFrameCallback((_) => n.pause());
          }
        }
        final colour = switch (now.phase) {
          IntervalPhase.work => AppColors.dawn,
          IntervalPhase.rest => AppColors.sage,
          IntervalPhase.done => AppColors.muted,
        };
        final span = now.phase == IntervalPhase.rest ? run.plan.rest : run.plan.work;
        final progress = now.phase == IntervalPhase.done || span == Duration.zero
            ? 1.0
            : 1 - now.left.inMilliseconds / span.inMilliseconds;
        return Column(children: [
          const SizedBox(height: 24),
          Text(
            switch (now.phase) {
              IntervalPhase.work => l.ivPhaseWork,
              IntervalPhase.rest => l.ivPhaseRest,
              IntervalPhase.done => l.ivDone,
            },
            style: AppText.display(30, w: FontWeight.w700, color: colour),
          ),
          Text(l.ivRoundOf(now.round, run.plan.rounds), style: AppText.muted(14)),
          const SizedBox(height: 16),
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: math.max(0, math.min(1, progress)),
                  strokeWidth: 10,
                  color: colour,
                  backgroundColor: AppColors.panel2,
                ),
              ),
              Text(_clock(now.left + const Duration(milliseconds: 999)),
                  textDirection: TextDirection.ltr,
                  style: AppText.display(56, w: FontWeight.w700).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton(
              onPressed: () {
                _lastPhase = null;
                n.stop();
              },
              child: Text(l.ivStop),
            ),
            if (now.phase != IntervalPhase.done) ...[
              const SizedBox(width: 16),
              FilledButton(
                onPressed: () => run.running ? n.pause() : n.resume(l),
                child: Text(run.running ? l.swPause : l.swResume),
              ),
            ],
          ]),
        ]);
      },
    );
  }
}
