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
import '../data/sqlite_shopping_repository.dart';
import '../domain/shopping_reminder_planner.dart';
import '../domain/shopping_repository.dart';
import 'l10n_shopping_reminder_messages.dart';
import 'shopping_facade.dart';
import 'shopping_reminders_service.dart';

final shoppingRepositoryProvider = FutureProvider<ShoppingRepository>(
  (ref) async => SqliteShoppingRepository(await ref.watch(appDatabaseProvider.future), now: ref.watch(clockState)),
);

final shoppingFacadeProvider = FutureProvider<ShoppingFacade>(
  (ref) async => ShoppingFacade(await ref.watch(shoppingRepositoryProvider.future)),
);

/// Its own channel and id range (after the bills' and the tasks'), so re-planning items leaves the other reminders alone.
final shoppingNotificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => kIsWeb
      ? const NoopNotificationScheduler()
      : LocalNotificationScheduler(
          channelId: 'shopping_reminders',
          idBase: 2 * LocalNotificationScheduler.idRange,
          channelName: lookupAppLocalizations(
            Locale((ref.watch(languageState).value ?? AppLanguage.fallback).code),
          ).shoppingReminderChannelName,
        ),
);

/// iOS keeps at most 64 pending notifications; bills and tasks already take 30 each.
// shortcut: 4 on iOS without touching the bills/todo limits; rebalance the three features if shopping needs more.
final shoppingReminderPlannerProvider = Provider<ShoppingReminderPlanner>(
  (ref) => ShoppingReminderPlanner(maxReminders: defaultTargetPlatform == TargetPlatform.iOS ? 4 : 250),
);

final shoppingRemindersServiceProvider = FutureProvider<ShoppingRemindersService>((ref) async {
  final language = await ref.watch(languageState.future);
  return ShoppingRemindersService(
    repository: await ref.watch(shoppingRepositoryProvider.future),
    scheduler: ref.watch(shoppingNotificationSchedulerProvider),
    planner: ref.watch(shoppingReminderPlannerProvider),
    messages: L10nShoppingReminderMessages(lookupAppLocalizations(Locale(language.code))),
    now: ref.watch(clockState),
  );
});
