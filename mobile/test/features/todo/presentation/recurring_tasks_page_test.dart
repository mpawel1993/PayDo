import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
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

Color? _yesColor(WidgetTester tester) {
  final finder = find.descendant(of: byId(TestIds.confirmDialogYes), matching: find.byType(FilledButton));
  final style = tester.widget<FilledButton>(finder).style ?? FilledButtonTheme.of(tester.element(finder)).style!;
  return style.backgroundColor!.resolve({});
}

String _fieldText(WidgetTester tester, String id) =>
    tester.widget<TextField>(find.descendant(of: byId(id), matching: find.byType(TextField))).controller!.text;

void main() {
  const monday = DateTime.monday;

  testWidgets('shows the title and a section with a plus button for every weekday, Monday first', (tester) async {
    await _pump(tester);

    expect(textOf(tester, TestIds.todoRecurringTitle), 'Zadania powtarzalne');
    expect(byId(TestIds.todoRecurringBackIcon), findsOneWidget);
    expect(textOf(tester, TestIds.todoRecurringSectionTitle(monday)), 'Poniedziałek');
    expect(textOf(tester, TestIds.todoRecurringSectionTitle(DateTime.sunday)), 'Niedziela');
    expect(textOf(tester, TestIds.todoRecurringEmpty(monday)), 'Brak zadań powtarzalnych');
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      expect(byId(TestIds.todoRecurringAddIcon(weekday)), findsOneWidget);
    }
  });

  testWidgets('the plus button adds a recurring task with a from–to time and a description', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoRecurringAdd(monday));
    expect(textOf(tester, TestIds.todoTaskDialogTitle), 'Nowe zadanie powtarzalne');
    expect(textOf(tester, TestIds.todoTaskDialogDate), 'Co tydzień: Poniedziałek');
    expect(
      tester.widget<FilledButton>(find.descendant(of: byId(TestIds.todoTaskDialogSave), matching: find.byType(FilledButton))).onPressed,
      isNull,
    );

    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Siłownia');
    await tester.enterText(byId(TestIds.todoTaskDialogDescription), 'Nogi');
    await _tap(tester, TestIds.todoTaskDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoTaskDialogEndTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoTaskDialogSave);

    final gym = repository.storedRecurring.single;
    expect(
      (gym.title, gym.weekday, gym.time, gym.endTime, gym.description, gym.startDate),
      ('Siłownia', monday, TaskTime(10, 0), TaskTime(11, 0), 'Nogi', CalendarDate(2026, 11, 2)),
    );
    expect(textOf(tester, TestIds.todoRecurringRowName(gym.id)), 'Siłownia');
    expect(textOf(tester, TestIds.todoRecurringRowDetails(gym.id)), '10:00 – 11:00');
    expect(textOf(tester, TestIds.todoRecurringRowDescription(gym.id)), 'Nogi');
    expect(byId(TestIds.todoRecurringEmpty(monday)), findsNothing);
  });

  testWidgets('a recurring task takes a reminder too, shown as a bell and prefilled when editing', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoRecurringAdd(monday));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Siłownia');
    await _tap(tester, TestIds.todoTaskDialogReminder);
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.minutes30.name));
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.day1.name));
    await _tap(tester, TestIds.todoReminderDialogSave);
    await _tap(tester, TestIds.todoTaskDialogSave);

    final gym = repository.storedRecurring.single;
    expect(gym.reminders, {TaskReminder.minutes30, TaskReminder.day1});
    expect(byId(TestIds.todoRecurringRowReminderIcon(gym.id)), findsOneWidget);

    await _tap(tester, TestIds.todoRecurringRowEdit(gym.id));
    expect(textOf(tester, TestIds.todoTaskDialogReminder), '30 minut wcześniej, 1 dzień wcześniej');
  });

  testWidgets('the pencil edits a recurring task in a prefilled dialog', (tester) async {
    final gym = RecurringTaskBuilder()
        .withId(1)
        .withTitle('Siłownia')
        .at(18, 0)
        .withDescription('Nogi')
        .startingOn(CalendarDate(2026, 11, 2))
        .build();
    final repository = InMemoryTodoRepository(recurring: [gym]);
    await _pump(tester, todo: repository);
    expect(byId(TestIds.todoRecurringRowEditIcon(1)), findsOneWidget);

    await _tap(tester, TestIds.todoRecurringRowEdit(1));
    expect(textOf(tester, TestIds.todoTaskDialogTitle), 'Edytuj zadanie powtarzalne');
    expect(textOf(tester, TestIds.todoTaskDialogSave), 'Zapisz');
    expect(_fieldText(tester, TestIds.todoTaskDialogName), 'Siłownia');
    expect(_fieldText(tester, TestIds.todoTaskDialogDescription), 'Nogi');
    expect(textOf(tester, TestIds.todoTaskDialogTime), '18:00');

    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Bieganie');
    await tester.enterText(byId(TestIds.todoTaskDialogDescription), '');
    await _tap(tester, TestIds.todoTaskDialogSave);
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zapisać zmiany w zadaniu powtarzalnym „Siłownia”?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    expect(repository.storedRecurring.single, gym, reason: 'nothing saved before Yes');
    await _tap(tester, TestIds.confirmDialogYes);

    final edited = repository.storedRecurring.single;
    expect((edited.title, edited.time, edited.description), ('Bieganie', TaskTime(18, 0), null));
    expect(textOf(tester, TestIds.todoRecurringRowName(1)), 'Bieganie');
    expect(byId(TestIds.todoRecurringRowDescription(1)), findsNothing);
  });

  testWidgets('No in the edit confirmation keeps the recurring task unchanged', (tester) async {
    final gym = RecurringTaskBuilder().withId(1).withTitle('Siłownia').startingOn(CalendarDate(2026, 11, 2)).build();
    final repository = InMemoryTodoRepository(recurring: [gym]);
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoRecurringRowEdit(1));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Bieganie');
    await _tap(tester, TestIds.todoTaskDialogSave);
    await _tap(tester, TestIds.confirmDialogNo);

    expect(repository.storedRecurring, [gym]);
    expect(textOf(tester, TestIds.todoRecurringRowName(1)), 'Siłownia');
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
