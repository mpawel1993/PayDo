import 'package:collection/collection.dart';

import '../../../core/time/calendar_date.dart';
import 'shopping_category.dart';
import 'shopping_error.dart';
import 'shopping_reminder.dart';

/// [checked] = ticked in "To buy", waiting for the arrow that moves it to "Bought".
enum ShoppingStatus {
  toBuy,
  checked,
  bought;

  /// The checkbox: ticks an item to buy, unticks a ticked or bought one (back to "To buy").
  ShoppingStatus get toggled => this == toBuy ? checked : toBuy;

  ShoppingSection get section => this == bought ? ShoppingSection.bought : ShoppingSection.toBuy;

  /// Null for null or an unknown name (stored by a newer version).
  static ShoppingStatus? fromName(Object? name) => values.asNameMap()[name];
}

enum ShoppingSection { toBuy, bought }

final class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.dueDate,
    this.reminders = const {},
    this.status = ShoppingStatus.toBuy,
  });

  static const maxNameLength = 80;

  final int id;
  final int categoryId;
  final String name;

  /// Buy by this day; null when there is none.
  final CalendarDate? dueDate;

  /// Only with a [dueDate]; one notification each.
  final Set<ShoppingReminder> reminders;
  final ShoppingStatus status;

  static String validateName(String name) => validateShoppingName(name, maxNameLength);

  /// Returns [reminders] when empty or with a [dueDate]; throws [RemindersWithoutDueDate] otherwise.
  static Set<ShoppingReminder> validateReminders(CalendarDate? dueDate, Set<ShoppingReminder> reminders) =>
      reminders.isEmpty || dueDate != null ? reminders : throw const RemindersWithoutDueDate();

  ShoppingItem withStatus(ShoppingStatus status) =>
      ShoppingItem(id: id, categoryId: categoryId, name: name, dueDate: dueDate, reminders: reminders, status: status);

  @override
  bool operator ==(Object other) =>
      other is ShoppingItem &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.dueDate == dueDate &&
      const SetEquality<ShoppingReminder>().equals(other.reminders, reminders) &&
      other.status == status;

  @override
  int get hashCode => Object.hash(id, categoryId, name, dueDate, Object.hashAllUnordered(reminders), status);

  @override
  String toString() => 'ShoppingItem($id, cat $categoryId, $name, $dueDate, $reminders, $status)';
}
