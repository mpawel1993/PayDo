import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_error.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_list.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder_planner.dart';

import '../../../support/builders/shopping_category_builder.dart';
import '../../../support/builders/shopping_item_builder.dart';
import '../../../support/random_data.dart';

void main() {
  final random = seededRandom(4);

  List<ShoppingCategory> categories() {
    final colors = [...CategoryColor.values]..shuffle(random);
    return [for (var i = 0; i < random.between(0, 8); i++) ShoppingCategoryBuilder().withId(i + 1).withColor(colors[i]).build()];
  }

  ShoppingItem item(int id, int categoryCount, CalendarDate around) {
    final b = ShoppingItemBuilder()
      ..withId(id)
      ..inCategory(random.between(1, categoryCount + 1)) // sometimes a category that does not exist
      ..withName(random.word())
      ..dueOn(random.chance(0.4) ? null : around.addDays(random.between(-10, 40)))
      ..withReminders({
        for (final r in ShoppingReminder.values)
          if (random.chance(0.3)) r,
      });
    switch (random.nextInt(3)) {
      case 1:
        b.checked();
      case 2:
        b.bought();
    }
    return b.build();
  }

  test('ShoppingList: sections split the items of known categories, each exactly once, sorted', () {
    for (var i = 0; i < propertyRuns; i++) {
      final cats = categories();
      final items = [for (var id = 1; id <= random.between(0, 30); id++) item(id, cats.length, CalendarDate(2026, 11, 6))];
      final list = ShoppingList(cats, items);
      final toBuy = list.section(ShoppingSection.toBuy);
      final bought = list.section(ShoppingSection.bought);

      expect(toBuy.map((e) => e.category), cats, reason: '"To buy" lists every category in order');
      expect(bought.every((e) => e.items.isNotEmpty), isTrue);
      final known = {for (final c in cats) c.id};
      final shown = [
        for (final e in [...toBuy, ...bought]) ...e.items,
      ];
      expect(shown.toSet(), items.where((i) => known.contains(i.categoryId)).toSet());
      expect(shown, hasLength(shown.toSet().length), reason: 'no item twice');
      for (final e in toBuy) {
        expect(e.items.every((i) => i.status != ShoppingStatus.bought && i.categoryId == e.category.id), isTrue);
      }
      for (final e in [...toBuy, ...bought]) {
        for (var k = 1; k < e.items.length; k++) {
          final (a, b) = (e.items[k - 1], e.items[k]);
          final ordered = switch ((a.dueDate, b.dueDate)) {
            (final x?, final y?) => x.isBefore(y) || (x == y && a.name.toLowerCase().compareTo(b.name.toLowerCase()) <= 0),
            (_?, null) => true,
            (null, _?) => false,
            _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()) <= 0,
          };
          expect(ordered, isTrue, reason: '$a before $b');
        }
      }
      expect({...list.freeColors, ...cats.map((c) => c.color)}, CategoryColor.values.toSet());
      expect(list.freeColors.any((c) => cats.any((cat) => cat.color == c)), isFalse);
    }
  });

  test('status: the checkbox ticks only an item to buy; ticking twice returns to "to buy"', () {
    for (final s in ShoppingStatus.values) {
      expect(s.toggled, s == ShoppingStatus.toBuy ? ShoppingStatus.checked : ShoppingStatus.toBuy);
    }
    expect(ShoppingStatus.toBuy.toggled.toggled, ShoppingStatus.toBuy);
  });

  test('names: trimmed within limits or a ShoppingError, never anything else', () {
    for (var i = 0; i < propertyRuns; i++) {
      final name = random.name();
      try {
        final valid = ShoppingItem.validateName(name);
        expect(valid, name.trim());
        expect(valid.length, inInclusiveRange(1, ShoppingItem.maxNameLength));
      } on ShoppingError catch (e) {
        expect(e, anyOf(isA<EmptyShoppingName>(), isA<ShoppingNameTooLong>()), reason: name);
      }
    }
  });

  test('ShoppingReminderPlanner: sorted, after now, within the horizon, capped, only items still to buy', () {
    for (var i = 0; i < propertyRuns; i++) {
      final now = random.date(fromYear: 2024, toYear: 2030).atMinute(random.between(0, 24 * 60 - 1));
      final planner = ShoppingReminderPlanner(horizonDays: random.between(1, 40), maxReminders: random.between(1, 30));
      final items = [for (var id = 1; id <= random.between(0, 30); id++) item(id, 3, CalendarDate.fromDateTime(now))];

      final plan = planner.plan(items: items, now: now);

      expect(plan.length, lessThanOrEqualTo(planner.maxReminders));
      for (var k = 0; k < plan.length; k++) {
        final n = plan[k];
        expect(n.at.isAfter(now), isTrue);
        expect(n.at.isAfter(now.add(Duration(days: planner.horizonDays))), isFalse);
        expect(n.item.status, ShoppingStatus.toBuy);
        expect(n.at.hour, 9);
        expect(n.item.reminders.any((r) => r.at(n.item.dueDate!) == n.at), isTrue);
        if (k > 0) expect(plan[k - 1].at.isAfter(n.at), isFalse);
      }
    }
  });
}
