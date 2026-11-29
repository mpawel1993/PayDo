import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/application/todo_facade.dart';
import 'package:paydo/features/todo/data/sqlite_todo_repository.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';
import 'package:paydo/features/todo/domain/week.dart';

import '../../../support/open_test_database.dart';

void main() {
  late AppDatabase db;
  late SqliteTodoRepository repository;
  late DateTime now;
  late TodoFacade facade;
  // Friday 6 Nov 2026; its week starts Monday 2 Nov.
  final fri = CalendarDate(2026, 11, 6);
  final mon = CalendarDate(2026, 11, 2);
  final week = Week.of(fri);

  setUp(() async {
    db = await openTestDatabase();
    now = DateTime(2026, 11, 6, 10);
    repository = SqliteTodoRepository(db, now: () => now);
    facade = TodoFacade(repository, () => now);
  });
  tearDown(() async => db.close());

  test('today follows the clock', () {
    expect(facade.today, fri);
  });

  group('tasks', () {
    test('addTask() stores a trimmed task with an optional time; weekPlan() shows it on its day', () async {
      final task = await facade.addTask('  Buy coffee ', mon, time: TaskTime(8, 0));

      expect((task.title, task.date, task.time), ('Buy coffee', mon, TaskTime(8, 0)));
      expect((await facade.weekPlan(week, [])).itemsOn(mon), [OneOffItem(task)]);
      expect((await facade.weekPlan(week.addWeeks(1), [])).days.values.every((i) => i.isEmpty), isTrue, reason: 'next week starts empty');
    });

    test('addTask() stores an optional end time after the start', () async {
      final task = await facade.addTask('Meeting', mon, time: TaskTime(10, 0), endTime: TaskTime(11, 30));
      expect((task.time, task.endTime), (TaskTime(10, 0), TaskTime(11, 30)));
    });

    test('addTask() rejects an end time without a start or not after it, without writing', () async {
      await expectLater(facade.addTask('Meeting', mon, endTime: TaskTime(11, 0)), throwsA(isA<InvalidTimeRange>()));
      await expectLater(facade.addTask('Meeting', mon, time: TaskTime(11, 0), endTime: TaskTime(10, 0)), throwsA(isA<InvalidTimeRange>()));
      expect(await repository.tasksBetween(mon, mon), isEmpty);
    });

    test('addTask() rejects an invalid title without writing', () async {
      await expectLater(facade.addTask('  ', mon), throwsA(isA<EmptyTodoTitle>()));
      expect(await repository.tasksBetween(mon, mon), isEmpty);
    });

    test('addTask() stores a trimmed description, a blank one as none', () async {
      expect((await facade.addTask('Car', mon, description: '  wash it ')).description, 'wash it');
      expect((await facade.addTask('Car', mon, description: '   ')).description, isNull);
    });

    test('updateTask() validates and stores the title, times and description; an empty description removes it', () async {
      final task = await facade.addTask('Car', mon, time: TaskTime(8, 0), description: 'wash');

      final updated = await facade.updateTask(task, title: ' Car wash ', time: TaskTime(9, 0), endTime: TaskTime(10, 0), description: ' ');

      expect(updated, TodoTask(id: task.id, title: 'Car wash', date: mon, time: TaskTime(9, 0), endTime: TaskTime(10, 0)));
      expect((await facade.weekPlan(week, [])).itemsOn(mon), [OneOffItem(updated)]);
      await expectLater(facade.updateTask(task, title: ' '), throwsA(isA<EmptyTodoTitle>()));
      await expectLater(facade.updateTask(task, title: 'X', endTime: TaskTime(9, 0)), throwsA(isA<InvalidTimeRange>()));
      await expectLater(facade.updateTask(task, title: 'X', description: 'x' * 501), throwsA(isA<TodoDescriptionTooLong>()));
      expect((await repository.tasksBetween(mon, mon)).single.title, 'Car wash');
    });

    test('addTask() and updateTask() store the reminder; an update without one removes it', () async {
      final task = await facade.addTask('Car', mon, reminders: {TaskReminder.hour1});
      expect(task.reminders, {TaskReminder.hour1});

      expect((await facade.updateTask(task, title: 'Car', reminders: {TaskReminder.day1})).reminders, {TaskReminder.day1});
      expect((await repository.tasksBetween(mon, mon)).single.reminders, {TaskReminder.day1});
      expect((await facade.updateTask(task, title: 'Car')).reminders, isEmpty);
      expect((await repository.tasksBetween(mon, mon)).single.reminders, isEmpty);
    });

    test('updateTask() refuses a done task without writing; not done it is editable again', () async {
      final task = await facade.addTask('Car', mon);
      await facade.setDone(OneOffItem(task), done: true);
      final done = (await repository.tasksBetween(mon, mon)).single;

      await expectLater(facade.updateTask(done, title: 'Bike'), throwsA(isA<TaskAlreadyDone>()));
      expect((await repository.tasksBetween(mon, mon)).single.title, 'Car');

      await facade.setDone(OneOffItem(done), done: false);
      expect((await facade.updateTask(done.withDone(false), title: 'Bike')).title, 'Bike');
    });

    test('setDone() and deleteTask() on a one-time task', () async {
      final task = await facade.addTask('Car', mon);

      await facade.setDone(OneOffItem(task), done: true);
      expect((await facade.weekPlan(week, [])).itemsOn(mon).single.done, isTrue);

      await facade.deleteTask(task);
      expect((await facade.weekPlan(week, [])).itemsOn(mon), isEmpty);
    });
  });

  group('recurring tasks', () {
    test('addRecurring() starts on Monday of the current week and shows every matching weekday', () async {
      final gym = await facade.addRecurring(' Gym ', DateTime.monday, time: TaskTime(7, 0));

      expect((gym.title, gym.weekday, gym.time, gym.startDate), ('Gym', 1, TaskTime(7, 0), mon));
      final recurring = await facade.recurringTasks();
      expect(recurring, [gym]);
      expect((await facade.weekPlan(week, recurring)).itemsOn(mon), [RecurringItem(gym, mon)]);
      expect((await facade.weekPlan(week.addWeeks(10), recurring)).itemsOn(mon.addDays(70)), [RecurringItem(gym, mon.addDays(70))]);
      expect((await facade.weekPlan(week.addWeeks(-1), recurring)).itemsOn(mon.addDays(-7)), isEmpty);
    });

    test('addRecurring() stores an optional end time after the start and rejects an invalid range', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday, time: TaskTime(18, 0), endTime: TaskTime(19, 30));
      expect((gym.time, gym.endTime), (TaskTime(18, 0), TaskTime(19, 30)));

      await expectLater(facade.addRecurring('Run', DateTime.monday, endTime: TaskTime(7, 0)), throwsA(isA<InvalidTimeRange>()));
      await expectLater(
        facade.addRecurring('Run', DateTime.monday, time: TaskTime(7, 0), endTime: TaskTime(6, 0)),
        throwsA(isA<InvalidTimeRange>()),
      );
      expect(await facade.recurringTasks(), [gym]);
    });

    test('addRecurring() and updateRecurring() store a description; every occurrence shows the edit', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday, description: ' legs ');
      expect(gym.description, 'legs');

      await facade.updateRecurring(gym, title: 'Run', time: TaskTime(7, 0), description: '');

      final recurring = await facade.recurringTasks();
      expect((recurring.single.title, recurring.single.time, recurring.single.description), ('Run', TaskTime(7, 0), null));
      expect((await facade.weekPlan(week.addWeeks(3), recurring)).itemsOn(mon.addDays(21)).single.title, 'Run');
      await expectLater(facade.updateRecurring(gym, title: ''), throwsA(isA<EmptyTodoTitle>()));
    });

    test('addRecurring() and updateRecurring() store the reminder', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday, reminders: {TaskReminder.minutes30});
      expect(gym.reminders, {TaskReminder.minutes30});

      await facade.updateRecurring(gym, title: 'Gym', reminders: {TaskReminder.week1, TaskReminder.atStart});
      expect((await facade.recurringTasks()).single.reminders, {TaskReminder.week1, TaskReminder.atStart});
    });

    test('addRecurring() validates the title and the weekday', () async {
      await expectLater(facade.addRecurring(' ', 1), throwsA(isA<EmptyTodoTitle>()));
      await expectLater(facade.addRecurring('Gym', 8), throwsA(isA<InvalidWeekday>()));
      expect(await facade.recurringTasks(), isEmpty);
    });

    test('setDone() on an occurrence marks only that date', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday);

      await facade.setDone(RecurringItem(gym, mon), done: true);

      final recurring = await facade.recurringTasks();
      expect((await facade.weekPlan(week, recurring)).itemsOn(mon).single.done, isTrue);
      expect((await facade.weekPlan(week.addWeeks(1), recurring)).itemsOn(mon.addDays(7)).single.done, isFalse);
    });

    test('removeRecurring() deletes a task with nothing done', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday);
      await facade.removeRecurring(gym);
      expect(await facade.recurringTasks(), isEmpty);
    });

    test('removeRecurring() archives a task with done occurrences, keeping them and dropping future ones', () async {
      final gym = await facade.addRecurring('Gym', DateTime.monday);
      await facade.setDone(RecurringItem(gym, mon), done: true);

      await facade.removeRecurring(gym);

      final recurring = await facade.recurringTasks();
      expect(recurring.single.endDate, fri);
      expect((await facade.weekPlan(week, recurring)).itemsOn(mon).single.done, isTrue);
      expect((await facade.weekPlan(week.addWeeks(1), recurring)).itemsOn(mon.addDays(7)), isEmpty);
    });
  });
}
