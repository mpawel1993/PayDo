import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:paydo/core/state/clock_state.dart';
import 'package:paydo/features/bills/application/bills_providers.dart';
import 'package:paydo/features/settings/application/settings_providers.dart';
import 'package:paydo/features/shopping/application/shopping_providers.dart';
import 'package:paydo/features/todo/application/todo_providers.dart';

import 'fakes/in_memory_bills_repository.dart';
import 'fakes/in_memory_settings_repository.dart';
import 'fakes/in_memory_shopping_repository.dart';
import 'fakes/in_memory_todo_repository.dart';
import 'fakes/recording_notification_scheduler.dart';

List<Override> settingsOverrides(InMemorySettingsRepository repository) => [settingsRepositoryProvider.overrideWith((ref) => repository)];

List<Override> billsOverrides(InMemoryBillsRepository repository, {RecordingNotificationScheduler? scheduler}) => [
  billsRepositoryProvider.overrideWith((ref) => repository),
  notificationSchedulerProvider.overrideWithValue(scheduler ?? RecordingNotificationScheduler()),
];

List<Override> todoOverrides(InMemoryTodoRepository repository, {RecordingNotificationScheduler? scheduler}) => [
  todoRepositoryProvider.overrideWith((ref) => repository),
  todoNotificationSchedulerProvider.overrideWithValue(scheduler ?? RecordingNotificationScheduler()),
];

List<Override> shoppingOverrides(InMemoryShoppingRepository repository, {RecordingNotificationScheduler? scheduler}) => [
  shoppingRepositoryProvider.overrideWith((ref) => repository),
  shoppingNotificationSchedulerProvider.overrideWithValue(scheduler ?? RecordingNotificationScheduler()),
];

Override clockOverride(DateTime now) => clockState.overrideWithValue(() => now);
