import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';

import '../../../support/builders/recurring_task_builder.dart';

void main() {
  final start = CalendarDate(2026, 1, 5);

  test('validateWeekday() accepts 1..7', () {
    expect(RecurringTask.validateWeekday(1), 1);
    expect(RecurringTask.validateWeekday(7), 7);
    expect(() => RecurringTask.validateWeekday(0), throwsA(isA<InvalidWeekday>()));
    expect(() => RecurringTask.validateWeekday(8), throwsA(isA<InvalidWeekday>()));
  });

  test('isActiveOn() its weekday from the start date until the exclusive end date', () {
    final gym = RecurringTaskBuilder().onWeekday(DateTime.monday).startingOn(start).endingOn(CalendarDate(2026, 1, 19)).build();

    expect(gym.isActiveOn(start), isTrue);
    expect(gym.isActiveOn(CalendarDate(2026, 1, 12)), isTrue);
    expect(gym.isActiveOn(CalendarDate(2026, 1, 13)), isFalse, reason: 'Tuesday');
    expect(gym.isActiveOn(CalendarDate(2025, 12, 29)), isFalse, reason: 'before the start');
    expect(gym.isActiveOn(CalendarDate(2026, 1, 19)), isFalse, reason: 'end is exclusive');
    expect(gym.isArchived, isTrue);
    expect(RecurringTaskBuilder().build().isArchived, isFalse);
  });
}
