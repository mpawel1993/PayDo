import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/application/shopping_facade.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_error.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_list.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

import '../../../support/builders/shopping_category_builder.dart';
import '../../../support/builders/shopping_item_builder.dart';
import '../../../support/fakes/in_memory_shopping_repository.dart';

void main() {
  final car = ShoppingCategoryBuilder().withId(1).withName('Car').build();
  final home = ShoppingCategoryBuilder().withId(2).withName('Home').withColor(CategoryColor.sky).build();
  final due = CalendarDate(2026, 12, 5);

  late InMemoryShoppingRepository repository;
  late ShoppingFacade facade;

  setUp(() {
    repository = InMemoryShoppingRepository(categories: [car, home]);
    facade = ShoppingFacade(repository);
  });

  group('categories', () {
    test('addCategory() trims the name and stores the colour', () async {
      final bricks = await facade.addCategory('  Bricks ', CategoryColor.pink);

      expect(bricks, ShoppingCategory(id: bricks.id, name: 'Bricks', color: CategoryColor.pink));
      expect(await facade.list(), ShoppingList([car, home, bricks], const []));
    });

    test('addCategory() rejects a blank name and a colour another category has', () async {
      await expectLater(facade.addCategory(' ', CategoryColor.pink), throwsA(isA<EmptyShoppingName>()));
      await expectLater(facade.addCategory('Bricks', CategoryColor.sky), throwsA(isA<CategoryColorTaken>()));
      expect(repository.storedCategories, [car, home]);
    });

    test('editCategory() renames and recolours; keeping its own colour is fine', () async {
      await facade.editCategory(car, name: 'Auto', color: CategoryColor.emerald);
      await facade.editCategory(home, name: 'Home', color: CategoryColor.red);

      expect(repository.storedCategories, [
        ShoppingCategoryBuilder().withId(1).withName('Auto').build(),
        ShoppingCategoryBuilder().withId(2).withName('Home').withColor(CategoryColor.red).build(),
      ]);
      await expectLater(facade.editCategory(car, name: 'Auto', color: CategoryColor.red), throwsA(isA<CategoryColorTaken>()));
    });

    test('deleteCategory() deletes its items too', () async {
      repository = InMemoryShoppingRepository(categories: [car, home], items: [ShoppingItemBuilder().inCategory(1).build()]);
      facade = ShoppingFacade(repository);

      await facade.deleteCategory(car);

      expect(await facade.list(), ShoppingList([home], const []));
    });
  });

  group('items', () {
    test('addItem() trims the name and stores due date and reminders', () async {
      final milk = await facade.addItem(car, ' Oil ', dueDate: due, reminders: {ShoppingReminder.day1});

      expect(repository.storedItems, [
        ShoppingItem(id: milk.id, categoryId: 1, name: 'Oil', dueDate: due, reminders: {ShoppingReminder.day1}),
      ]);
    });

    test('addItem() rejects a too long name and reminders without a due date', () async {
      await expectLater(facade.addItem(car, 'a' * 81), throwsA(isA<ShoppingNameTooLong>()));
      await expectLater(facade.addItem(car, 'Oil', reminders: {ShoppingReminder.day1}), throwsA(isA<RemindersWithoutDueDate>()));
      expect(repository.storedItems, isEmpty);
    });

    test('editItem() replaces name, due date and reminders of an item to buy', () async {
      final oil = ShoppingItemBuilder().withId(5).withName('Oil').dueOn(due).withReminders({ShoppingReminder.day1}).build();
      repository = InMemoryShoppingRepository(categories: [car], items: [oil]);
      facade = ShoppingFacade(repository);

      await facade.editItem(oil, name: ' Engine oil ');

      expect(repository.storedItems, [ShoppingItemBuilder().withId(5).withName('Engine oil').build()]);
    });

    test('editItem() refuses a ticked or bought item', () async {
      for (final item in [ShoppingItemBuilder().checked().build(), ShoppingItemBuilder().bought().build()]) {
        await expectLater(facade.editItem(item, name: 'Other'), throwsA(isA<ItemAlreadyBought>()));
      }
    });

    test('toggle() ticks, unticks and brings a bought item back; moveToBought() moves a ticked one', () async {
      final oil = ShoppingItemBuilder().withId(5).build();
      repository = InMemoryShoppingRepository(categories: [car], items: [oil]);
      facade = ShoppingFacade(repository);

      await facade.toggle(oil);
      expect(repository.storedItems.single.status, ShoppingStatus.checked);
      await facade.moveToBought(repository.storedItems.single);
      expect(repository.storedItems.single.status, ShoppingStatus.bought);
      await facade.toggle(repository.storedItems.single);
      expect(repository.storedItems.single.status, ShoppingStatus.toBuy);
    });

    test('deleteItem()', () async {
      final oil = ShoppingItemBuilder().withId(5).build();
      repository = InMemoryShoppingRepository(categories: [car], items: [oil]);
      facade = ShoppingFacade(repository);

      await facade.deleteItem(oil);

      expect(repository.storedItems, isEmpty);
    });
  });
}
