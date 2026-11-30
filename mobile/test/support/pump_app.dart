import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/l10n/generated/app_localizations.dart';
import 'package:paydo/core/state/clock_state.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/theme/app_theme.dart';

import 'fakes/in_memory_bills_repository.dart';
import 'fakes/in_memory_settings_repository.dart';
import 'fakes/in_memory_shopping_repository.dart';
import 'fakes/in_memory_todo_repository.dart';
import 'fakes/recording_notification_scheduler.dart';
import 'overrides.dart';

final testNow = DateTime(2026, 11, 6, 10);

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('pl'),
  InMemorySettingsRepository? settings,
  InMemoryBillsRepository? bills,
  InMemoryTodoRepository? todo,
  InMemoryShoppingRepository? shopping,
  RecordingNotificationScheduler? scheduler,
  RecordingNotificationScheduler? todoScheduler,
  RecordingNotificationScheduler? shoppingScheduler,
  DateTime? now,
  Clock? clock,
  AppColors palette = AppColors.dark,
  List<Override> overrides = const [],
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      ...settingsOverrides(settings ?? InMemorySettingsRepository()),
      ...billsOverrides(bills ?? InMemoryBillsRepository(), scheduler: scheduler),
      ...todoOverrides(todo ?? InMemoryTodoRepository(), scheduler: todoScheduler),
      ...shoppingOverrides(shopping ?? InMemoryShoppingRepository(), scheduler: shoppingScheduler),
      if (clock != null) clockState.overrideWithValue(clock) else clockOverride(now ?? testNow),
      ...overrides,
    ],
    child: MaterialApp(
      theme: buildAppTheme(palette),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  ),
);
