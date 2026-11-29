import '../../../core/time/calendar_date.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_error.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_list.dart';
import '../domain/shopping_reminder.dart';
import '../domain/shopping_repository.dart';

final class ShoppingFacade {
  const ShoppingFacade(this._repository);

  final ShoppingRepository _repository;

  Future<ShoppingList> list() async => ShoppingList(await _repository.categories(), await _repository.items());

  /// Throws [CategoryColorTaken] when a category other than [exceptId] has [color].
  Future<void> _checkColorFree(CategoryColor color, {int? exceptId}) async {
    if ((await _repository.categories()).any((c) => c.color == color && c.id != exceptId)) throw CategoryColorTaken(color);
  }

  Future<ShoppingCategory> addCategory(String name, CategoryColor color) async {
    final valid = ShoppingCategory.validateName(name);
    await _checkColorFree(color);
    return _repository.insertCategory(name: valid, color: color);
  }

  /// Validates like [addCategory]; the category may keep its own colour.
  Future<void> editCategory(ShoppingCategory category, {required String name, required CategoryColor color}) async {
    final valid = ShoppingCategory.validateName(name);
    await _checkColorFree(color, exceptId: category.id);
    await _repository.updateCategory(category.id, name: valid, color: color);
  }

  /// Its items go too.
  Future<void> deleteCategory(ShoppingCategory category) => _repository.deleteCategory(category.id);

  Future<ShoppingItem> addItem(
    ShoppingCategory category,
    String name, {
    CalendarDate? dueDate,
    Set<ShoppingReminder> reminders = const {},
  }) async => _repository.insertItem(
    categoryId: category.id,
    name: ShoppingItem.validateName(name),
    dueDate: dueDate,
    reminders: ShoppingItem.validateReminders(dueDate, reminders),
  );

  /// Validates like [addItem]; a ticked or bought item is read-only.
  Future<void> editItem(
    ShoppingItem item, {
    required String name,
    CalendarDate? dueDate,
    Set<ShoppingReminder> reminders = const {},
  }) async {
    if (item.status != ShoppingStatus.toBuy) throw ItemAlreadyBought(item.id);
    await _repository.updateItem(
      item.id,
      name: ShoppingItem.validateName(name),
      dueDate: dueDate,
      reminders: ShoppingItem.validateReminders(dueDate, reminders),
    );
  }

  /// The checkbox; a ticked item stays in "To buy" until [moveToBought].
  Future<void> toggle(ShoppingItem item) => _repository.setItemStatus(item.id, item.status.toggled);

  /// The arrow of a ticked item.
  Future<void> moveToBought(ShoppingItem item) => _repository.setItemStatus(item.id, ShoppingStatus.bought);

  Future<void> deleteItem(ShoppingItem item) => _repository.deleteItem(item.id);
}
