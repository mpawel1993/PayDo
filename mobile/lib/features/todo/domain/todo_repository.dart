import '../../../core/time/calendar_date.dart';
import 'recurring_task.dart';
import 'task_reminder.dart';
import 'task_time.dart';
import 'todo_task.dart';

abstract interface class TodoRepository {
  /// One-time tasks dated [from]..[to] inclusive.
  Future<List<TodoTask>> tasksBetween(CalendarDate from, CalendarDate to);

  Future<TodoTask> insertTask({
    required String title,
    required CalendarDate date,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  });

  /// Replaces the title, times, description and reminders; keeps the date and done state.
  Future<void> updateTask(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  });

  Future<void> setTaskDone(int id, {required bool done});

  Future<void> deleteTask(int id);

  Future<List<RecurringTask>> recurringTasks();

  Future<RecurringTask> insertRecurring({
    required String title,
    required int weekday,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
    required CalendarDate startDate,
  });

  /// Replaces the title, times, description and reminders; keeps the weekday, dates and done occurrences.
  Future<void> updateRecurring(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  });

  Future<void> archiveRecurring(int id, CalendarDate endDate);

  Future<void> deleteRecurring(int id);

  /// Whether any occurrence of the recurring task is done.
  Future<bool> hasDoneOccurrences(int id);

  /// Done occurrences dated [from]..[to] inclusive, as (recurring task id, date).
  Future<Set<(int, CalendarDate)>> doneOccurrencesBetween(CalendarDate from, CalendarDate to);

  Future<void> setOccurrenceDone(int id, CalendarDate date, {required bool done});
}
