import 'dart:math' as math;

import '../shared/local_date.dart';

/// One worship day as the consistency model sees it.
class DayActivity {
  const DayActivity({required this.date, required this.done, required this.planned});
  final LocalDate date;

  /// Awrad completed that day.
  final int done;

  /// Awrad the user had committed to that day.
  final int planned;

  /// A day is kept when at least one wird was done. A small wird kept daily
  /// is the habit the app rewards.
  bool get kept => done > 0;

  double get completion => planned == 0 ? 0 : math.min(1, done / planned);
}

/// A run of unkept days that followed a kept period: a lapse (فتور).
class Lapse {
  const Lapse({required this.start, required this.end});
  final LocalDate start;
  final LocalDate end;
  int get days => end.daysSince(start) + 1;
}

class ConsistencyReport {
  const ConsistencyReport({
    required this.score,
    required this.streak,
    required this.keptDays,
    required this.windowDays,
    required this.lapses,
  });

  /// 0–100. Weighted toward recent days.
  final int score;

  /// Consecutive kept days ending today (or yesterday, if today is still open).
  final int streak;
  final int keptDays;
  final int windowDays;
  final List<Lapse> lapses;
}

/// Scores how regularly the user keeps their awrad.
///
/// `score = 100 × (0.7 × keptRatio + 0.3 × completionRatio)`, where both
/// ratios weight each day by `0.5^(age / halfLife)`. Keeping *some* wird
/// every day matters more than completing all of them occasionally.
class ConsistencyModel {
  const ConsistencyModel({
    this.windowDays = 30,
    this.halfLifeDays = 10,
    this.keptWeight = 0.7,
    this.minLapseDays = 3,
    this.minKeptBeforeLapse = 7,
  });

  final int windowDays;
  final double halfLifeDays;
  final double keptWeight;
  final int minLapseDays;
  final int minKeptBeforeLapse;

  /// [history] maps worship days to activity; missing days count as unkept
  /// with the [plannedPerDay] default. [today] is still in progress, so it only
  /// counts in the user's favour.
  ConsistencyReport evaluate({
    required Map<LocalDate, DayActivity> history,
    required LocalDate today,
    required int plannedPerDay,
    LocalDate? firstDay,
  }) {
    DayActivity at(LocalDate d) =>
        history[d] ?? DayActivity(date: d, done: 0, planned: plannedPerDay);

    // Days before the user started are not held against them.
    final start = firstDay ?? today.addDays(-(windowDays - 1));
    var wSum = 0.0, keptSum = 0.0, compSum = 0.0;
    var kept = 0, counted = 0;
    for (var age = 0; age < windowDays; age++) {
      final d = today.addDays(-age);
      if (d.isBefore(start)) break;
      final a = at(d);
      if (age == 0 && !a.kept) continue; // today is not over yet
      final w = math.pow(0.5, age / halfLifeDays).toDouble();
      wSum += w;
      keptSum += w * (a.kept ? 1 : 0);
      compSum += w * a.completion;
      counted++;
      if (a.kept) kept++;
    }
    final score = wSum == 0
        ? 0
        : (100 * (keptWeight * keptSum / wSum + (1 - keptWeight) * compSum / wSum)).round();

    var streak = 0;
    var d = at(today).kept ? today : today.addDays(-1);
    while (!d.isBefore(start) && at(d).kept) {
      streak++;
      d = d.addDays(-1);
    }

    return ConsistencyReport(
      score: score,
      streak: streak,
      keptDays: kept,
      windowDays: counted,
      lapses: findLapses(history: history, from: start, to: today.addDays(-1)),
    );
  }

  /// Lapses between [from] and [to] inclusive, oldest first.
  ///
  /// A gap counts as a lapse when it lasts [minLapseDays] or more and the
  /// two weeks before it had at least [minKeptBeforeLapse] kept days, so a
  /// regular weekly rest day does not hide a real lapse.
  List<Lapse> findLapses({
    required Map<LocalDate, DayActivity> history,
    required LocalDate from,
    required LocalDate to,
  }) {
    bool kept(LocalDate d) => history[d]?.kept ?? false;
    final out = <Lapse>[];
    LocalDate? gapStart;
    var keptBeforeGap = 0;
    for (var d = from; !d.isAfter(to); d = d.addDays(1)) {
      if (kept(d)) {
        if (gapStart != null) {
          final gapDays = d.daysSince(gapStart);
          if (gapDays >= minLapseDays && keptBeforeGap >= minKeptBeforeLapse) {
            out.add(Lapse(start: gapStart, end: d.addDays(-1)));
          }
          gapStart = null;
        }
      } else if (gapStart == null) {
        gapStart = d;
        keptBeforeGap = 0;
        for (var b = d.addDays(-14); b.isBefore(d); b = b.addDays(1)) {
          if (!b.isBefore(from) && kept(b)) keptBeforeGap++;
        }
      }
    }
    // A gap still open at the end is an ongoing lapse.
    if (gapStart != null &&
        to.daysSince(gapStart) + 1 >= minLapseDays &&
        keptBeforeGap >= minKeptBeforeLapse) {
      out.add(Lapse(start: gapStart, end: to));
    }
    return out;
  }
}
