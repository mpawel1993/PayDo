import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/todo_window.dart';
import 'package:paydo/features/todo/domain/week.dart';

void main() {
  final today = CalendarDate(2026, 11, 6);
  final window = TodoWindow.around(today);

  test('spans from the week 10 years back to the week 10 years ahead', () {
    expect(window.current, Week.of(today));
    expect(window.firstDate, CalendarDate(2016, 11, 6));
    expect(window.first, Week.of(CalendarDate(2016, 11, 6)));
    expect(window.lastDate, CalendarDate(2036, 11, 6));
    expect(window.last, Week.of(CalendarDate(2036, 11, 6)));
    expect(window.currentIndex, window.first.weeksUntil(window.current));
    expect(window.currentIndex, greaterThan(520));
    expect(window.length, window.first.weeksUntil(window.last) + 1);
  });

  test('weekAt() and indexOf() map indexes to weeks', () {
    expect(window.weekAt(0), window.first);
    expect(window.weekAt(window.currentIndex), window.current);
    expect(window.indexOf(window.last), window.length - 1);
    expect(() => window.weekAt(window.length), throwsRangeError);
  });

  test('contains() only the weeks in range', () {
    expect(window.contains(window.first), isTrue);
    expect(window.contains(window.last), isTrue);
    expect(window.contains(window.first.addWeeks(-1)), isFalse);
    expect(window.contains(window.last.addWeeks(1)), isFalse);
  });

  test('ten years before or after a 29 February is the 28 February', () {
    expect(TodoWindow.around(CalendarDate(2028, 2, 29)).lastDate, CalendarDate(2038, 2, 28));
    expect(TodoWindow.around(CalendarDate(2028, 2, 29)).firstDate, CalendarDate(2018, 2, 28));
  });
}
