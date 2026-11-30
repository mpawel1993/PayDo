import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/widgets/app_checkbox.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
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

bool _reminderChecked(WidgetTester tester, TaskReminder reminder) => tester
    .widget<AppCheckbox>(find.ancestor(of: byId(TestIds.todoReminderOptionCheckbox(reminder.name)), matching: find.byType(AppCheckbox)))
    .value;

bool _enabled(WidgetTester tester, String id) =>
    tester.widget<TextButton>(find.descendant(of: byId(id), matching: find.byType(TextButton))).onPressed != null;

Color? _yesColor(WidgetTester tester) {
  final finder = find.descendant(of: byId(TestIds.confirmDialogYes), matching: find.byType(FilledButton));
  final style = tester.widget<FilledButton>(finder).style ?? FilledButtonTheme.of(tester.element(finder)).style!;
  return style.backgroundColor!.resolve({});
}

String _fieldText(WidgetTester tester, String id) =>
    tester.widget<TextField>(find.descendant(of: byId(id), matching: find.byType(TextField))).controller!.text;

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

  testWidgets('the week range stays on one line on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester);

    final label = tester.renderObject<RenderParagraph>(find.descendant(of: byId(TestIds.todoWeekLabel), matching: find.byType(RichText)));
    expect(label.size.height, lessThan(AppFontSize.xl * 2), reason: 'one line, scaled down when it does not fit');
    expect(tester.getRect(byId(TestIds.todoWeekLabel)).right, lessThanOrEqualTo(tester.getRect(byId(TestIds.todoNextWeek)).left));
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
    expect(textOf(tester, TestIds.todoTaskDialogTitle), 'Nowe zadanie');
    expect(textOf(tester, TestIds.todoTaskDialogDate), 'Środa 04.11.2026');
    expect(textOf(tester, TestIds.todoTaskDialogTime), 'Od');
    expect(
      tester.widget<FilledButton>(find.descendant(of: byId(TestIds.todoTaskDialogSave), matching: find.byType(FilledButton))).onPressed,
      isNull,
    );

    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Posprzątać pokój');
    await _tap(tester, TestIds.todoTaskDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoTaskDialogTime), '10:00', reason: 'the picker starts at the current time');
    await _tap(tester, TestIds.todoTaskDialogSave);

    expect(byId(TestIds.todoTaskDialog), findsNothing);
    final task = repository.storedTasks.single;
    expect((task.title, task.date, task.time), ('Posprzątać pokój', _wed, TaskTime(10, 0)));
    expect(textOf(tester, TestIds.todoItemName(_wed.key, 't${task.id}')), 'Posprzątać pokój');
    expect(textOf(tester, TestIds.todoItemTime(_wed.key, 't${task.id}')), '10:00');
  });

  testWidgets('the dialog takes an optional from–to time; "to" appears once "from" is set and starts an hour later', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    expect(textOf(tester, TestIds.todoTaskDialogTime), 'Od');
    expect(byId(TestIds.todoTaskDialogEndTime), findsNothing);

    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Spotkanie');
    await _tap(tester, TestIds.todoTaskDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoTaskDialogEndTime), 'Do');
    await _tap(tester, TestIds.todoTaskDialogEndTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.todoTaskDialogEndTime), '11:00');
    await _tap(tester, TestIds.todoTaskDialogSave);

    final task = repository.storedTasks.single;
    expect((task.time, task.endTime), (TaskTime(10, 0), TaskTime(11, 0)));
    expect(textOf(tester, TestIds.todoItemTime(_mon.key, 't${task.id}')), '10:00 – 11:00');
  });

  testWidgets('clearing "from" also clears and hides "to"', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Spotkanie');
    await _tap(tester, TestIds.todoTaskDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoTaskDialogEndTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(byId(TestIds.todoTaskDialogEndTimeClear), findsOneWidget);

    await _tap(tester, TestIds.todoTaskDialogTimeClear);
    expect(byId(TestIds.todoTaskDialogEndTime), findsNothing);
    await _tap(tester, TestIds.todoTaskDialogSave);

    expect((repository.storedTasks.single.time, repository.storedTasks.single.endTime), (null, null));
  });

  testWidgets('the time can be cleared; a task without a time has no time line', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Kawa');
    await _tap(tester, TestIds.todoTaskDialogTime);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, TestIds.todoTaskDialogTimeClear);
    expect(textOf(tester, TestIds.todoTaskDialogTime), 'Od');
    expect(byId(TestIds.todoTaskDialogTimeClear), findsNothing);
    await _tap(tester, TestIds.todoTaskDialogSave);

    final task = repository.storedTasks.single;
    expect(task.time, isNull);
    expect(byId(TestIds.todoItemTime(_mon.key, 't${task.id}')), findsNothing);
  });

  testWidgets('a task with a description is marked with a chevron and expands on tap; one without has no chevron', (tester) async {
    final repository = InMemoryTodoRepository(
      tasks: [
        TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).withDescription('Dla gości w sobotę').build(),
        TodoTaskBuilder().withId(2).withTitle('Auto').on(_mon).build(),
      ],
    );
    await _pump(tester, todo: repository);
    expect(byId(TestIds.todoItemExpandIcon(_mon.key, 't1')), findsOneWidget);
    expect(byId(TestIds.todoItemExpandIcon(_mon.key, 't2')), findsNothing);
    expect(byId(TestIds.todoItemDescription(_mon.key, 't1')), findsNothing);

    await _tap(tester, TestIds.todoItem(_mon.key, 't1'));
    expect(textOf(tester, TestIds.todoItemDescription(_mon.key, 't1')), 'Dla gości w sobotę');
    expect(repository.storedTasks.first.done, isFalse, reason: 'tapping a described task expands it, the checkbox marks it done');

    await _tap(tester, TestIds.todoItem(_mon.key, 't1'));
    expect(byId(TestIds.todoItemDescription(_mon.key, 't1')), findsNothing);

    await _tap(tester, TestIds.todoItemCheckbox(_mon.key, 't1'));
    expect(repository.storedTasks.first.done, isTrue);
  });

  testWidgets('the dialog takes an optional description', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Kawa');
    await tester.enterText(byId(TestIds.todoTaskDialogDescription), 'Dla gości');
    await _tap(tester, TestIds.todoTaskDialogSave);

    final task = repository.storedTasks.single;
    expect(task.description, 'Dla gości');
    expect(byId(TestIds.todoItemExpandIcon(_mon.key, 't${task.id}')), findsOneWidget);
  });

  testWidgets('the dialog takes several reminders picked from presets; the row shows a bell', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_wed.key));
    expect(textOf(tester, TestIds.todoTaskDialogReminder), 'Przypomnienie');
    expect(byId(TestIds.todoTaskDialogReminderClear), findsNothing);
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Dentysta');
    await _tap(tester, TestIds.todoTaskDialogReminder);

    expect(textOf(tester, TestIds.todoReminderDialogTitle), 'Przypomnij mi');
    expect(
      [for (final r in TaskReminder.values) textOf(tester, TestIds.todoReminderOption(r.name))],
      [
        'W chwili rozpoczęcia',
        '15 minut wcześniej',
        '30 minut wcześniej',
        '1 godzinę wcześniej',
        '2 godziny wcześniej',
        '1 dzień wcześniej',
        '1 tydzień wcześniej',
      ],
    );
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.week1.name));
    await _tap(tester, TestIds.todoReminderOptionCheckbox(TaskReminder.day1.name));
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.atStart.name));
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.hour1.name));
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.hour1.name));
    expect(_reminderChecked(tester, TaskReminder.hour1), isFalse, reason: 'a second tap unticks');
    expect(_reminderChecked(tester, TaskReminder.week1), isTrue);
    await _tap(tester, TestIds.todoReminderDialogSave);

    expect(byId(TestIds.todoReminderDialog), findsNothing);
    expect(textOf(tester, TestIds.todoTaskDialogReminder), 'W chwili rozpoczęcia, 1 dzień wcześniej, 1 tydzień wcześniej');
    expect(byId(TestIds.todoTaskDialogReminderClear), findsOneWidget);
    await _tap(tester, TestIds.todoTaskDialogSave);

    final task = repository.storedTasks.single;
    expect(task.title, 'Dentysta');
    expect(task.reminders, {TaskReminder.atStart, TaskReminder.day1, TaskReminder.week1});
    expect(byId(TestIds.todoItemReminderIcon(_wed.key, 't${task.id}')), findsOneWidget);
  });

  testWidgets('cancelling the reminder list keeps the previous choice', (tester) async {
    await _pump(tester);
    await _tap(tester, TestIds.todoDayAdd(_wed.key));
    await _tap(tester, TestIds.todoTaskDialogReminder);
    await _tap(tester, TestIds.todoReminderOption(TaskReminder.day1.name));
    await _tap(tester, TestIds.todoReminderDialogCancel);

    expect(byId(TestIds.todoReminderDialog), findsNothing);
    expect(textOf(tester, TestIds.todoTaskDialogReminder), 'Przypomnienie');
  });

  testWidgets('editing prefills the reminder; clearing it removes the reminder and the bell', (tester) async {
    final repository = InMemoryTodoRepository(
      tasks: [
        TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).withReminders({TaskReminder.day1}).build(),
      ],
    );
    await _pump(tester, todo: repository);
    expect(byId(TestIds.todoItemReminderIcon(_mon.key, 't1')), findsOneWidget);

    await _tap(tester, TestIds.todoItemEdit(_mon.key, 't1'));
    expect(textOf(tester, TestIds.todoTaskDialogReminder), '1 dzień wcześniej');
    await _tap(tester, TestIds.todoTaskDialogReminderClear);
    expect(textOf(tester, TestIds.todoTaskDialogReminder), 'Przypomnienie');
    await _tap(tester, TestIds.todoTaskDialogSave);
    await _tap(tester, TestIds.confirmDialogYes);

    expect(repository.storedTasks.single.reminders, isEmpty);
    expect(byId(TestIds.todoItemReminderIcon(_mon.key, 't1')), findsNothing);
  });

  testWidgets('the pencil edits a one-time task in a prefilled dialog; clearing the description removes it', (tester) async {
    final repository = InMemoryTodoRepository(
      tasks: [TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).at(8, 0).until(9, 0).withDescription('Dla gości').build()],
    );
    await _pump(tester, todo: repository);
    expect(byId(TestIds.todoItemEditIcon(_mon.key, 't1')), findsOneWidget);

    await _tap(tester, TestIds.todoItemEdit(_mon.key, 't1'));
    expect(textOf(tester, TestIds.todoTaskDialogTitle), 'Edytuj zadanie');
    expect(textOf(tester, TestIds.todoTaskDialogDate), 'Poniedziałek 02.11.2026');
    expect(textOf(tester, TestIds.todoTaskDialogSave), 'Zapisz');
    expect(_fieldText(tester, TestIds.todoTaskDialogName), 'Kawa');
    expect(_fieldText(tester, TestIds.todoTaskDialogDescription), 'Dla gości');
    expect(textOf(tester, TestIds.todoTaskDialogTime), '08:00');
    expect(textOf(tester, TestIds.todoTaskDialogEndTime), '09:00');

    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Kawa ziarnista');
    await tester.enterText(byId(TestIds.todoTaskDialogDescription), '');
    await _tap(tester, TestIds.todoTaskDialogEndTimeClear);
    await _tap(tester, TestIds.todoTaskDialogSave);
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zapisać zmiany w zadaniu „Kawa”?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    expect(repository.storedTasks.single.title, 'Kawa', reason: 'nothing saved before Yes');
    await _tap(tester, TestIds.confirmDialogYes);

    final task = repository.storedTasks.single;
    expect((task.title, task.time, task.endTime, task.description), ('Kawa ziarnista', TaskTime(8, 0), null, null));
    expect(textOf(tester, TestIds.todoItemName(_mon.key, 't1')), 'Kawa ziarnista');
    expect(byId(TestIds.todoItemExpandIcon(_mon.key, 't1')), findsNothing);
  });

  testWidgets('a done task is read-only: the pencil is disabled until it is unticked', (tester) async {
    final repository = InMemoryTodoRepository(tasks: [TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).done().build()]);
    await _pump(tester, todo: repository);

    expect(_enabled(tester, TestIds.todoItemEdit(_mon.key, 't1')), isFalse);
    await tester.tap(byId(TestIds.todoItemEdit(_mon.key, 't1')));
    await tester.pumpAndSettle();
    expect(byId(TestIds.todoTaskDialog), findsNothing);
    expect(_checked(tester, _mon, 't1'), isTrue, reason: 'a tap on a disabled button does not reach the row');

    await _tap(tester, TestIds.todoItemCheckbox(_mon.key, 't1'));
    expect(_enabled(tester, TestIds.todoItemEdit(_mon.key, 't1')), isTrue);
  });

  testWidgets('No in the edit confirmation keeps the task unchanged', (tester) async {
    final coffee = TodoTaskBuilder().withId(1).withTitle('Kawa').on(_mon).build();
    final repository = InMemoryTodoRepository(tasks: [coffee]);
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoItemEdit(_mon.key, 't1'));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Herbata');
    await _tap(tester, TestIds.todoTaskDialogSave);
    await _tap(tester, TestIds.confirmDialogNo);

    expect(byId(TestIds.confirmDialog), findsNothing);
    expect(repository.storedTasks, [coffee]);
    expect(textOf(tester, TestIds.todoItemName(_mon.key, 't1')), 'Kawa');
  });

  testWidgets('adding a task needs no confirmation', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Kawa');
    await _tap(tester, TestIds.todoTaskDialogSave);

    expect(byId(TestIds.confirmDialog), findsNothing);
    expect(repository.storedTasks.single.title, 'Kawa');
  });

  testWidgets('recurring occurrences expand to their description but are edited on the recurring page', (tester) async {
    final gym = RecurringTaskBuilder().withId(2).withTitle('Siłownia').startingOn(_mon).withDescription('Nogi').build();
    await _pump(tester, todo: InMemoryTodoRepository(recurring: [gym]));

    expect(byId(TestIds.todoItemEdit(_mon.key, 'r2')), findsNothing);
    await _tap(tester, TestIds.todoItem(_mon.key, 'r2'));
    expect(textOf(tester, TestIds.todoItemDescription(_mon.key, 'r2')), 'Nogi');
  });

  testWidgets('cancelling the dialog adds nothing', (tester) async {
    final repository = InMemoryTodoRepository();
    await _pump(tester, todo: repository);

    await _tap(tester, TestIds.todoDayAdd(_mon.key));
    await tester.enterText(byId(TestIds.todoTaskDialogName), 'Kawa');
    await _tap(tester, TestIds.todoTaskDialogCancel);

    expect(byId(TestIds.todoTaskDialog), findsNothing);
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
