import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/task_reminder_planner.dart';
import '../domain/todo_repository.dart';

abstract interface class TodoReminderMessages {
  String title(TodoReminder reminder);

  String body(TodoReminder reminder);
}

final class TodoRemindersService {
  TodoRemindersService({
    required TodoRepository repository,
    required NotificationScheduler scheduler,
    required TaskReminderPlanner planner,
    required TodoReminderMessages messages,
    required DateTime Function() now,
  }) : _repository = repository,
       _scheduler = scheduler,
       _planner = planner,
       _messages = messages,
       _now = now;

  final TodoRepository _repository;
  final NotificationScheduler _scheduler;
  final TaskReminderPlanner _planner;
  final TodoReminderMessages _messages;
  final DateTime Function() _now;

  Future<void> _previous = Future.value();

  /// Runs one at a time, like the bill reminders: the last call, reading the tasks when it starts, wins.
  Future<List<ScheduledNotification>> reschedule() {
    final run = _previous.then((_) => _reschedule());
    _previous = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<List<ScheduledNotification>> _reschedule() async {
    final now = _now();
    final today = CalendarDate.fromDateTime(now);
    final last = _planner.lastTaskDate(today);
    final reminders = _planner.plan(
      tasks: await _repository.tasksBetween(today, last),
      recurring: await _repository.recurringTasks(),
      doneOccurrences: await _repository.doneOccurrencesBetween(today, last),
      now: now,
    );
    final notifications = [
      for (final (i, r) in reminders.indexed) ScheduledNotification(id: i, at: r.at, title: _messages.title(r), body: _messages.body(r)),
    ];
    await _scheduler.replaceAll(notifications);
    return notifications;
  }
}
