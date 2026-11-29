import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/task_reminder_planner.dart';
import 'todo_reminders_service.dart';

final class L10nTodoReminderMessages implements TodoReminderMessages {
  const L10nTodoReminderMessages(this._l10n);

  final AppLocalizations _l10n;

  @override
  String title(TodoReminder reminder) => reminder.item.title;

  @override
  String body(TodoReminder reminder) {
    final date = reminder.item.date;
    return switch (reminder.item.time) {
      final t? => _l10n.todoReminderBody(
        DateTime(date.year, date.month, date.day),
        DateTime(date.year, date.month, date.day, t.hour, t.minute),
      ),
      null => _l10n.todoReminderBodyAllDay(DateTime(date.year, date.month, date.day)),
    };
  }
}
