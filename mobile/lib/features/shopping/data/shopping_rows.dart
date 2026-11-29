import '../../../core/time/calendar_date.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_reminder.dart';

/// `shopping_categories` row: preset and colour as enum names.
abstract final class ShoppingCategoryRow {
  static ShoppingCategory fromRow(Map<String, Object?> row) => ShoppingCategory(
    id: row['id']! as int,
    name: row['name'] as String?,
    preset: CategoryPreset.values.asNameMap()[row['preset']],
    color: CategoryColor.values.byName(row['color']! as String),
  );
}

/// `shopping_items` row: due date as UTC-midnight millis, reminders as comma-separated names, status as its name.
abstract final class ShoppingItemRow {
  static ShoppingItem fromRow(Map<String, Object?> row) => ShoppingItem(
    id: row['id']! as int,
    categoryId: row['category_id']! as int,
    name: row['name']! as String,
    dueDate: switch (row['due_date']) {
      final int millis => CalendarDate.fromUtcMillis(millis),
      _ => null,
    },
    reminders: {
      if (row['reminder'] case final String stored)
        for (final name in stored.split(',')) ?ShoppingReminder.fromName(name),
    },
    status: ShoppingStatus.fromName(row['status']) ?? ShoppingStatus.toBuy,
  );
}

/// Names in [ShoppingReminder] order, comma-separated; null without reminders.
// shortcut: a list in one TEXT column like the task reminders; move to a child table if reminders get their own data.
String? storedShoppingReminders(Set<ShoppingReminder> reminders) => reminders.isEmpty
    ? null
    : [
        for (final r in ShoppingReminder.values)
          if (reminders.contains(r)) r.name,
      ].join(',');
