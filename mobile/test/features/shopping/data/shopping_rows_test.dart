import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/data/shopping_rows.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

void main() {
  test('category rows map name, preset and colour', () {
    expect(
      ShoppingCategoryRow.fromRow({'id': 1, 'name': null, 'preset': 'home', 'color': 'orange'}),
      const ShoppingCategory(id: 1, preset: CategoryPreset.home, color: CategoryColor.orange),
    );
    expect(
      ShoppingCategoryRow.fromRow({'id': 2, 'name': 'Car', 'preset': null, 'color': 'pink'}),
      const ShoppingCategory(id: 2, name: 'Car', color: CategoryColor.pink),
    );
  });

  test('item rows map the due date (UTC-midnight millis), reminders and status; unknown names are skipped', () {
    final due = CalendarDate(2026, 12, 5);
    expect(
      ShoppingItemRow.fromRow({
        'id': 3,
        'category_id': 1,
        'name': 'Milk',
        'due_date': due.toUtcMillis(),
        'reminder': 'week1,month1,onDueDay',
        'status': 'checked',
      }),
      ShoppingItem(
        id: 3,
        categoryId: 1,
        name: 'Milk',
        dueDate: due,
        reminders: {ShoppingReminder.week1, ShoppingReminder.onDueDay},
        status: ShoppingStatus.checked,
      ),
    );
    expect(
      ShoppingItemRow.fromRow({'id': 4, 'category_id': 1, 'name': 'Soap', 'due_date': null, 'reminder': null, 'status': 'lost'}),
      const ShoppingItem(id: 4, categoryId: 1, name: 'Soap'),
    );
  });

  test('storedShoppingReminders() keeps the enum order, null when empty', () {
    expect(storedShoppingReminders({ShoppingReminder.week1, ShoppingReminder.onDueDay}), 'onDueDay,week1');
    expect(storedShoppingReminders(const {}), isNull);
  });
}
