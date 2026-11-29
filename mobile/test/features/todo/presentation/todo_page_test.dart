import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/widgets/app_checkbox.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/week.dart';
import 'package:paydo/features/todo/presentation/todo_page.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';
import '../../../support/fakes/in_memory_todo_repository.dart';
import '../../../support/finders.dart';
import '../../../support/pump_app.dart';

// testNow is Friday 6 Nov 2026 10:00; its week is Mon 2 .. Sun 8 Nov.
final _mon = CalendarDate(2026, 11, 2);
final _wed = CalendarDate(2026, 11, 4);
final _week = Week.of(_mon);

Future<void> _pump(WidgetTester tester, {InMemoryTodoRepository? todo, Locale locale = const Locale('pl')}) async {
  await pumpApp(tester, const TodoPage(), todo: todo ?? InMemoryTodoRepository(), locale: locale);
  await tester.pumpAndSettle();
}

bool _checked(WidgetTester tester, CalendarDate day, String key) =>
    tester.widget<AppCheckbox>(find.ancestor(of: byId(TestIds.todoItemCheckbox(day.key, key)), matching: find.byType(AppCheckbox))).value;

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the header with the calendar and recurring buttons and the current week', (tester) async {
    await _pump(tester);

    expect(byId(TestIds.todoPage), findsOneWidget);
    expect(textOf(tester, TestIds.todoTitle), 'Todo');
    expect(byId(TestIds.todoJumpIcon), findsOneWidget);
    expect(textOf(tester, TestIds.todoRecurringButton), 'Powtarzalne');
    expect(textOf(tester, TestIds.todoWeekLabel), '02.11.2026 – 08.11.2026');
    for (final id in [TestIds.todoPreviousWeekIcon, TestIds.todoNextWeekIcon, TestIds.todoPager, TestIds.todoWeek(_week.key)]) {
      expect(byId(id), findsOneWidget);
    }
  });

  testWidgets('shows the seven days Monday..Sunday with an empty message and a plus button', (tester) async {
    await _pump(tester);

    expect(textOf(tester, TestIds.todoDayTitle(_mon.key)), 'Poniedziałek 02.11');
    expect(textOf(tester, TestIds.todoDayTitle(_wed.key)), 'Środa 04.11');
    expect(textOf(tester, TestIds.todoDayTitle(CalendarDate(2026, 11, 8).key)), 'Niedziela 08.11');
    expect(textOf(tester, TestIds.todoDayEmpty(_mon.key)), 'Brak zadań');
    for (final day in _week.days) {
      expect(byId(TestIds.todoDayAddIcon(day.key)), findsOneWidget);
    }
  });

  testWidgets('shows English names for the en locale', (tester) async {
    await _pump(tester, locale: const Locale('en'));
    expect(textOf(tester, TestIds.todoRecurringButton), 'Recurring');
    expect(textOf(tester, TestIds.todoDayTitle(_mon.key)), 'Monday 02.11');
    expect(textOf(tester, TestIds.todoDayEmpty(_mon.key)), 'No tasks');
  });

  testWidgets('lists one-time tasks with their time and recurring ones with a weekly tag; only one-time tasks can be deleted', (
    tester,
  ) async {
    final coffee = TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).at(8, 0).build();
    final gym = RecurringTaskBuilder()
        .withId(2)
        .withTitle('Siłownia')
        .onWeekday(DateTime.monday)
        .startingOn(_mon)
        .at(7, 0)
        .until(8, 30)
        .build();
    await _pump(
      tester,
      todo: InMemoryTodoRepository(tasks: [coffee], recurring: [gym]),
    );

    expect(textOf(tester, TestIds.todoItemName(_mon.key, 'r2')), 'Siłownia');
    expect(textOf(tester, TestIds.todoItemTime(_mon.key, 'r2')), '07:00 – 08:30');
    expect(textOf(tester, TestIds.todoItemWeeklyTag(_mon.key, 'r2')), 'co tydzień');
    expect(byId(TestIds.todoItemDelete(_mon.key, 'r2')), findsNothing);
    expect(textOf(tester, TestIds.todoItemName(_mon.key, 't1')), 'Kawa');
    expect(textOf(tester, TestIds.todoItemTime(_mon.key, 't1')), '08:00');
    expect(byId(TestIds.todoItemWeeklyTag(_mon.key, 't1')), findsNothing);
    expect(byId(TestIds.todoItemDeleteIcon(_mon.key, 't1')), findsOneWidget);
    expect(byId(TestIds.todoDayEmpty(_mon.key)), findsNothing);
  });

  testWidgets('tapping the checkbox or the row marks the task done and persists it', (tester) async {
    final repository = InMemoryTodoRepository(tasks: [TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).build()]);
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoItemCheckbox(_mon.key, 't1'));
    expect(_checked(tester, _mon, 't1'), isTrue);
    expect(repository.storedTasks.single.done, isTrue);
    expect(textWidget(tester, TestIds.todoItemName(_mon.key, 't1')).style?.decoration, TextDecoration.lineThrough);

    await _tap(tester, TestIds.todoItem(_mon.key, 't1'));
    expect(_checked(tester, _mon, 't1'), isFalse);
    expect(repository.storedTasks.single.done, isFalse);
  });

  testWidgets('the day plus button adds a task with an optional time to that day', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_wed.key));
    expect(textOf(tester, TestIds.todoAddDialogTitle), 'Nowe zadanie');
    expect(textOf(tester, TestIds.todoAddDialogDate), 'Środa 04.11.2026');
    expect(textOf(tester, TestIds.todoAddDialogTime), 'Od');
    expect(
      tester.widget<FilledButton>(find.descendant(of: byId(TestIds.todoAddDialogSave), matching: find.byType(FilledButton))).onPressed,
      isNull,
    );

    await tester.enterText(byId(TestIds.todoAddDialogName), 'Posprzątać pokój');
    await _tap(tester, TestIds.todoAddDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoAddDialogTime), '10:00', reason: 'the picker starts at the current time');
    await _tap(tester, TestIds.todoAddDialogSave);

    expect(byId(TestIds.todoAddDialog), findsNothing);
    final task = repository.storedTasks.single;
    expect((task.title, task.date, task.time), ('Posprzątać pokój', _wed, TaskTime(10, 0)));
    expect(textOf(tester, TestIds.todoItemName(_wed.key, 't${task.id}')), 'Posprzątać pokój');
    expect(textOf(tester, TestIds.todoItemTime(_wed.key, 't${task.id}')), '10:00');
  });

  testWidgets('the dialog takes an optional from–to time; "to" appears once "from" is set and starts an hour later', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    expect(textOf(tester, TestIds.todoAddDialogTime), 'Od');
    expect(byId(TestIds.todoAddDialogEndTime), findsNothing);

    await tester.enterText(byId(TestIds.todoAddDialogName), 'Spotkanie');
    await _tap(tester, TestIds.todoAddDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoAddDialogEndTime), 'Do');
    await _tap(tester, TestIds.todoAddDialogEndTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoAddDialogEndTime), '11:00');
    await _tap(tester, TestIds.todoAddDialogSave);

    final task = repository.storedTasks.single;
    expect((task.time, task.endTime), (TaskTime(10, 0), TaskTime(11, 0)));
    expect(textOf(tester, TestIds.todoItemTime(_mon.key, 't${task.id}')), '10:00 – 11:00');
  });

  testWidgets('clearing "from" also clears and hides "to"', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoAddDialogName), 'Spotkanie');
    await _tap(tester, TestIds.todoAddDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoAddDialogEndTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(byId(TestIds.todoAddDialogEndTimeClear), findsOneWidget);

    await _tap(tester, TestIds.todoAddDialogTimeClear);
    expect(byId(TestIds.todoAddDialogEndTime), findsNothing);
    await _tap(tester, TestIds.todoAddDialogSave);

    expect((repository.storedTasks.single.time, repository.storedTasks.single.endTime), (null, null));
  });

  testWidgets('the time can be cleared; a task without a time has no time line', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoAddDialogName), 'Kawa');
    await _tap(tester, TestIds.todoAddDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoAddDialogTimeClear);
    expect(textOf(tester, TestIds.todoAddDialogTime), 'Od');
    expect(byId(TestIds.todoAddDialogTimeClear), findsNothing);
    await _tap(tester, TestIds.todoAddDialogSave);

    final task = repository.storedTasks.single;
    expect(task.time, isNull);
    expect(byId(TestIds.todoItemTime(_mon.key, 't${task.id}')), findsNothing);
  });

  testWidgets('cancelling the dialog adds nothing', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoAddDialogName), 'Kawa');
    await _tap(tester, TestIds.todoAddDialogCancel);

    expect(byId(TestIds.todoAddDialog), findsNothing);
    expect(repository.storedTasks, isEmpty);
  });

  testWidgets('a one-time task is deleted after confirming', (tester) async {
    final repository = InMemoryTodoRepository(tasks: [TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).build()]);
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoItemDelete(_mon.key, 't1'));
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno usunąć zadanie „Kawa”?');
    await _tap(tester, TestIds.confirmDialogNo);
    expect(repository.storedTasks, hasLength(1));

    await _tap(tester, TestIds.todoItemDelete(_mon.key, 't1'));
    await _tap(tester, TestIds.confirmDialogYes);
    expect(repository.storedTasks, isEmpty);
    expect(byId(TestIds.todoItem(_mon.key, 't1')), findsNothing);
  });

  testWidgets('the arrows and swiping change the week; the next week starts empty', (tester) async {
    final repository = InMemoryTodoRepository(tasks: [TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).build()]);
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoNextWeek);
    expect(textOf(tester, TestIds.todoWeekLabel), '09.11.2026 – 15.11.2026');
    final next = _mon.addDays(7);
    expect(textOf(tester, TestIds.todoDayEmpty(next.key)), 'Brak zadań');

    await _tap(tester, TestIds.todoPreviousWeek);
    expect(textOf(tester, TestIds.todoWeekLabel), '02.11.2026 – 08.11.2026');

    await tester.drag(byId(TestIds.todoPager), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoWeekLabel), '09.11.2026 – 15.11.2026');
    await tester.drag(byId(TestIds.todoPager), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoWeekLabel), '02.11.2026 – 08.11.2026');
  });

  testWidgets('the calendar button jumps to the week of the picked date', (tester) async {
    await _pump(tester);

    await _tap(tester, TestIds.todoJump);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(textOf(tester, TestIds.todoWeekLabel), '16.11.2026 – 22.11.2026');
    expect(byId(TestIds.todoDay(CalendarDate(2026, 11, 20).key)), findsOneWidget);
  });

  testWidgets('the target button, left of the calendar, goes back to the current week; disabled while on it', (tester) async {
    await _pump(tester);
    final button = find.descendant(of: byId(TestIds.todoCurrentWeek), matching: find.byType(TextButton));
    expect(byId(TestIds.todoCurrentWeekIcon), findsOneWidget);
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    expect(tester.getCenter(byId(TestIds.todoCurrentWeek)).dx, lessThan(tester.getCenter(byId(TestIds.todoJump)).dx));

    await _tap(tester, TestIds.todoNextWeek);
    await _tap(tester, TestIds.todoNextWeek);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    await _tap(tester, TestIds.todoCurrentWeek);
    expect(textOf(tester, TestIds.todoWeekLabel), '02.11.2026 – 08.11.2026');

    await _tap(tester, TestIds.todoJump);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoCurrentWeek);
    expect(textOf(tester, TestIds.todoWeekLabel), '02.11.2026 – 08.11.2026');
    expect(byId(TestIds.todoWeek(_week.key)), findsOneWidget);
  });

  testWidgets('the recurring button opens the recurring tasks page', (tester) async {
    await _pump(tester);

    await _tap(tester, TestIds.todoRecurringButton);

    expect(byId(TestIds.todoRecurringPage), findsOneWidget);
  });
}
