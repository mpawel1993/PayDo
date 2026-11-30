import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('pl')];

  /// App name shown by the OS (task switcher, browser tab)
  ///
  /// In en, this message translates to:
  /// **'PayDo'**
  String get appTitle;

  /// Bottom navigation: bills tab label and page title
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get navBills;

  /// Bottom navigation: todo tab label and page title
  ///
  /// In en, this message translates to:
  /// **'Todo'**
  String get navTodo;

  /// Bottom navigation: settings tab label and page title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Settings: language section label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language option: Polish
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get languagePolish;

  /// Language option: English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Bills page: button opening the bill templates page
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get billsTemplatesButton;

  /// Bill templates page title
  ///
  /// In en, this message translates to:
  /// **'Bill templates'**
  String get billTemplatesTitle;

  /// Bill category: personal
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get billCategoryPersonal;

  /// Bill category: company
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get billCategoryCompany;

  /// Bills page: empty category section
  ///
  /// In en, this message translates to:
  /// **'No bills. Add a template.'**
  String get billsEmpty;

  /// Bill templates page: empty category section
  ///
  /// In en, this message translates to:
  /// **'No templates'**
  String get billTemplatesEmpty;

  /// Bill templates page: new template name placeholder
  ///
  /// In en, this message translates to:
  /// **'Bill name'**
  String get billTemplateNameHint;

  /// Bill templates page: add template button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get billTemplateAdd;

  /// Bills page: section button adding a bill for this month only (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Add a one-time {category} bill'**
  String billAddOneOff(String category);

  /// Bills page: title of the dialog adding a bill for one month only
  ///
  /// In en, this message translates to:
  /// **'One-time bill'**
  String get billAddOneOffTitle;

  /// Bills page: tag next to the name of a bill added for one month only
  ///
  /// In en, this message translates to:
  /// **'one-time'**
  String get billOneOffTag;

  /// Bills page: confirmation before deleting a one-time bill
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the bill “{name}”?'**
  String confirmDeleteBill(String name);

  /// Bill templates page: delete template button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String billTemplateDelete(String name);

  /// Back button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Bills page: previous month button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// Bills page: next month button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// Generic data loading error
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get loadError;

  /// Bottom navigation: shopping tab label and page title
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get navShopping;

  /// Bills page: due date of a bill
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String billDueDate(DateTime date);

  /// Bills page: date the bill was paid
  ///
  /// In en, this message translates to:
  /// **'Paid: {date}'**
  String billPaidOn(DateTime date);

  /// Bills page: due date button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Set due date of {name}'**
  String billSetDueDate(String name);

  /// Overdue bill notification title
  ///
  /// In en, this message translates to:
  /// **'Unpaid bill'**
  String get reminderTitle;

  /// Overdue bill notification body
  ///
  /// In en, this message translates to:
  /// **'{name} – payment was due {date}. Mark the bill as paid.'**
  String reminderBody(String name, DateTime date);

  /// Android notification channel name for overdue bill reminders
  ///
  /// In en, this message translates to:
  /// **'Bill reminders'**
  String get reminderChannelName;

  /// Bill templates: optional due day of month field placeholder
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get billTemplateDueDayHint;

  /// Bill templates: due day calendar title
  ///
  /// In en, this message translates to:
  /// **'Due day of the month'**
  String get billTemplateDueDayPickerTitle;

  /// Bill templates: due day calendar option to clear the day
  ///
  /// In en, this message translates to:
  /// **'No due day'**
  String get billTemplateNoDueDay;

  /// Bill templates: default due day of a template
  ///
  /// In en, this message translates to:
  /// **'Due on day {day}'**
  String billTemplateDueDay(int day);

  /// Bill templates: edit button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String billTemplateEdit(String name);

  /// Bill templates: edit dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get billTemplateEditTitle;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Confirmation dialog: yes
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// Confirmation dialog: no
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Confirmation before deleting a bill template
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the template “{name}”?'**
  String confirmDeleteTemplate(String name);

  /// Confirmation before saving bill template changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the template “{name}”?'**
  String confirmEditTemplate(String name);

  /// Todo page: button opening the recurring tasks
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get todoRecurringButton;

  /// Todo page: calendar button jumping to the week of a date (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Go to date'**
  String get todoJumpToDate;

  /// Todo page: previous week button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// Todo page: next week button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// Todo page: the shown week, Monday – Sunday
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String todoWeekRange(String from, String to);

  /// Todo page: day without tasks
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get todoDayEmpty;

  /// Todo page: day button adding a task (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Add a task on {day}'**
  String todoAddTask(String day);

  /// Todo page: title of the dialog adding a task
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get todoAddTaskTitle;

  /// Todo: task name placeholder
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get todoTaskNameHint;

  /// Todo: button clearing the optional time (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get todoClearTime;

  /// Todo: time picker title
  ///
  /// In en, this message translates to:
  /// **'Task time'**
  String get todoTimePickerTitle;

  /// Todo: add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get todoAdd;

  /// Todo page: tag of an occurrence of a recurring task
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get todoWeeklyTag;

  /// Todo: delete button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String todoDelete(String name);

  /// Todo page: confirmation before deleting a task
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the task “{name}”?'**
  String confirmDeleteTask(String name);

  /// Recurring tasks page: confirmation before deleting
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the recurring task “{name}”?'**
  String confirmDeleteRecurring(String name);

  /// Recurring tasks page: title
  ///
  /// In en, this message translates to:
  /// **'Recurring tasks'**
  String get todoRecurringTitle;

  /// Recurring tasks page: empty weekday section
  ///
  /// In en, this message translates to:
  /// **'No recurring tasks'**
  String get todoRecurringEmpty;

  /// Todo page: button going back to the current week (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Current week'**
  String get todoCurrentWeek;

  /// Todo add dialog: optional start time placeholder
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get todoStartTimeHint;

  /// Todo add dialog: optional end time placeholder
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get todoEndTimeHint;

  /// Todo: end time picker title
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get todoEndTimePickerTitle;

  /// Todo page: start – end time of a task
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String todoTimeRange(String from, String to);

  /// Todo task dialog: optional description placeholder
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get todoDescriptionHint;

  /// Todo task dialog: title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get todoEditTaskTitle;

  /// Recurring task dialog: title when adding
  ///
  /// In en, this message translates to:
  /// **'New recurring task'**
  String get todoNewRecurringTitle;

  /// Recurring task dialog: title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit recurring task'**
  String get todoEditRecurringTitle;

  /// Recurring task dialog: which weekday it repeats on
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String todoEveryWeekday(String day);

  /// Recurring tasks page: weekday button adding a task (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Add a recurring task on {day}'**
  String todoAddRecurring(String day);

  /// Todo: edit button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String todoEdit(String name);

  /// Todo page: a task with a description expands on tap (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Show the description of {name}'**
  String todoShowDescription(String name);

  /// Task dialog: placeholder of the optional reminder button
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get todoReminderHint;

  /// Task dialog: title of the reminder choice dialog
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get todoReminderPickerTitle;

  /// Task dialog: button clearing the reminder (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get todoClearReminder;

  /// Reminder option: when the task starts (09:00 without a time)
  ///
  /// In en, this message translates to:
  /// **'At the start'**
  String get todoReminderAtStart;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get todoReminderMinutes15;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get todoReminderMinutes30;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get todoReminderHour1;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'2 hours before'**
  String get todoReminderHours2;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get todoReminderDay1;

  /// Reminder option
  ///
  /// In en, this message translates to:
  /// **'1 week before'**
  String get todoReminderWeek1;

  /// Todo: bell icon of a task with a reminder (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Reminder: {when}'**
  String todoReminderSet(String when);

  /// Task reminder notification body; the title is the task title
  ///
  /// In en, this message translates to:
  /// **'Task: {date} at {time}'**
  String todoReminderBody(DateTime date, DateTime time);

  /// Reminder notification body of a task without a time
  ///
  /// In en, this message translates to:
  /// **'Task: {date}'**
  String todoReminderBodyAllDay(DateTime date);

  /// Android notification channel name for task reminders
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get todoReminderChannelName;

  /// Bills page: title of the dialog editing a one-time bill
  ///
  /// In en, this message translates to:
  /// **'Edit one-time bill'**
  String get billEditOneOffTitle;

  /// Confirmation before saving one-time bill changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the bill “{name}”?'**
  String confirmEditBill(String name);

  /// Confirmation before changing the due date of a one-time bill with the calendar
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change the due date of “{name}” to {date}?'**
  String confirmChangeBillDueDate(String name, DateTime date);

  /// Confirmation before saving task changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the task “{name}”?'**
  String confirmEditTask(String name);

  /// Confirmation before saving recurring task changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the recurring task “{name}”?'**
  String confirmEditRecurring(String name);

  /// Shopping page: section switch, items still to buy
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get shoppingSectionToBuy;

  /// Shopping page: section switch, bought items
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get shoppingSectionBought;

  /// Shopping: seeded category name
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get shoppingCategoryGroceries;

  /// Shopping: seeded category name
  ///
  /// In en, this message translates to:
  /// **'Drugstore'**
  String get shoppingCategoryDrugstore;

  /// Shopping: seeded category name
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get shoppingCategoryHome;

  /// Shopping: seeded category name
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shoppingCategoryOther;

  /// Shopping page: button adding a category
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get shoppingAddCategory;

  /// Category dialog: title when adding
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get shoppingNewCategoryTitle;

  /// Category dialog: title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get shoppingEditCategoryTitle;

  /// Category dialog: name placeholder
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get shoppingCategoryNameHint;

  /// Category dialog: label of the colour choice
  ///
  /// In en, this message translates to:
  /// **'List colour'**
  String get shoppingCategoryColor;

  /// Category dialog: colour swatch (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'{color, select, emerald{Emerald} sky{Sky blue} orange{Orange} violet{Violet} pink{Pink} yellow{Yellow} red{Red} other{Grey}}'**
  String shoppingColor(String color);

  /// Shopping page: category without items
  ///
  /// In en, this message translates to:
  /// **'No items'**
  String get shoppingCategoryEmpty;

  /// Shopping page: empty bought section
  ///
  /// In en, this message translates to:
  /// **'Nothing bought yet'**
  String get shoppingBoughtEmpty;

  /// Shopping page: category button adding an item (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Add an item to {category}'**
  String shoppingAddItem(String category);

  /// Item dialog: title when adding
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get shoppingNewItemTitle;

  /// Item dialog: title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get shoppingEditItemTitle;

  /// Item dialog: name placeholder
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get shoppingItemNameHint;

  /// Item dialog: placeholder of the optional due date button
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get shoppingDueDateHint;

  /// Item dialog: button clearing the due date (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get shoppingClearDueDate;

  /// Shopping page: due date of an item
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String shoppingDueDate(String date);

  /// Item dialog: placeholder of the optional reminder button
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get shoppingReminderHint;

  /// Item dialog: title of the reminder choice dialog
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get shoppingReminderPickerTitle;

  /// Item dialog: button clearing the reminders (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get shoppingClearReminder;

  /// Shopping reminder option: 09:00 on the due date
  ///
  /// In en, this message translates to:
  /// **'On the due date'**
  String get shoppingReminderOnDueDay;

  /// Shopping reminder option
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get shoppingReminderDay1;

  /// Shopping reminder option
  ///
  /// In en, this message translates to:
  /// **'2 days before'**
  String get shoppingReminderDays2;

  /// Shopping reminder option
  ///
  /// In en, this message translates to:
  /// **'1 week before'**
  String get shoppingReminderWeek1;

  /// Shopping page: bell icon of an item with reminders (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Reminder: {when}'**
  String shoppingReminderSet(String when);

  /// Shopping reminder notification body; the title is the item name
  ///
  /// In en, this message translates to:
  /// **'Buy by {date}'**
  String shoppingReminderBody(DateTime date);

  /// Android notification channel of shopping reminders
  ///
  /// In en, this message translates to:
  /// **'Shopping reminders'**
  String get shoppingReminderChannelName;

  /// Shopping dialogs: add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get shoppingAdd;

  /// Shopping: edit button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String shoppingEdit(String name);

  /// Shopping: delete button (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String shoppingDelete(String name);

  /// Shopping page: arrow of a ticked item (accessibility label)
  ///
  /// In en, this message translates to:
  /// **'Move {name} to bought'**
  String shoppingMoveToBought(String name);

  /// Confirmation before saving item changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the item “{name}”?'**
  String confirmEditShoppingItem(String name);

  /// Confirmation before deleting an item
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the item “{name}”?'**
  String confirmDeleteShoppingItem(String name);

  /// Confirmation before saving category changes
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save changes to the category “{name}”?'**
  String confirmEditShoppingCategory(String name);

  /// Confirmation before deleting a category and its items
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the category “{name}” with all its items?'**
  String confirmDeleteShoppingCategory(String name);

  /// Settings page: theme section label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme option: follow the phone's light/dark setting
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme option: light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option: dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
