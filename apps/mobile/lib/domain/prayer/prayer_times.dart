import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../shared/local_date.dart';

/// The moments a worship day is organised around.
///
/// [nextFajr] is the following morning's Fajr, which ends the worship day.
enum PrayerName { fajr, sunrise, dhuhr, asr, maghrib, isha, nextFajr }

/// Calculation conventions the user can choose in settings.
enum CalcMethod {
  muslimWorldLeague,
  egyptian,
  karachi,
  ummAlQura,
  jordan,
  gulfRegion,
  kuwait,
  qatar,
  dubai,
  turkiye,
  moonsightingCommittee,
  northAmerica,
}

enum AsrMadhab { shafi, hanafi }

class PrayerSettings {
  const PrayerSettings({
    required this.latitude,
    required this.longitude,
    this.method = CalcMethod.muslimWorldLeague,
    this.madhab = AsrMadhab.shafi,
  });

  final double latitude;
  final double longitude;
  final CalcMethod method;
  final AsrMadhab madhab;

  PrayerSettings copyWith({
    double? latitude,
    double? longitude,
    CalcMethod? method,
    AsrMadhab? madhab,
  }) =>
      PrayerSettings(
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        method: method ?? this.method,
        madhab: madhab ?? this.madhab,
      );
}

/// Prayer times for one worship day, in the device's local time
/// (or shifted by an explicit UTC offset in tests).
class PrayerDay {
  const PrayerDay({required this.date, required this.times});

  /// The calendar date whose Fajr opens this worship day.
  final LocalDate date;
  final Map<PrayerName, DateTime> times;

  DateTime operator [](PrayerName p) => times[p]!;

  /// The obligatory prayer whose window contains [now], or null before Fajr.
  PrayerName? currentPrayer(DateTime now) {
    PrayerName? current;
    for (final p in const [
      PrayerName.fajr,
      PrayerName.dhuhr,
      PrayerName.asr,
      PrayerName.maghrib,
      PrayerName.isha,
    ]) {
      if (!now.isBefore(this[p])) current = p;
    }
    return current;
  }

  /// The next obligatory prayer after [now] (may be [PrayerName.nextFajr]).
  PrayerName nextPrayer(DateTime now) {
    for (final p in const [
      PrayerName.fajr,
      PrayerName.dhuhr,
      PrayerName.asr,
      PrayerName.maghrib,
      PrayerName.isha,
      PrayerName.nextFajr,
    ]) {
      if (now.isBefore(this[p])) return p;
    }
    return PrayerName.nextFajr;
  }
}

/// Computes prayer times on the device. Pure and deterministic.
class PrayerCalculator {
  const PrayerCalculator(this.settings);

  final PrayerSettings settings;

  /// Times for the worship day that starts at Fajr on [date].
  ///
  /// [utcOffset] fixes the zone for tests and previews; by default times are
  /// converted to the device's local zone.
  PrayerDay compute(LocalDate date, {Duration? utcOffset}) {
    final coords = adhan.Coordinates(settings.latitude, settings.longitude);
    final params = _params()
      ..madhab = settings.madhab == AsrMadhab.hanafi
          ? adhan.Madhab.hanafi
          : adhan.Madhab.shafi;
    final pt = adhan.PrayerTimes(
      coordinates: coords,
      date: DateTime(date.year, date.month, date.day),
      calculationParameters: params,
    );
    DateTime local(DateTime utc) {
      if (utcOffset == null) return utc.toLocal();
      final shifted = utc.toUtc().add(utcOffset);
      return DateTime(shifted.year, shifted.month, shifted.day, shifted.hour,
          shifted.minute, shifted.second);
    }

    return PrayerDay(date: date, times: {
      PrayerName.fajr: local(pt.fajr),
      PrayerName.sunrise: local(pt.sunrise),
      PrayerName.dhuhr: local(pt.dhuhr),
      PrayerName.asr: local(pt.asr),
      PrayerName.maghrib: local(pt.maghrib),
      PrayerName.isha: local(pt.isha),
      PrayerName.nextFajr: local(pt.fajrAfter),
    });
  }

  /// The worship day that [now] belongs to. The day runs from Fajr to the
  /// next Fajr, so night prayer at 3am still counts for the previous day.
  PrayerDay worshipDayAt(DateTime now, {Duration? utcOffset}) {
    final today = LocalDate.fromDateTime(now);
    final day = compute(today, utcOffset: utcOffset);
    if (now.isBefore(day[PrayerName.fajr])) {
      return compute(today.addDays(-1), utcOffset: utcOffset);
    }
    return day;
  }

  adhan.CalculationParameters _params() => switch (settings.method) {
        CalcMethod.muslimWorldLeague =>
          adhan.CalculationMethodParameters.muslimWorldLeague(),
        CalcMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
        CalcMethod.karachi => adhan.CalculationMethodParameters.karachi(),
        CalcMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
        CalcMethod.jordan => adhan.CalculationMethodParameters.jordan(),
        CalcMethod.gulfRegion => adhan.CalculationMethodParameters.gulfRegion(),
        CalcMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
        CalcMethod.qatar => adhan.CalculationMethodParameters.qatar(),
        CalcMethod.dubai => adhan.CalculationMethodParameters.dubai(),
        CalcMethod.turkiye => adhan.CalculationMethodParameters.turkiye(),
        CalcMethod.moonsightingCommittee =>
          adhan.CalculationMethodParameters.moonsightingCommittee(),
        CalcMethod.northAmerica =>
          adhan.CalculationMethodParameters.northAmerica(),
      };
}

/// A time expressed relative to a prayer: "after Asr", "60 min before Fajr".
class PrayerAnchor {
  const PrayerAnchor(this.prayer, [this.offsetMinutes = 0]);

  final PrayerName prayer;

  /// Minutes after the prayer (negative = before).
  final int offsetMinutes;

  DateTime resolve(PrayerDay day) =>
      day[prayer].add(Duration(minutes: offsetMinutes));

  Map<String, Object?> toJson() =>
      {'prayer': prayer.name, 'offset': offsetMinutes};

  factory PrayerAnchor.fromJson(Map<String, Object?> j) => PrayerAnchor(
        PrayerName.values.byName(j['prayer']! as String),
        (j['offset'] as int?) ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is PrayerAnchor && other.prayer == prayer && other.offsetMinutes == offsetMinutes;

  @override
  int get hashCode => Object.hash(prayer, offsetMinutes);
}
