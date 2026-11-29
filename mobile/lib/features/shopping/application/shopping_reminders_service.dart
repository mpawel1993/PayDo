import '../../../core/notifications/notification_scheduler.dart';
import '../domain/shopping_reminder_planner.dart';
import '../domain/shopping_repository.dart';

abstract interface class ShoppingReminderMessages {
  String title(ShoppingNotice notice);

  String body(ShoppingNotice notice);
}

final class ShoppingRemindersService {
  ShoppingRemindersService({
    required ShoppingRepository repository,
    required NotificationScheduler scheduler,
    required ShoppingReminderPlanner planner,
    required ShoppingReminderMessages messages,
    required DateTime Function() now,
  }) : _repository = repository,
       _scheduler = scheduler,
       _planner = planner,
       _messages = messages,
       _now = now;

  final ShoppingRepository _repository;
  final NotificationScheduler _scheduler;
  final ShoppingReminderPlanner _planner;
  final ShoppingReminderMessages _messages;
  final DateTime Function() _now;

  Future<void> _previous = Future.value();

  /// Runs one at a time, like the bill and task reminders: the last call, reading the items when it starts, wins.
  Future<List<ScheduledNotification>> reschedule() {
    final run = _previous.then((_) => _reschedule());
    _previous = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  // shortcut: reads every item (bought ones too); filter in SQL if the list grows to thousands.
  Future<List<ScheduledNotification>> _reschedule() async {
    final notices = _planner.plan(items: await _repository.items(), now: _now());
    final notifications = [
      for (final (i, n) in notices.indexed) ScheduledNotification(id: i, at: n.at, title: _messages.title(n), body: _messages.body(n)),
    ];
    await _scheduler.replaceAll(notifications);
    return notifications;
  }
}
