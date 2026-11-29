import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/application/shopping_state.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_list.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

import '../../../support/builders/shopping_category_builder.dart';
import '../../../support/builders/shopping_item_builder.dart';
import '../../../support/fakes/in_memory_shopping_repository.dart';
import '../../../support/fakes/in_memory_settings_repository.dart';
import '../../../support/fakes/recording_notification_scheduler.dart';
import '../../../support/overrides.dart';

final _now = DateTime(2026, 11, 6, 10);
final _sat = CalendarDate(2026, 11, 7);
final _car = ShoppingCategoryBuilder().withId(1).withName('Car').build();

ProviderContainer _container(InMemoryShoppingRepository repository, {RecordingNotificationScheduler? scheduler}) => ProviderContainer.test(
  overrides: [
    ...settingsOverrides(InMemorySettingsRepository()),
    ...shoppingOverrides(repository, scheduler: scheduler),
    clockOverride(_now),
  ],
);

void main() {
  setUpAll(initializeDateFormatting);

  test('the section starts on "To buy" and can be switched', () {
    final c = _container(InMemoryShoppingRepository());
    expect(c.read(shoppingSectionState), ShoppingSection.toBuy);

    c.read(shoppingSectionState.notifier).select(ShoppingSection.bought);

    expect(c.read(shoppingSectionState), ShoppingSection.bought);
  });

  test('loads the list and keeps it in sync with every change', () async {
    final repository = InMemoryShoppingRepository(categories: [_car]);
    final c = _container(repository);
    final notifier = c.read(shoppingListState.notifier);
    expect(await c.read(shoppingListState.future), ShoppingList([_car], const []));

    final bricks = await notifier.addCategory('Bricks', CategoryColor.sky);
    await notifier.addItem(_car, 'Oil');
    final oil = repository.storedItems.single;
    await notifier.editItem(oil, name: 'Engine oil', dueDate: _sat);
    await notifier.toggle(repository.storedItems.single);
    await notifier.moveToBought(repository.storedItems.single);
    await notifier.editCategory(bricks, name: 'Garden', color: CategoryColor.pink);

    expect(
      c.read(shoppingListState).value,
      ShoppingList(
        [_car, ShoppingCategoryBuilder().withId(bricks.id).withName('Garden').withColor(CategoryColor.pink).build()],
        [ShoppingItemBuilder().withId(oil.id).withName('Engine oil').dueOn(_sat).bought().build()],
      ),
    );

    await notifier.deleteItem(repository.storedItems.single);
    await notifier.deleteCategory(_car);
    expect(c.read(shoppingListState).value, ShoppingList([repository.storedCategories.single], const []));
  });

  test('every change re-plans the reminders', () async {
    final scheduler = RecordingNotificationScheduler();
    final repository = InMemoryShoppingRepository(categories: [_car]);
    final c = _container(repository, scheduler: scheduler);
    c.listen(shoppingReminderSyncState, (_, _) {});
    await c.read(shoppingReminderSyncState.future);
    expect(scheduler.scheduled, isEmpty);

    await c.read(shoppingListState.notifier).addItem(_car, 'Oil', dueDate: _sat, reminders: {ShoppingReminder.onDueDay});
    await c.read(shoppingReminderSyncState.future);

    expect(scheduler.scheduled.single.at, DateTime(2026, 11, 7, 9));
    expect(scheduler.scheduled.single.title, 'Oil');
  });
}
