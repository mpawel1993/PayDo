import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_reminder.dart';

/// The user's name, or the seeded name in the app language.
String categoryName(BuildContext context, ShoppingCategory category) {
  if (category.name case final name?) return name;
  final l10n = AppLocalizations.of(context);
  return switch (category.preset!) {
    CategoryPreset.groceries => l10n.shoppingCategoryGroceries,
    CategoryPreset.drugstore => l10n.shoppingCategoryDrugstore,
    CategoryPreset.home => l10n.shoppingCategoryHome,
    CategoryPreset.other => l10n.shoppingCategoryOther,
  };
}

Color categoryColor(BuildContext context, CategoryColor color) => switch (color) {
  CategoryColor.emerald => context.colors.primary,
  CategoryColor.sky => context.colors.sky,
  CategoryColor.orange => context.colors.orange,
  CategoryColor.violet => context.colors.violet,
  CategoryColor.pink => context.colors.pink,
  CategoryColor.yellow => context.colors.yellow,
  CategoryColor.red => context.colors.danger,
  CategoryColor.slate => context.colors.slate,
};

/// "20.11.2026"
String shoppingDateLabel(CalendarDate date) => DateFormat('dd.MM.yyyy').format(DateTime(date.year, date.month, date.day));

String shoppingReminderLabel(BuildContext context, ShoppingReminder reminder) {
  final l10n = AppLocalizations.of(context);
  return switch (reminder) {
    ShoppingReminder.onDueDay => l10n.shoppingReminderOnDueDay,
    ShoppingReminder.day1 => l10n.shoppingReminderDay1,
    ShoppingReminder.days2 => l10n.shoppingReminderDays2,
    ShoppingReminder.week1 => l10n.shoppingReminderWeek1,
  };
}

/// "W dniu terminu, 1 dzień wcześniej", in [ShoppingReminder] order.
String shoppingRemindersLabel(BuildContext context, Set<ShoppingReminder> reminders) => [
  for (final r in ShoppingReminder.values)
    if (reminders.contains(r)) shoppingReminderLabel(context, r),
].join(', ');
