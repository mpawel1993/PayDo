import '../../../core/time/calendar_date.dart';
import 'recurring_task.dart';
import 'task_time.dart';
import 'todo_task.dart';

abstract interface class TodoRepository {
  /// One-time tasks dated [from]..[to] inclusive.
  Future<List<TodoTask>> tasksBetween(CalendarDate from, CalendarDate to);

  Future<TodoTask> insertTask({required String title, required CalendarDate date, TaskTime? time, TaskTime? endTime});

  Future<void> setTaskDone(int id, {required bool done});

  Future<void> deleteTask(int id);

  Future<List<RecurringTask>> recurringTasks();

  Future<RecurringTask> insertRecurring({
    required String title,
    required int weekday,
    TaskTime? time,
    TaskTime? endTime,
    required CalendarDate startDate,
  });

  Future<void> archiveRecurring(int id, CalendarDate endDate);

  Future<void> deleteRecurring(int id);

  /// Whether any occurrence of the recurring task is done.
  Future<bool> hasDoneOccurrences(int id);

  /// Done occurrences dated [from]..[to] inclusive, as (recurring task id, date).
  Future<Set<(int, CalendarDate)>> doneOccurrencesBetween(CalendarDate from, CalendarDate to);

  Future<void> setOccurrenceDone(int id, CalendarDate date, {required bool done});
}
