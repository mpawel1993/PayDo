import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder_planner.dart';

import '../../../support/builders/shopping_item_builder.dart';

void main() {
  // Friday 6 Nov 2026 10:00.
  final now = DateTime(2026, 11, 6, 10);
  final sat = CalendarDate(2026, 11, 7);

  test('one notice per reminder of an item to buy, earliest first', () {
    final milk = ShoppingItemBuilder().withId(1).dueOn(sat).withReminders({ShoppingReminder.onDueDay, ShoppingReminder.day1}).build();
    final notices = const ShoppingReminderPlanner().plan(items: [milk], now: now);

    expect(notices, [ShoppingNotice(item: milk, at: DateTime(2026, 11, 7, 9))]);
  });

  test('skips past reminders, items without a due date, ticked and bought ones', () {
    final reminders = {ShoppingReminder.onDueDay};
    final items = [
      ShoppingItemBuilder().withId(1).dueOn(CalendarDate(2026, 11, 6)).withReminders(reminders).build(), // 09:00 today has passed
      ShoppingItemBuilder().withId(2).withReminders(const {}).build(),
      ShoppingItemBuilder().withId(3).dueOn(sat).withReminders(reminders).checked().build(),
      ShoppingItemBuilder().withId(4).dueOn(sat).withReminders(reminders).bought().build(),
    ];

    expect(const ShoppingReminderPlanner().plan(items: items, now: now), isEmpty);
  });

  test('keeps the horizon and the platform limit, earliest first', () {
    final week1 = {ShoppingReminder.week1, ShoppingReminder.onDueDay};
    final far = ShoppingItemBuilder().withId(1).dueOn(CalendarDate(2026, 11, 20)).withReminders(week1).build();
    final near = ShoppingItemBuilder().withId(2).dueOn(sat).withReminders({ShoppingReminder.onDueDay}).build();

    final first = ShoppingNotice(item: near, at: DateTime(2026, 11, 7, 9));

    expect(const ShoppingReminderPlanner(horizonDays: 10).plan(items: [far, near], now: now), [
      first,
      ShoppingNotice(item: far, at: DateTime(2026, 11, 13, 9)),
    ]);
    expect(const ShoppingReminderPlanner(maxReminders: 1).plan(items: [far, near], now: now), [first]);
  });
}
