import '../../../core/time/calendar_date.dart';

/// When an item's notification comes, at [minute] of the due date minus [daysBefore].
enum ShoppingReminder {
  onDueDay(0),
  day1(1),
  days2(2),
  week1(7);

  const ShoppingReminder(this.daysBefore);

  final int daysBefore;

  /// 09:00, like the all-day task reminders.
  static const minute = 9 * 60;

  /// Local moment of the reminder for an item due on [dueDate].
  DateTime at(CalendarDate dueDate) => dueDate.addDays(-daysBefore).atMinute(minute);

  /// Null for null or an unknown name (stored by a newer version).
  static ShoppingReminder? fromName(Object? name) => values.asNameMap()[name];
}
