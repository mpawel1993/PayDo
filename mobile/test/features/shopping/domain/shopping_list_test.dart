import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_list.dart';

import '../../../support/builders/shopping_category_builder.dart';
import '../../../support/builders/shopping_item_builder.dart';

/// Records compare their list fields by identity, so compare the parts.
Matcher _sections(List<(ShoppingCategory, List<ShoppingItem>)> expected) => isA<List<CategoryItems>>()
    .having((s) => [for (final e in s) e.category], 'categories', [for (final e in expected) e.$1])
    .having((s) => [for (final e in s) e.items], 'items', [for (final e in expected) e.$2]);

void main() {
  final car = ShoppingCategoryBuilder().withId(1).withName('Car').build();
  final home = ShoppingCategoryBuilder().withId(2).withName('Home').withColor(CategoryColor.sky).build();

  test('"To buy" lists every category with its items to buy and ticked ones', () {
    final oil = ShoppingItemBuilder().withId(1).inCategory(1).withName('Oil').build();
    final wipers = ShoppingItemBuilder().withId(2).inCategory(1).withName('Wipers').checked().build();
    final tyres = ShoppingItemBuilder().withId(3).inCategory(1).withName('Tyres').bought().build();
    final list = ShoppingList([car, home], [oil, wipers, tyres]);

    expect(
      list.section(ShoppingSection.toBuy),
      _sections([
        (car, [oil, wipers]),
        (home, []),
      ]),
    );
  });

  test('"Bought" lists only categories with bought items', () {
    final tyres = ShoppingItemBuilder().withId(3).inCategory(2).withName('Tyres').bought().build();
    final list = ShoppingList([car, home], [ShoppingItemBuilder().withId(1).inCategory(1).build(), tyres]);

    expect(
      list.section(ShoppingSection.bought),
      _sections([
        (home, [tyres]),
      ]),
    );
  });

  test('dated items come first by due date, then the rest by name', () {
    final b = ShoppingItemBuilder().withId(1).withName('b').build();
    final a = ShoppingItemBuilder().withId(2).withName('A').build();
    final late = ShoppingItemBuilder().withId(3).withName('late').dueOn(CalendarDate(2026, 12, 9)).build();
    final soon = ShoppingItemBuilder().withId(4).withName('z soon').dueOn(CalendarDate(2026, 12, 1)).build();

    expect(ShoppingList([car], [b, a, late, soon]).section(ShoppingSection.toBuy).single.items, [soon, late, a, b]);
  });

  test('freeColors are the colours no category uses, in order', () {
    expect(ShoppingList([car, home], const []).freeColors, CategoryColor.values.skip(2));
    expect(const ShoppingList([], []).freeColors, CategoryColor.values);
  });
}
