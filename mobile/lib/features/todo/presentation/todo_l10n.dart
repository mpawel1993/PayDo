import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/task_reminder.dart';
import '../domain/task_time.dart';
import '../domain/week.dart';

String _locale(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

String _capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

DateTime _day(CalendarDate date) => DateTime(date.year, date.month, date.day);

/// 1 = Monday .. 7 = Sunday, in the app language.
String weekdayName(BuildContext context, int weekday) =>
    _capitalized(DateFormat.EEEE(_locale(context)).format(DateTime(2024, 1, weekday))); // 1 Jan 2024 is a Monday

/// "Poniedziałek 02.11"
String dayTitle(BuildContext context, CalendarDate date) =>
    '${weekdayName(context, date.weekday)} ${DateFormat('dd.MM').format(_day(date))}';

/// "Poniedziałek 02.11.2026"
String fullDayTitle(BuildContext context, CalendarDate date) =>
    '${weekdayName(context, date.weekday)} ${DateFormat('dd.MM.yyyy').format(_day(date))}';

/// "02.11.2026 – 08.11.2026"
String weekLabel(BuildContext context, Week week) {
  final format = DateFormat('dd.MM.yyyy');
  return AppLocalizations.of(context).todoWeekRange(format.format(_day(week.monday)), format.format(_day(week.sunday)));
}

/// "W chwili rozpoczęcia, 1 dzień wcześniej", in [TaskReminder] order.
String remindersLabel(BuildContext context, Set<TaskReminder> reminders) => [
  for (final r in TaskReminder.values)
    if (reminders.contains(r)) reminderLabel(context, r),
].join(', ');

String reminderLabel(BuildContext context, TaskReminder reminder) {
  final l10n = AppLocalizations.of(context);
  return switch (reminder) {
    TaskReminder.atStart => l10n.todoReminderAtStart,
    TaskReminder.minutes15 => l10n.todoReminderMinutes15,
    TaskReminder.minutes30 => l10n.todoReminderMinutes30,
    TaskReminder.hour1 => l10n.todoReminderHour1,
    TaskReminder.hours2 => l10n.todoReminderHours2,
    TaskReminder.day1 => l10n.todoReminderDay1,
    TaskReminder.week1 => l10n.todoReminderWeek1,
  };
}

/// "10:00", or "10:00 – 11:30" with an end.
String taskTimeRangeLabel(BuildContext context, TaskTime time, TaskTime? endTime) => endTime == null
    ? taskTimeLabel(context, time)
    : AppLocalizations.of(context).todoTimeRange(taskTimeLabel(context, time), taskTimeLabel(context, endTime));

String taskTimeLabel(BuildContext context, TaskTime time) => MaterialLocalizations.of(context).formatTimeOfDay(
  TimeOfDay(hour: time.hour, minute: time.minute),
  alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
);
