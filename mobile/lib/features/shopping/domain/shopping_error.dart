import 'shopping_category.dart';

sealed class ShoppingError implements Exception {
  const ShoppingError();
}

final class EmptyShoppingName extends ShoppingError {
  const EmptyShoppingName();
}

final class ShoppingNameTooLong extends ShoppingError {
  const ShoppingNameTooLong(this.maxLength);

  final int maxLength;
}

/// Every category has its own colour.
final class CategoryColorTaken extends ShoppingError {
  const CategoryColorTaken(this.color);

  final CategoryColor color;
}

/// Reminders count from the due date.
final class RemindersWithoutDueDate extends ShoppingError {
  const RemindersWithoutDueDate();
}

/// A ticked or bought item is read-only until it is unticked.
final class ItemAlreadyBought extends ShoppingError {
  const ItemAlreadyBought(this.id);

  final int id;
}
