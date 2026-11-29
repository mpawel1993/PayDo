import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/state/today_state.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_list.dart';
import '../domain/shopping_reminder.dart';
import 'shopping_facade.dart';
import 'shopping_providers.dart';

/// Which section the page shows: "To buy" or "Bought".
final shoppingSectionState = NotifierProvider<ShoppingSectionNotifier, ShoppingSection>(ShoppingSectionNotifier.new);

class ShoppingSectionNotifier extends Notifier<ShoppingSection> {
  @override
  ShoppingSection build() => ShoppingSection.toBuy;

  void select(ShoppingSection section) => state = section;
}

final shoppingListState = AsyncNotifierProvider<ShoppingListNotifier, ShoppingList>(ShoppingListNotifier.new);

class ShoppingListNotifier extends AsyncNotifier<ShoppingList> {
  @override
  Future<ShoppingList> build() async => (await ref.watch(shoppingFacadeProvider.future)).list();

  /// Runs [change], reloads the list and re-plans the reminders.
  Future<T> _change<T>(Future<T> Function(ShoppingFacade facade) change) async {
    final facade = await ref.read(shoppingFacadeProvider.future);
    final result = await change(facade);
    state = AsyncData(await facade.list());
    ref.invalidate(shoppingReminderSyncState);
    return result;
  }

  Future<ShoppingCategory> addCategory(String name, CategoryColor color) => _change((f) => f.addCategory(name, color));

  Future<void> editCategory(ShoppingCategory category, {required String name, required CategoryColor color}) =>
      _change((f) => f.editCategory(category, name: name, color: color));

  Future<void> deleteCategory(ShoppingCategory category) => _change((f) => f.deleteCategory(category));

  Future<void> addItem(ShoppingCategory category, String name, {CalendarDate? dueDate, Set<ShoppingReminder> reminders = const {}}) =>
      _change((f) => f.addItem(category, name, dueDate: dueDate, reminders: reminders));

  Future<void> editItem(ShoppingItem item, {required String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders = const {}}) =>
      _change((f) => f.editItem(item, name: name, dueDate: dueDate, reminders: reminders));

  Future<void> toggle(ShoppingItem item) => _change((f) => f.toggle(item));

  Future<void> moveToBought(ShoppingItem item) => _change((f) => f.moveToBought(item));

  Future<void> deleteItem(ShoppingItem item) => _change((f) => f.deleteItem(item));
}

/// Re-plans item reminders; invalidated after every change of items and re-run every day. Watched by the app shell.
final shoppingReminderSyncState = FutureProvider<List<ScheduledNotification>>((ref) async {
  ref.watch(todayState);
  return (await ref.watch(shoppingRemindersServiceProvider.future)).reschedule();
});
