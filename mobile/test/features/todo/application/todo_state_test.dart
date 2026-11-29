import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:paydo/core/notifications/notification_scheduler.dart';
import 'package:paydo/core/state/clock_state.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/application/todo_state.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';
import 'package:paydo/features/todo/domain/todo_window.dart';
import 'package:paydo/features/todo/domain/week.dart';

import '../../../support/builders/recurring_task_builder.dart';
import '../../../support/builders/todo_task_builder.dart';
import '../../../support/fakes/in_memory_settings_repository.dart';
import '../../../support/fakes/in_memory_todo_repository.dart';
import '../../../support/fakes/recording_notification_scheduler.dart';
import '../../../support/overrides.dart';

final _now = DateTime(2026, 11, 6, 10);
final _fri = CalendarDate(2026, 11, 6);
final _mon = CalendarDate(2026, 11, 2);
final _week = Week.of(_fri);

ProviderContainer _container([InMemoryTodoRepository? repository]) =>
    ProviderContainer.test(overrides: [...todoOverrides(repository ?? InMemoryTodoRepository()), clockOverride(_now)]);

void main() {
  setUpAll(initializeDateFormatting);

  group('week atoms', () {
    test('the current week and the window follow today', () {
      final c = _container();
      expect(c.read(currentWeekState), _week);
      expect(c.read(todoWindowState), TodoWindow.around(_fri));
      expect(c.read(selectedWeekState), _week);
    });

    test('previous() / next() move by a week and stop at the window bounds', () {
      final c = _container();
      final notifier = c.read(selectedWeekState.notifier);
      final window = c.read(todoWindowState);

      notifier.next();
      expect(c.read(selectedWeekState), _week.addWeeks(1));
      notifier
        ..previous()
        ..previous();
      expect(c.read(selectedWeekState), _week.addWeeks(-1));

      notifier.select(window.first);
      notifier.previous();
      expect(c.read(selectedWeekState), window.first);
      notifier.select(window.last);
      notifier.next();
      expect(c.read(selectedWeekState), window.last);
    });

    test('selectCurrent() goes back to the current week from anywhere', () {
      final c = _container();
      c.read(selectedWeekState.notifier).selectDate(CalendarDate(2036, 11, 6));

      c.read(selectedWeekState.notifier).selectCurrent();

      expect(c.read(selectedWeekState), _week);
    });

    test('selectDate() jumps to the week of any date in the window, up to 10 years ahead', () {
      final c = _container();
      c.read(selectedWeekState.notifier).selectDate(CalendarDate(2036, 11, 6));
      expect(c.read(selectedWeekState), Week.of(CalendarDate(2036, 11, 6)));

      c.read(selectedWeekState.notifier).selectDate(CalendarDate(2037, 1, 1));
      expect(c.read(selectedWeekState), Week.of(CalendarDate(2036, 11, 6)), reason: 'outside the window');
    });

    testWidgets('a new day in the same week keeps the selection; a new week selects it', (tester) async {
      var now = DateTime(2026, 11, 6, 23);
      final c = ProviderContainer.test(overrides: [...todoOverrides(InMemoryTodoRepository()), clockState.overrideWithValue(() => now)]);
      c.listen(selectedWeekState, (_, _) {});
      c.read(selectedWeekState.notifier)
        ..next()
        ..next();

      now = DateTime(2026, 11, 7, 0, 1);
      await tester.pump(const Duration(hours: 1));
      expect(c.read(selectedWeekState), _week.addWeeks(2));

      now = DateTime(2026, 11, 9, 0, 1);
      await tester.pump(const Duration(days: 2));
      expect(c.read(currentWeekState), _week.addWeeks(1));
      expect(c.read(selectedWeekState), _week.addWeeks(1));
      c.dispose(); // cancels the midnight timer before the pending-timer check
    });
  });

  group('weekPlanState', () {
    test('loads the week with one-time and recurring tasks', () async {
      final coffee = TodoTaskBuilder().withId(1).on(_mon).build();
      final gym = RecurringTaskBuilder().withId(2).onWeekday(DateTime.monday).startingOn(_mon).build();
      final c = _container(InMemoryTodoRepository(tasks: [coffee], recurring: [gym]));

      final plan = await c.read(weekPlanState(_week).future);

      expect(plan.itemsOn(_mon), [OneOffItem(coffee), RecurringItem(gym, _mon)]);
    });

    test('addTask() persists and shows the task with its time', () async {
      final repository = InMemoryTodoRepository();
      final c = _container(repository);
      await c.read(weekPlanState(_week).future);

      await c.read(weekPlanState(_week).notifier).addTask(_mon, 'Clean car', time: TaskTime(9, 30), endTime: TaskTime(10, 15));

      final item = (await c.read(weekPlanState(_week).future)).itemsOn(_mon).single;
      expect((item.title, item.time, item.endTime), ('Clean car', TaskTime(9, 30), TaskTime(10, 15)));
      expect(repository.storedTasks.single.title, 'Clean car');
    });

    test('toggle() flips a one-time task and a single recurring occurrence', () async {
      final coffee = TodoTaskBuilder().withId(1).on(_mon).build();
      final gym = RecurringTaskBuilder().withId(2).onWeekday(DateTime.monday).startingOn(_mon).build();
      final repository = InMemoryTodoRepository(tasks: [coffee], recurring: [gym]);
      final c = _container(repository);
      final notifier = c.read(weekPlanState(_week).notifier);
      await c.read(weekPlanState(_week).future);

      await notifier.toggle(OneOffItem(coffee));
      await notifier.toggle(RecurringItem(gym, _mon));

      expect((await c.read(weekPlanState(_week).future)).itemsOn(_mon).map((i) => i.done), [true, true]);
      expect(repository.storedTasks.single.done, isTrue);
      expect(repository.storedDone, {(2, _mon)});

      await notifier.toggle(RecurringItem(gym, _mon, done: true));
      expect(repository.storedDone, isEmpty);
    });

    test('editTask() updates the task in the plan and re-sorts by time', () async {
      final coffee = TodoTaskBuilder().withId(1).withTitle('Coffee').on(_mon).at(8, 0).build();
      final car = TodoTaskBuilder().withId(2).withTitle('Car').on(_mon).at(9, 0).build();
      final repository = InMemoryTodoRepository(tasks: [coffee, car]);
      final c = _container(repository);
      await c.read(weekPlanState(_week).future);

      await c
          .read(weekPlanState(_week).notifier)
          .editTask(OneOffItem(coffee), title: 'Coffee', time: TaskTime(10, 0), description: 'beans');

      final items = (await c.read(weekPlanState(_week).future)).itemsOn(_mon);
      expect(items.map((i) => (i.title, i.description)), [('Car', null), ('Coffee', 'beans')]);
      expect(repository.storedTasks.first.time, TaskTime(10, 0));
    });

    test('deleteTask() removes a one-time task', () async {
      final coffee = TodoTaskBuilder().withId(1).on(_mon).build();
      final repository = InMemoryTodoRepository(tasks: [coffee]);
      final c = _container(repository);
      await c.read(weekPlanState(_week).future);

      await c.read(weekPlanState(_week).notifier).deleteTask(OneOffItem(coffee));

      expect((await c.read(weekPlanState(_week).future)).itemsOn(_mon), isEmpty);
      expect(repository.storedTasks, isEmpty);
    });
  });

  group('recurringTasksState', () {
    test('add() and remove() update every week plan; archived tasks are not active', () async {
      final repository = InMemoryTodoRepository();
      final c = _container(repository);
      await c.read(recurringTasksState.future);
      await c.read(weekPlanState(_week).future);

      await c.read(recurringTasksState.notifier).add('Gym', DateTime.monday, time: TaskTime(7, 0), endTime: TaskTime(8, 0));
      final gym = repository.storedRecurring.single;
      expect(gym.endTime, TaskTime(8, 0));
      expect(c.read(activeRecurringTasksState).value, [gym]);
      expect((await c.read(weekPlanState(_week).future)).itemsOn(_mon), [RecurringItem(gym, _mon)]);

      await c.read(weekPlanState(_week).notifier).toggle(RecurringItem(gym, _mon));
      await c.read(recurringTasksState.notifier).remove(gym);

      await c.read(recurringTasksState.notifier).edit(repository.storedRecurring.single, title: 'Run', description: 'park');
      expect((await c.read(weekPlanState(_week).future)).itemsOn(_mon).single.description, 'park');
      expect(repository.storedRecurring.single.isArchived, isTrue);
      expect(c.read(activeRecurringTasksState).value, isEmpty);
      expect((await c.read(weekPlanState(_week).future)).itemsOn(_mon).single.done, isTrue, reason: 'done history stays');
    });
  });

  group('todoReminderSyncState', () {
    test('plans reminders on start and re-plans after every change', () async {
      final scheduler = RecordingNotificationScheduler();
      final repository = InMemoryTodoRepository();
      final c = ProviderContainer.test(
        overrides: [
          ...todoOverrides(repository, scheduler: scheduler),
          ...settingsOverrides(InMemorySettingsRepository()),
          clockOverride(_now),
        ],
      );
      c.listen(todoReminderSyncState, (_, _) {});
      await c.read(todoReminderSyncState.future);
      expect(scheduler.scheduled, isEmpty);
      final sat = CalendarDate(2026, 11, 7);
      final plan = c.read(weekPlanState(_week).notifier);
      await c.read(weekPlanState(_week).future);

      await plan.addTask(sat, 'Kawa', time: TaskTime(8, 0), reminders: {TaskReminder.hour1});
      await c.read(todoReminderSyncState.future);
      expect(scheduler.scheduled, [
        ScheduledNotification(id: 0, at: DateTime(2026, 11, 7, 7), title: 'Kawa', body: 'Zadanie: sobota, 7 listopada, godz. 08:00'),
      ]);

      final item = (await c.read(weekPlanState(_week).future)).itemsOn(sat).single as OneOffItem;
      await plan.editTask(item, title: 'Kawa', time: TaskTime(8, 0), reminders: {TaskReminder.hours2, TaskReminder.atStart});
      await c.read(todoReminderSyncState.future);
      expect(scheduler.scheduled.map((n) => n.at), [DateTime(2026, 11, 7, 6), DateTime(2026, 11, 7, 8)]);

      await plan.toggle((await c.read(weekPlanState(_week).future)).itemsOn(sat).single);
      await c.read(todoReminderSyncState.future);
      expect(scheduler.scheduled, isEmpty, reason: 'done tasks are not reminded');

      await c.read(recurringTasksState.notifier).add('Siłownia', DateTime.sunday, time: TaskTime(18, 0), reminders: {TaskReminder.atStart});
      await c.read(todoReminderSyncState.future);
      expect(scheduler.scheduled.first.at, DateTime(2026, 11, 8, 18));
      expect(repository.storedRecurring.single.reminders, {TaskReminder.atStart});
    });
  });
}
