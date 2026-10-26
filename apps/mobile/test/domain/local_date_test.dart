import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses, prints and compares', () {
    final d = LocalDate.parse('2026-03-09');
    expect(d.toString(), '2026-03-09');
    expect(d < const LocalDate(2026, 3, 10), isTrue);
  });

  test('day arithmetic crosses month and year boundaries', () {
    expect(const LocalDate(2026, 12, 31).addDays(1), const LocalDate(2027, 1, 1));
    expect(const LocalDate(2026, 3, 1).addDays(-1), const LocalDate(2026, 2, 28));
    expect(const LocalDate(2026, 10, 26).daysSince(const LocalDate(2026, 10, 1)), 25);
  });
}

extension on LocalDate {
  bool operator <(LocalDate o) => isBefore(o);
}
