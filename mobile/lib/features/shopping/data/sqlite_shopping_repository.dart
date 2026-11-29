import 'package:sqflite/sqflite.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_reminder.dart';
import '../domain/shopping_repository.dart';
import 'shopping_rows.dart';

final class SqliteShoppingRepository implements ShoppingRepository {
  const SqliteShoppingRepository(this._database, {required DateTime Function() now}) : _now = now;

  static const categoriesTable = 'shopping_categories';
  static const itemsTable = 'shopping_items';

  final AppDatabase _database;
  final DateTime Function() _now;

  Database get _db => _database.db;

  @override
  Future<List<ShoppingCategory>> categories() async => [
    for (final row in await _db.query(categoriesTable, orderBy: 'id')) ShoppingCategoryRow.fromRow(row),
  ];

  @override
  Future<ShoppingCategory> insertCategory({required String name, required CategoryColor color}) async {
    final id = await _db.insert(categoriesTable, {'name': name, 'color': color.name, 'created_at': _now().millisecondsSinceEpoch});
    return ShoppingCategory(id: id, name: name, color: color);
  }

  @override
  Future<void> updateCategory(int id, {required String name, required CategoryColor color}) =>
      _db.update(categoriesTable, {'name': name, 'color': color.name}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> deleteCategory(int id) => _db.delete(categoriesTable, where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<ShoppingItem>> items() async => [for (final row in await _db.query(itemsTable, orderBy: 'id')) ShoppingItemRow.fromRow(row)];

  @override
  Future<ShoppingItem> insertItem({
    required int categoryId,
    required String name,
    CalendarDate? dueDate,
    Set<ShoppingReminder> reminders = const {},
  }) async {
    final id = await _db.insert(itemsTable, {
      'category_id': categoryId,
      ..._editRow(name, dueDate, reminders),
      'status': ShoppingStatus.toBuy.name,
      'created_at': _now().millisecondsSinceEpoch,
    });
    return ShoppingItem(id: id, categoryId: categoryId, name: name, dueDate: dueDate, reminders: reminders);
  }

  @override
  Future<void> updateItem(int id, {required String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders = const {}}) =>
      _db.update(itemsTable, _editRow(name, dueDate, reminders), where: 'id = ?', whereArgs: [id]);

  static Map<String, Object?> _editRow(String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders) => {
    'name': name,
    'due_date': dueDate?.toUtcMillis(),
    'reminder': storedShoppingReminders(reminders),
  };

  @override
  Future<void> setItemStatus(int id, ShoppingStatus status) =>
      _db.update(itemsTable, {'status': status.name}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> deleteItem(int id) => _db.delete(itemsTable, where: 'id = ?', whereArgs: [id]);
}
