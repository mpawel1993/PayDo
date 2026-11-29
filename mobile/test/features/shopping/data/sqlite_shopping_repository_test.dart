import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/shopping/data/sqlite_shopping_repository.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../support/open_test_database.dart';

void main() {
  late AppDatabase db;
  late SqliteShoppingRepository repository;
  final now = DateTime.utc(2026, 11, 6, 9);
  final due = CalendarDate(2026, 12, 5);

  setUp(() async {
    db = await openTestDatabase();
    repository = SqliteShoppingRepository(db, now: () => now);
  });
  tearDown(() async => db.close());

  group('categories', () {
    test('a fresh database has the four seeded categories, each in its own colour', () async {
      expect(await repository.categories(), const [
        ShoppingCategory(id: 1, preset: CategoryPreset.groceries, color: CategoryColor.emerald),
        ShoppingCategory(id: 2, preset: CategoryPreset.drugstore, color: CategoryColor.sky),
        ShoppingCategory(id: 3, preset: CategoryPreset.home, color: CategoryColor.orange),
        ShoppingCategory(id: 4, preset: CategoryPreset.other, color: CategoryColor.violet),
      ]);
    });

    test('insertCategory() assigns an id and round-trips', () async {
      final car = await repository.insertCategory(name: 'Car', color: CategoryColor.pink);

      expect(car, ShoppingCategory(id: car.id, name: 'Car', color: CategoryColor.pink));
      expect((await repository.categories()).last, car);
      expect(
        (await db.db.query(SqliteShoppingRepository.categoriesTable, where: 'id = ?', whereArgs: [car.id])).single['created_at'],
        now.millisecondsSinceEpoch,
      );
    });

    test('updateCategory() renames a seeded category (the name wins over the preset) and changes its colour', () async {
      await repository.updateCategory(1, name: 'Food', color: CategoryColor.red);

      expect(
        (await repository.categories()).first,
        const ShoppingCategory(id: 1, name: 'Food', preset: CategoryPreset.groceries, color: CategoryColor.red),
      );
    });

    test('two categories cannot share a colour', () async {
      expect(() => repository.insertCategory(name: 'Car', color: CategoryColor.emerald), throwsA(isA<DatabaseException>()));
    });

    test('deleteCategory() deletes its items too', () async {
      await repository.insertItem(categoryId: 1, name: 'Milk');
      final soap = await repository.insertItem(categoryId: 2, name: 'Soap');

      await repository.deleteCategory(1);

      expect((await repository.categories()).map((c) => c.id), [2, 3, 4]);
      expect(await repository.items(), [soap]);
    });
  });

  group('items', () {
    test('insertItem() assigns an id and round-trips with due date and reminders; items() is ordered by id', () async {
      final milk = await repository.insertItem(
        categoryId: 1,
        name: 'Milk',
        dueDate: due,
        reminders: {ShoppingReminder.day1, ShoppingReminder.onDueDay},
      );
      final soap = await repository.insertItem(categoryId: 2, name: 'Soap');

      expect(
        milk,
        ShoppingItem(id: milk.id, categoryId: 1, name: 'Milk', dueDate: due, reminders: {ShoppingReminder.onDueDay, ShoppingReminder.day1}),
      );
      expect(await repository.items(), [milk, soap]);
      final row = (await db.db.query(SqliteShoppingRepository.itemsTable, where: 'id = ?', whereArgs: [milk.id])).single;
      expect(row['reminder'], 'onDueDay,day1');
      expect(row['status'], 'toBuy');
      expect(row['created_at'], now.millisecondsSinceEpoch);
    });

    test('updateItem() replaces the name, due date and reminders; keeps the category and status', () async {
      final milk = await repository.insertItem(categoryId: 1, name: 'Milk', dueDate: due, reminders: {ShoppingReminder.day1});
      await repository.setItemStatus(milk.id, ShoppingStatus.checked);

      await repository.updateItem(milk.id, name: 'Oat milk');

      expect(await repository.items(), [ShoppingItem(id: milk.id, categoryId: 1, name: 'Oat milk', status: ShoppingStatus.checked)]);
    });

    test('setItemStatus() and deleteItem()', () async {
      final milk = await repository.insertItem(categoryId: 1, name: 'Milk');
      final soap = await repository.insertItem(categoryId: 2, name: 'Soap');

      await repository.setItemStatus(milk.id, ShoppingStatus.bought);
      await repository.deleteItem(soap.id);

      expect(await repository.items(), [milk.withStatus(ShoppingStatus.bought)]);
    });

    test('an item needs an existing category', () async {
      expect(() => repository.insertItem(categoryId: 99, name: 'Ghost'), throwsA(isA<DatabaseException>()));
    });
  });
}
