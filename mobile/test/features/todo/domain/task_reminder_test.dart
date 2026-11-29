import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';

void main() {
  final fri = CalendarDate(2026, 11, 6);

  test('moves back from the start time by its lead', () {
    final ten = TaskTime(10, 0);
    expect(TaskReminder.atStart.at(fri, ten), DateTime(2026, 11, 6, 10));
    expect(TaskReminder.minutes15.at(fri, ten), DateTime(2026, 11, 6, 9, 45));
    expect(TaskReminder.minutes30.at(fri, ten), DateTime(2026, 11, 6, 9, 30));
    expect(TaskReminder.hour1.at(fri, ten), DateTime(2026, 11, 6, 9));
    expect(TaskReminder.hours2.at(fri, ten), DateTime(2026, 11, 6, 8));
    expect(TaskReminder.day1.at(fri, ten), DateTime(2026, 11, 5, 10));
    expect(TaskReminder.week1.at(fri, ten), DateTime(2026, 10, 30, 10));
  });

  test('crosses midnight and keeps the wall-clock time over whole days', () {
    expect(TaskReminder.hour1.at(fri, TaskTime(0, 30)), DateTime(2026, 11, 5, 23, 30));
    // 25 Oct 2026 is a DST change in Europe: a week before 1 Nov 10:00 is still 10:00.
    expect(TaskReminder.week1.at(CalendarDate(2026, 11, 1), TaskTime(10, 0)), DateTime(2026, 10, 25, 10));
  });

  test('a task without a time counts from 09:00', () {
    expect(TaskReminder.atStart.at(fri, null), DateTime(2026, 11, 6, 9));
    expect(TaskReminder.hour1.at(fri, null), DateTime(2026, 11, 6, 8));
    expect(TaskReminder.day1.at(fri, null), DateTime(2026, 11, 5, 9));
  });

  test('maxLeadDays is the longest lead', () {
    expect(TaskReminder.values.map((r) => r.before.inDays).reduce((a, b) => a > b ? a : b), TaskReminder.maxLeadDays);
  });

  test('fromName() reads a stored name; null or unknown is no reminder', () {
    expect(TaskReminder.fromName('hour1'), TaskReminder.hour1);
    expect(TaskReminder.fromName(null), isNull);
    expect(TaskReminder.fromName('month1'), isNull);
  });

  test('is part of task equality', () {
    expect(TodoTaskBuilder().withReminders({TaskReminder.hour1}).build(), isNot(TodoTaskBuilder().build()));
    expect(RecurringTaskBuilder().withReminders({TaskReminder.day1}).build(), isNot(RecurringTaskBuilder().build()));
    expect(TodoTaskBuilder().withReminders({TaskReminder.hour1}).build().withDone(true).reminders, {TaskReminder.hour1});
    expect(
      TodoTaskBuilder().withReminders({TaskReminder.day1, TaskReminder.hour1}).build(),
      TodoTaskBuilder().withReminders({TaskReminder.hour1, TaskReminder.day1}).build(),
      reason: 'order does not matter',
    );
  });
}
