import 'dart:math' as math;

import 'package:hijri/hijri_calendar.dart';

import '../awrad/wird.dart';
import '../adhkar/tasbih.dart';
import '../consistency/consistency.dart';
import '../events/act_event.dart';
import '../prayer/prayer_times.dart';
import '../shared/local_date.dart';

/// The parts of a worship day, from Fajr to the night prayer.
enum DayWindow { afterFajr, duha, afterDhuhr, afterAsr, afterMaghrib, afterIsha, suhoor }

/// Which part of the day a wird is anchored in.
DayWindow windowOf(PrayerAnchor a) => switch (a.prayer) {
      PrayerName.fajr => a.offsetMinutes < 0 ? DayWindow.suhoor : DayWindow.afterFajr,
      PrayerName.sunrise => DayWindow.duha,
      PrayerName.dhuhr => DayWindow.afterDhuhr,
      PrayerName.asr => DayWindow.afterAsr,
      PrayerName.maghrib => DayWindow.afterMaghrib,
      PrayerName.isha => DayWindow.afterIsha,
      PrayerName.nextFajr => DayWindow.suhoor,
    };

/// Everything the "My trace" screen shows, computed from the event log.
class InsightsReport {
  const InsightsReport({
    required this.today,
    required this.daysTracked,
    required this.consistency,
    required this.previousScore,
    required this.year,
    required this.rhythm,
    required this.weakWeekday,
    required this.lapses,
    required this.bestStreak,
    required this.ramadan,
  });

  final LocalDate today;

  /// Days since the first recorded event, including today.
  final int daysTracked;
  final ConsistencyReport consistency;

  /// The score 30 days ago, to show the trend. Null without enough history.
  final int? previousScore;

  /// Activity level 0–4 for each day of the last 52 weeks, oldest first.
  final List<(LocalDate, int)> year;

  /// Share of planned awrad kept in each part of the day, last 30 days.
  final Map<DayWindow, double> rhythm;

  /// The weekday (1 = Monday … 7 = Sunday) clearly weaker than the rest.
  final int? weakWeekday;
  final List<Lapse> lapses;
  final int bestStreak;
  final RamadanCarryOver? ramadan;

  /// The most recent lapse, if it is still going on.
  Lapse? get ongoingLapse {
    if (lapses.isEmpty) return null;
    final last = lapses.last;
    return last.end == today.addDays(-1) ? last : null;
  }

  /// The most recent finished lapse within the last 60 days.
  Lapse? get recoveredLapse {
    for (final l in lapses.reversed) {
      if (l == ongoingLapse) continue;
      return today.daysSince(l.end) <= 60 ? l : null;
    }
    return null;
  }

  bool get hasEnoughData => daysTracked >= 7;
}

/// How much of Ramadan's devotion stayed afterwards.
class RamadanCarryOver {
  const RamadanCarryOver({required this.ramadanRate, required this.afterRate, required this.keptWirdId});
  final double ramadanRate;
  final double afterRate;

  /// The wird kept most faithfully after Ramadan.
  final String? keptWirdId;

  /// Share of Ramadan's level that remained, 0–1.
  double get carried => ramadanRate == 0 ? 0 : math.min(1, afterRate / ramadanRate);
}

class InsightsModel {
  const InsightsModel({this.consistency = const ConsistencyModel()});
  final ConsistencyModel consistency;

