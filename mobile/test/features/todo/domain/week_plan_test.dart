import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';
import 'package:paydo/features/todo/domain/week.dart';
import 'package:paydo/features/todo/domain/week_plan.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';

void main() {
  final monday = CalendarDate(2026, 11, 2);
  final tuesday = CalendarDate(2026, 11, 3);
  final week = Week.of(monday);

  test('has all seven days, empty without tasks', () {
    final plan = WeekPlan.build(week, [], [], {});
    expect(plan.days.keys, week.days);
    expect(plan.days.values.every((items) => items.isEmpty), isTrue);
  });

  test('puts one-time tasks on their day and recurring tasks on their weekday', () {
    final coffee = TodoTaskBuilder().withId(1).withTitle('Buy coffee').on(monday).build();
    final date = TodoTaskBuilder().withId(2).withTitle('Go date').on(tuesday).done().build();
    final gym = RecurringTaskBuilder().withId(1).withTitle('Gym').onWeekday(DateTime.monday).build();

    final plan = WeekPlan.build(week, [coffee, date], [gym], {(1, monday)});

    expect(plan.itemsOn(monday), [OneOffItem(coffee), RecurringItem(gym, monday, done: true)]);
    expect(plan.itemsOn(tuesday), [OneOffItem(date)]);
    expect(plan.itemsOn(monday.addDays(2)), isEmpty);
  });

  test('ignores tasks outside the week and recurring tasks not active yet', () {
    final later = TodoTaskBuilder().on(monday.addDays(7)).build();
    final future = RecurringTaskBuilder().onWeekday(DateTime.monday).startingOn(monday.addDays(7)).build();

    final plan = WeekPlan.build(week, [later], [future], {});

    expect(plan.days.values.every((items) => items.isEmpty), isTrue);
  });

  test('keeps done occurrences of recurring tasks that were removed, drops the undone ones', () {
    final removed = RecurringTaskBuilder().withId(1).onWeekday(DateTime.monday).startingOn(monday).endingOn(monday).build();
    final other = RecurringTaskBuilder().withId(2).onWeekday(DateTime.tuesday).startingOn(monday).endingOn(monday).build();

    final plan = WeekPlan.build(week, [], [removed, other], {(1, monday)});

    expect(plan.itemsOn(monday), [RecurringItem(removed, monday, done: true)]);
    expect(plan.itemsOn(tuesday), isEmpty);
  });

  test('sorts timed items by time first, then untimed ones by title', () {
    final late = TodoTaskBuilder().withId(1).withTitle('a late').on(monday).at(18, 0).build();
    final untimedB = TodoTaskBuilder().withId(2).withTitle('b').on(monday).build();
    final untimedA = TodoTaskBuilder().withId(3).withTitle('A').on(monday).build();
    final gym = RecurringTaskBuilder().withId(1).withTitle('Gym').onWeekday(DateTime.monday).at(7, 0).build();

    final plan = WeekPlan.build(week, [late, untimedB, untimedA], [gym], {});

    expect(plan.itemsOn(monday).map((i) => i.title), ['Gym', 'a late', 'A', 'b']);
  });

  test('replaced() swaps or removes one item and leaves the rest', () {
    final coffee = TodoTaskBuilder().withId(1).withTitle('Coffee').on(monday).build();
    final car = TodoTaskBuilder().withId(2).withTitle('Car').on(monday).build();
    final plan = WeekPlan.build(week, [coffee, car], [], {});

    final toggled = plan.replaced(OneOffItem(coffee), OneOffItem(coffee).withDone(true));
    expect(toggled.itemsOn(monday), [OneOffItem(car), OneOffItem(coffee.withDone(true))]);

    final removed = plan.replaced(OneOffItem(car), null);
    expect(removed.itemsOn(monday), [OneOffItem(coffee)]);
    expect(plan.itemsOn(monday), hasLength(2), reason: 'the original is unchanged');
  });

  test('item keys are unique per kind within a day', () {
    final task = TodoTaskBuilder().withId(1).on(monday).build();
    final gym = RecurringTaskBuilder().withId(1).build();
    expect(OneOffItem(task).key, 't1');
    expect(RecurringItem(gym, monday).key, 'r1');
  });
}
