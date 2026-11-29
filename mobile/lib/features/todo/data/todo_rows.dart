import '../../../core/time/calendar_date.dart';
import '../domain/recurring_task.dart';
import '../domain/task_time.dart';
import '../domain/todo_task.dart';

/// `todo_tasks` row: dates as UTC-midnight millis, times as minute of the day, done 0/1.
abstract final class TodoTaskRow {
  static TodoTask fromRow(Map<String, Object?> row) => TodoTask(
    id: row['id']! as int,
    title: row['title']! as String,
    date: CalendarDate.fromUtcMillis(row['date']! as int),
    time: _time(row['time']),
    endTime: _time(row['end_time']),
    description: row['description'] as String?,
    done: row['done'] == 1,
  );

  static Map<String, Object?> toRow(TodoTask task, {required DateTime createdAt}) => {
    'id': task.id,
    'title': task.title,
    'date': task.date.toUtcMillis(),
    'time': task.time?.minuteOfDay,
    'end_time': task.endTime?.minuteOfDay,
    'description': task.description,
    'done': task.done ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

/// `todo_recurring` row.
abstract final class RecurringTaskRow {
  static RecurringTask fromRow(Map<String, Object?> row) => RecurringTask(
    id: row['id']! as int,
    title: row['title']! as String,
    weekday: row['weekday']! as int,
    time: _time(row['time']),
    endTime: _time(row['end_time']),
    description: row['description'] as String?,
    startDate: CalendarDate.fromUtcMillis(row['start_date']! as int),
    endDate: switch (row['end_date']) {
      final int millis => CalendarDate.fromUtcMillis(millis),
      _ => null,
    },
  );

  static Map<String, Object?> toRow(RecurringTask task, {required DateTime createdAt}) => {
    'id': task.id,
    'title': task.title,
    'weekday': task.weekday,
    'time': task.time?.minuteOfDay,
    'end_time': task.endTime?.minuteOfDay,
    'description': task.description,
    'start_date': task.startDate.toUtcMillis(),
    'end_date': task.endDate?.toUtcMillis(),
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

TaskTime? _time(Object? minutes) => minutes is int ? TaskTime.fromMinuteOfDay(minutes) : null;
