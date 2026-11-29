import '../../../core/time/calendar_date.dart';
import 'shopping_category.dart';
import 'shopping_item.dart';
import 'shopping_reminder.dart';

abstract interface class ShoppingRepository {
  /// Ordered by id.
  Future<List<ShoppingCategory>> categories();

  Future<ShoppingCategory> insertCategory({required String name, required CategoryColor color});

  /// Replaces the name and colour.
  Future<void> updateCategory(int id, {required String name, required CategoryColor color});

  /// Deletes its items too.
  Future<void> deleteCategory(int id);

  /// Every item, ordered by id.
  Future<List<ShoppingItem>> items();

  Future<ShoppingItem> insertItem({
    required int categoryId,
    required String name,
    CalendarDate? dueDate,
    Set<ShoppingReminder> reminders = const {},
  });

  /// Replaces the name, due date and reminders; keeps the category and status.
  Future<void> updateItem(int id, {required String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders = const {}});

  Future<void> setItemStatus(int id, ShoppingStatus status);

  Future<void> deleteItem(int id);
}
