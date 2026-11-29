import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

void main() {
  final due = CalendarDate(2026, 12, 5);

  test('reminds at 09:00 of the due date minus the lead', () {
    expect(ShoppingReminder.onDueDay.at(due), DateTime(2026, 12, 5, 9));
    expect(ShoppingReminder.day1.at(due), DateTime(2026, 12, 4, 9));
    expect(ShoppingReminder.days2.at(due), DateTime(2026, 12, 3, 9));
    expect(ShoppingReminder.week1.at(due), DateTime(2026, 11, 28, 9));
  });

  test('fromName() maps stored names, null for unknown', () {
    expect(ShoppingReminder.fromName('days2'), ShoppingReminder.days2);
    expect(ShoppingReminder.fromName('month1'), isNull);
    expect(ShoppingReminder.fromName(null), isNull);
  });
}
