import 'builders/bill_template_builder.dart';
import 'builders/recurring_task_builder.dart';
import 'builders/shopping_category_builder.dart';
import 'builders/shopping_item_builder.dart';
import 'builders/todo_task_builder.dart';
import 'fakes/in_memory_bills_repository.dart';
import 'fakes/in_memory_shopping_repository.dart';
import 'fakes/in_memory_todo_repository.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_reminder.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';

// testNow is Friday 6 Nov 2026 10:00; data on screen in every state (done, paid, overdue, ticked, bought, with reminders).
InMemoryBillsRepository sampleBills() => InMemoryBillsRepository(
  templates: [
    BillTemplateBuilder().withId(1).withName('Prąd').startingAt(YearMonth(2026, 1)).withDueDay(3).build(),
    BillTemplateBuilder().withId(2).withName('Woda').startingAt(YearMonth(2026, 1)).withDueDay(20).build(),
    BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(YearMonth(2026, 11)).build(),
  ],
);

InMemoryTodoRepository sampleTodo() => InMemoryTodoRepository(
  tasks: [
    TodoTaskBuilder().withId(1).withTitle('Coffee').on(CalendarDate(2026, 11, 6)).at(8, 0).until(9, 0).build(),
    TodoTaskBuilder().withId(2).withTitle('Car').on(CalendarDate(2026, 11, 6)).withDescription('Oil').withReminders({
      TaskReminder.day1,
    }).build(),
    TodoTaskBuilder().withId(3).withTitle('Done').on(CalendarDate(2026, 11, 4)).done().build(),
  ],
  recurring: [RecurringTaskBuilder().withId(4).withTitle('Gym').build()],
);

InMemoryShoppingRepository sampleShopping() => InMemoryShoppingRepository(
  categories: [
    ShoppingCategoryBuilder().withId(1).preset(CategoryPreset.groceries).build(),
    ShoppingCategoryBuilder().withId(2).withName('Car').withColor(CategoryColor.yellow).build(),
  ],
  items: [
    ShoppingItemBuilder().withId(5).withName('Milk').dueOn(CalendarDate(2026, 11, 20)).withReminders({ShoppingReminder.day1}).build(),
    ShoppingItemBuilder().withId(6).inCategory(2).withName('Oil').checked().build(),
    ShoppingItemBuilder().withId(7).withName('Bread').bought().build(),
  ],
);
