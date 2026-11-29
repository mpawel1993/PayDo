import 'package:sqflite/sqflite.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/recurring_task.dart';
import '../domain/task_reminder.dart';
import '../domain/task_time.dart';
import '../domain/todo_repository.dart';
import '../domain/todo_task.dart';
import 'todo_rows.dart';

final class SqliteTodoRepository implements TodoRepository {
  const SqliteTodoRepository(this._database, {required DateTime Function() now}) : _now = now;

  static const tasksTable = 'todo_tasks';
  static const recurringTable = 'todo_recurring';
  static const doneTable = 'todo_recurring_done';

  final AppDatabase _database;
  final DateTime Function() _now;

  Database get _db => _database.db;

  @override
  Future<List<TodoTask>> tasksBetween(CalendarDate from, CalendarDate to) async => [
    for (final row in await _db.query(
      tasksTable,
      where: 'date >= ? AND date <= ?',
      whereArgs: [from.toUtcMillis(), to.toUtcMillis()],
      orderBy: 'id',
    ))
      TodoTaskRow.fromRow(row),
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
    final task = TodoTask(id: 0, title: title, date: date, time: time, endTime: endTime, description: description, reminders: reminders);
    final row = TodoTaskRow.toRow(task, createdAt: _now())..remove('id');
    return TodoTask(
      id: await _db.insert(tasksTable, row),
      title: title,
      date: date,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
    );
  }

  @override
  Future<void> setTaskDone(int id, {required bool done}) =>
      _db.update(tasksTable, {'done': done ? 1 : 0}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> updateTask(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) => _db.update(tasksTable, _editRow(title, time, endTime, description, reminders), where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> updateRecurring(
    int id, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) => _db.update(recurringTable, _editRow(title, time, endTime, description, reminders), where: 'id = ?', whereArgs: [id]);

  static Map<String, Object?> _editRow(String title, TaskTime? time, TaskTime? endTime, String? description, Set<TaskReminder> reminders) =>
      {
        'title': title,
        'time': time?.minuteOfDay,
        'end_time': endTime?.minuteOfDay,
        'description': description,
        'reminder': storedReminders(reminders),
      };

  @override
  Future<void> deleteTask(int id) => _db.delete(tasksTable, where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<RecurringTask>> recurringTasks() async => [
    for (final row in await _db.query(recurringTable, orderBy: 'id')) RecurringTaskRow.fromRow(row),
  ];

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
      id: 0,
      title: title,
      weekday: weekday,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
      startDate: startDate,
    );
    final id = await _db.insert(recurringTable, RecurringTaskRow.toRow(task, createdAt: _now())..remove('id'));
    return RecurringTask(
      id: id,
      title: title,
      weekday: weekday,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
      startDate: startDate,
    );
  }

  @override
  Future<void> archiveRecurring(int id, CalendarDate endDate) =>
      _db.update(recurringTable, {'end_date': endDate.toUtcMillis()}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> deleteRecurring(int id) => _db.delete(recurringTable, where: 'id = ?', whereArgs: [id]);

  @override
  Future<bool> hasDoneOccurrences(int id) async =>
      (await _db.query(doneTable, columns: ['1'], where: 'recurring_id = ?', whereArgs: [id], limit: 1)).isNotEmpty;

  @override
  Future<Set<(int, CalendarDate)>> doneOccurrencesBetween(CalendarDate from, CalendarDate to) async => {
    for (final row in await _db.query(doneTable, where: 'date >= ? AND date <= ?', whereArgs: [from.toUtcMillis(), to.toUtcMillis()]))
      (row['recurring_id']! as int, CalendarDate.fromUtcMillis(row['date']! as int)),
  };

  @override
  Future<void> setOccurrenceDone(int id, CalendarDate date, {required bool done}) => done
      ? _db.insert(doneTable, {'recurring_id': id, 'date': date.toUtcMillis()}, conflictAlgorithm: ConflictAlgorithm.ignore)
      : _db.delete(doneTable, where: 'recurring_id = ? AND date = ?', whereArgs: [id, date.toUtcMillis()]);
}
