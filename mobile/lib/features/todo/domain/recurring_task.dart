import 'package:collection/collection.dart';

import '../../../core/time/calendar_date.dart';
import 'task_reminder.dart';
import 'task_time.dart';
import 'todo_error.dart';

/// A task repeated every week on [weekday] (1 = Monday .. 7 = Sunday).
final class RecurringTask {
  const RecurringTask({
    required this.id,
    required this.title,
    required this.weekday,
    this.time,
    this.endTime,
    this.description,
    this.reminders = const {},
    required this.startDate,
    this.endDate,
  });

  final int id;
  final String title;
  final int weekday;

  /// Start time.
  final TaskTime? time;

  /// Only with a [time], and after it.
  final TaskTime? endTime;

  /// Why the task was added; null when there is none.
  final String? description;

  /// One notification each; empty without notifications.
  final Set<TaskReminder> reminders;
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
      other.endTime == endTime &&
      other.description == description &&
      const SetEquality<TaskReminder>().equals(other.reminders, reminders) &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(id, title, weekday, time, endTime, description, Object.hashAllUnordered(reminders), startDate, endDate);

  @override
  String toString() => 'RecurringTask($id, $title, weekday: $weekday, $time-$endTime, $reminders, $startDate, $endDate)';
}
