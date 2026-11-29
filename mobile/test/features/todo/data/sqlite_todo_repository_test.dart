import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/db/migrations.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/data/sqlite_todo_repository.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';

import '../../../support/open_test_database.dart';

void main() {
  late AppDatabase db;
  late SqliteTodoRepository repository;
  final now = DateTime.utc(2026, 11, 6, 9);
  final mon = CalendarDate(2026, 11, 2);
  final sun = CalendarDate(2026, 11, 8);

  setUp(() async {
    db = await openTestDatabase();
    repository = SqliteTodoRepository(db, now: () => now);
  });
  tearDown(() async => db.close());

  group('tasks', () {
    test('insertTask() assigns an id and round-trips; tasksBetween() is inclusive and ordered by id', () async {
      final coffee = await repository.insertTask(title: 'Coffee', date: mon, time: TaskTime(8, 0));
      final car = await repository.insertTask(title: 'Car', date: sun);
      await repository.insertTask(title: 'Later', date: sun.addDays(1));

      expect(coffee, TodoTask(id: coffee.id, title: 'Coffee', date: mon, time: TaskTime(8, 0)));
      expect(await repository.tasksBetween(mon, sun), [coffee, car]);
      expect((await db.db.query(SqliteTodoRepository.tasksTable)).first['created_at'], now.millisecondsSinceEpoch);
    });

    test('insertTask() stores an optional end time', () async {
      final meeting = await repository.insertTask(title: 'Meeting', date: mon, time: TaskTime(10, 0), endTime: TaskTime(11, 30));

      expect(meeting.endTime, TaskTime(11, 30));
      expect(await repository.tasksBetween(mon, mon), [meeting]);
    });

    test('insertTask() stores a description; updateTask() replaces title, times and description, keeping date and done', () async {
      final task = await repository.insertTask(title: 'Coffee', date: mon, description: 'for guests');
      expect(task.description, 'for guests');
      await repository.setTaskDone(task.id, done: true);

      await repository.updateTask(task.id, title: 'Tea', time: TaskTime(9, 0), endTime: TaskTime(9, 30));

      expect(await repository.tasksBetween(mon, mon), [
        TodoTask(id: task.id, title: 'Tea', date: mon, time: TaskTime(9, 0), endTime: TaskTime(9, 30), done: true),
      ]);
    });

    test('setTaskDone() flips only that task; deleteTask() removes it', () async {
      final coffee = await repository.insertTask(title: 'Coffee', date: mon);
      final car = await repository.insertTask(title: 'Car', date: mon);

      await repository.setTaskDone(coffee.id, done: true);
      expect(await repository.tasksBetween(mon, mon), [coffee.withDone(true), car]);
      await repository.setTaskDone(coffee.id, done: false);
      expect(await repository.tasksBetween(mon, mon), [coffee, car]);

      await repository.deleteTask(car.id);
      expect(await repository.tasksBetween(mon, mon), [coffee]);
    });
  });

  group('recurring tasks', () {
    test('insertRecurring() round-trips, archiveRecurring() sets the end date', () async {
      final gym = await repository.insertRecurring(title: 'Gym', weekday: 1, time: TaskTime(7, 0), startDate: mon);

      expect(gym, RecurringTask(id: gym.id, title: 'Gym', weekday: 1, time: TaskTime(7, 0), startDate: mon));
      expect(await repository.recurringTasks(), [gym]);

      await repository.archiveRecurring(gym.id, sun);
      expect((await repository.recurringTasks()).single.endDate, sun);
    });

    test('insertRecurring() stores an optional end time', () async {
      final gym = await repository.insertRecurring(
        title: 'Gym',
        weekday: 1,
        time: TaskTime(18, 0),
        endTime: TaskTime(19, 30),
        startDate: mon,
      );

      expect(gym.endTime, TaskTime(19, 30));
      expect(await repository.recurringTasks(), [gym]);
    });

    test('insertRecurring() stores a description; updateRecurring() replaces title, times and description only', () async {
      final gym = await repository.insertRecurring(title: 'Gym', weekday: 1, description: 'legs', startDate: mon);
      expect(gym.description, 'legs');
      await repository.setOccurrenceDone(gym.id, mon, done: true);

      await repository.updateRecurring(gym.id, title: 'Run', time: TaskTime(7, 0), description: 'park');

      expect(await repository.recurringTasks(), [
        RecurringTask(id: gym.id, title: 'Run', weekday: 1, time: TaskTime(7, 0), description: 'park', startDate: mon),
      ]);
      expect(await repository.doneOccurrencesBetween(mon, mon), {(gym.id, mon)});
    });

    test('occurrences: set done / undone, query by range, hasDoneOccurrences()', () async {
      final gym = await repository.insertRecurring(title: 'Gym', weekday: 1, startDate: mon);
      final run = await repository.insertRecurring(title: 'Run', weekday: 3, startDate: mon);

      await repository.setOccurrenceDone(gym.id, mon, done: true);
      await repository.setOccurrenceDone(gym.id, mon.addDays(7), done: true);
      await repository.setOccurrenceDone(gym.id, mon, done: true);

      expect(await repository.doneOccurrencesBetween(mon, sun), {(gym.id, mon)});
      expect(await repository.hasDoneOccurrences(gym.id), isTrue);
      expect(await repository.hasDoneOccurrences(run.id), isFalse);

      await repository.setOccurrenceDone(gym.id, mon, done: false);
      expect(await repository.doneOccurrencesBetween(mon, sun), isEmpty);
    });

    test('deleteRecurring() removes the task and its occurrences', () async {
      final gym = await repository.insertRecurring(title: 'Gym', weekday: 1, startDate: mon);
      await repository.setOccurrenceDone(gym.id, mon, done: true);

      await repository.deleteRecurring(gym.id);

      expect(await repository.recurringTasks(), isEmpty);
      expect(await db.db.query(SqliteTodoRepository.doneTable), isEmpty);
    });
  });

  test('migration 8 gives existing tasks no end time', () async {
    final dir = await Directory.systemTemp.createTemp('paydo_todo_migration8');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'todo.db');

    final v7 = await openTestDatabase(path: path, migrations: appMigrations.sublist(0, 7));
    await v7.db.insert('todo_tasks', {'id': 1, 'title': 'Coffee', 'date': mon.toUtcMillis(), 'time': 480, 'created_at': 0});
    await v7.close();

    final v8 = await openTestDatabase(path: path);
    addTearDown(v8.close);

    final task = (await SqliteTodoRepository(v8, now: () => now).tasksBetween(mon, mon)).single;
    expect((task.time, task.endTime), (TaskTime(8, 0), null));
  });

  test('migration 9 gives existing recurring tasks no end time', () async {
    final dir = await Directory.systemTemp.createTemp('paydo_todo_migration9');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'todo.db');

    final v8 = await openTestDatabase(path: path, migrations: appMigrations.sublist(0, 8));
    await v8.db.insert('todo_recurring', {
      'id': 1,
      'title': 'Gym',
      'weekday': 1,
      'time': 1080,
      'start_date': mon.toUtcMillis(),
      'created_at': 0,
    });
    await v8.close();

    final v9 = await openTestDatabase(path: path);
    addTearDown(v9.close);

    final gym = (await SqliteTodoRepository(v9, now: () => now).recurringTasks()).single;
    expect((gym.time, gym.endTime), (TaskTime(18, 0), null));
  });

  test('migration 10 gives existing tasks and recurring tasks no description', () async {
    final dir = await Directory.systemTemp.createTemp('paydo_todo_migration10');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'todo.db');

    final v9 = await openTestDatabase(path: path, migrations: appMigrations.sublist(0, 9));
    await v9.db.insert('todo_tasks', {'id': 1, 'title': 'Coffee', 'date': mon.toUtcMillis(), 'created_at': 0});
    await v9.db.insert('todo_recurring', {'id': 2, 'title': 'Gym', 'weekday': 1, 'start_date': mon.toUtcMillis(), 'created_at': 0});
    await v9.close();

    final v10 = await openTestDatabase(path: path);
    addTearDown(v10.close);
    final repo = SqliteTodoRepository(v10, now: () => now);

    expect((await repo.tasksBetween(mon, mon)).single.description, isNull);
    expect((await repo.recurringTasks()).single.description, isNull);
    await repo.updateTask(1, title: 'Coffee', description: 'beans');
    expect((await repo.tasksBetween(mon, mon)).single.description, 'beans');
  });

  test('insert and update store an optional reminder on tasks and recurring tasks', () async {
    final coffee = await repository.insertTask(title: 'Coffee', date: mon, reminders: {TaskReminder.hour1});
    final gym = await repository.insertRecurring(title: 'Gym', weekday: 1, reminders: {TaskReminder.day1}, startDate: mon);
    expect((await repository.tasksBetween(mon, mon)).single, coffee);
    expect(coffee.reminders, {TaskReminder.hour1});
    expect((await repository.recurringTasks()).single, gym);
    expect(gym.reminders, {TaskReminder.day1});

    await repository.updateTask(coffee.id, title: 'Coffee', reminders: {TaskReminder.week1, TaskReminder.day1, TaskReminder.atStart});
    await repository.updateRecurring(gym.id, title: 'Gym');
    expect((await repository.tasksBetween(mon, mon)).single.reminders, {TaskReminder.atStart, TaskReminder.day1, TaskReminder.week1});
    expect((await repository.recurringTasks()).single.reminders, isEmpty);
  });

  test('migration 11 gives existing tasks and recurring tasks no reminder', () async {
    final dir = await Directory.systemTemp.createTemp('paydo_todo_migration11');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'todo.db');

    final v10 = await openTestDatabase(path: path, migrations: appMigrations.sublist(0, 10));
    await v10.db.insert('todo_tasks', {'id': 1, 'title': 'Coffee', 'date': mon.toUtcMillis(), 'created_at': 0});
    await v10.db.insert('todo_recurring', {'id': 2, 'title': 'Gym', 'weekday': 1, 'start_date': mon.toUtcMillis(), 'created_at': 0});
    await v10.close();

    final v11 = await openTestDatabase(path: path);
    addTearDown(v11.close);
    final repo = SqliteTodoRepository(v11, now: () => now);

    expect((await repo.tasksBetween(mon, mon)).single.reminders, isEmpty);
    expect((await repo.recurringTasks()).single.reminders, isEmpty);
  });
}
