import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

final class ShoppingItemBuilder {
  int _id = 1;
  int _categoryId = 1;
  String _name = 'Milk';
  CalendarDate? _dueDate;
  Set<ShoppingReminder> _reminders = const {};
  ShoppingStatus _status = ShoppingStatus.toBuy;

  ShoppingItemBuilder withId(int id) => this.._id = id;

  ShoppingItemBuilder inCategory(int categoryId) => this.._categoryId = categoryId;

  ShoppingItemBuilder withName(String name) => this.._name = name;

  ShoppingItemBuilder dueOn(CalendarDate? dueDate) => this.._dueDate = dueDate;

  ShoppingItemBuilder withReminders(Set<ShoppingReminder> reminders) => this.._reminders = reminders;

  ShoppingItemBuilder checked() => this.._status = ShoppingStatus.checked;

  ShoppingItemBuilder bought() => this.._status = ShoppingStatus.bought;

  ShoppingItem build() =>
      ShoppingItem(id: _id, categoryId: _categoryId, name: _name, dueDate: _dueDate, reminders: _reminders, status: _status);
}
