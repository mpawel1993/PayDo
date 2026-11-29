import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/state/today_state.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/recurring_task.dart';
import '../domain/task_reminder.dart';
import '../domain/task_time.dart';
import '../domain/todo_item.dart';
import '../domain/todo_window.dart';
import '../domain/week.dart';
import '../domain/week_plan.dart';
import 'todo_providers.dart';

final currentWeekState = Provider<Week>((ref) => Week.of(ref.watch(todayState)));

final todoWindowState = Provider<TodoWindow>((ref) => TodoWindow.around(ref.watch(todayState)));

final selectedWeekState = NotifierProvider<SelectedWeekNotifier, Week>(SelectedWeekNotifier.new);

class SelectedWeekNotifier extends Notifier<Week> {
  /// Watches the week, not the day, so a new day keeps the selection.
  @override
  Week build() => ref.watch(currentWeekState);

  void select(Week week) {
    if (ref.read(todoWindowState).contains(week)) state = week;
  }

  void selectDate(CalendarDate date) => select(Week.of(date));

  void selectCurrent() => select(ref.read(currentWeekState));

  void previous() => select(state.addWeeks(-1));

  void next() => select(state.addWeeks(1));
}

final recurringTasksState = AsyncNotifierProvider<RecurringTasksNotifier, List<RecurringTask>>(RecurringTasksNotifier.new);

class RecurringTasksNotifier extends AsyncNotifier<List<RecurringTask>> {
  @override
  Future<List<RecurringTask>> build() async => (await ref.watch(todoFacadeProvider.future)).recurringTasks();

  Future<void> add(
    String title,
    int weekday, {
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final facade = await ref.read(todoFacadeProvider.future);
    await facade.addRecurring(title, weekday, time: time, endTime: endTime, description: description, reminders: reminders);
    state = AsyncData(await facade.recurringTasks());
    ref.invalidate(todoReminderSyncState);
  }

  Future<void> edit(
    RecurringTask task, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final facade = await ref.read(todoFacadeProvider.future);
    await facade.updateRecurring(task, title: title, time: time, endTime: endTime, description: description, reminders: reminders);
    state = AsyncData(await facade.recurringTasks());
    ref.invalidate(todoReminderSyncState);
  }

  Future<void> remove(RecurringTask task) async {
    final facade = await ref.read(todoFacadeProvider.future);
    await facade.removeRecurring(task);
    state = AsyncData(await facade.recurringTasks());
    ref.invalidate(todoReminderSyncState);
  }
}

final activeRecurringTasksState = Provider<AsyncValue<List<RecurringTask>>>(
  (ref) => ref.watch(recurringTasksState).whenData((tasks) => [...tasks.where((t) => !t.isArchived)]),
);

final weekPlanState = AsyncNotifierProvider.family<WeekPlanNotifier, WeekPlan, Week>(WeekPlanNotifier.new);

class WeekPlanNotifier extends AsyncNotifier<WeekPlan> {
  WeekPlanNotifier(this.week);

  final Week week;

  @override
  Future<WeekPlan> build() async {
    final recurring = await ref.watch(recurringTasksState.future);
    return (await ref.watch(todoFacadeProvider.future)).weekPlan(week, recurring);
  }

  Future<void> addTask(
    CalendarDate date,
    String title, {
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final facade = await ref.read(todoFacadeProvider.future);
    await facade.addTask(title, date, time: time, endTime: endTime, description: description, reminders: reminders);
    state = AsyncData(await facade.weekPlan(week, await ref.read(recurringTasksState.future)));
    ref.invalidate(todoReminderSyncState);
  }

  Future<void> editTask(
    OneOffItem item, {
    required String title,
    TaskTime? time,
    TaskTime? endTime,
    String? description,
    Set<TaskReminder> reminders = const {},
  }) async {
    final current = await future;
    final facade = await ref.read(todoFacadeProvider.future);
    final updated = await facade.updateTask(
      item.task,
      title: title,
      time: time,
      endTime: endTime,
      description: description,
      reminders: reminders,
    );
    state = AsyncData(current.replaced(item, OneOffItem(updated)));
    ref.invalidate(todoReminderSyncState);
  }

  Future<void> toggle(TodoItem item) async {
    final current = await future;
    await (await ref.read(todoFacadeProvider.future)).setDone(item, done: !item.done);
    state = AsyncData(current.replaced(item, item.withDone(!item.done)));
    ref.invalidate(todoReminderSyncState);
  }

  Future<void> deleteTask(OneOffItem item) async {
    final current = await future;
    await (await ref.read(todoFacadeProvider.future)).deleteTask(item.task);
    state = AsyncData(current.replaced(item, null));
    ref.invalidate(todoReminderSyncState);
  }
}

/// Re-plans task reminders; invalidated after every change of tasks and re-run every day. Watched by the app shell.
final todoReminderSyncState = FutureProvider<List<ScheduledNotification>>((ref) async {
  ref.watch(todayState);
  return (await ref.watch(todoRemindersServiceProvider.future)).reschedule();
});
