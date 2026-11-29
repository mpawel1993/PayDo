import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_reminder_planner.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';

void main() {
  // Friday 6 Nov 2026 10:00.
  final now = DateTime(2026, 11, 6, 10);
  final fri = CalendarDate(2026, 11, 6);
  const planner = TaskReminderPlanner(horizonDays: 14);

  List<TodoReminder> plan({
    List<TodoTaskBuilder> tasks = const [],
    List<RecurringTaskBuilder> recurring = const [],
    Set<(int, CalendarDate)> done = const {},
    TaskReminderPlanner planner = planner,
  }) => planner.plan(tasks: tasks.map((t) => t.build()), recurring: recurring.map((r) => r.build()), doneOccurrences: done, now: now);

  test('lastTaskDate() reaches the horizon plus the longest lead', () {
    expect(planner.lastTaskDate(fri), CalendarDate(2026, 11, 27));
  });

  test('a not-done one-time task with a reminder gets one notification', () {
    final task = TodoTaskBuilder().withId(1).on(fri).at(12, 0).withReminders({TaskReminder.hour1});
    expect(plan(tasks: [task]), [TodoReminder(item: OneOffItem(task.build()), at: DateTime(2026, 11, 6, 11))]);
  });

  test('several reminders on one task give one notification each', () {
    final trip = TodoTaskBuilder().withId(1).on(CalendarDate(2026, 11, 14)).at(8, 0).withReminders({
      TaskReminder.atStart,
      TaskReminder.day1,
      TaskReminder.week1,
    });
    expect(plan(tasks: [trip]).map((r) => r.at), [DateTime(2026, 11, 7, 8), DateTime(2026, 11, 13, 8), DateTime(2026, 11, 14, 8)]);
  });

  test('skips tasks without a reminder, done ones and reminders already past', () {
    expect(
      plan(
        tasks: [
          TodoTaskBuilder().withId(1).on(fri).at(12, 0),
          TodoTaskBuilder().withId(2).on(fri).at(12, 0).withReminders({TaskReminder.hour1}).done(),
          TodoTaskBuilder().withId(3).on(fri).at(10, 30).withReminders({TaskReminder.hour1}),
        ],
      ),
      isEmpty,
    );
  });

  test('keeps reminders within the horizon only', () {
    final late = CalendarDate(2026, 11, 25);
    final weekBefore = TodoTaskBuilder().withId(1).on(late).at(8, 0).withReminders({TaskReminder.week1});
    final atStart = TodoTaskBuilder().withId(2).on(late).at(8, 0).withReminders({TaskReminder.atStart});
    expect(plan(tasks: [weekBefore, atStart]), [TodoReminder(item: OneOffItem(weekBefore.build()), at: DateTime(2026, 11, 18, 8))]);
  });

  test('a recurring task reminds before every active, not-done occurrence', () {
    final gym = RecurringTaskBuilder().withId(5).onWeekday(DateTime.monday).startingOn(CalendarDate(2026, 1, 5)).at(7, 0).withReminders({
      TaskReminder.day1,
    });
    final mon16 = CalendarDate(2026, 11, 16);

    expect(plan(recurring: [gym]).map((r) => r.at), [DateTime(2026, 11, 8, 7), DateTime(2026, 11, 15, 7)]);
    expect(plan(recurring: [gym], done: {(5, mon16)}), [
      TodoReminder(item: RecurringItem(gym.build(), CalendarDate(2026, 11, 9)), at: DateTime(2026, 11, 8, 7)),
    ]);
    expect(plan(recurring: [gym.endingOn(mon16)]).map((r) => r.at), [DateTime(2026, 11, 8, 7)], reason: 'archived from the 16th');
  });

  test('earliest first, up to maxReminders', () {
    final a = TodoTaskBuilder().withId(1).on(CalendarDate(2026, 11, 9)).withReminders({TaskReminder.atStart});
    final b = TodoTaskBuilder().withId(2).on(CalendarDate(2026, 11, 7)).withReminders({TaskReminder.atStart});
    final c = TodoTaskBuilder().withId(3).on(CalendarDate(2026, 11, 8)).withReminders({TaskReminder.atStart});

    expect(plan(tasks: [a, b, c], planner: const TaskReminderPlanner(horizonDays: 14, maxReminders: 2)).map((r) => r.at), [
      DateTime(2026, 11, 7, 9),
      DateTime(2026, 11, 8, 9),
    ]);
  });
}
