// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PayDo';

  @override
  String get navBills => 'Bills';

  @override
  String get navTodo => 'Todo';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languagePolish => 'Polish';

  @override
  String get languageEnglish => 'English';

  @override
  String get billsTemplatesButton => 'Templates';

  @override
  String get billTemplatesTitle => 'Bill templates';

  @override
  String get billCategoryPersonal => 'Personal';

  @override
  String get billCategoryCompany => 'Company';

  @override
  String get billsEmpty => 'No bills. Add a template.';

  @override
  String get billTemplatesEmpty => 'No templates';

  @override
  String get billTemplateNameHint => 'Bill name';

  @override
  String get billTemplateAdd => 'Add';

  @override
  String billAddOneOff(String category) {
    return 'Add a one-time $category bill';
  }

  @override
  String get billAddOneOffTitle => 'One-time bill';

  @override
  String get billOneOffTag => 'one-time';

  @override
  String confirmDeleteBill(String name) {
    return 'Are you sure you want to delete the bill “$name”?';
  }

  @override
  String billTemplateDelete(String name) {
    return 'Delete $name';
  }

  @override
  String get back => 'Back';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get loadError => 'Could not load data';

  @override
  String get navShopping => 'Shopping';

  @override
  String billDueDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Due: $dateString';
  }

  @override
  String billPaidOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Paid: $dateString';
  }

  @override
  String billSetDueDate(String name) {
    return 'Set due date of $name';
  }

  @override
  String get reminderTitle => 'Unpaid bill';

  @override
  String reminderBody(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$name – payment was due $dateString. Mark the bill as paid.';
  }

  @override
  String get reminderChannelName => 'Bill reminders';

  @override
  String get billTemplateDueDayHint => 'Day';

  @override
  String get billTemplateDueDayPickerTitle => 'Due day of the month';

  @override
  String get billTemplateNoDueDay => 'No due day';

  @override
  String billTemplateDueDay(int day) {
    return 'Due on day $day';
  }

  @override
  String billTemplateEdit(String name) {
    return 'Edit $name';
  }

  @override
  String get billTemplateEditTitle => 'Edit template';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String confirmDeleteTemplate(String name) {
    return 'Are you sure you want to delete the template “$name”?';
  }

  @override
  String confirmEditTemplate(String name) {
    return 'Are you sure you want to save changes to the template “$name”?';
  }

  @override
  String get todoRecurringButton => 'Recurring';

  @override
  String get todoJumpToDate => 'Go to date';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String todoWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get todoDayEmpty => 'No tasks';

  @override
  String todoAddTask(String day) {
    return 'Add a task on $day';
  }

  @override
  String get todoAddTaskTitle => 'New task';

  @override
  String get todoTaskNameHint => 'Task name';

  @override
  String get todoClearTime => 'No time';

  @override
  String get todoTimePickerTitle => 'Task time';

  @override
  String get todoAdd => 'Add';

  @override
  String get todoWeeklyTag => 'weekly';

  @override
  String todoDelete(String name) {
    return 'Delete $name';
  }

  @override
  String confirmDeleteTask(String name) {
    return 'Are you sure you want to delete the task “$name”?';
  }

  @override
  String confirmDeleteRecurring(String name) {
    return 'Are you sure you want to delete the recurring task “$name”?';
  }

  @override
  String get todoRecurringTitle => 'Recurring tasks';

  @override
  String get todoRecurringEmpty => 'No recurring tasks';

  @override
  String get todoCurrentWeek => 'Current week';

  @override
  String get todoStartTimeHint => 'From';

  @override
  String get todoEndTimeHint => 'To';

  @override
  String get todoEndTimePickerTitle => 'End time';

  @override
  String todoTimeRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get todoDescriptionHint => 'Description (optional)';

  @override
  String get todoEditTaskTitle => 'Edit task';

  @override
  String get todoNewRecurringTitle => 'New recurring task';

  @override
  String get todoEditRecurringTitle => 'Edit recurring task';

  @override
  String todoEveryWeekday(String day) {
    return 'Every $day';
  }

  @override
  String todoAddRecurring(String day) {
    return 'Add a recurring task on $day';
  }

  @override
  String todoEdit(String name) {
    return 'Edit $name';
  }

  @override
  String todoShowDescription(String name) {
    return 'Show the description of $name';
  }

  @override
  String get todoReminderHint => 'Reminder';

  @override
  String get todoReminderPickerTitle => 'Remind me';

  @override
  String get todoClearReminder => 'No reminder';

  @override
  String get todoReminderAtStart => 'At the start';

  @override
  String get todoReminderMinutes15 => '15 minutes before';

  @override
  String get todoReminderMinutes30 => '30 minutes before';

  @override
  String get todoReminderHour1 => '1 hour before';

  @override
  String get todoReminderHours2 => '2 hours before';

  @override
  String get todoReminderDay1 => '1 day before';

  @override
  String get todoReminderWeek1 => '1 week before';

  @override
  String todoReminderSet(String when) {
    return 'Reminder: $when';
  }

  @override
  String todoReminderBody(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Task: $dateString at $timeString';
  }

  @override
  String todoReminderBodyAllDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Task: $dateString';
  }

  @override
  String get todoReminderChannelName => 'Task reminders';

  @override
  String get billEditOneOffTitle => 'Edit one-time bill';

  @override
  String confirmEditBill(String name) {
    return 'Are you sure you want to save changes to the bill “$name”?';
  }

  @override
  String confirmChangeBillDueDate(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Are you sure you want to change the due date of “$name” to $dateString?';
  }

  @override
  String confirmEditTask(String name) {
    return 'Are you sure you want to save changes to the task “$name”?';
  }

  @override
  String confirmEditRecurring(String name) {
    return 'Are you sure you want to save changes to the recurring task “$name”?';
  }

  @override
  String get shoppingSectionToBuy => 'To buy';

  @override
  String get shoppingSectionBought => 'Bought';

  @override
  String get shoppingCategoryGroceries => 'Groceries';

  @override
  String get shoppingCategoryDrugstore => 'Drugstore';

  @override
  String get shoppingCategoryHome => 'Home';

  @override
  String get shoppingCategoryOther => 'Other';

  @override
  String get shoppingAddCategory => 'Add category';

  @override
  String get shoppingNewCategoryTitle => 'New category';

  @override
  String get shoppingEditCategoryTitle => 'Edit category';

  @override
  String get shoppingCategoryNameHint => 'Category name';

  @override
  String get shoppingCategoryColor => 'List colour';

  @override
  String shoppingColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'emerald': 'Emerald',
      'sky': 'Sky blue',
      'orange': 'Orange',
      'violet': 'Violet',
      'pink': 'Pink',
      'yellow': 'Yellow',
      'red': 'Red',
      'other': 'Grey',
    });
    return '$_temp0';
  }

  @override
  String get shoppingCategoryEmpty => 'No items';

  @override
  String get shoppingBoughtEmpty => 'Nothing bought yet';

  @override
  String shoppingAddItem(String category) {
    return 'Add an item to $category';
  }

  @override
  String get shoppingNewItemTitle => 'New item';

  @override
  String get shoppingEditItemTitle => 'Edit item';

  @override
  String get shoppingItemNameHint => 'Item name';

  @override
  String get shoppingDueDateHint => 'Due date';

  @override
  String get shoppingClearDueDate => 'No due date';

  @override
  String shoppingDueDate(String date) {
    return 'Due: $date';
  }

  @override
  String get shoppingReminderHint => 'Reminder';

  @override
  String get shoppingReminderPickerTitle => 'Remind me';

  @override
  String get shoppingClearReminder => 'No reminder';

  @override
  String get shoppingReminderOnDueDay => 'On the due date';

  @override
  String get shoppingReminderDay1 => '1 day before';

  @override
  String get shoppingReminderDays2 => '2 days before';

  @override
  String get shoppingReminderWeek1 => '1 week before';

  @override
  String shoppingReminderSet(String when) {
    return 'Reminder: $when';
  }

  @override
  String shoppingReminderBody(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Buy by $dateString';
  }

  @override
  String get shoppingReminderChannelName => 'Shopping reminders';

  @override
  String get shoppingAdd => 'Add';

  @override
  String shoppingEdit(String name) {
    return 'Edit $name';
  }

  @override
  String shoppingDelete(String name) {
    return 'Delete $name';
  }

  @override
  String shoppingMoveToBought(String name) {
    return 'Move $name to bought';
  }

  @override
  String confirmEditShoppingItem(String name) {
    return 'Are you sure you want to save changes to the item “$name”?';
  }

  @override
  String confirmDeleteShoppingItem(String name) {
    return 'Are you sure you want to delete the item “$name”?';
  }

  @override
  String confirmEditShoppingCategory(String name) {
    return 'Are you sure you want to save changes to the category “$name”?';
  }

  @override
  String confirmDeleteShoppingCategory(String name) {
    return 'Are you sure you want to delete the category “$name” with all its items?';
  }

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
