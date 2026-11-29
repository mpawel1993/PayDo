import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/data/todo_rows.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';

void main() {
  final createdAt = DateTime.utc(2026, 11, 6);

  test('maps a task to a row and back', () {
    final task = TodoTaskBuilder()
        .withId(3)
        .withTitle('Gym')
        .on(CalendarDate(2026, 11, 2))
        .at(7, 30)
        .until(8, 45)
        .withDescription('Legs')
        .withReminders({TaskReminder.week1, TaskReminder.atStart})
        .done()
        .build();

    final row = TodoTaskRow.toRow(task, createdAt: createdAt);

    expect(row, {
      'id': 3,
      'title': 'Gym',
      'date': CalendarDate(2026, 11, 2).toUtcMillis(),
      'time': 7 * 60 + 30,
      'end_time': 8 * 60 + 45,
      'description': 'Legs',
      'reminder': 'atStart,week1',
      'done': 1,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    expect(TodoTaskRow.fromRow(row), task);
  });

  test('a task without a time and not done', () {
    final task = TodoTaskBuilder().build();
    final row = TodoTaskRow.toRow(task, createdAt: createdAt);
    expect((row['time'], row['end_time'], row['description'], row['reminder'], row['done']), (null, null, null, null, 0));
    expect(TodoTaskRow.fromRow({...row, 'reminder': 'month1,day1'}).reminders, {TaskReminder.day1}, reason: 'unknown names are skipped');
    expect(TodoTaskRow.fromRow({...row, 'reminder': 'hour1'}).reminders, {TaskReminder.hour1}, reason: 'a single name');
    expect(TodoTaskRow.fromRow(row), task);
  });

  test('maps a recurring task to a row and back', () {
    final gym = RecurringTaskBuilder()
        .withId(2)
        .onWeekday(DateTime.friday)
        .at(18, 0)
        .until(19, 30)
        .withDescription('Legs')
        .withReminders({TaskReminder.week1})
        .startingOn(CalendarDate(2026, 1, 5))
        .endingOn(CalendarDate(2026, 3, 2))
        .build();

    final row = RecurringTaskRow.toRow(gym, createdAt: createdAt);

    expect(row, {
      'id': 2,
      'title': 'Gym',
      'weekday': 5,
      'time': 18 * 60,
      'end_time': 19 * 60 + 30,
      'description': 'Legs',
      'reminder': 'week1',
      'start_date': CalendarDate(2026, 1, 5).toUtcMillis(),
      'end_date': CalendarDate(2026, 3, 2).toUtcMillis(),
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    expect(RecurringTaskRow.fromRow(row), gym);
    expect(
      RecurringTaskRow.fromRow({...row, 'time': null, 'end_time': null, 'description': null, 'reminder': null, 'end_date': null}),
      RecurringTaskBuilder().withId(2).onWeekday(5).build(),
    );
  });
}
