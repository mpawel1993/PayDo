import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/data/sqlite_todo_repository.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_repository.dart';

import '../../../support/fakes/in_memory_todo_repository.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Model-based: the same random operations on SQLite and on the in-memory fake used by the widget tests must give the same data.
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  final from = CalendarDate(2026, 1, 1);
  final to = CalendarDate(2026, 12, 31);

  for (final seed in [21, 22, 23]) {
    test('SQLite and the fake stay identical over random operations (seed $seed)', () async {
      final random = seededRandom(seed);
      final sqlite = SqliteTodoRepository(db, now: () => DateTime.utc(2026, 11, 6));
      final fake = InMemoryTodoRepository();
      final repos = <TodoRepository>[sqlite, fake];
      final log = <String>[];

      TaskTime? time() => random.chance(0.5) ? null : TaskTime(random.between(0, 22), random.pick([0, 30]));
      TaskTime? endAfter(TaskTime? start) => start == null || random.chance(0.5) ? null : TaskTime(start.hour + 1, start.minute);
      String? description() => random.chance(0.6) ? null : random.word();
      Set<TaskReminder> reminders() => {
        for (final r in TaskReminder.values)
          if (random.chance(0.25)) r,
      };
      CalendarDate date() => from.addDays(random.nextInt(365));

      for (var step = 0; step < propertyRuns; step++) {
        final tasks = await sqlite.tasksBetween(from, to);
        final recurring = await sqlite.recurringTasks();
        final (t, d, rem) = (time(), description(), reminders());
        final e = endAfter(t);

        switch (random.nextInt(9)) {
          case 0 || 1:
            final (title, day) = (random.word(), date());
            log.add('insertTask $title $day');
            for (final r in repos) {
              await r.insertTask(title: title, date: day, time: t, endTime: e, description: d, reminders: rem);
            }
          case 2 when tasks.isNotEmpty:
            final (task, title) = (random.pick(tasks), random.word());
            log.add('updateTask ${task.id} $title');
            for (final r in repos) {
              await r.updateTask(task.id, title: title, time: t, endTime: e, description: d, reminders: rem);
            }
          case 3 when tasks.isNotEmpty:
            final (task, done) = (random.pick(tasks), random.chance(0.5));
            log.add('setTaskDone ${task.id} $done');
            for (final r in repos) {
              await r.setTaskDone(task.id, done: done);
            }
          case 4 when tasks.isNotEmpty:
            final task = random.pick(tasks);
            log.add('deleteTask ${task.id}');
            for (final r in repos) {
              await r.deleteTask(task.id);
            }
          case 5:
            final (title, weekday, start) = (random.word(), random.between(1, 7), date());
            log.add('insertRecurring $title $weekday');
            for (final r in repos) {
              await r.insertRecurring(
                title: title,
                weekday: weekday,
                time: t,
                endTime: e,
                description: d,
                reminders: rem,
                startDate: start,
              );
            }
          case 6 when recurring.isNotEmpty:
            final task = random.pick(recurring);
            final title = random.word();
            log.add('updateRecurring ${task.id}');
            for (final r in repos) {
              await r.updateRecurring(task.id, title: title, time: t, endTime: e, description: d, reminders: rem);
            }
          case 7 when recurring.isNotEmpty:
            final (task, day, done) = (random.pick(recurring), date(), random.chance(0.7));
            log.add('setOccurrenceDone ${task.id} $day $done');
            for (final r in repos) {
              await r.setOccurrenceDone(task.id, day, done: done);
            }
          case 8 when recurring.isNotEmpty:
            final task = random.pick(recurring);
            final archive = random.chance(0.5);
            final day = date();
            log.add('${archive ? 'archive' : 'delete'}Recurring ${task.id}');
            for (final r in repos) {
              archive ? await r.archiveRecurring(task.id, day) : await r.deleteRecurring(task.id);
            }
        }

        final reason = 'after ${log.length} ops, last: ${log.lastOrNull} (seed $seed)';
        expect(await fake.tasksBetween(from, to), await sqlite.tasksBetween(from, to), reason: reason);
        expect(await fake.recurringTasks(), await sqlite.recurringTasks(), reason: reason);
        expect(await fake.doneOccurrencesBetween(from, to), await sqlite.doneOccurrencesBetween(from, to), reason: reason);
        for (final r in await sqlite.recurringTasks()) {
          expect(await fake.hasDoneOccurrences(r.id), await sqlite.hasDoneOccurrences(r.id), reason: reason);
        }
      }
    });
  }
}
