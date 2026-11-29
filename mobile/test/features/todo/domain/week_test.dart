import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/week.dart';

void main() {
  final monday = CalendarDate(2025, 12, 29);

  test('of() finds the Monday of any day of the week', () {
    for (var d = 0; d < 7; d++) {
      expect(Week.of(monday.addDays(d)).monday, monday);
    }
    expect(Week.of(monday.addDays(7)).monday, CalendarDate(2026, 1, 5));
  });

  test('days are Monday..Sunday across a year boundary', () {
    final week = Week.of(monday);
    expect(week.days, [for (var d = 0; d < 7; d++) monday.addDays(d)]);
    expect(week.sunday, CalendarDate(2026, 1, 4));
    expect(week.contains(CalendarDate(2026, 1, 4)), isTrue);
    expect(week.contains(CalendarDate(2026, 1, 5)), isFalse);
    expect(week.contains(CalendarDate(2025, 12, 28)), isFalse);
  });

  test('addWeeks() and weeksUntil() are inverse, key is the Monday key', () {
    final week = Week.of(monday);
    expect(week.addWeeks(1).monday, CalendarDate(2026, 1, 5));
    expect(week.addWeeks(-1).monday, CalendarDate(2025, 12, 22));
    expect(week.weeksUntil(week.addWeeks(520)), 520);
    expect(week.addWeeks(3).weeksUntil(week), -3);
    expect(week.key, 20251229);
  });

  test('has value equality and ordering', () {
    expect(Week.of(monday), Week.of(monday.addDays(3)));
    expect(Week.of(monday).isBefore(Week.of(monday).addWeeks(1)), isTrue);
  });
}
