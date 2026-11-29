import 'package:collection/collection.dart';

import '../../../core/time/calendar_date.dart';
import 'task_reminder.dart';
import 'task_time.dart';
import 'todo_error.dart';

/// A task planned for one day.
final class TodoTask {
  const TodoTask({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    this.endTime,
    this.description,
    this.reminders = const {},
    this.done = false,
  });

  static const maxTitleLength = 80;
  static const maxDescriptionLength = 500;

  final int id;
  final String title;
  final CalendarDate date;

  /// Start time.
  final TaskTime? time;

  /// Only with a [time], and after it.
  final TaskTime? endTime;

  /// Why the task was added; null when there is none.
  final String? description;

  /// One notification each; empty without notifications.
  final Set<TaskReminder> reminders;
  final bool done;

  static String validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw const EmptyTodoTitle();
    if (trimmed.length > maxTitleLength) throw const TodoTitleTooLong(maxTitleLength);
    return trimmed;
  }

  /// Returns [endTime] when it is null or after a set [time]; throws [InvalidTimeRange] otherwise.
  static TaskTime? validateEndTime(TaskTime? time, TaskTime? endTime) =>
      endTime == null || (time != null && endTime.compareTo(time) > 0) ? endTime : throw const InvalidTimeRange();

  /// Trimmed description, or null when blank; throws [TodoDescriptionTooLong] past [maxDescriptionLength].
  static String? validateDescription(String? description) {
    final trimmed = description?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxDescriptionLength) throw const TodoDescriptionTooLong(maxDescriptionLength);
    return trimmed;
  }

  TodoTask withDone(bool done) =>
      TodoTask(id: id, title: title, date: date, time: time, endTime: endTime, description: description, reminders: reminders, done: done);

  @override
  bool operator ==(Object other) =>
      other is TodoTask &&
      other.id == id &&
      other.title == title &&
      other.date == date &&
      other.time == time &&
      other.endTime == endTime &&
      other.description == description &&
      const SetEquality<TaskReminder>().equals(other.reminders, reminders) &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, title, date, time, endTime, description, Object.hashAllUnordered(reminders), done);

  @override
  String toString() => 'TodoTask($id, $title, $date, $time-$endTime, $reminders, done: $done)';
}
