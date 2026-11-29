import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_error.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

import '../../../support/builders/shopping_item_builder.dart';

void main() {
  final due = CalendarDate(2026, 12, 5);

  test('validateName() trims and rejects blank or too long names', () {
    expect(ShoppingItem.validateName(' Milk '), 'Milk');
    expect(ShoppingItem.validateName('a' * 80), 'a' * 80);
    expect(() => ShoppingItem.validateName(''), throwsA(isA<EmptyShoppingName>()));
    expect(() => ShoppingItem.validateName('a' * 81), throwsA(isA<ShoppingNameTooLong>().having((e) => e.maxLength, 'maxLength', 80)));
  });

  test('validateReminders() needs a due date for reminders', () {
    expect(ShoppingItem.validateReminders(null, const {}), isEmpty);
    expect(ShoppingItem.validateReminders(due, {ShoppingReminder.day1}), {ShoppingReminder.day1});
    expect(() => ShoppingItem.validateReminders(null, {ShoppingReminder.day1}), throwsA(isA<RemindersWithoutDueDate>()));
  });

  test('the checkbox ticks an item to buy and unticks a ticked or bought one', () {
    expect(ShoppingStatus.toBuy.toggled, ShoppingStatus.checked);
    expect(ShoppingStatus.checked.toggled, ShoppingStatus.toBuy);
    expect(ShoppingStatus.bought.toggled, ShoppingStatus.toBuy);
  });

  test('a ticked item stays in "To buy" until it is moved', () {
    expect(ShoppingStatus.toBuy.section, ShoppingSection.toBuy);
    expect(ShoppingStatus.checked.section, ShoppingSection.toBuy);
    expect(ShoppingStatus.bought.section, ShoppingSection.bought);
  });

  test('fromName() maps stored names, null for unknown', () {
    expect(ShoppingStatus.fromName('checked'), ShoppingStatus.checked);
    expect(ShoppingStatus.fromName('lost'), isNull);
  });

  test('withStatus() keeps everything else; value equality includes the reminders', () {
    final item = ShoppingItemBuilder().dueOn(due).withReminders({ShoppingReminder.day1}).build();
    expect(
      item.withStatus(ShoppingStatus.bought),
      ShoppingItemBuilder().dueOn(due).withReminders({ShoppingReminder.day1}).bought().build(),
    );
    expect(item, ShoppingItemBuilder().dueOn(due).withReminders({ShoppingReminder.day1}).build());
    expect(item.hashCode, ShoppingItemBuilder().dueOn(due).withReminders({ShoppingReminder.day1}).build().hashCode);
    expect(item, isNot(ShoppingItemBuilder().dueOn(due).build()));
  });
}
