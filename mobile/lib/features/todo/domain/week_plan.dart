import 'package:collection/collection.dart';

import '../../../core/time/calendar_date.dart';
import 'recurring_task.dart';
import 'todo_item.dart';
import 'todo_task.dart';
import 'week.dart';

final class WeekPlan {
  const WeekPlan(this.week, this.days);

  /// Every day of [week] with its one-time tasks and the occurrences of recurring tasks active that day,
  /// plus done occurrences of recurring tasks that no longer are (removed ones keep their done history).
  /// Timed items first by time, then the rest; ties by title.
  factory WeekPlan.build(
    Week week,
    Iterable<TodoTask> tasks,
    Iterable<RecurringTask> recurring,
    Set<(int, CalendarDate)> doneOccurrences,
  ) => WeekPlan(week, {
    for (final day in week.days)
      day: [
        for (final t in tasks)
          if (t.date == day) OneOffItem(t),
        for (final r in recurring)
          if (doneOccurrences.contains((r.id, day))) RecurringItem(r, day, done: true) else if (r.isActiveOn(day)) RecurringItem(r, day),
      ].sorted(_byTimeThenTitle),
  });

  static int _byTimeThenTitle(TodoItem a, TodoItem b) => switch ((a.time, b.time)) {
    (final x?, final y?) when x != y => x.compareTo(y),
    (_?, null) => -1,
    (null, _?) => 1,
    _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
  };

  final Week week;
  final Map<CalendarDate, List<TodoItem>> days;

  List<TodoItem> itemsOn(CalendarDate date) => days[date] ?? const [];

  /// A copy with [item] (matched by date and key) replaced by [updated], or removed when [updated] is null.
  WeekPlan replaced(TodoItem item, TodoItem? updated) => WeekPlan(week, {
    for (final MapEntry(key: day, value: items) in days.entries)
      day: day != item.date
          ? items
          : [
              for (final i in items)
                if (i.key != item.key) i else ?updated,
            ].sorted(_byTimeThenTitle),
  });

  @override
  bool operator ==(Object other) =>
      other is WeekPlan &&
      other.week == week &&
      const MapEquality<CalendarDate, List<TodoItem>>(values: ListEquality<TodoItem>()).equals(other.days, days);

  @override
  int get hashCode => Object.hash(week, Object.hashAllUnordered(days.entries.map((e) => Object.hash(e.key, Object.hashAll(e.value)))));
}
