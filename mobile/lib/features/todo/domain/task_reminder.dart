import '../../../core/time/calendar_date.dart';
import 'task_time.dart';

/// When a task's notification comes, relative to its start; a task without a time starts at [allDayMinute].
enum TaskReminder {
  atStart(Duration.zero),
  minutes15(Duration(minutes: 15)),
  minutes30(Duration(minutes: 30)),
  hour1(Duration(hours: 1)),
  hours2(Duration(hours: 2)),
  day1(Duration(days: 1)),
  week1(Duration(days: 7));

  const TaskReminder(this.before);

  final Duration before;

  /// 09:00, like the first overdue bill reminder.
  static const allDayMinute = 9 * 60;

  /// The longest [before], in days.
  static const maxLeadDays = 7;

  /// Local moment of the reminder for a task on [date] starting at [time].
  /// Whole days move the date, so a DST change keeps the wall-clock time.
  DateTime at(CalendarDate date, TaskTime? time) =>
      date.addDays(-before.inDays).atMinute((time?.minuteOfDay ?? allDayMinute) - before.inMinutes % Duration.minutesPerDay);

  /// Null for null or an unknown name (stored by a newer version).
  static TaskReminder? fromName(Object? name) => values.asNameMap()[name];
}
