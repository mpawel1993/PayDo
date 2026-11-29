import '../../../core/time/calendar_date.dart';
import 'task_time.dart';
import 'todo_error.dart';

/// A task repeated every week on [weekday] (1 = Monday .. 7 = Sunday).
final class RecurringTask {
  const RecurringTask({required this.id, required this.title, required this.weekday, this.time, required this.startDate, this.endDate});

  final int id;
  final String title;
  final int weekday;
  final TaskTime? time;
  final CalendarDate startDate;

  /// Exclusive: no occurrence on [endDate] and later.
  final CalendarDate? endDate;

  static int validateWeekday(int weekday) =>
      weekday < DateTime.monday || weekday > DateTime.sunday ? throw InvalidWeekday(weekday) : weekday;

  bool get isArchived => endDate != null;

  bool isActiveOn(CalendarDate date) =>
      date.weekday == weekday && !date.isBefore(startDate) && (endDate == null || date.isBefore(endDate!));

  @override
  bool operator ==(Object other) =>
      other is RecurringTask &&
      other.id == id &&
      other.title == title &&
      other.weekday == weekday &&
      other.time == time &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(id, title, weekday, time, startDate, endDate);

  @override
  String toString() => 'RecurringTask($id, $title, weekday: $weekday, $time, $startDate, $endDate)';
}
