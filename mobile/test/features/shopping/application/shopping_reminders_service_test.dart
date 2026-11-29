import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/notifications/notification_scheduler.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/application/shopping_reminders_service.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder_planner.dart';

import '../../../support/builders/shopping_item_builder.dart';
import '../../../support/fakes/in_memory_shopping_repository.dart';
import '../../../support/fakes/recording_notification_scheduler.dart';

final class _Messages implements ShoppingReminderMessages {
  @override
  String title(ShoppingNotice notice) => notice.item.name;

  @override
  String body(ShoppingNotice notice) => '${notice.item.dueDate}';
}

void main() {
  // Friday 6 Nov 2026 10:00.
  final now = DateTime(2026, 11, 6, 10);
  final sat = CalendarDate(2026, 11, 7);

  test('schedules the reminders of items to buy, earliest first, with sequential ids', () async {
    final repository = InMemoryShoppingRepository(
      items: [
        ShoppingItemBuilder().withId(1).withName('Milk').dueOn(sat).withReminders({ShoppingReminder.onDueDay}).build(),
        ShoppingItemBuilder().withId(2).withName('Soap').dueOn(sat.addDays(1)).withReminders({ShoppingReminder.day1}).build(),
        ShoppingItemBuilder().withId(3).withName('Oil').dueOn(sat).withReminders({ShoppingReminder.onDueDay}).bought().build(),
      ],
    );
    final scheduler = RecordingNotificationScheduler();
    final service = ShoppingRemindersService(
      repository: repository,
      scheduler: scheduler,
      planner: const ShoppingReminderPlanner(),
      messages: _Messages(),
      now: () => now,
    );

    final scheduled = await service.reschedule();

    final expected = [
      ScheduledNotification(id: 0, at: DateTime(2026, 11, 7, 9), title: 'Milk', body: '$sat'),
      ScheduledNotification(id: 1, at: DateTime(2026, 11, 7, 9), title: 'Soap', body: '${sat.addDays(1)}'),
    ];
    expect(scheduled, expected);
    expect(scheduler.scheduled, expected);
  });

  test('runs one at a time', () async {
    final scheduler = RecordingNotificationScheduler();
    final service = ShoppingRemindersService(
      repository: InMemoryShoppingRepository(),
      scheduler: scheduler,
      planner: const ShoppingReminderPlanner(),
      messages: _Messages(),
      now: () => now,
    );

    await Future.wait([service.reschedule(), service.reschedule()]);

    expect(scheduler.calls, 2);
  });
}
