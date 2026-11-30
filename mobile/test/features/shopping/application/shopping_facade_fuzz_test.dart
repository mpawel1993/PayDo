import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/application/shopping_facade.dart';
import 'package:paydo/features/shopping/data/sqlite_shopping_repository.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_error.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';

import '../../../support/fuzz.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Random (often invalid) calls through the facade onto real SQLite: only ShoppingErrors, and the stored data always valid.
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  for (final seed in [41, 42, 43]) {
    test('the facade keeps every rule under random input (seed $seed)', () async {
      final random = seededRandom(seed);
      final facade = ShoppingFacade(SqliteShoppingRepository(db, now: () => DateTime.utc(2026, 11, 6)));
      final log = <String>[];

      for (var step = 0; step < propertyRuns; step++) {
        final list = await facade.list();
        final name = random.name(maxLength: random.pick([ShoppingCategory.maxNameLength, ShoppingItem.maxNameLength]));
        final color = random.pick(CategoryColor.values);
        final due = random.chance(0.4) ? null : CalendarDate(2026, 11, 6).addDays(random.between(-30, 60));
        final reminders = {
          for (final r in ShoppingReminder.values)
            if (random.chance(0.3)) r,
        };
        final Future<void> Function() action;
        switch (random.nextInt(8)) {
          case 0:
            log.add('addCategory "$name" $color');
            action = () => facade.addCategory(name, color);
          case 1 when list.categories.isNotEmpty:
            final c = random.pick(list.categories);
            log.add('editCategory ${c.id} "$name" $color');
            action = () => facade.editCategory(c, name: name, color: color);
          case 2 when list.categories.isNotEmpty && random.chance(0.2):
            final c = random.pick(list.categories);
            log.add('deleteCategory ${c.id}');
            action = () => facade.deleteCategory(c);
          case 3 || 4 when list.categories.isNotEmpty:
            final c = random.pick(list.categories);
            log.add('addItem ${c.id} "$name" $due $reminders');
            action = () => facade.addItem(c, name, dueDate: due, reminders: reminders);
          case 5 when list.items.isNotEmpty:
            final i = random.pick(list.items);
            log.add('editItem ${i.id} (${i.status}) "$name" $due $reminders');
            action = () => facade.editItem(i, name: name, dueDate: due, reminders: reminders);
          case 6 when list.items.isNotEmpty:
            final i = random.pick(list.items);
            final move = random.chance(0.4);
            log.add('${move ? 'moveToBought' : 'toggle'} ${i.id} (${i.status})');
            action = () => move ? facade.moveToBought(i) : facade.toggle(i);
          case 7 when list.items.isNotEmpty:
            final i = random.pick(list.items);
            log.add('deleteItem ${i.id}');
            action = () => facade.deleteItem(i);
          default:
            continue;
        }
        await expectOnlyDomainErrors(action, (e) => e is ShoppingError, log);

        final after = await facade.list();
        final reason = log.join('\n');
        expect(after.categories.length, lessThanOrEqualTo(CategoryColor.values.length), reason: reason);
        expect(after.categories.map((c) => c.color).toSet(), hasLength(after.categories.length), reason: 'colours unique\n$reason');
        for (final c in after.categories) {
          if (c.name case final n?) expect(n.length, inInclusiveRange(1, ShoppingCategory.maxNameLength), reason: reason);
          if (c.name case final n?) expect(n, n.trim(), reason: reason);
        }
        for (final i in after.items) {
          expect(i.name.length, inInclusiveRange(1, ShoppingItem.maxNameLength), reason: reason);
          expect(i.name, i.name.trim(), reason: reason);
          expect(i.reminders.isEmpty || i.dueDate != null, isTrue, reason: 'reminders need a due date\n$reason');
          expect(after.categories.any((c) => c.id == i.categoryId), isTrue, reason: 'no orphan items\n$reason');
        }
      }
    });
  }
}
