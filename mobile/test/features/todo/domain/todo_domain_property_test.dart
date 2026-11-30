import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_reminder_planner.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';
import 'package:paydo/features/todo/domain/todo_window.dart';
import 'package:paydo/features/todo/domain/week.dart';
import 'package:paydo/features/todo/domain/week_plan.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';
import '../../../support/random_data.dart';

void main() {
  final random = seededRandom(2);

  TaskTime? time() => random.chance(0.4) ? null : TaskTime(random.between(0, 23), random.pick([0, 15, 30, 45, 59]));

  Set<TaskReminder> reminders() => {
    for (final r in TaskReminder.values)
      if (random.chance(0.3)) r,
  };

  test('Week: contains its day, Monday..Sunday, addWeeks/weeksUntil agree', () {
    for (var i = 0; i < propertyRuns; i++) {
      final date = random.date();
      final week = Week.of(date);
      final n = random.between(-600, 600);
      final reason = '$date n=$n';

      expect(week.contains(date), isTrue, reason: reason);
      expect(week.monday.weekday, DateTime.monday, reason: reason);
      expect(week.sunday.weekday, DateTime.sunday, reason: reason);
      expect(week.days.toSet(), hasLength(7), reason: reason);
      expect(week.weeksUntil(week.addWeeks(n)), n, reason: reason);
      expect(Week.of(week.days[random.nextInt(7)]), week, reason: reason);
    }
  });

  test('TodoWindow: index <-> week round-trip, current week inside, bounds', () {
    for (var i = 0; i < propertyRuns ~/ 3; i++) {
      final window = TodoWindow.around(random.date(fromYear: 1990, toYear: 2080));
      final index = random.nextInt(window.length);
      final week = window.weekAt(index);

      expect(window.indexOf(week), index);
      expect(window.contains(week), isTrue);
      expect(window.contains(window.current), isTrue);
      expect(window.contains(window.first.addWeeks(-1)), isFalse);
      expect(window.contains(window.last.addWeeks(1)), isFalse);
      expect(() => window.weekAt(window.length), throwsRangeError);
    }
  });

  test('validation: titles trimmed within limits, end time only after start, blank description = none', () {
    for (var i = 0; i < propertyRuns; i++) {
      final title = random.name(maxLength: TodoTask.maxTitleLength);
      final trimmed = title.trim();
      if (trimmed.isEmpty) {
        expect(() => TodoTask.validateTitle(title), throwsA(isA<EmptyTodoTitle>()), reason: title);
      } else if (trimmed.length > TodoTask.maxTitleLength) {
        expect(() => TodoTask.validateTitle(title), throwsA(isA<TodoTitleTooLong>()), reason: title);
      } else {
        expect(TodoTask.validateTitle(title), trimmed, reason: title);
      }

      final (start, end) = (time(), time());
      final valid = end == null || (start != null && end.compareTo(start) > 0);
      if (valid) {
        expect(TodoTask.validateEndTime(start, end), end);
      } else {
        expect(() => TodoTask.validateEndTime(start, end), throwsA(isA<InvalidTimeRange>()), reason: '$start-$end');
      }

      final description = random.name(maxLength: TodoTask.maxDescriptionLength);
      if (description.trim().isEmpty) expect(TodoTask.validateDescription(description), isNull);
    }
  });

  test('WeekPlan: every task of the week on its day once, sorted timed first then by title', () {
    for (var i = 0; i < propertyRuns ~/ 3; i++) {
      final week = Week.of(random.date(fromYear: 2020, toYear: 2030));
      final tasks = [
        for (var id = 1; id <= random.between(0, 25); id++)
          (TodoTaskBuilder()
                ..withId(id)
                ..withTitle(random.word())
                ..on(week.monday.addDays(random.between(-3, 9))))
              .build(),
      ];
      final plan = WeekPlan.build(week, tasks, const <RecurringTask>[], const {});

      final shown = [for (final day in week.days) ...plan.itemsOn(day)];
      expect(shown, hasLength(tasks.where((t) => week.contains(t.date)).length));
      for (final day in week.days) {
        final items = plan.itemsOn(day);
        expect(items.every((item) => item.date == day), isTrue);
        for (var k = 1; k < items.length; k++) {
          final (a, b) = (items[k - 1], items[k]);
          final ordered = switch ((a.time, b.time)) {
            (final x?, final y?) => x.compareTo(y) < 0 || (x == y && a.title.toLowerCase().compareTo(b.title.toLowerCase()) <= 0),
            (_?, null) => true,
            (null, _?) => false,
            _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()) <= 0,
          };
          expect(ordered, isTrue, reason: '$a before $b');
        }
      }
    }
  });

  test('TaskReminderPlanner: sorted, after now, within the horizon, capped, never for done items', () {
    for (var i = 0; i < propertyRuns ~/ 3; i++) {
      final now = random.date(fromYear: 2024, toYear: 2030).atMinute(random.between(0, 24 * 60 - 1));
      final today = CalendarDate.fromDateTime(now);
      final planner = TaskReminderPlanner(horizonDays: random.between(1, 40), maxReminders: random.between(1, 60));
      final tasks = [
        for (var id = 1; id <= random.between(0, 30); id++)
          () {
            final start = time();
            final b = TodoTaskBuilder()
              ..withId(id)
              ..on(today.addDays(random.between(-3, 50)))
              ..withReminders(reminders());
            if (start != null) b.at(start.hour, start.minute);
            if (random.chance(0.3)) b.done();
            return b.build();
          }(),
      ];
      final recurring = [
        for (var id = 100; id < 100 + random.between(0, 4); id++)
          (RecurringTaskBuilder()
                ..withId(id)
                ..withReminders(reminders()))
              .build(),
      ];

      final plan = planner.plan(tasks: tasks, recurring: recurring, doneOccurrences: const {}, now: now);

      expect(plan.length, lessThanOrEqualTo(planner.maxReminders));
      for (var k = 0; k < plan.length; k++) {
        final r = plan[k];
        expect(r.at.isAfter(now), isTrue, reason: '$r now=$now');
        expect(r.at.isAfter(now.add(Duration(days: planner.horizonDays))), isFalse, reason: '$r');
        expect(r.item.done, isFalse, reason: '$r');
        if (k > 0) expect(plan[k - 1].at.isAfter(r.at), isFalse);
      }
    }
  });
}
