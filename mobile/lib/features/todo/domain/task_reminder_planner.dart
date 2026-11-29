import 'package:collection/collection.dart';

import '../../../core/time/calendar_date.dart';
import 'recurring_task.dart';
import 'task_reminder.dart';
import 'todo_item.dart';
import 'todo_task.dart';

final class TodoReminder {
  const TodoReminder({required this.item, required this.at});

  final TodoItem item;

  /// Local date-time of the notification.
  final DateTime at;

  @override
  bool operator ==(Object other) => other is TodoReminder && other.item == item && other.at == at;

  @override
  int get hashCode => Object.hash(item, at);

  @override
  String toString() => 'TodoReminder($item, $at)';
}

/// Plans one notification per reminder of a not-done task (or recurring occurrence), after now and within [horizonDays].
final class TaskReminderPlanner {
  const TaskReminderPlanner({this.horizonDays = 30, this.maxReminders = 250});

  /// Re-planning (app start, every change, every new day) extends the horizon.
  final int horizonDays;

  /// Platform limit of pending notifications; the earliest reminders are kept.
  final int maxReminders;

  /// Last task date whose reminder can fall within the horizon from [today].
  CalendarDate lastTaskDate(CalendarDate today) => today.addDays(horizonDays + TaskReminder.maxLeadDays);

  /// [tasks] and [doneOccurrences] must cover today..[lastTaskDate].
  List<TodoReminder> plan({
    required Iterable<TodoTask> tasks,
    required Iterable<RecurringTask> recurring,
    required Set<(int, CalendarDate)> doneOccurrences,
    required DateTime now,
  }) {
    final today = CalendarDate.fromDateTime(now);
    final lastDay = lastTaskDate(today);
    final until = now.add(Duration(days: horizonDays));
    final reminders = [
      for (final item in <TodoItem>[
        for (final t in tasks)
          if (!t.date.isBefore(today) && !t.date.isAfter(lastDay)) OneOffItem(t),
        for (final r in recurring)
          if (r.reminders.isNotEmpty)
            for (var day = today; !day.isAfter(lastDay); day = day.addDays(1))
              if (r.isActiveOn(day)) RecurringItem(r, day, done: doneOccurrences.contains((r.id, day))),
      ])
        if (!item.done)
          for (final reminder in item.reminders)
            if (reminder.at(item.date, item.time) case final at when at.isAfter(now) && !at.isAfter(until))
              TodoReminder(item: item, at: at),
    ];
    mergeSort(reminders, compare: (a, b) => a.at.compareTo(b.at));
    return reminders.take(maxReminders).toList();
  }
}
