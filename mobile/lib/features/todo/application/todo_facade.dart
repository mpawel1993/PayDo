import '../../../core/time/calendar_date.dart';
import '../domain/recurring_task.dart';
import '../domain/task_time.dart';
import '../domain/todo_item.dart';
import '../domain/todo_repository.dart';
import '../domain/todo_task.dart';
import '../domain/week.dart';
import '../domain/week_plan.dart';

final class TodoFacade {
  const TodoFacade(this._repository, this._now);

  final TodoRepository _repository;
  final DateTime Function() _now;

  CalendarDate get today => CalendarDate.fromDateTime(_now());

  Future<WeekPlan> weekPlan(Week week, List<RecurringTask> recurring) async => WeekPlan.build(
    week,
    await _repository.tasksBetween(week.monday, week.sunday),
    recurring,
    await _repository.doneOccurrencesBetween(week.monday, week.sunday),
  );

  Future<TodoTask> addTask(String title, CalendarDate date, {TaskTime? time, TaskTime? endTime}) async => _repository.insertTask(
    title: TodoTask.validateTitle(title),
    date: date,
    time: time,
    endTime: TodoTask.validateEndTime(time, endTime),
  );

  Future<void> setDone(TodoItem item, {required bool done}) => switch (item) {
    OneOffItem(:final task) => _repository.setTaskDone(task.id, done: done),
    RecurringItem(:final task, :final date) => _repository.setOccurrenceDone(task.id, date, done: done),
  };

  Future<void> deleteTask(TodoTask task) => _repository.deleteTask(task.id);

  Future<List<RecurringTask>> recurringTasks() => _repository.recurringTasks();

  /// Starts on Monday of the current week, so this week's occurrence shows even if its day has passed.
  Future<RecurringTask> addRecurring(String title, int weekday, {TaskTime? time, TaskTime? endTime}) async => _repository.insertRecurring(
    title: TodoTask.validateTitle(title),
    weekday: RecurringTask.validateWeekday(weekday),
    time: time,
    endTime: TodoTask.validateEndTime(time, endTime),
    startDate: Week.of(today).monday,
  );

  /// Archived from today when some occurrence is done (that history stays); deleted otherwise.
  Future<void> removeRecurring(RecurringTask task) async =>
      await _repository.hasDoneOccurrences(task.id) ? _repository.archiveRecurring(task.id, today) : _repository.deleteRecurring(task.id);
}
