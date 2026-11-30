import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/domain/shopping_repository.dart';

final class InMemoryShoppingRepository implements ShoppingRepository {
  InMemoryShoppingRepository({List<ShoppingCategory> categories = const [], List<ShoppingItem> items = const []})
    : _categories = [...categories],
      _items = [...items],
      _nextCategoryId = categories.fold(0, (max, c) => c.id > max ? c.id : max) + 1,
      _nextItemId = items.fold(0, (max, i) => i.id > max ? i.id : max) + 1;

  final List<ShoppingCategory> _categories;
  final List<ShoppingItem> _items;
  // One counter per table, like SQLite AUTOINCREMENT: a category and an item can share an id.
  int _nextCategoryId;
  int _nextItemId;

  List<ShoppingCategory> get storedCategories => List.unmodifiable(_categories);

  List<ShoppingItem> get storedItems => List.unmodifiable(_items);

  @override
  Future<List<ShoppingCategory>> categories() async => [..._categories];

  @override
  Future<ShoppingCategory> insertCategory({required String name, required CategoryColor color}) async {
    final category = ShoppingCategory(id: _nextCategoryId++, name: name, color: color);
    _categories.add(category);
    return category;
  }

  @override
  Future<void> updateCategory(int id, {required String name, required CategoryColor color}) async {
    final i = _categories.indexWhere((c) => c.id == id);
    _categories[i] = ShoppingCategory(id: id, name: name, preset: _categories[i].preset, color: color);
  }

  @override
  Future<void> deleteCategory(int id) async {
    _categories.removeWhere((c) => c.id == id);
    _items.removeWhere((i) => i.categoryId == id);
  }

  @override
  Future<List<ShoppingItem>> items() async => [..._items];

  @override
  Future<ShoppingItem> insertItem({
    required int categoryId,
    required String name,
    CalendarDate? dueDate,
    Set<ShoppingReminder> reminders = const {},
  }) async {
    final item = ShoppingItem(id: _nextItemId++, categoryId: categoryId, name: name, dueDate: dueDate, reminders: reminders);
    _items.add(item);
    return item;
  }

  @override
  Future<void> updateItem(int id, {required String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders = const {}}) async {
    final i = _items.indexWhere((item) => item.id == id);
    final item = _items[i];
    _items[i] = ShoppingItem(id: id, categoryId: item.categoryId, name: name, dueDate: dueDate, reminders: reminders, status: item.status);
  }

  @override
  Future<void> setItemStatus(int id, ShoppingStatus status) async {
    final i = _items.indexWhere((item) => item.id == id);
    _items[i] = _items[i].withStatus(status);
  }

  @override
  Future<void> deleteItem(int id) async => _items.removeWhere((item) => item.id == id);
}
