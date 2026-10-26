/// A calendar day with no time or zone, such as the day a wird was done.
///
/// Stored as `YYYY-MM-DD`, so a day recorded in Palestine stays the same
/// day when the user later opens the app abroad.
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.fromDateTime(DateTime t) => LocalDate(t.year, t.month, t.day);

  factory LocalDate.parse(String s) {
    final parts = s.split('-');
    if (parts.length != 3) throw FormatException('Bad LocalDate', s);
    return LocalDate(
        int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }

  final int year;
  final int month;
  final int day;

  /// Noon avoids daylight-saving edges when doing day arithmetic.
  DateTime get _noonUtc => DateTime.utc(year, month, day, 12);

  /// Local midnight at the start of this day.
  DateTime get startOfDay => DateTime(year, month, day);

  LocalDate addDays(int n) =>
      LocalDate.fromDateTime(_noonUtc.add(Duration(days: n)));

  /// Whole days from [other] to this date (positive when this is later).
  int daysSince(LocalDate other) =>
      _noonUtc.difference(other._noonUtc).inHours ~/ 24;

  /// Monday = 1 … Sunday = 7, as in [DateTime.weekday].
  int get weekday => _noonUtc.weekday;

  bool isBefore(LocalDate o) => compareTo(o) < 0;
  bool isAfter(LocalDate o) => compareTo(o) > 0;

  @override
  int compareTo(LocalDate o) => year != o.year
      ? year - o.year
      : month != o.month
          ? month - o.month
          : day - o.day;

  @override
  bool operator ==(Object other) =>
      other is LocalDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
