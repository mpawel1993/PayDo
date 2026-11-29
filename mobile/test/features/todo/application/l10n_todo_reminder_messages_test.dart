import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:paydo/core/l10n/generated/app_localizations.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/application/l10n_todo_reminder_messages.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_reminder_planner.dart';
import 'package:paydo/features/todo/domain/todo_item.dart';

import '../../../support/builders/todo_task_builder.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final mon = CalendarDate(2026, 11, 9);
  final timed = TodoReminder(
    item: OneOffItem(TodoTaskBuilder().withTitle('Siłownia').on(mon).at(7, 0).withReminders({TaskReminder.hour1}).build()),
    at: DateTime(2026, 11, 9, 6),
  );
  final allDay = TodoReminder(
    item: OneOffItem(TodoTaskBuilder().withTitle('Siłownia').on(mon).withReminders({TaskReminder.day1}).build()),
    at: DateTime(2026, 11, 8, 9),
  );

  test('Polish texts: the task title and when it is', () {
    final messages = L10nTodoReminderMessages(lookupAppLocalizations(const Locale('pl')));
    expect(messages.title(timed), 'Siłownia');
    expect(messages.body(timed), 'Zadanie: poniedziałek, 9 listopada, godz. 07:00');
    expect(messages.body(allDay), 'Zadanie: poniedziałek, 9 listopada');
  });

  test('English texts', () {
    final messages = L10nTodoReminderMessages(lookupAppLocalizations(const Locale('en')));
    expect(messages.title(timed), 'Siłownia');
    expect(messages.body(timed), 'Task: Monday, November 9 at 07:00');
    expect(messages.body(allDay), 'Task: Monday, November 9');
  });
}
