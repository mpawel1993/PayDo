import '../../../core/time/calendar_date.dart';
import 'recurring_task.dart';
import 'task_reminder.dart';
import 'task_time.dart';
import 'todo_task.dart';

/// What a day shows: a one-time task or one occurrence of a recurring task.
sealed class TodoItem {
  const TodoItem();

  String get title;

  TaskTime? get time;

  TaskTime? get endTime;

  String? get description;

  Set<TaskReminder> get reminders;

  CalendarDate get date;

  bool get done;

  /// Unique within a day.
  String get key;

  TodoItem withDone(bool done);
}

final class OneOffItem extends TodoItem {
  const OneOffItem(this.task);

  final TodoTask task;

  @override
  String get title => task.title;

  @override
  TaskTime? get time => task.time;

  @override
  TaskTime? get endTime => task.endTime;

  @override
  String? get description => task.description;

  @override
  Set<TaskReminder> get reminders => task.reminders;

  @override
  CalendarDate get date => task.date;

  @override
  bool get done => task.done;

  @override
  String get key => 't${task.id}';

  @override
  OneOffItem withDone(bool done) => OneOffItem(task.withDone(done));

  @override
  bool operator ==(Object other) => other is OneOffItem && other.task == task;

  @override
  int get hashCode => task.hashCode;

  @override
  String toString() => 'OneOffItem($task)';
}

final class RecurringItem extends TodoItem {
  const RecurringItem(this.task, this.date, {this.done = false});

  final RecurringTask task;

  @override
  final CalendarDate date;

  @override
  final bool done;

  @override
  String get title => task.title;

  @override
  TaskTime? get time => task.time;

  @override
  TaskTime? get endTime => task.endTime;

  @override
  String? get description => task.description;

  @override
  Set<TaskReminder> get reminders => task.reminders;

  @override
  String get key => 'r${task.id}';

  @override
  RecurringItem withDone(bool done) => RecurringItem(task, date, done: done);

  @override
  bool operator ==(Object other) => other is RecurringItem && other.task == task && other.date == date && other.done == done;

  @override
  int get hashCode => Object.hash(task, date, done);

  @override
  String toString() => 'RecurringItem(${task.id}, $date, done: $done)';
}
