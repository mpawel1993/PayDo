import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/widgets/app_checkbox.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/presentation/shopping_page.dart';

import '../../../support/builders/shopping_category_builder.dart';
import '../../../support/builders/shopping_item_builder.dart';
import '../../../support/fakes/in_memory_shopping_repository.dart';
import '../../../support/finders.dart';
import '../../../support/pump_app.dart';

// testNow is Friday 6 Nov 2026 10:00.
final _groceries = ShoppingCategoryBuilder().withId(1).preset(CategoryPreset.groceries).build();
final _car = ShoppingCategoryBuilder().withId(2).withName('Car').withColor(CategoryColor.sky).build();
final _due = CalendarDate(2026, 11, 20);

InMemoryShoppingRepository _repository({List<ShoppingItem> items = const []}) =>
    InMemoryShoppingRepository(categories: [_groceries, _car], items: items);

Future<void> _pump(WidgetTester tester, InMemoryShoppingRepository repository, {Locale locale = const Locale('pl')}) async {
  await pumpApp(tester, const ShoppingPage(), shopping: repository, locale: locale);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

bool _checked(WidgetTester tester, int id) =>
    tester.widget<AppCheckbox>(find.ancestor(of: byId(TestIds.shoppingItemCheckbox(id)), matching: find.byType(AppCheckbox))).value;

bool _enabled(WidgetTester tester, String id) =>
    tester.widget<TextButton>(find.descendant(of: byId(id), matching: find.byType(TextButton))).onPressed != null;

bool _filled(WidgetTester tester, String id) => find.descendant(of: byId(id), matching: find.byType(FilledButton)).evaluate().isNotEmpty;

Color? _yesColor(WidgetTester tester) {
  final finder = find.descendant(of: byId(TestIds.confirmDialogYes), matching: find.byType(FilledButton));
  return tester.widget<FilledButton>(finder).style!.backgroundColor!.resolve({});
}

Color _rowBorder(WidgetTester tester, int id) {
  final container = tester.widget<Container>(find.descendant(of: byId(TestIds.shoppingItem(id)), matching: find.byType(Container)).first);
  return ((container.decoration! as BoxDecoration).border! as Border).top.color;
}

String _fieldText(WidgetTester tester, String id) =>
    tester.widget<TextField>(find.descendant(of: byId(id), matching: find.byType(TextField))).controller!.text;

void main() {
  testWidgets('shows the title, the section switch on "To buy" and every category card', (tester) async {
    await _pump(tester, _repository());

    expect(textOf(tester, TestIds.shoppingTitle), 'Zakupy');
    expect(textOf(tester, TestIds.shoppingSectionToBuy), 'Do kupienia');
    expect(textOf(tester, TestIds.shoppingSectionBought), 'Kupione');
    expect(_filled(tester, TestIds.shoppingSectionToBuy), isTrue);
    expect(_filled(tester, TestIds.shoppingSectionBought), isFalse);
    expect(textOf(tester, TestIds.shoppingCategoryTitle(1)), 'Spożywcze');
    expect(textOf(tester, TestIds.shoppingCategoryTitle(2)), 'Car');
    expect(textOf(tester, TestIds.shoppingCategoryEmpty(1)), 'Brak produktów');
    expect(textOf(tester, TestIds.shoppingAddCategory), 'Dodaj kategorię');
    for (final id in [TestIds.shoppingCategoryAddIcon(1), TestIds.shoppingCategoryEditIcon(1), TestIds.shoppingCategoryDeleteIcon(1)]) {
      expect(byId(id), findsOneWidget);
    }
  });

  testWidgets('seeded categories follow the app language', (tester) async {
    await _pump(tester, _repository(), locale: const Locale('en'));

    expect(textOf(tester, TestIds.shoppingTitle), 'Shopping');
    expect(textOf(tester, TestIds.shoppingCategoryTitle(1)), 'Groceries');
    expect(textOf(tester, TestIds.shoppingSectionToBuy), 'To buy');
  });

  testWidgets('adds an item with a due date and a reminder; rows take the category colour', (tester) async {
    final repository = _repository();
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingCategoryAdd(2));
    expect(textOf(tester, TestIds.shoppingItemDialogTitle), 'Nowy produkt');
    expect(textOf(tester, TestIds.shoppingItemDialogCategory), 'Car');
    expect(byId(TestIds.shoppingItemDialogReminder), findsNothing, reason: 'reminders need a due date');
    await tester.enterText(byId(TestIds.shoppingItemDialogName), 'Oil');
    await _tap(tester, TestIds.shoppingItemDialogDueDate);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.shoppingItemDialogReminder);
    await _tap(tester, TestIds.shoppingReminderOption(ShoppingReminder.day1.name));
    await _tap(tester, TestIds.shoppingReminderDialogSave);
    await _tap(tester, TestIds.shoppingItemDialogSave);

    final oil = repository.storedItems.single;
    expect(oil, ShoppingItem(id: oil.id, categoryId: 2, name: 'Oil', dueDate: _due, reminders: {ShoppingReminder.day1}));
    expect(textOf(tester, TestIds.shoppingItemName(oil.id)), 'Oil');
    expect(textOf(tester, TestIds.shoppingItemDueDate(oil.id)), 'Termin: 20.11.2026');
    expect(byId(TestIds.shoppingItemReminderIcon(oil.id)), findsOneWidget);
    expect(_rowBorder(tester, oil.id), AppColors.dark.sky);
  });

  testWidgets('clearing the due date clears the reminders', (tester) async {
    final repository = _repository(
      items: [
        ShoppingItemBuilder().withId(5).dueOn(_due).withReminders({ShoppingReminder.day1}).build(),
      ],
    );
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingItemEdit(5));
    await _tap(tester, TestIds.shoppingItemDialogDueDateClear);
    expect(byId(TestIds.shoppingItemDialogReminder), findsNothing);
    await _tap(tester, TestIds.shoppingItemDialogSave);
    await _tap(tester, TestIds.confirmDialogYes);

    expect(repository.storedItems.single, ShoppingItemBuilder().withId(5).build());
  });

  testWidgets('ticking keeps the item in "To buy" with an arrow; the arrow moves it to "Bought"', (tester) async {
    final repository = _repository(items: [ShoppingItemBuilder().withId(5).withName('Milk').build()]);
    await _pump(tester, repository);
    expect(byId(TestIds.shoppingItemMove(5)), findsNothing);

    await _tap(tester, TestIds.shoppingItemCheckbox(5));

    expect(_checked(tester, 5), isTrue);
    expect(byId(TestIds.shoppingItemMoveIcon(5)), findsOneWidget);
    expect(_enabled(tester, TestIds.shoppingItemEdit(5)), isFalse, reason: 'a ticked item is read-only');

    await _tap(tester, TestIds.shoppingItemMove(5));

    expect(byId(TestIds.shoppingItem(5)), findsNothing);
    expect(repository.storedItems.single.status, ShoppingStatus.bought);

    await _tap(tester, TestIds.shoppingSectionBought);
    expect(_filled(tester, TestIds.shoppingSectionBought), isTrue);
    expect(_checked(tester, 5), isTrue);
    expect(byId(TestIds.shoppingItemEdit(5)), findsNothing);
    expect(byId(TestIds.shoppingAddCategory), findsNothing);

    await _tap(tester, TestIds.shoppingItemCheckbox(5));

    expect(repository.storedItems.single.status, ShoppingStatus.toBuy);
    expect(textOf(tester, TestIds.shoppingBoughtEmpty), 'Nic jeszcze nie kupiono');
  });

  testWidgets('tapping a row ticks it too', (tester) async {
    final repository = _repository(items: [ShoppingItemBuilder().withId(5).build()]);
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingItemName(5));

    expect(repository.storedItems.single.status, ShoppingStatus.checked);
  });

  testWidgets('editing an item asks a yellow yes/no first; "no" keeps it', (tester) async {
    final repository = _repository(items: [ShoppingItemBuilder().withId(5).withName('Milk').build()]);
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingItemEdit(5));
    expect(textOf(tester, TestIds.shoppingItemDialogTitle), 'Edytuj produkt');
    expect(_fieldText(tester, TestIds.shoppingItemDialogName), 'Milk');
    await tester.enterText(byId(TestIds.shoppingItemDialogName), 'Oat milk');
    await _tap(tester, TestIds.shoppingItemDialogSave);

    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zapisać zmiany w produkcie „Milk”?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    await _tap(tester, TestIds.confirmDialogNo);
    expect(repository.storedItems.single.name, 'Milk');

    await _tap(tester, TestIds.shoppingItemEdit(5));
    await tester.enterText(byId(TestIds.shoppingItemDialogName), 'Oat milk');
    await _tap(tester, TestIds.shoppingItemDialogSave);
    await _tap(tester, TestIds.confirmDialogYes);
    expect(textOf(tester, TestIds.shoppingItemName(5)), 'Oat milk');
  });

  testWidgets('deleting an item asks a red yes/no first', (tester) async {
    final repository = _repository(items: [ShoppingItemBuilder().withId(5).withName('Milk').build()]);
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingItemDelete(5));
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno usunąć produkt „Milk”?');
    expect(_yesColor(tester), AppColors.dark.danger);
    await _tap(tester, TestIds.confirmDialogNo);
    expect(repository.storedItems, hasLength(1));

    await _tap(tester, TestIds.shoppingItemDelete(5));
    await _tap(tester, TestIds.confirmDialogYes);
    expect(repository.storedItems, isEmpty);
    expect(byId(TestIds.shoppingItem(5)), findsNothing);
  });

  testWidgets('adds a category in a colour no other category has', (tester) async {
    final repository = _repository();
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingAddCategory);
    expect(textOf(tester, TestIds.shoppingCategoryDialogTitle), 'Nowa kategoria');
    expect(byId(TestIds.shoppingCategoryDialogColor(CategoryColor.emerald.name)), findsNothing, reason: 'taken by Spożywcze');
    expect(byId(TestIds.shoppingCategoryDialogColor(CategoryColor.sky.name)), findsNothing, reason: 'taken by Car');
    await tester.enterText(byId(TestIds.shoppingCategoryDialogName), 'Bricks');
    await _tap(tester, TestIds.shoppingCategoryDialogColor(CategoryColor.pink.name));
    await _tap(tester, TestIds.shoppingCategoryDialogSave);

    final bricks = repository.storedCategories.last;
    expect(bricks, ShoppingCategory(id: bricks.id, name: 'Bricks', color: CategoryColor.pink));
    expect(textOf(tester, TestIds.shoppingCategoryTitle(bricks.id)), 'Bricks');
  });

  testWidgets('no "add category" once every colour is taken', (tester) async {
    await _pump(
      tester,
      InMemoryShoppingRepository(
        categories: [for (final (i, c) in CategoryColor.values.indexed) ShoppingCategoryBuilder().withId(i + 1).withColor(c).build()],
      ),
    );

    expect(byId(TestIds.shoppingAddCategory), findsNothing);
  });

  testWidgets('editing a category asks a yellow yes/no first', (tester) async {
    final repository = _repository();
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingCategoryEdit(1));
    expect(textOf(tester, TestIds.shoppingCategoryDialogTitle), 'Edytuj kategorię');
    expect(_fieldText(tester, TestIds.shoppingCategoryDialogName), 'Spożywcze');
    expect(byId(TestIds.shoppingCategoryDialogColor(CategoryColor.emerald.name)), findsOneWidget, reason: 'its own colour');
    await tester.enterText(byId(TestIds.shoppingCategoryDialogName), 'Food');
    await _tap(tester, TestIds.shoppingCategoryDialogColor(CategoryColor.red.name));
    await _tap(tester, TestIds.shoppingCategoryDialogSave);

    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zapisać zmiany w kategorii „Spożywcze”?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    await _tap(tester, TestIds.confirmDialogYes);

    expect(
      repository.storedCategories.first,
      ShoppingCategory(id: 1, name: 'Food', preset: CategoryPreset.groceries, color: CategoryColor.red),
    );
    expect(textOf(tester, TestIds.shoppingCategoryTitle(1)), 'Food');
  });

  testWidgets('deleting a category warns that its items go too', (tester) async {
    final repository = _repository(items: [ShoppingItemBuilder().withId(5).inCategory(2).build()]);
    await _pump(tester, repository);

    await _tap(tester, TestIds.shoppingCategoryDelete(2));
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno usunąć kategorię „Car” razem z jej produktami?');
    expect(_yesColor(tester), AppColors.dark.danger);
    await _tap(tester, TestIds.confirmDialogYes);

    expect(repository.storedCategories, [_groceries]);
    expect(repository.storedItems, isEmpty);
    expect(byId(TestIds.shoppingCategory(2)), findsNothing);
  });
}
