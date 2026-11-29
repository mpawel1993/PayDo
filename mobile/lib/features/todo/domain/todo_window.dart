import '../../../core/time/calendar_date.dart';
import 'week.dart';

/// Weeks reachable from today: [weeksBack] before the current one up to the week [yearsAhead] years ahead.
final class TodoWindow {
  const TodoWindow._(this.today, this.current, this.first, this.last, this.lastDate);

  factory TodoWindow.around(CalendarDate today) {
    final current = Week.of(today);
    final year = today.year + yearsAhead;
    final lastDayOfMonth = DateTime.utc(year, today.month + 1, 0).day;
    final lastDate = CalendarDate(year, today.month, today.day < lastDayOfMonth ? today.day : lastDayOfMonth);
    return TodoWindow._(today, current, current.addWeeks(-weeksBack), Week.of(lastDate), lastDate);
  }

  static const weeksBack = 52;
  static const yearsAhead = 10;

  final CalendarDate today;
  final Week current;
  final Week first;
  final Week last;

  /// Last date the calendar offers.
  final CalendarDate lastDate;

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