  InsightsReport build({
    required List<ActEvent> events,
    required List<Wird> awrad,
    required LocalDate today,
  }) {
    final done = completedByDay(events);
    final active = {for (final w in awrad) w.id};
    final planned = math.max(1, awrad.length);
    final pageDays = <LocalDate>{
      for (final e in events)
        if (e.payload is PageReviewed || e.payload is PageMemorized || e.payload is DhikrSessionCompleted) e.localDate,
    };

    // A day with only memorization work or dhikr still counts as kept.
    final history = <LocalDate, DayActivity>{};
    for (final d in {...done.keys, ...pageDays}) {
      final n = (done[d] ?? const <String>{}).where(active.contains).length;
      history[d] = DayActivity(date: d, done: math.max(n, pageDays.contains(d) ? 1 : 0), planned: planned);
    }

    final first = events.isEmpty
        ? today
        : events.map((e) => e.localDate).reduce((a, b) => a.isBefore(b) ? a : b);
    final report = consistency.evaluate(
        history: history, today: today, plannedPerDay: planned, firstDay: first);
    final previous = today.daysSince(first) >= 37
        ? consistency
            .evaluate(history: history, today: today.addDays(-30), plannedPerDay: planned, firstDay: first)
            .score
        : null;

    // 52 weeks, each starting on Saturday, the last one containing today.
    final yearStart = today.addDays(-((today.weekday + 1) % 7) - 7 * 51);
    final year = <(LocalDate, int)>[];
    for (var d = yearStart; !d.isAfter(today); d = d.addDays(1)) {
      year.add((d, _level(history[d])));
    }

    return InsightsReport(
      today: today,
      daysTracked: today.daysSince(first) + 1,
      consistency: report,
      previousScore: previous,
      year: year,
      rhythm: _rhythm(done, awrad, today, first),
      weakWeekday: _weakWeekday(history, today, first),
      lapses: consistency.findLapses(history: history, from: first, to: today.addDays(-1)),
      bestStreak: _bestStreak(history, first, today),
      ramadan: _ramadan(done, awrad, today, first),
    );
  }

  static int _level(DayActivity? a) {
    if (a == null || !a.kept) return 0;
    final c = a.completion;
    return c < 0.35 ? 1 : c < 0.6 ? 2 : c < 0.9 ? 3 : 4;
  }

  /// Kept rate per part of the day over the last 30 days (or since start).
  static Map<DayWindow, double> _rhythm(
      Map<LocalDate, Set<String>> done, List<Wird> awrad, LocalDate today, LocalDate first) {
    final from = _later(first, today.addDays(-29));
    final days = today.daysSince(from) + 1;
    final byWindow = <DayWindow, List<Wird>>{};
    for (final w in awrad) {
      byWindow.putIfAbsent(windowOf(w.anchor), () => []).add(w);
    }
    return {
      for (final MapEntry(key: window, value: ws) in byWindow.entries)
        window: () {
          var kept = 0;
          for (var d = from; !d.isAfter(today); d = d.addDays(1)) {
            final set = done[d] ?? const <String>{};
            kept += ws.where((w) => set.contains(w.id)).length;
          }
          return kept / (ws.length * days);
        }(),
    };
  }

  /// A weekday at least 20 points below the average of the others, over the
  /// last 8 weeks. Needs 4 weeks of history to avoid noise.
  static int? _weakWeekday(Map<LocalDate, DayActivity> h, LocalDate today, LocalDate first) {
    final from = _later(first, today.addDays(-56));
    if (today.daysSince(from) < 28) return null;
    final sum = List.filled(8, 0.0), n = List.filled(8, 0);
    for (var d = from; d.isBefore(today); d = d.addDays(1)) {
      sum[d.weekday] += h[d]?.completion ?? 0;
      n[d.weekday]++;
    }
    final rate = [for (var w = 1; w <= 7; w++) n[w] == 0 ? 0.0 : sum[w] / n[w]];
    var weakest = 0;
    for (var i = 1; i < 7; i++) {
      if (rate[i] < rate[weakest]) weakest = i;
    }
    final others = [for (var i = 0; i < 7; i++) if (i != weakest) rate[i]];
    final avg = others.reduce((a, b) => a + b) / others.length;
    return avg - rate[weakest] >= 0.2 ? weakest + 1 : null;
  }

  static int _bestStreak(Map<LocalDate, DayActivity> h, LocalDate first, LocalDate today) {
    var best = 0, run = 0;
    for (var d = first; !d.isAfter(today); d = d.addDays(1)) {
      run = (h[d]?.kept ?? false) ? run + 1 : 0;
      best = math.max(best, run);
    }
    return best;
  }

