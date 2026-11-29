import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/presentation/recurring_tasks_page.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/fakes/in_memory_todo_repository.dart';
import '../../../support/finders.dart';
import '../../../support/pump_app.dart';

Future<void> _pump(WidgetTester tester, {InMemoryTodoRepository? todo}) async {
  await pumpApp(tester, const RecurringTasksPage(), todo: todo ?? InMemoryTodoRepository());
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the title and a section for every weekday, Monday first', (tester) async {
    await _pump(tester);

    expect(textOf(tester, TestIds.todoRecurringTitle), 'Zadania powtarzalne');
    expect(byId(TestIds.todoRecurringBackIcon), findsOneWidget);
    expect(textOf(tester, TestIds.todoRecurringSectionTitle(DateTime.monday)), 'Poniedziałek');
    expect(textOf(tester, TestIds.todoRecurringSectionTitle(DateTime.sunday)), 'Niedziela');
    expect(textOf(tester, TestIds.todoRecurringEmpty(DateTime.monday)), 'Brak zadań powtarzalnych');
  });

  testWidgets('adds a recurring task with an optional time to a weekday', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);
    final monday = DateTime.monday;
    expect(textOf(tester, TestIds.todoRecurringTimeInput(monday)), 'Od');

    await tester.enterText(byId(TestIds.todoRecurringInput(monday)), 'Siłownia');
    await _tap(tester, TestIds.todoRecurringTimeInput(monday));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoRecurringAdd(monday));

    final gym = repository.storedRecurring.single;
    expect((gym.title, gym.weekday, gym.time, gym.startDate), ('Siłownia', monday, TaskTime(10, 0), CalendarDate(2026, 11, 2)));
    expect(textOf(tester, TestIds.todoRecurringRowName(gym.id)), 'Siłownia');
    expect(textOf(tester, TestIds.todoRecurringRowDetails(gym.id)), '10:00');
    expect(textOf(tester, TestIds.todoRecurringTimeInput(monday)), 'Od', reason: 'the field resets');
    expect(byId(TestIds.todoRecurringEmpty(monday)), findsNothing);
  });

  testWidgets('adds a recurring task with a from–to time; "to" appears once "from" is set', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);
    final monday = DateTime.monday;
    expect(byId(TestIds.todoRecurringEndTimeInput(monday)), findsNothing);

    await tester.enterText(byId(TestIds.todoRecurringInput(monday)), 'Siłownia');
    await _tap(tester, TestIds.todoRecurringTimeInput(monday));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoRecurringEndTimeInput(monday)), 'Do');
    await _tap(tester, TestIds.todoRecurringEndTimeInput(monday));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoRecurringAdd(monday));

    final gym = repository.storedRecurring.single;
    expect((gym.time, gym.endTime), (TaskTime(10, 0), TaskTime(11, 0)));
    expect(textOf(tester, TestIds.todoRecurringRowDetails(gym.id)), '10:00 – 11:00');
    expect(byId(TestIds.todoRecurringEndTimeInput(monday)), findsNothing, reason: 'the fields reset');
  });

  testWidgets('the add button is disabled without a name', (tester) async {
    await _pump(tester);
    final button = find.descendant(of: byId(TestIds.todoRecurringAdd(DateTime.friday)), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(byId(TestIds.todoRecurringAddIcon(DateTime.friday)), findsOneWidget);
  });

  testWidgets('deletes a recurring task after confirming; archived ones are not listed', (tester) async {
    final gym = RecurringTaskBuilder().withId(1).withTitle('Siłownia').startingOn(CalendarDate(2026, 11, 2)).build();
    final old = RecurringTaskBuilder().withId(2).withTitle('Stare').endingOn(CalendarDate(2026, 10, 1)).build();
    final repository = InMemoryTodoRepository(recurring: [gym, old]);
    await _pump(tester, todo: repository);
    expect(byId(TestIds.todoRecurringRow(2)), findsNothing);
    expect(textOf(tester, TestIds.todoRecurringRowName(1)), 'Siłownia');
    expect(byId(TestIds.todoRecurringRowDetails(1)), findsNothing, reason: 'no time');

    await _tap(tester, TestIds.todoRecurringRowDelete(1));
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno usunąć zadanie powtarzalne „Siłownia”?');
    await _tap(tester, TestIds.confirmDialogYes);

    expect(repository.storedRecurring.map((r) => r.id), [2]);
    expect(byId(TestIds.todoRecurringRow(1)), findsNothing);
  });

  testWidgets('the back button closes the page', (tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const ValueKey<String>('test.open'),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecurringTasksPage())),
          child: const Text('open'),
        ),
      ),
      todo: InMemoryTodoRepository(),
    );
    await tester.tap(byId('test.open'));
    await tester.pumpAndSettle();
    expect(byId(TestIds.todoRecurringPage), findsOneWidget);

    await _tap(tester, TestIds.todoRecurringBack);
    expect(byId(TestIds.todoRecurringPage), findsNothing);
  });
}
