// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'PayDo';

  @override
  String get navBills => 'Rachunki';

  @override
  String get navTodo => 'Todo';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageEnglish => 'Angielski';

  @override
  String get billsTemplatesButton => 'Szablony';

  @override
  String get billTemplatesTitle => 'Szablony rachunków';

  @override
  String get billCategoryPersonal => 'Osobiste';

  @override
  String get billCategoryCompany => 'Firmowe';

  @override
  String get billsEmpty => 'Brak rachunków. Dodaj szablon.';

  @override
  String get billTemplatesEmpty => 'Brak szablonów';

  @override
  String get billTemplateNameHint => 'Nazwa rachunku';

  @override
  String get billTemplateAdd => 'Dodaj';

  @override
  String billAddOneOff(String category) {
    return 'Dodaj jednorazowy rachunek: $category';
  }

  @override
  String get billAddOneOffTitle => 'Rachunek jednorazowy';

  @override
  String get billOneOffTag => 'jednorazowy';

  @override
  String confirmDeleteBill(String name) {
    return 'Czy na pewno usunąć rachunek „$name”?';
  }

  @override
  String billTemplateDelete(String name) {
    return 'Usuń $name';
  }

  @override
  String get back => 'Wstecz';

  @override
  String get previousMonth => 'Poprzedni miesiąc';

  @override
  String get nextMonth => 'Następny miesiąc';

  @override
  String get loadError => 'Nie udało się wczytać danych';

  @override
  String get navShopping => 'Zakupy';

  @override
  String billDueDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Termin: $dateString';
  }

  @override
  String billPaidOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zapłacono: $dateString';
  }

  @override
  String billSetDueDate(String name) {
    return 'Ustaw termin płatności: $name';
  }

  @override
  String get reminderTitle => 'Nieopłacony rachunek';

  @override
  String reminderBody(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$name – termin płatności minął $dateString. Oznacz rachunek jako opłacony.';
  }

  @override
  String get reminderChannelName => 'Przypomnienia o rachunkach';

  @override
  String get billTemplateDueDayHint => 'Dzień';

  @override
  String get billTemplateDueDayPickerTitle => 'Dzień terminu płatności';

  @override
  String get billTemplateNoDueDay => 'Bez terminu';

  @override
  String billTemplateDueDay(int day) {
    return 'Termin: $day. dzień miesiąca';
  }

  @override
  String billTemplateEdit(String name) {
    return 'Edytuj $name';
  }

  @override
  String get billTemplateEditTitle => 'Edytuj szablon';

  @override
  String get save => 'Zapisz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String confirmDeleteTemplate(String name) {
    return 'Czy na pewno usunąć szablon „$name”?';
  }

  @override
  String confirmEditTemplate(String name) {
    return 'Czy na pewno zapisać zmiany w szablonie „$name”?';
  }

  @override
  String get todoRecurringButton => 'Powtarzalne';

  @override
  String get todoJumpToDate => 'Przejdź do daty';

  @override
  String get previousWeek => 'Poprzedni tydzień';

  @override
  String get nextWeek => 'Następny tydzień';

  @override
  String todoWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get todoDayEmpty => 'Brak zadań';

  @override
  String todoAddTask(String day) {
    return 'Dodaj zadanie: $day';
  }

  @override
  String get todoAddTaskTitle => 'Nowe zadanie';

  @override
  String get todoTaskNameHint => 'Nazwa zadania';

  @override
  String get todoClearTime => 'Bez godziny';

  @override
  String get todoTimePickerTitle => 'Godzina zadania';

  @override
  String get todoAdd => 'Dodaj';

  @override
  String get todoWeeklyTag => 'co tydzień';

  @override
  String todoDelete(String name) {
    return 'Usuń $name';
  }

  @override
  String confirmDeleteTask(String name) {
    return 'Czy na pewno usunąć zadanie „$name”?';
  }

  @override
  String confirmDeleteRecurring(String name) {
    return 'Czy na pewno usunąć zadanie powtarzalne „$name”?';
  }

  @override
  String get todoRecurringTitle => 'Zadania powtarzalne';

  @override
  String get todoRecurringEmpty => 'Brak zadań powtarzalnych';

  @override
  String get todoCurrentWeek => 'Bieżący tydzień';

  @override
  String get todoStartTimeHint => 'Od';

  @override
  String get todoEndTimeHint => 'Do';

  @override
  String get todoEndTimePickerTitle => 'Godzina końca';

  @override
  String todoTimeRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get todoDescriptionHint => 'Opis (opcjonalnie)';

  @override
  String get todoEditTaskTitle => 'Edytuj zadanie';

  @override
  String get todoNewRecurringTitle => 'Nowe zadanie powtarzalne';

  @override
  String get todoEditRecurringTitle => 'Edytuj zadanie powtarzalne';

  @override
  String todoEveryWeekday(String day) {
    return 'Co tydzień: $day';
  }

  @override
  String todoAddRecurring(String day) {
    return 'Dodaj zadanie powtarzalne: $day';
  }

  @override
  String todoEdit(String name) {
    return 'Edytuj $name';
  }

  @override
  String todoShowDescription(String name) {
    return 'Pokaż opis: $name';
  }

  @override
  String get todoReminderHint => 'Przypomnienie';

  @override
  String get todoReminderPickerTitle => 'Przypomnij mi';

  @override
  String get todoClearReminder => 'Bez przypomnienia';

  @override
  String get todoReminderAtStart => 'W chwili rozpoczęcia';

  @override
  String get todoReminderMinutes15 => '15 minut wcześniej';

  @override
  String get todoReminderMinutes30 => '30 minut wcześniej';

  @override
  String get todoReminderHour1 => '1 godzinę wcześniej';

  @override
  String get todoReminderHours2 => '2 godziny wcześniej';

  @override
  String get todoReminderDay1 => '1 dzień wcześniej';

  @override
  String get todoReminderWeek1 => '1 tydzień wcześniej';

  @override
  String todoReminderSet(String when) {
    return 'Przypomnienie: $when';
  }

  @override
  String todoReminderBody(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Zadanie: $dateString, godz. $timeString';
  }

  @override
  String todoReminderBodyAllDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zadanie: $dateString';
  }

  @override
  String get todoReminderChannelName => 'Przypomnienia o zadaniach';

  @override
  String get billEditOneOffTitle => 'Edytuj rachunek jednorazowy';

  @override
  String confirmEditBill(String name) {
    return 'Czy na pewno zapisać zmiany w rachunku „$name”?';
  }

  @override
  String confirmChangeBillDueDate(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Czy na pewno zmienić termin rachunku „$name” na $dateString?';
  }

  @override
  String confirmEditTask(String name) {
    return 'Czy na pewno zapisać zmiany w zadaniu „$name”?';
  }

  @override
  String confirmEditRecurring(String name) {
    return 'Czy na pewno zapisać zmiany w zadaniu powtarzalnym „$name”?';
  }

  @override
  String get shoppingSectionToBuy => 'Do kupienia';

  @override
  String get shoppingSectionBought => 'Kupione';

  @override
  String get shoppingCategoryGroceries => 'Spożywcze';

  @override
  String get shoppingCategoryDrugstore => 'Drogeria';

  @override
  String get shoppingCategoryHome => 'Dom';

  @override
  String get shoppingCategoryOther => 'Inne';

  @override
  String get shoppingAddCategory => 'Dodaj kategorię';

  @override
  String get shoppingNewCategoryTitle => 'Nowa kategoria';

  @override
  String get shoppingEditCategoryTitle => 'Edytuj kategorię';

  @override
  String get shoppingCategoryNameHint => 'Nazwa kategorii';

  @override
  String get shoppingCategoryColor => 'Kolor listy';

  @override
  String shoppingColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'emerald': 'Szmaragdowy',
      'sky': 'Błękitny',
      'orange': 'Pomarańczowy',
      'violet': 'Fioletowy',
      'pink': 'Różowy',
      'yellow': 'Żółty',
      'red': 'Czerwony',
      'other': 'Szary',
    });
    return '$_temp0';
  }

  @override
  String get shoppingCategoryEmpty => 'Brak produktów';

  @override
  String get shoppingBoughtEmpty => 'Nic jeszcze nie kupiono';

  @override
  String shoppingAddItem(String category) {
    return 'Dodaj produkt: $category';
  }

  @override
  String get shoppingNewItemTitle => 'Nowy produkt';

  @override
  String get shoppingEditItemTitle => 'Edytuj produkt';

  @override
  String get shoppingItemNameHint => 'Nazwa produktu';

  @override
  String get shoppingDueDateHint => 'Termin';

  @override
  String get shoppingClearDueDate => 'Bez terminu';

  @override
  String shoppingDueDate(String date) {
    return 'Termin: $date';
  }

  @override
  String get shoppingReminderHint => 'Przypomnienie';

  @override
  String get shoppingReminderPickerTitle => 'Przypomnij mi';

  @override
  String get shoppingClearReminder => 'Bez przypomnienia';

  @override
  String get shoppingReminderOnDueDay => 'W dniu terminu';

  @override
  String get shoppingReminderDay1 => '1 dzień wcześniej';

  @override
  String get shoppingReminderDays2 => '2 dni wcześniej';

  @override
  String get shoppingReminderWeek1 => '1 tydzień wcześniej';

  @override
  String shoppingReminderSet(String when) {
    return 'Przypomnienie: $when';
  }

  @override
  String shoppingReminderBody(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Kup do: $dateString';
  }

  @override
  String get shoppingReminderChannelName => 'Przypomnienia o zakupach';

  @override
  String get shoppingAdd => 'Dodaj';

  @override
  String shoppingEdit(String name) {
    return 'Edytuj $name';
  }

  @override
  String shoppingDelete(String name) {
    return 'Usuń $name';
  }

  @override
  String shoppingMoveToBought(String name) {
    return 'Przenieś do kupionych: $name';
  }

  @override
  String confirmEditShoppingItem(String name) {
    return 'Czy na pewno zapisać zmiany w produkcie „$name”?';
  }

  @override
  String confirmDeleteShoppingItem(String name) {
    return 'Czy na pewno usunąć produkt „$name”?';
  }

  @override
  String confirmEditShoppingCategory(String name) {
    return 'Czy na pewno zapisać zmiany w kategorii „$name”?';
  }

  @override
  String confirmDeleteShoppingCategory(String name) {
    return 'Czy na pewno usunąć kategorię „$name” razem z jej produktami?';
  }

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';
}
