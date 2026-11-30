import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_repository.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';

final class InMemoryTodoRepository implements TodoRepository {
  InMemoryTodoRepository({
    List<TodoTask> tasks = const [],
    List<RecurringTask> recurring = const [],
    Set<(int, CalendarDate)> done = const {},
  }) : _tasks = [...tasks],
       _recurring = [...recurring],
       _done = {...done},
       _nextTaskId = tasks.fold(0, (max, t) => t.id > max ? t.id : max) + 1,
       _nextRecurringId = recurring.fold(0, (max, r) => r.id > max ? r.id : max) + 1;

  final List<TodoTask> _tasks;
  final List<RecurringTask> _recurring;
  final Set<(int, CalendarDate)> _done;
  // One counter per table, like SQLite AUTOINCREMENT: a task and a recurring task can share an id.
  int _nextTaskId;
  int _nextRecurringId;

  List<TodoTask> get storedTasks => List.unmodifiable(_tasks);

  List<RecurringTask> get storedRecurring => List.unmodifiable(_recurring);

  Set<(int, CalendarDate)> get storedDone => Set.unmodifiable(_done);

  @override
  Future<List<TodoTask>> tasksBetween(CalendarDate from, CalendarDate to) async => [
    for (final t in _tasks)
      if (!t.date.isBefore(from) && !t.date.isAfter(to)) t,
  ];

  @override
  Future<TodoTask> insertTask({
    required String title,
    required CalendarDate date,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final task = TodoTask(
      id: _nextTaskId++,
      title: title,
      date: date,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
    );
    _tasks.add(task);
    return task;
  }

  @override
  Future<void> setTaskDone(int id, {required bool done}) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    _tasks[i] = _tasks[i].withDone(done);
  }

  @override
  Future<void> updateTask(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    final t = _tasks[i];
    _tasks[i] = TodoTask(
      id: id,
      title: title,
      date: t.date,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
      done: t.done,
    );
  }

  @override
  Future<void> updateRecurring(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final i = _recurring.indexWhere((r) => r.id == id);
    final r = _recurring[i];
    _recurring[i] = RecurringTask(
      id: id,
      title: title,
      weekday: r.weekday,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
      startDate: r.startDate,
      endDate: r.endDate,
    );
  }

  @override
  Future<void> deleteTask(int id) async => _tasks.removeWhere((t) => t.id == id);

  @override
  Future<List<RecurringTask>> recurringTasks() async => [..._recurring];

  @override
  Future<RecurringTask> insertRecurring({
    required String title,
    required int weekday,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
    required CalendarDate startDate,
  }) async {
    final task = RecurringTask(
      id: _nextRecurringId++,
      title: title,
      weekday: weekday,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
      startDate: startDate,
    );
    _recurring.add(task);
    return task;
  }

  @override
  Future<void> archiveRecurring(int id, CalendarDate endDate) async {
    final i = _recurring.indexWhere((r) => r.id == id);
    final r = _recurring[i];
    _recurring[i] = RecurringTask(
      id: r.id,
      title: r.title,
      weekday: r.weekday,
      time: r.time,
      endTime: r.endTime,
      description: r.description,
      reminders: r.reminders,
      startDate: r.startDate,
      endDate: endDate,
    );
  }

  @override
  Future<void> deleteRecurring(int id) async {
    _recurring.removeWhere((r) => r.id == id);
    _done.removeWhere((d) => d.$1 == id);
  }

  @override
  Future<bool> hasDoneOccurrences(int id) async => _done.any((d) => d.$1 == id);

  @override
  Future<Set<(int, CalendarDate)>> doneOccurrencesBetween(CalendarDate from, CalendarDate to) async => {
    for (final d in _done)
      if (!d.$2.isBefore(from) && !d.$2.isAfter(to)) d,
  };

  @override
  Future<void> setOccurrenceDone(int id, CalendarDate date, {required bool done}) async =>
      done ? _done.add((id, date)) : _done.remove((id, date));
}
