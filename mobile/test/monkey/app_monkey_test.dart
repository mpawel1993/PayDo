import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/features/bills/domain/bill_template.dart';
import 'package:paydo/features/navigation/presentation/app_shell.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_item.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';

import '../support/fakes/in_memory_bills_repository.dart';
import '../support/fakes/in_memory_shopping_repository.dart';
import '../support/fakes/in_memory_todo_repository.dart';
import '../support/finders.dart';
import '../support/monkey.dart';
import '../support/pump_app.dart';
import '../support/random_data.dart';
import '../support/sample_data.dart';

/// Whatever a random user does, the app never throws or overflows, and the stored data keeps the domain rules.
void main() {
  final configs = [
    (name: 'phone, dark, pl', size: const Size(360, 640), palette: AppColors.dark, locale: 'pl'),
    (name: 'phone, light, en', size: const Size(360, 640), palette: AppColors.light, locale: 'en'),
    (name: 'phone landscape, dark, en', size: const Size(740, 360), palette: AppColors.dark, locale: 'en'),
    (name: 'tablet, light, pl', size: const Size(1280, 800), palette: AppColors.light, locale: 'pl'),
  ];
  final seeds = testSeed == 0 ? [101, 202] : [testSeed];

  for (final config in configs) {
    for (final seed in seeds) {
      testWidgets('monkey: ${config.name} (seed $seed)', (tester) async {
        tester.view.physicalSize = config.size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (bills, todo, shopping) = (sampleBills(), sampleTodo(), sampleShopping());
        await pumpApp(
          tester,
          const AppShell(),
          palette: config.palette,
          locale: Locale(config.locale),
          bills: bills,
          todo: todo,
          shopping: shopping,
        );
        await tester.pumpAndSettle();

        final monkey = Monkey(tester, seed);
        await monkey.run();
        await monkey.backToRoot();

        // Guards against a monkey stuck on one screen (it reaches ~100 distinct widgets in 600 steps).
        final tapped = {
          for (final line in monkey.log)
            if (line.contains(' tap ')) line.split(' tap ').last,
        };
        expect(tapped.length, greaterThan(monkeySteps ~/ 10), reason: 'too few distinct widgets reached: $tapped');

        expect(byId(TestIds.navigationShell), findsOneWidget, reason: 'back at the app shell');
        expect(tester.takeException(), isNull);
        _expectValid(bills, todo, shopping, monkey.log);
      });
    }
  }
}

void _expectValid(InMemoryBillsRepository bills, InMemoryTodoRepository todo, InMemoryShoppingRepository shopping, List<String> log) {
  final reason = log.join('\n');
  for (final t in bills.storedTemplates) {
    expect(
      t.name.trim().isNotEmpty && t.name.length <= BillTemplate.maxNameLength && t.name == t.name.trim(),
      isTrue,
      reason: '$t\n$reason',
    );
  }
  for (final t in todo.storedTasks) {
    expect(t.title.trim().isNotEmpty && t.title.length <= TodoTask.maxTitleLength, isTrue, reason: '$t\n$reason');
    if (t.endTime case final e?) expect(t.time != null && e.compareTo(t.time!) > 0, isTrue, reason: '$t\n$reason');
  }
  for (final r in todo.storedRecurring) {
    expect(r.title.trim().isNotEmpty && r.title.length <= TodoTask.maxTitleLength, isTrue, reason: '$r\n$reason');
  }
  final categories = shopping.storedCategories;
  expect(categories.map((c) => c.color).toSet(), hasLength(categories.length), reason: 'category colours unique\n$reason');
  for (final c in categories) {
    if (c.name case final n?) expect(n.trim().isNotEmpty && n.length <= ShoppingCategory.maxNameLength, isTrue, reason: '$c\n$reason');
  }
  for (final i in shopping.storedItems) {
    expect(i.name.trim().isNotEmpty && i.name.length <= ShoppingItem.maxNameLength, isTrue, reason: '$i\n$reason');
    expect(i.reminders.isEmpty || i.dueDate != null, isTrue, reason: '$i\n$reason');
    expect(categories.any((c) => c.id == i.categoryId), isTrue, reason: 'orphan $i\n$reason');
  }
}
