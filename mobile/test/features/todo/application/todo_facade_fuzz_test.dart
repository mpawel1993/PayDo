import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/application/todo_facade.dart';
import 'package:paydo/features/todo/data/sqlite_todo_repository.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';
import 'package:paydo/features/todo/domain/week.dart';

import '../../../support/fuzz.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Random (often invalid) calls through the facade onto real SQLite: only TodoErrors, and the stored data always valid.
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  final now = DateTime(2026, 11, 6, 10);
  final week = Week.of(CalendarDate.fromDateTime(now));

  for (final seed in [51, 52, 53]) {
    test('the facade keeps every rule under random input (seed $seed)', () async {
      final random = seededRandom(seed);
      final facade = TodoFacade(SqliteTodoRepository(db, now: () => now), () => now);
      final log = <String>[];
      TaskTime? time() => random.chance(0.4) ? null : TaskTime(random.between(0, 23), random.pick([0, 30, 59]));

      for (var step = 0; step < propertyRuns; step++) {
        final recurring = await facade.recurringTasks();
        final plan = await facade.weekPlan(week, recurring);
        final items = [for (final day in week.days) ...plan.itemsOn(day)];
        final oneOffs = [
          for (final i in items)
            if (i is OneOffItem) i.task,
        ];
        final title = random.name(maxLength: TodoTask.maxTitleLength);
        final (start, end) = (time(), time());
        final description = random.chance(0.5) ? null : random.name(maxLength: TodoTask.maxDescriptionLength);

        final Future<void> Function() action;
        switch (random.nextInt(7)) {
          case 0 || 1:
            final day = random.pick(week.days);
            log.add('addTask "$title" $day $start-$end');
            action = () => facade.addTask(title, day, time: start, endTime: end, description: description);
          case 2 when oneOffs.isNotEmpty:
            final t = random.pick(oneOffs);
            log.add('updateTask ${t.id} (done ${t.done}) "$title" $start-$end');
            action = () => facade.updateTask(t, title: title, time: start, endTime: end, description: description);
          case 3 when items.isNotEmpty:
            final i = random.pick(items);
            log.add('setDone ${i.key} ${!i.done}');
            action = () => facade.setDone(i, done: !i.done);
          case 4 when oneOffs.isNotEmpty:
            final t = random.pick(oneOffs);
            log.add('deleteTask ${t.id}');
            action = () => facade.deleteTask(t);
          case 5:
            final weekday = random.between(0, 8); // 0 and 8 are invalid
            log.add('addRecurring "$title" $weekday');
            action = () => facade.addRecurring(title, weekday, time: start, endTime: end, description: description);
          case 6 when recurring.isNotEmpty:
            final r = random.pick(recurring);
            final remove = random.chance(0.4);
            log.add('${remove ? 'removeRecurring' : 'updateRecurring'} ${r.id}');
            action = () => remove
                ? facade.removeRecurring(r)
                : facade.updateRecurring(r, title: title, time: start, endTime: end, description: description);
          default:
            continue;
        }
        await expectOnlyDomainErrors(action, (e) => e is TodoError, log);

        final reason = log.join('\n');
        final after = await facade.weekPlan(week, await facade.recurringTasks());
        for (final i in [for (final day in week.days) ...after.itemsOn(day)]) {
          expect(i.title.length, inInclusiveRange(1, TodoTask.maxTitleLength), reason: reason);
          expect(i.title, i.title.trim(), reason: reason);
          if (i.endTime case final e?) expect(i.time != null && e.compareTo(i.time!) > 0, isTrue, reason: 'end after start\n$reason');
          if (i.description case final d?) expect(d.trim().isNotEmpty && d.length <= TodoTask.maxDescriptionLength, isTrue, reason: reason);
        }
        for (final r in await facade.recurringTasks()) {
          expect(r.weekday, inInclusiveRange(DateTime.monday, DateTime.sunday), reason: reason);
        }
      }
    });
  }
}
