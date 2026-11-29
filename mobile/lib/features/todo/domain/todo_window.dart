import '../../../core/time/calendar_date.dart';
import 'week.dart';

/// Weeks reachable from today: from the week [yearsBack] years back to the week [yearsAhead] years ahead.
final class TodoWindow {
  const TodoWindow._(this.today, this.current, this.firstDate, this.lastDate);

  factory TodoWindow.around(CalendarDate today) =>
      TodoWindow._(today, Week.of(today), _addYears(today, -yearsBack), _addYears(today, yearsAhead));

  static const yearsBack = 10;
  static const yearsAhead = 10;

  /// Clamped to the month length: 29 February becomes 28 February in a common year.
  static CalendarDate _addYears(CalendarDate date, int years) {
    final year = date.year + years;
    final lastDayOfMonth = DateTime.utc(year, date.month + 1, 0).day;
    return CalendarDate(year, date.month, date.day < lastDayOfMonth ? date.day : lastDayOfMonth);
  }

  final CalendarDate today;
  final Week current;

  /// First date the calendar offers.
  final CalendarDate firstDate;

  /// Last date the calendar offers.
  final CalendarDate lastDate;

  Week get first => Week.of(firstDate);

  Week get last => Week.of(lastDate);

  int get length => first.weeksUntil(last) + 1;

  int get currentIndex => indexOf(current);

  Week weekAt(int index) => first.addWeeks(RangeError.checkValidIndex(index, this, 'index', length));

  int indexOf(Week week) => first.weeksUntil(week);

  bool contains(Week week) => !week.isBefore(first) && !week.isAfter(last);

  @override
  bool operator ==(Object other) => other is TodoWindow && other.today == today;

  @override
  int get hashCode => today.hashCode;
}
