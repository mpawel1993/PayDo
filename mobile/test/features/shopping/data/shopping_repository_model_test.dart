import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/data/sqlite_shopping_repository.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/shopping/domain/shopping_repository.dart';

import '../../../support/fakes/in_memory_shopping_repository.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Model-based: the same random operations on SQLite and on the in-memory fake used by the widget tests must give the same data.
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  for (final seed in [11, 12, 13]) {
    test('SQLite and the fake stay identical over random operations (seed $seed)', () async {
      final random = seededRandom(seed);
      final sqlite = SqliteShoppingRepository(db, now: () => DateTime.utc(2026, 11, 6));
      final fake = InMemoryShoppingRepository(categories: await sqlite.categories()); // the seeded categories
      final repos = <ShoppingRepository>[sqlite, fake];
      final log = <String>[];

      for (var step = 0; step < propertyRuns; step++) {
        final categories = await sqlite.categories();
        final items = await sqlite.items();
        final free = [
          for (final c in CategoryColor.values)
            if (!categories.any((cat) => cat.color == c)) c,
        ];
        CalendarDate? due() => random.chance(0.4) ? null : CalendarDate(2026, 11, 6).addDays(random.between(-30, 60));
        Set<ShoppingReminder> reminders() => {
          for (final r in ShoppingReminder.values)
            if (random.chance(0.3)) r,
        };

        final op = random.nextInt(8);
        switch (op) {
          case 0 when free.isNotEmpty:
            final (name, color) = (random.word(), random.pick(free));
            log.add('insertCategory $name $color');
            for (final r in repos) {
              await r.insertCategory(name: name, color: color);
            }
          case 1 when categories.isNotEmpty:
            final c = random.pick(categories);
            final color = random.pick([c.color, ...free]);
            final name = random.word();
            log.add('updateCategory ${c.id} $name $color');
            for (final r in repos) {
              await r.updateCategory(c.id, name: name, color: color);
            }
          case 2 when categories.isNotEmpty && random.chance(0.3):
            final c = random.pick(categories);
            log.add('deleteCategory ${c.id}');
            for (final r in repos) {
              await r.deleteCategory(c.id);
            }
          case 3 || 4 when categories.isNotEmpty:
            final (c, name, d) = (random.pick(categories), random.name().trim(), due());
            final rem = d == null ? <ShoppingReminder>{} : reminders();
            log.add('insertItem ${c.id} "$name" $d $rem');
            for (final r in repos) {
              await r.insertItem(categoryId: c.id, name: name, dueDate: d, reminders: rem);
            }
          case 5 when items.isNotEmpty:
            final (i, name, d) = (random.pick(items), random.word(), due());
            final rem = d == null ? <ShoppingReminder>{} : reminders();
            log.add('updateItem ${i.id} $name $d $rem');
            for (final r in repos) {
              await r.updateItem(i.id, name: name, dueDate: d, reminders: rem);
            }
          case 6 when items.isNotEmpty:
            final (i, s) = (random.pick(items), random.pick(ShoppingStatus.values));
            log.add('setItemStatus ${i.id} $s');
            for (final r in repos) {
              await r.setItemStatus(i.id, s);
            }
          case 7 when items.isNotEmpty:
            final i = random.pick(items);
            log.add('deleteItem ${i.id}');
            for (final r in repos) {
              await r.deleteItem(i.id);
            }
        }

        final reason = 'after ${log.length} ops, last: ${log.lastOrNull} (seed $seed)';
        expect(await fake.categories(), await sqlite.categories(), reason: reason);
        expect(await fake.items(), await sqlite.items(), reason: reason);
      }
      expect(log, isNotEmpty);
    });
  }
}
