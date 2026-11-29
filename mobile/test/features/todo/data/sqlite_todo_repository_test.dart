import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/data/sqlite_todo_repository.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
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
}
