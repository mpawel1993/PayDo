import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';

import '../../support/random_data.dart';

void main() {
  final random = seededRandom(1);

  test('CalendarDate: storage round-trip, addDays inverse, order = key order = DateTime order, weekday', () {
    for (var i = 0; i < propertyRuns; i++) {
      final a = random.date();
      final b = random.date();
      final n = random.between(-4000, 4000);
      final reason = 'a=$a b=$b n=$n (seed $testSeed)';

      expect(CalendarDate.fromUtcMillis(a.toUtcMillis()), a, reason: reason);
      expect(a.addDays(n).addDays(-n), a, reason: reason);
      expect(a.compareTo(b).sign, a.key.compareTo(b.key).sign, reason: reason);
      expect(
        a.compareTo(b).sign,
        DateTime.utc(a.year, a.month, a.day).compareTo(DateTime.utc(b.year, b.month, b.day)).sign,
        reason: reason,
      );
      expect(a.weekday, DateTime.utc(a.year, a.month, a.day).weekday, reason: reason);
      expect(a.addDays(n).toUtcMillis() - a.toUtcMillis(), n * Duration.millisecondsPerDay, reason: reason);
      expect(a.isBefore(b) || a.isAfter(b) || a == b, isTrue, reason: reason);
      expect(CalendarDate(a.year, a.month, a.day), a, reason: reason);
      expect(CalendarDate(a.year, a.month, a.day).hashCode, a.hashCode, reason: reason);
    }
  });

  test('CalendarDate rejects impossible days', () {
    for (var i = 0; i < propertyRuns; i++) {
      final year = random.between(1970, 2100);
      final month = random.between(1, 12);
      final days = DateTime.utc(year, month + 1, 0).day;
      expect(CalendarDate(year, month, days).day, days);
      expect(() => CalendarDate(year, month, days + 1), throwsArgumentError, reason: '$year-$month-${days + 1}');
    }
  });

  test('YearMonth: addMonths inverse, monthsUntil consistent, key round-trip', () {
    for (var i = 0; i < propertyRuns; i++) {
      final a = random.yearMonth();
      final n = random.between(-600, 600);
      final reason = 'a=$a n=$n';

      expect(a.addMonths(n).addMonths(-n), a, reason: reason);
      expect(a.monthsUntil(a.addMonths(n)), n, reason: reason);
      expect(YearMonth.fromKey(a.key), a, reason: reason);
      expect(a.addMonths(n).month, inInclusiveRange(1, 12), reason: reason);
      expect(a.addMonths(n).isAfter(a), n > 0, reason: reason);
    }
  });
}
