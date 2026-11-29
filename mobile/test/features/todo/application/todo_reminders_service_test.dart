import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/notifications/notification_scheduler.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/application/todo_reminders_service.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_reminder_planner.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';
import '../../../support/fakes/in_memory_todo_repository.dart';
import '../../../support/fakes/recording_notification_scheduler.dart';

final class _Messages implements TodoReminderMessages {
  @override
  String title(TodoReminder reminder) => reminder.item.title;

  @override
  String body(TodoReminder reminder) => '${reminder.item.date}';
}

void main() {
  // Friday 6 Nov 2026 10:00.
  final now = DateTime(2026, 11, 6, 10);
  final sat = CalendarDate(2026, 11, 7);
  final mon = CalendarDate(2026, 11, 9);

  TodoRemindersService service(InMemoryTodoRepository repository, NotificationScheduler scheduler) => TodoRemindersService(
    repository: repository,
    scheduler: scheduler,
    planner: const TaskReminderPlanner(horizonDays: 3),
    messages: _Messages(),
    now: () => now,
  );

  test('schedules one-time and recurring reminders, earliest first, with sequential ids', () async {
    final repository = InMemoryTodoRepository(
      tasks: [
        TodoTaskBuilder().withId(1).withTitle('Coffee').on(sat).at(8, 0).withReminders({TaskReminder.hour1}).build(),
        TodoTaskBuilder().withId(2).withTitle('Car').on(sat).at(8, 0).build(),
      ],
      recurring: [
        RecurringTaskBuilder().withId(3).withTitle('Gym').onWeekday(DateTime.monday).at(7, 0).withReminders({TaskReminder.day1}).build(),
      ],
    );
    final scheduler = RecordingNotificationScheduler();

    final result = await service(repository, scheduler).reschedule();

    final expected = [
      ScheduledNotification(id: 0, at: DateTime(2026, 11, 7, 7), title: 'Coffee', body: '$sat'),
      ScheduledNotification(id: 1, at: DateTime(2026, 11, 8, 7), title: 'Gym', body: '$mon'),
    ];
    expect(result, expected);
    expect(scheduler.scheduled, expected);
  });

  test('reads tasks far enough ahead for a week-before reminder; done occurrences are skipped', () async {
    final far = CalendarDate(2026, 11, 14);
    final repository = InMemoryTodoRepository(
      tasks: [
        TodoTaskBuilder().withId(1).withTitle('Trip').on(far).withReminders({TaskReminder.week1}).build(),
      ],
      recurring: [
        RecurringTaskBuilder().withId(2).onWeekday(DateTime.monday).withReminders({TaskReminder.day1}).build(),
      ],
      done: {(2, mon)},
    );
    final scheduler = RecordingNotificationScheduler();

    await service(repository, scheduler).reschedule();

    expect(scheduler.scheduled.map((n) => (n.title, n.at)), [('Trip', DateTime(2026, 11, 7, 9))]);
  });
}
