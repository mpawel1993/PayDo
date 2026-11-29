import '../../../core/time/calendar_date.dart';
import 'task_time.dart';
import 'todo_error.dart';

/// A task planned for one day.
final class TodoTask {
  const TodoTask({required this.id, required this.title, required this.date, this.time, this.done = false});

  static const maxTitleLength = 80;

  final int id;
  final String title;
  final CalendarDate date;
  final TaskTime? time;
  final bool done;

  static String validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw const EmptyTodoTitle();
    if (trimmed.length > maxTitleLength) throw const TodoTitleTooLong(maxTitleLength);
    return trimmed;
  }

  TodoTask withDone(bool done) => TodoTask(id: id, title: title, date: date, time: time, done: done);

  @override
  bool operator ==(Object other) =>
      other is TodoTask && other.id == id && other.title == title && other.date == date && other.time == time && other.done == done;

  @override
  int get hashCode => Object.hash(id, title, date, time, done);

  @override
  String toString() => 'TodoTask($id, $title, $date, $time, done: $done)';
}
