import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_providers.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/notifications/local_notification_scheduler.dart';
import '../../../core/notifications/noop_notification_scheduler.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/state/clock_state.dart';
import '../../settings/application/language_state.dart';
import '../../settings/domain/app_language.dart';
import '../data/sqlite_todo_repository.dart';
import '../domain/task_reminder_planner.dart';
import '../domain/todo_repository.dart';
import 'l10n_todo_reminder_messages.dart';
import 'todo_facade.dart';
import 'todo_reminders_service.dart';

final todoRepositoryProvider = FutureProvider<TodoRepository>(
  (ref) async => SqliteTodoRepository(await ref.watch(appDatabaseProvider.future), now: ref.watch(clockState)),
);

final todoFacadeProvider = FutureProvider<TodoFacade>(
  (ref) async => TodoFacade(await ref.watch(todoRepositoryProvider.future), ref.watch(clockState)),
);

/// Its own channel and id range, so re-planning tasks leaves the bill reminders alone.
final todoNotificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => kIsWeb
      ? const NoopNotificationScheduler()
      : LocalNotificationScheduler(
          channelId: 'todo_reminders',
          idBase: LocalNotificationScheduler.idRange,
          channelName: lookupAppLocalizations(
            Locale((ref.watch(languageState).value ?? AppLanguage.fallback).code),
          ).todoReminderChannelName,
        ),
);

/// iOS keeps at most 64 pending notifications, shared with the bill reminders.
final todoReminderPlannerProvider = Provider<TaskReminderPlanner>(
  (ref) => TaskReminderPlanner(maxReminders: defaultTargetPlatform == TargetPlatform.iOS ? 30 : 250),
);

final todoRemindersServiceProvider = FutureProvider<TodoRemindersService>((ref) async {
  final language = await ref.watch(languageState.future);
  return TodoRemindersService(
    repository: await ref.watch(todoRepositoryProvider.future),
    scheduler: ref.watch(todoNotificationSchedulerProvider),
    planner: ref.watch(todoReminderPlannerProvider),
    messages: L10nTodoReminderMessages(lookupAppLocalizations(Locale(language.code))),
    now: ref.watch(clockState),
  );
});
