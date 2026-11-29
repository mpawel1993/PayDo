import 'package:collection/collection.dart';

import 'shopping_category.dart';
import 'shopping_item.dart';

typedef CategoryItems = ({ShoppingCategory category, List<ShoppingItem> items});

final class ShoppingList {
  const ShoppingList(this.categories, this.items);

  final List<ShoppingCategory> categories;
  final List<ShoppingItem> items;

  /// Categories in order with their items of [section]: dated items first by due date, then the rest; ties by name.
  /// "To buy" lists every category (items are added there); "Bought" only those with bought items.
  List<CategoryItems> section(ShoppingSection section) => [
    for (final category in categories)
      if (items.where((i) => i.categoryId == category.id && i.status.section == section).sorted(_byDueDateThenName) case final items
          when section == ShoppingSection.toBuy || items.isNotEmpty)
        (category: category, items: items),
  ];

  /// Colours no category uses yet, in [CategoryColor] order.
  List<CategoryColor> get freeColors => [
    for (final c in CategoryColor.values)
      if (!categories.any((category) => category.color == c)) c,
  ];

  static int _byDueDateThenName(ShoppingItem a, ShoppingItem b) => switch ((a.dueDate, b.dueDate)) {
    (final x?, final y?) when x != y => x.compareTo(y),
    (_?, null) => -1,
    (null, _?) => 1,
    _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  };

  @override
  bool operator ==(Object other) =>
      other is ShoppingList &&
      const ListEquality<ShoppingCategory>().equals(other.categories, categories) &&
      const ListEquality<ShoppingItem>().equals(other.items, items);

  @override
  int get hashCode => Object.hash(Object.hashAll(categories), Object.hashAll(items));
}