  /// Compares the last Ramadan in the history with the days after it.
  static RamadanCarryOver? _ramadan(
      Map<LocalDate, Set<String>> done, List<Wird> awrad, LocalDate today, LocalDate first) {
    var ramadan = <LocalDate>[], after = <LocalDate>[];
    var wasRamadan = false;
    for (var d = first; d.isBefore(today); d = d.addDays(1)) {
      final isRamadan = HijriCalendar.fromDate(DateTime(d.year, d.month, d.day)).hMonth == 9;
      if (isRamadan && !wasRamadan) {
        // A newer Ramadan restarts the comparison.
        ramadan = [];
        after = [];
      }
      (isRamadan ? ramadan : after).add(d);
      wasRamadan = isRamadan;
    }
    if (ramadan.isEmpty) return null;
    if (ramadan.length < 10 || after.length < 14) return null;
    double rate(List<LocalDate> days, [String? id]) {
      var kept = 0;
      for (final d in days) {
        final set = done[d] ?? const <String>{};
        kept += id == null ? awrad.where((w) => set.contains(w.id)).length : (set.contains(id) ? 1 : 0);
      }
      return kept / (days.length * (id == null ? math.max(1, awrad.length) : 1));
    }

    String? keptId;
    var bestRate = 0.0;
    for (final w in awrad) {
      final r = rate(after, w.id);
      if (r > bestRate) {
        bestRate = r;
        keptId = w.id;
      }
    }
    return RamadanCarryOver(ramadanRate: rate(ramadan), afterRate: rate(after), keptWirdId: keptId);
  }

  static LocalDate _later(LocalDate a, LocalDate b) => a.isAfter(b) ? a : b;
}

/// The week ending today, as reviewed on Friday.
class WeekReview {
  const WeekReview({
    required this.from,
    required this.to,
    required this.awradDone,
    required this.awradPlanned,
    required this.pagesMemorized,
    required this.pagesReviewed,
    this.tasbih = 0,
    required this.mostMissedWirdId,
    required this.mostMissedCount,
    required this.lastIntention,
  });

  final LocalDate from;
  final LocalDate to;
  final int awradDone;
  final int awradPlanned;
  final int pagesMemorized;
  final int pagesReviewed;

  /// Tasbih said in the week, from the misbaha.
  final int tasbih;
  final String? mostMissedWirdId;
  final int mostMissedCount;

  /// The most recent intention set before today, to look back on.
  final String? lastIntention;

  static WeekReview build({
    required List<ActEvent> events,
    required List<Wird> awrad,
    required LocalDate today,
  }) {
    final from = today.addDays(-6);
    bool inWeek(LocalDate d) => !d.isBefore(from) && !d.isAfter(today);
    final done = completedByDay(events);
    var doneCount = 0;
    final missed = {for (final w in awrad) w.id: 0};
    for (var d = from; !d.isAfter(today); d = d.addDays(1)) {
      final set = done[d] ?? const <String>{};
      for (final w in awrad) {
        if (set.contains(w.id)) {
          doneCount++;
        } else {
          missed[w.id] = missed[w.id]! + 1;
        }
      }
    }
    String? worst;
    var worstCount = 0;
    for (final MapEntry(:key, :value) in missed.entries) {
      if (value > worstCount) {
        worst = key;
        worstCount = value;
      }
    }
    String? intention;
    for (final e in [...events]..sort((a, b) => a.recordedAt.compareTo(b.recordedAt))) {
      if (e.payload case IntentionSet(:final text) when e.localDate.isBefore(today)) {
        intention = text;
      }
    }
    return WeekReview(
      from: from,
      to: today,
      awradDone: doneCount,
      awradPlanned: awrad.length * 7,
      pagesMemorized: events.where((e) => e.payload is PageMemorized && inWeek(e.localDate)).length,
      pagesReviewed: events.where((e) => e.payload is PageReviewed && inWeek(e.localDate)).length,
      tasbih: [for (var d = from; !d.isAfter(today); d = d.addDays(1)) tasbihOn(events, d)].fold(0, (a, b) => a + b),
      mostMissedWirdId: worst,
      mostMissedCount: worstCount,
      lastIntention: intention,
    );
  }
}
