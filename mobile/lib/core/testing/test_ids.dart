abstract final class TestIds {
  static const appLoading = 'app.loading';

  static const navigationShell = 'navigation.shell';
  static const navigationBar = 'navigation.bar';
  static const navigationTabBills = 'navigation.tab_bills';
  static const navigationTabBillsIcon = 'navigation.tab_bills_icon';
  static const navigationTabTodo = 'navigation.tab_todo';
  static const navigationTabTodoIcon = 'navigation.tab_todo_icon';
  static const navigationTabShopping = 'navigation.tab_shopping';
  static const navigationTabShoppingIcon = 'navigation.tab_shopping_icon';
  static const navigationTabSettings = 'navigation.tab_settings';
  static const navigationTabSettingsIcon = 'navigation.tab_settings_icon';

  static const billsPage = 'bills.page';
  static const billsTitle = 'bills.title';
  static const billsTemplatesButton = 'bills.templates_button';
  static const billsMonthLabel = 'bills.month_label';
  static const billsPreviousMonth = 'bills.previous_month';
  static const billsPreviousMonthIcon = 'bills.previous_month_icon';
  static const billsNextMonth = 'bills.next_month';
  static const billsNextMonthIcon = 'bills.next_month_icon';
  static const billsPager = 'bills.pager';
  static String billsMonth(int monthKey) => 'bills.month.$monthKey';
  static String billsMonthLoading(int monthKey) => 'bills.month.$monthKey.loading';
  static String billsMonthError(int monthKey) => 'bills.month.$monthKey.error';
  static String billsSection(int monthKey, String category) => 'bills.month.$monthKey.section.$category';
  static String billsSectionTitle(int monthKey, String category) => 'bills.month.$monthKey.section.$category.title';
  static String billsSectionEmpty(int monthKey, String category) => 'bills.month.$monthKey.section.$category.empty';
  static String billsRow(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId';
  static String billsRowName(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.name';
  static String billsRowCheckbox(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.checkbox';
  static String billsRowDetails(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.details';
  static String billsRowDueDate(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.due_date';
  static String billsRowDueDateIcon(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.due_date_icon';
  static String billsSectionAdd(int monthKey, String category) => 'bills.month.$monthKey.section.$category.add';
  static String billsSectionAddIcon(int monthKey, String category) => 'bills.month.$monthKey.section.$category.add_icon';
  static const billsAddDialog = 'bills.add_dialog';
  static const billsAddDialogTitle = 'bills.add_dialog.title';
  static const billsAddDialogMonth = 'bills.add_dialog.month';
  static const billsAddDialogName = 'bills.add_dialog.name';
  static const billsAddDialogDueDay = 'bills.add_dialog.due_day';
  static String billsRowOneOffTag(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.one_off_tag';
  static String billsRowDelete(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.delete';
  static String billsRowEdit(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.edit';
  static String billsRowEditIcon(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.edit_icon';
  static String billsRowDeleteIcon(int monthKey, int templateId) => 'bills.month.$monthKey.row.$templateId.delete_icon';
  static const billsAddDialogSave = 'bills.add_dialog.save';
  static const billsAddDialogCancel = 'bills.add_dialog.cancel';

  static const billTemplatesPage = 'bill_templates.page';
  static const billTemplatesTitle = 'bill_templates.title';
  static const billTemplatesBack = 'bill_templates.back';
  static const billTemplatesBackIcon = 'bill_templates.back_icon';
  static const billTemplatesLoading = 'bill_templates.loading';
  static const billTemplatesError = 'bill_templates.error';
  static String billTemplatesSection(String category) => 'bill_templates.section.$category';
  static String billTemplatesSectionTitle(String category) => 'bill_templates.section.$category.title';
  static String billTemplatesEmpty(String category) => 'bill_templates.section.$category.empty';
  static String billTemplatesInput(String category) => 'bill_templates.section.$category.input';
  static String billTemplatesAdd(String category) => 'bill_templates.section.$category.add';
  static String billTemplatesAddIcon(String category) => 'bill_templates.section.$category.add_icon';
  static String billTemplatesRow(int id) => 'bill_templates.row.$id';
  static String billTemplatesRowName(int id) => 'bill_templates.row.$id.name';
  static String billTemplatesRowDelete(int id) => 'bill_templates.row.$id.delete';
  static String billTemplatesRowDeleteIcon(int id) => 'bill_templates.row.$id.delete_icon';
  static String billTemplatesRowDetails(int id) => 'bill_templates.row.$id.details';
  static String billTemplatesRowEdit(int id) => 'bill_templates.row.$id.edit';
  static String billTemplatesRowEditIcon(int id) => 'bill_templates.row.$id.edit_icon';
  static String billTemplatesDueDayInput(String category) => 'bill_templates.section.$category.due_day_input';
  static const billTemplatesEditDialog = 'bill_templates.edit_dialog';
  static const billTemplatesEditTitle = 'bill_templates.edit_dialog.title';
  static const billTemplatesEditName = 'bill_templates.edit_dialog.name';
  static const billTemplatesEditDueDay = 'bill_templates.edit_dialog.due_day';
  static const billTemplatesEditSave = 'bill_templates.edit_dialog.save';
  static const billTemplatesEditCancel = 'bill_templates.edit_dialog.cancel';

  static const confirmDialog = 'dialog.confirm';
  static const confirmDialogMessage = 'dialog.confirm.message';
  static const confirmDialogYes = 'dialog.confirm.yes';
  static const confirmDialogNo = 'dialog.confirm.no';

  static const dayPicker = 'dialog.day_picker';
  static const dayPickerTitle = 'dialog.day_picker.title';
  static const dayPickerClear = 'dialog.day_picker.clear';
  static const dayPickerCancel = 'dialog.day_picker.cancel';
  static String dayPickerDay(int day) => 'dialog.day_picker.day_$day';

  static const todoPage = 'todo.page';
  static const todoTitle = 'todo.title';
  static const todoCurrentWeek = 'todo.current_week';
  static const todoCurrentWeekIcon = 'todo.current_week_icon';
  static const todoJump = 'todo.jump';
  static const todoJumpIcon = 'todo.jump_icon';
  static const todoRecurringButton = 'todo.recurring_button';
  static const todoWeekLabel = 'todo.week_label';
  static const todoPreviousWeek = 'todo.previous_week';
  static const todoPreviousWeekIcon = 'todo.previous_week_icon';
  static const todoNextWeek = 'todo.next_week';
  static const todoNextWeekIcon = 'todo.next_week_icon';
  static const todoPager = 'todo.pager';
  static const todoTaskDialog = 'todo.task_dialog';
  static const todoTaskDialogTitle = 'todo.task_dialog.title';
  static const todoTaskDialogDate = 'todo.task_dialog.date';
  static const todoTaskDialogName = 'todo.task_dialog.name';
  static const todoTaskDialogDescription = 'todo.task_dialog.description';
  static const todoTaskDialogTime = 'todo.task_dialog.time';
  static const todoTaskDialogTimeClear = 'todo.task_dialog.time_clear';
  static const todoTaskDialogEndTime = 'todo.task_dialog.end_time';
  static const todoTaskDialogEndTimeClear = 'todo.task_dialog.end_time_clear';
  static const todoTaskDialogReminder = 'todo.task_dialog.reminder';
  static const todoTaskDialogReminderClear = 'todo.task_dialog.reminder_clear';
  static const todoReminderDialog = 'todo.reminder_dialog';
  static const todoReminderDialogTitle = 'todo.reminder_dialog.title';
  static const todoReminderDialogSave = 'todo.reminder_dialog.save';
  static const todoReminderDialogCancel = 'todo.reminder_dialog.cancel';
  static const todoTaskDialogSave = 'todo.task_dialog.save';
  static const todoTaskDialogCancel = 'todo.task_dialog.cancel';
  static const todoRecurringPage = 'todo_recurring.page';
  static const todoRecurringTitle = 'todo_recurring.title';
  static const todoRecurringBack = 'todo_recurring.back';
  static const todoRecurringBackIcon = 'todo_recurring.back_icon';
  static const todoRecurringLoading = 'todo_recurring.loading';
  static const todoRecurringError = 'todo_recurring.error';
  static String todoWeek(int weekKey) => 'todo.week.$weekKey';
  static String todoWeekLoading(int weekKey) => 'todo.week.$weekKey.loading';
  static String todoWeekError(int weekKey) => 'todo.week.$weekKey.error';
  static String todoDay(int dateKey) => 'todo.day.$dateKey';
  static String todoDayTitle(int dateKey) => 'todo.day.$dateKey.title';
  static String todoDayEmpty(int dateKey) => 'todo.day.$dateKey.empty';
  static String todoDayAdd(int dateKey) => 'todo.day.$dateKey.add';
  static String todoDayAddIcon(int dateKey) => 'todo.day.$dateKey.add_icon';
  static String todoItem(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey';
  static String todoItemName(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.name';
  static String todoItemCheckbox(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.checkbox';
  static String todoItemTime(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.time';
  static String todoItemWeeklyTag(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.weekly_tag';
  static String todoItemExpandIcon(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.expand_icon';
  static String todoItemDescription(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.description';
  static String todoItemReminderIcon(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.reminder_icon';
  static String todoItemEdit(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.edit';
  static String todoItemEditIcon(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.edit_icon';
  static String todoItemDelete(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.delete';
  static String todoItemDeleteIcon(int dateKey, String itemKey) => 'todo.day.$dateKey.item.$itemKey.delete_icon';
  static String todoReminderOption(String reminder) => 'todo.reminder_dialog.option.$reminder';
  static String todoReminderOptionCheckbox(String reminder) => 'todo.reminder_dialog.option.$reminder.checkbox';
  static String todoRecurringSection(int weekday) => 'todo_recurring.section.$weekday';
  static String todoRecurringSectionTitle(int weekday) => 'todo_recurring.section.$weekday.title';
  static String todoRecurringEmpty(int weekday) => 'todo_recurring.section.$weekday.empty';
  static String todoRecurringAdd(int weekday) => 'todo_recurring.section.$weekday.add';
  static String todoRecurringAddIcon(int weekday) => 'todo_recurring.section.$weekday.add_icon';
  static String todoRecurringRow(int id) => 'todo_recurring.row.$id';
  static String todoRecurringRowName(int id) => 'todo_recurring.row.$id.name';
  static String todoRecurringRowDetails(int id) => 'todo_recurring.row.$id.details';
  static String todoRecurringRowDescription(int id) => 'todo_recurring.row.$id.description';
  static String todoRecurringRowReminderIcon(int id) => 'todo_recurring.row.$id.reminder_icon';
  static String todoRecurringRowEdit(int id) => 'todo_recurring.row.$id.edit';
  static String todoRecurringRowEditIcon(int id) => 'todo_recurring.row.$id.edit_icon';
  static String todoRecurringRowDelete(int id) => 'todo_recurring.row.$id.delete';
  static String todoRecurringRowDeleteIcon(int id) => 'todo_recurring.row.$id.delete_icon';

  static const shoppingPage = 'shopping.page';
  static const shoppingTitle = 'shopping.title';
  static const shoppingSectionToBuy = 'shopping.section_to_buy';
  static const shoppingSectionBought = 'shopping.section_bought';
  static const shoppingLoading = 'shopping.loading';
  static const shoppingError = 'shopping.error';
  static const shoppingBoughtEmpty = 'shopping.bought_empty';
  static const shoppingAddCategory = 'shopping.add_category';
  static const shoppingCategoryDialog = 'shopping.category_dialog';
  static const shoppingCategoryDialogTitle = 'shopping.category_dialog.title';
  static const shoppingCategoryDialogName = 'shopping.category_dialog.name';
  static const shoppingCategoryDialogColorLabel = 'shopping.category_dialog.color_label';
  static const shoppingCategoryDialogSave = 'shopping.category_dialog.save';
  static const shoppingCategoryDialogCancel = 'shopping.category_dialog.cancel';
  static const shoppingItemDialog = 'shopping.item_dialog';
  static const shoppingItemDialogTitle = 'shopping.item_dialog.title';
  static const shoppingItemDialogCategory = 'shopping.item_dialog.category';
  static const shoppingItemDialogName = 'shopping.item_dialog.name';
  static const shoppingItemDialogDueDate = 'shopping.item_dialog.due_date';
  static const shoppingItemDialogDueDateClear = 'shopping.item_dialog.due_date_clear';
  static const shoppingItemDialogReminder = 'shopping.item_dialog.reminder';
  static const shoppingItemDialogReminderClear = 'shopping.item_dialog.reminder_clear';
  static const shoppingItemDialogSave = 'shopping.item_dialog.save';
  static const shoppingItemDialogCancel = 'shopping.item_dialog.cancel';
  static const shoppingReminderDialog = 'shopping.reminder_dialog';
  static const shoppingReminderDialogTitle = 'shopping.reminder_dialog.title';
  static const shoppingReminderDialogSave = 'shopping.reminder_dialog.save';
  static const shoppingReminderDialogCancel = 'shopping.reminder_dialog.cancel';
  static String shoppingCategoryDialogColor(String color) => 'shopping.category_dialog.color.$color';
  static String shoppingReminderOption(String reminder) => 'shopping.reminder_dialog.option.$reminder';
  static String shoppingReminderOptionCheckbox(String reminder) => 'shopping.reminder_dialog.option.$reminder.checkbox';
  static String shoppingCategory(int id) => 'shopping.category.$id';
  static String shoppingCategoryTitle(int id) => 'shopping.category.$id.title';
  static String shoppingCategoryEmpty(int id) => 'shopping.category.$id.empty';
  static String shoppingCategoryAdd(int id) => 'shopping.category.$id.add';
  static String shoppingCategoryAddIcon(int id) => 'shopping.category.$id.add_icon';
  static String shoppingCategoryEdit(int id) => 'shopping.category.$id.edit';
  static String shoppingCategoryEditIcon(int id) => 'shopping.category.$id.edit_icon';
  static String shoppingCategoryDelete(int id) => 'shopping.category.$id.delete';
  static String shoppingCategoryDeleteIcon(int id) => 'shopping.category.$id.delete_icon';
  static String shoppingItem(int id) => 'shopping.item.$id';
  static String shoppingItemName(int id) => 'shopping.item.$id.name';
  static String shoppingItemDueDate(int id) => 'shopping.item.$id.due_date';
  static String shoppingItemReminderIcon(int id) => 'shopping.item.$id.reminder_icon';
  static String shoppingItemEdit(int id) => 'shopping.item.$id.edit';
  static String shoppingItemEditIcon(int id) => 'shopping.item.$id.edit_icon';
  static String shoppingItemDelete(int id) => 'shopping.item.$id.delete';
  static String shoppingItemDeleteIcon(int id) => 'shopping.item.$id.delete_icon';
  static String shoppingItemMove(int id) => 'shopping.item.$id.move';
  static String shoppingItemMoveIcon(int id) => 'shopping.item.$id.move_icon';
  static String shoppingItemCheckbox(int id) => 'shopping.item.$id.checkbox';

  static const settingsPage = 'settings.page';
  static const settingsTitle = 'settings.title';
  static const settingsLanguageLabel = 'settings.language_label';
  static const settingsLanguageOptions = 'settings.language_options';
  static const settingsLanguageOptionPl = 'settings.language_option_pl';
  static const settingsLanguageOptionEn = 'settings.language_option_en';
  static const settingsThemeLabel = 'settings.theme_label';
  static const settingsThemeOptions = 'settings.theme_options';
  static const settingsThemeOptionSystem = 'settings.theme_option_system';
  static const settingsThemeOptionLight = 'settings.theme_option_light';
  static const settingsThemeOptionDark = 'settings.theme_option_dark';

  static const all = <String>[
    appLoading,
    navigationShell,
    navigationBar,
    navigationTabBills,
    navigationTabBillsIcon,
    navigationTabTodo,
    navigationTabTodoIcon,
    navigationTabShopping,
    navigationTabShoppingIcon,
    navigationTabSettings,
    navigationTabSettingsIcon,
    billsPage,
    billsTitle,
    billsTemplatesButton,
    billsMonthLabel,
    billsPreviousMonth,
    billsPreviousMonthIcon,
    billsNextMonth,
    billsNextMonthIcon,
    billsPager,
    billsAddDialog,
    billsAddDialogTitle,
    billsAddDialogMonth,
    billsAddDialogName,
    billsAddDialogDueDay,
    billsAddDialogSave,
    billsAddDialogCancel,
    billTemplatesPage,
    billTemplatesTitle,
    billTemplatesBack,
    billTemplatesBackIcon,
    billTemplatesLoading,
    billTemplatesError,
    billTemplatesEditDialog,
    billTemplatesEditTitle,
    billTemplatesEditName,
    billTemplatesEditDueDay,
    billTemplatesEditSave,
    billTemplatesEditCancel,
    confirmDialog,
    confirmDialogMessage,
    confirmDialogYes,
    confirmDialogNo,
    dayPicker,
    dayPickerTitle,
    dayPickerClear,
    dayPickerCancel,
    todoPage,
    todoTitle,
    todoCurrentWeek,
    todoCurrentWeekIcon,
    todoJump,
    todoJumpIcon,
    todoRecurringButton,
    todoWeekLabel,
    todoPreviousWeek,
    todoPreviousWeekIcon,
    todoNextWeek,
    todoNextWeekIcon,
    todoPager,
    todoTaskDialog,
    todoTaskDialogTitle,
    todoTaskDialogDate,
    todoTaskDialogName,
    todoTaskDialogDescription,
    todoTaskDialogTime,
    todoTaskDialogTimeClear,
    todoTaskDialogEndTime,
    todoTaskDialogEndTimeClear,
    todoTaskDialogReminder,
    todoTaskDialogReminderClear,
    todoReminderDialog,
    todoReminderDialogTitle,
    todoReminderDialogSave,
    todoReminderDialogCancel,
    todoTaskDialogSave,
    todoTaskDialogCancel,
    todoRecurringPage,
    todoRecurringTitle,
    todoRecurringBack,
    todoRecurringBackIcon,
    todoRecurringLoading,
    todoRecurringError,
    shoppingPage,
    shoppingTitle,
    shoppingSectionToBuy,
    shoppingSectionBought,
    shoppingLoading,
    shoppingError,
    shoppingBoughtEmpty,
    shoppingAddCategory,
    shoppingCategoryDialog,
    shoppingCategoryDialogTitle,
    shoppingCategoryDialogName,
    shoppingCategoryDialogColorLabel,
    shoppingCategoryDialogSave,
    shoppingCategoryDialogCancel,
    shoppingItemDialog,
    shoppingItemDialogTitle,
    shoppingItemDialogCategory,
    shoppingItemDialogName,
    shoppingItemDialogDueDate,
    shoppingItemDialogDueDateClear,
    shoppingItemDialogReminder,
    shoppingItemDialogReminderClear,
    shoppingItemDialogSave,
    shoppingItemDialogCancel,
    shoppingReminderDialog,
    shoppingReminderDialogTitle,
    shoppingReminderDialogSave,
    shoppingReminderDialogCancel,
    settingsPage,
    settingsTitle,
    settingsLanguageLabel,
    settingsLanguageOptions,
    settingsLanguageOptionPl,
    settingsLanguageOptionEn,
    settingsThemeLabel,
    settingsThemeOptions,
    settingsThemeOptionSystem,
    settingsThemeOptionLight,
    settingsThemeOptionDark,
  ];
}
