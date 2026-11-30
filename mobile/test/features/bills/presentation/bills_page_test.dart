import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/core/widgets/app_checkbox.dart';
import 'package:paydo/features/bills/domain/bill.dart';
import 'package:paydo/features/bills/domain/bill_category.dart';
import 'package:paydo/features/bills/presentation/bills_page.dart';

import '../../../support/builders/bill_template_builder.dart';
import '../../../support/fakes/in_memory_bills_repository.dart';
import '../../../support/finders.dart';
import '../../../support/pump_app.dart';

final _nov = YearMonth(2026, 11);
final _oct = YearMonth(2026, 10);
const _personal = 'personal';
const _company = 'company';

InMemoryBillsRepository _repository({Map<(int, YearMonth), BillEntry> entries = const {}}) => InMemoryBillsRepository(
  templates: [
    BillTemplateBuilder().withId(1).withName('Czynsz').startingAt(YearMonth(2026, 1)).build(),
    BillTemplateBuilder().withId(2).withName('ZUS').inCategory(BillCategory.company).startingAt(YearMonth(2026, 1)).build(),
  ],
  entries: entries,
);

Future<void> _pump(WidgetTester tester, {InMemoryBillsRepository? bills, Locale locale = const Locale('pl')}) async {
  await pumpApp(tester, const BillsPage(), bills: bills ?? _repository(), locale: locale);
  await tester.pumpAndSettle();
}

bool _checked(WidgetTester tester, YearMonth month, int id) =>
    tester.widget<AppCheckbox>(find.ancestor(of: byId(TestIds.billsRowCheckbox(month.key, id)), matching: find.byType(AppCheckbox))).value;

bool _enabled(WidgetTester tester, String id) =>
    tester.widget<TextButton>(find.descendant(of: byId(id), matching: find.byType(TextButton))).onPressed != null;

Color? _yesColor(WidgetTester tester) {
  final finder = find.descendant(of: byId(TestIds.confirmDialogYes), matching: find.byType(FilledButton));
  final style = tester.widget<FilledButton>(finder).style ?? FilledButtonTheme.of(tester.element(finder)).style!;
  return style.backgroundColor!.resolve({});
}

Color? _borderColor(WidgetTester tester, YearMonth month, int id) {
  final row = tester.widget<Container>(find.descendant(of: byId(TestIds.billsRow(month.key, id)), matching: find.byType(Container)).first);
  return ((row.decoration! as BoxDecoration).border! as Border).top.color;
}

void main() {
  testWidgets('shows the header with the current month and the templates button', (tester) async {
    await _pump(tester);

    expect(byId(TestIds.billsPage), findsOneWidget);
    expect(textOf(tester, TestIds.billsTitle), 'Rachunki');
    expect(textOf(tester, TestIds.billsTemplatesButton), 'Szablony');
    expect(textOf(tester, TestIds.billsMonthLabel), 'Listopad 2026');
    expect(byId(TestIds.billsPreviousMonth), findsOneWidget);
    expect(byId(TestIds.billsNextMonth), findsOneWidget);
    expect(byId(TestIds.billsPreviousMonthIcon), findsOneWidget);
    expect(byId(TestIds.billsNextMonthIcon), findsOneWidget);
    expect(byId(TestIds.billsPager), findsOneWidget);
    expect(byId(TestIds.billsMonth(_nov.key)), findsOneWidget);
  });

  testWidgets('shows the month in English for the en locale', (tester) async {
    await _pump(tester, locale: const Locale('en'));

    expect(textOf(tester, TestIds.billsTitle), 'Bills');
    expect(textOf(tester, TestIds.billsTemplatesButton), 'Templates');
    expect(textOf(tester, TestIds.billsMonthLabel), 'November 2026');
    expect(textOf(tester, TestIds.billsSectionTitle(_nov.key, _personal)), 'Personal');
    expect(textOf(tester, TestIds.billsSectionTitle(_nov.key, _company)), 'Company');
  });

  testWidgets('lists the bills in Personal and Company sections', (tester) async {
    await _pump(tester);

    expect(byId(TestIds.billsSection(_nov.key, _personal)), findsOneWidget);
    expect(byId(TestIds.billsSection(_nov.key, _company)), findsOneWidget);
    expect(textOf(tester, TestIds.billsSectionTitle(_nov.key, _personal)), 'Osobiste');
    expect(textOf(tester, TestIds.billsSectionTitle(_nov.key, _company)), 'Firmowe');
    expect(byId(TestIds.billsRow(_nov.key, 1)), findsOneWidget);
    expect(textOf(tester, TestIds.billsRowName(_nov.key, 1)), 'Czynsz');
    expect(textOf(tester, TestIds.billsRowName(_nov.key, 2)), 'ZUS');
    expect(
      find.descendant(of: byId(TestIds.billsSection(_nov.key, _company)), matching: byId(TestIds.billsRow(_nov.key, 2))),
      findsOneWidget,
    );
    expect(_checked(tester, _nov, 1), isFalse);
  });

  testWidgets('shows an empty message in sections without bills', (tester) async {
    await _pump(tester, bills: InMemoryBillsRepository());

    expect(textOf(tester, TestIds.billsSectionEmpty(_nov.key, _personal)), 'Brak rachunków. Dodaj szablon.');
    expect(byId(TestIds.billsSectionEmpty(_nov.key, _company)), findsOneWidget);
  });

  testWidgets('tapping the checkbox marks the bill paid and persists it', (tester) async {
    final repository = _repository();
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsRowCheckbox(_nov.key, 1)));
    await tester.pumpAndSettle();

    expect(_checked(tester, _nov, 1), isTrue);
    expect(repository.paidIn(_nov), {1});
    final name = textWidget(tester, TestIds.billsRowName(_nov.key, 1));
    expect(name.style?.decoration, TextDecoration.lineThrough);
    expect(name.style?.color, AppColors.dark.textMuted);

    await tester.tap(byId(TestIds.billsRow(_nov.key, 1)));
    await tester.pumpAndSettle();
    expect(_checked(tester, _nov, 1), isFalse);
    expect(repository.paidIn(_nov), isEmpty);
  });

  testWidgets('the section plus button adds a one-time bill to that month and section only', (tester) async {
    final repository = InMemoryBillsRepository();
    await _pump(tester, bills: repository);
    expect(byId(TestIds.billsSectionAddIcon(_nov.key, _personal)), findsOneWidget);

    await tester.tap(byId(TestIds.billsSectionAdd(_nov.key, _company)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsAddDialogTitle), 'Rachunek jednorazowy');
    expect(textOf(tester, TestIds.billsAddDialogMonth), 'Listopad 2026');
    expect(
      tester.widget<FilledButton>(find.descendant(of: byId(TestIds.billsAddDialogSave), matching: find.byType(FilledButton))).onPressed,
      isNull,
    );

    await tester.enterText(byId(TestIds.billsAddDialogName), 'Naprawa');
    await tester.pump();
    await tester.tap(byId(TestIds.billsAddDialogSave));
    await tester.pumpAndSettle();

    expect(byId(TestIds.billsAddDialog), findsNothing);
    final id = repository.storedTemplates.single.id;
    expect(textOf(tester, TestIds.billsRowName(_nov.key, id)), 'Naprawa');
    expect(
      find.descendant(of: byId(TestIds.billsSection(_nov.key, _company)), matching: byId(TestIds.billsRow(_nov.key, id))),
      findsOneWidget,
    );

    await tester.tap(byId(TestIds.billsNextMonth));
    await tester.pumpAndSettle();
    expect(byId(TestIds.billsRow(YearMonth(2026, 12).key, id)), findsNothing);
  });

  testWidgets('the one-time bill dialog takes an optional due day shown under the name', (tester) async {
    final repository = InMemoryBillsRepository();
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsSectionAdd(_nov.key, _personal)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsAddDialogDueDay), 'Dzień');
    await tester.enterText(byId(TestIds.billsAddDialogName), 'Naprawa');
    await pickDay(tester, TestIds.billsAddDialogDueDay, 20);
    expect(textOf(tester, TestIds.billsAddDialogDueDay), '20');
    await tester.tap(byId(TestIds.billsAddDialogSave));
    await tester.pumpAndSettle();

    final stored = repository.storedTemplates.single;
    expect(stored.dueDay, 20);
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, stored.id)), 'Termin: 20.11.2026');
  });

  testWidgets('a one-time bill can be deleted after confirming', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    final repository = InMemoryBillsRepository(templates: [once]);
    await _pump(tester, bills: repository);
    expect(byId(TestIds.billsRowDeleteIcon(_nov.key, 3)), findsOneWidget);

    await tester.tap(byId(TestIds.billsRowDelete(_nov.key, 3)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno usunąć rachunek „Naprawa”?');
    await tester.tap(byId(TestIds.confirmDialogNo));
    await tester.pumpAndSettle();
    expect(repository.storedTemplates, [once]);

    await tester.tap(byId(TestIds.billsRowDelete(_nov.key, 3)));
    await tester.pumpAndSettle();
    await tester.tap(byId(TestIds.confirmDialogYes));
    await tester.pumpAndSettle();

    expect(repository.storedTemplates, isEmpty);
    expect(byId(TestIds.billsRow(_nov.key, 3)), findsNothing);
  });

  testWidgets('one-time bills have an info border; overdue still wins with danger', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    final late = BillTemplateBuilder().withId(4).withName('Kurier').oneOffIn(_oct).build();
    await _pump(tester, bills: InMemoryBillsRepository(templates: [..._repository().storedTemplates, once, late]));

    expect(_borderColor(tester, _nov, 1), AppColors.dark.border);
    expect(_borderColor(tester, _nov, 3), AppColors.dark.info);

    await tester.tap(byId(TestIds.billsPreviousMonth));
    await tester.pumpAndSettle();
    expect(_borderColor(tester, _oct, 4), AppColors.dark.danger);
  });

  testWidgets('one-time bills show a "jednorazowy" tag, template bills do not', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    await _pump(tester, bills: InMemoryBillsRepository(templates: [..._repository().storedTemplates, once]));

    expect(textOf(tester, TestIds.billsRowOneOffTag(_nov.key, 3)), 'jednorazowy');
    expect(byId(TestIds.billsRowOneOffTag(_nov.key, 1)), findsNothing);
  });

  testWidgets('template bills have no delete or edit button', (tester) async {
    await _pump(tester);
    expect(byId(TestIds.billsRowDelete(_nov.key, 1)), findsNothing);
    expect(byId(TestIds.billsRowEdit(_nov.key, 1)), findsNothing);
  });

  testWidgets('the pencil edits a one-time bill in a prefilled dialog after a yellow confirmation', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).withDueDay(10).build();
    final repository = InMemoryBillsRepository(templates: [once]);
    await _pump(tester, bills: repository);
    expect(byId(TestIds.billsRowEditIcon(_nov.key, 3)), findsOneWidget);

    await tester.tap(byId(TestIds.billsRowEdit(_nov.key, 3)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsAddDialogTitle), 'Edytuj rachunek jednorazowy');
    expect(textOf(tester, TestIds.billsAddDialogMonth), 'Listopad 2026');
    expect(
      tester.widget<TextField>(find.descendant(of: byId(TestIds.billsAddDialogName), matching: find.byType(TextField))).controller!.text,
      'Naprawa',
    );
    expect(textOf(tester, TestIds.billsAddDialogDueDay), '10');
    expect(textOf(tester, TestIds.billsAddDialogSave), 'Zapisz');

    await tester.enterText(byId(TestIds.billsAddDialogName), 'Naprawa auta');
    await pickDay(tester, TestIds.billsAddDialogDueDay, 20);
    await tester.tap(byId(TestIds.billsAddDialogSave));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zapisać zmiany w rachunku „Naprawa”?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    expect(repository.storedTemplates, [once], reason: 'nothing saved before Yes');
    await tester.tap(byId(TestIds.confirmDialogYes));
    await tester.pumpAndSettle();

    expect(byId(TestIds.billsAddDialog), findsNothing);
    final stored = repository.storedTemplates.single;
    expect((stored.name, stored.dueDay, stored.isOneOff), ('Naprawa auta', 20, true));
    expect(textOf(tester, TestIds.billsRowName(_nov.key, 3)), 'Naprawa auta');
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 3)), 'Termin: 20.11.2026');
  });

  testWidgets('a paid bill is read-only: calendar and pencil are disabled until it is unticked', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    final paid = BillEntry(paidAt: DateTime.utc(2026, 11, 5));
    final repository = InMemoryBillsRepository(
      templates: [..._repository().storedTemplates, once],
      entries: {(1, _nov): paid, (3, _nov): paid},
    );
    await _pump(tester, bills: repository);

    for (final id in [TestIds.billsRowDueDate(_nov.key, 1), TestIds.billsRowDueDate(_nov.key, 3), TestIds.billsRowEdit(_nov.key, 3)]) {
      expect(_enabled(tester, id), isFalse, reason: id);
    }
    expect(_enabled(tester, TestIds.billsRowDueDate(_nov.key, 2)), isTrue, reason: 'unpaid ZUS');
    for (final id in [TestIds.billsRowEdit(_nov.key, 3), TestIds.billsRowDueDate(_nov.key, 3)]) {
      await tester.tap(byId(id));
      await tester.pumpAndSettle();
      expect(byId(TestIds.billsAddDialog), findsNothing);
      expect(_checked(tester, _nov, 3), isTrue, reason: 'a tap on disabled $id does not reach the row');
    }

    await tester.tap(byId(TestIds.billsRowCheckbox(_nov.key, 3)));
    await tester.pumpAndSettle();
    expect(_enabled(tester, TestIds.billsRowEdit(_nov.key, 3)), isTrue);
    expect(_enabled(tester, TestIds.billsRowDueDate(_nov.key, 3)), isTrue);
  });

  testWidgets('No in the confirmation keeps the one-time bill unchanged', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    final repository = InMemoryBillsRepository(templates: [once]);
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsRowEdit(_nov.key, 3)));
    await tester.pumpAndSettle();
    await tester.enterText(byId(TestIds.billsAddDialogName), 'Inna');
    await tester.tap(byId(TestIds.billsAddDialogSave));
    await tester.pumpAndSettle();
    await tester.tap(byId(TestIds.confirmDialogNo));
    await tester.pumpAndSettle();

    expect(byId(TestIds.confirmDialog), findsNothing);
    expect(repository.storedTemplates, [once]);
    expect(textOf(tester, TestIds.billsRowName(_nov.key, 3)), 'Naprawa');
  });

  testWidgets('cancelling the edit changes nothing', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).build();
    final repository = InMemoryBillsRepository(templates: [once]);
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsRowEdit(_nov.key, 3)));
    await tester.pumpAndSettle();
    await tester.enterText(byId(TestIds.billsAddDialogName), 'Inna');
    await tester.tap(byId(TestIds.billsAddDialogCancel));
    await tester.pumpAndSettle();

    expect(repository.storedTemplates, [once]);
  });

  testWidgets('cancelling the one-time bill dialog adds nothing', (tester) async {
    final repository = InMemoryBillsRepository();
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsSectionAdd(_nov.key, _personal)));
    await tester.pumpAndSettle();
    await tester.enterText(byId(TestIds.billsAddDialogName), 'Naprawa');
    await tester.tap(byId(TestIds.billsAddDialogCancel));
    await tester.pumpAndSettle();

    expect(byId(TestIds.billsAddDialog), findsNothing);
    expect(repository.storedTemplates, isEmpty);
  });

  testWidgets('the previous / next buttons change the month', (tester) async {
    await _pump(tester);

    await tester.tap(byId(TestIds.billsPreviousMonth));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsMonthLabel), 'Październik 2026');
    expect(byId(TestIds.billsMonth(_oct.key)), findsOneWidget);

    await tester.tap(byId(TestIds.billsNextMonth));
    await tester.pumpAndSettle();
    await tester.tap(byId(TestIds.billsNextMonth));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsMonthLabel), 'Grudzień 2026');
  });

  testWidgets('crossing into a new month shows the new current month', (tester) async {
    var now = DateTime(2026, 11, 30, 23);
    await pumpApp(tester, const BillsPage(), bills: _repository(), clock: () => now);
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsMonthLabel), 'Listopad 2026');

    now = DateTime(2026, 12, 1, 0, 1);
    await tester.pump(const Duration(hours: 1));
    await tester.pumpAndSettle();

    expect(textOf(tester, TestIds.billsMonthLabel), 'Grudzień 2026');
    expect(byId(TestIds.billsMonth(YearMonth(2026, 12).key)), findsOneWidget);
    expect(byId(TestIds.billsMonth(YearMonth(2027, 1).key)), findsNothing);
  });

  testWidgets('swiping right shows the previous month, swiping left the next one', (tester) async {
    await _pump(tester);

    await tester.fling(byId(TestIds.billsPager), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsMonthLabel), 'Październik 2026');

    await tester.fling(byId(TestIds.billsPager), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    await tester.fling(byId(TestIds.billsPager), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsMonthLabel), 'Grudzień 2026');
  });

  testWidgets('stops 10 years back and 12 months ahead', (tester) async {
    await _pump(tester);

    for (var i = 0; i < 120; i++) {
      await tester.tap(byId(TestIds.billsPreviousMonth));
      await tester.pumpAndSettle();
    }
    expect(textOf(tester, TestIds.billsMonthLabel), 'Listopad 2016');
    expect(
      tester.widget<TextButton>(find.descendant(of: byId(TestIds.billsPreviousMonth), matching: find.byType(TextButton))).onPressed,
      isNull,
    );

    for (var i = 0; i < 132; i++) {
      await tester.tap(byId(TestIds.billsNextMonth));
      await tester.pumpAndSettle();
    }
    expect(textOf(tester, TestIds.billsMonthLabel), 'Listopad 2027');
    expect(
      tester.widget<TextButton>(find.descendant(of: byId(TestIds.billsNextMonth), matching: find.byType(TextButton))).onPressed,
      isNull,
    );
  });

  testWidgets('unpaid bills of past months are highlighted as overdue', (tester) async {
    await _pump(
      tester,
      bills: _repository(entries: {(2, _oct): BillEntry(paidAt: DateTime.utc(2026, 10, 10))}),
    );

    await tester.tap(byId(TestIds.billsPreviousMonth));
    await tester.pumpAndSettle();

    expect(textWidget(tester, TestIds.billsRowName(_oct.key, 1)).style?.color, AppColors.dark.danger);
    expect(textWidget(tester, TestIds.billsRowName(_oct.key, 2)).style?.color, AppColors.dark.textMuted);
  });

  testWidgets('the current month bills are not overdue', (tester) async {
    await _pump(tester);
    expect(textWidget(tester, TestIds.billsRowName(_nov.key, 1)).style?.color, AppColors.dark.text);
  });

  testWidgets('the templates button opens the templates page', (tester) async {
    await _pump(tester);

    await tester.tap(byId(TestIds.billsTemplatesButton));
    await tester.pumpAndSettle();

    expect(byId(TestIds.billTemplatesPage), findsOneWidget);
  });

  testWidgets('a bill with a due date that passed is overdue, on the due day it is not', (tester) async {
    await _pump(
      tester,
      bills: _repository(
        entries: {
          (1, _nov): BillEntry(dueDate: CalendarDate(2026, 11, 5)),
          (2, _nov): BillEntry(dueDate: CalendarDate(2026, 11, 6)),
        },
      ),
    );

    expect(textWidget(tester, TestIds.billsRowName(_nov.key, 1)).style?.color, AppColors.dark.danger);
    expect(textWidget(tester, TestIds.billsRowName(_nov.key, 2)).style?.color, AppColors.dark.text);
  });

  testWidgets('shows the due date and the payment date under the bill name', (tester) async {
    await _pump(
      tester,
      bills: _repository(entries: {(1, _nov): BillEntry(dueDate: CalendarDate(2026, 11, 20))}),
    );

    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 1)), 'Termin: 20.11.2026');
    expect(byId(TestIds.billsRowDetails(_nov.key, 2)), findsNothing);

    await tester.tap(byId(TestIds.billsRowCheckbox(_nov.key, 1)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 1)), 'Termin: 20.11.2026 · Zapłacono: 6.11.2026');

    await tester.tap(byId(TestIds.billsRowCheckbox(_nov.key, 2)));
    await tester.pumpAndSettle();
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 2)), 'Zapłacono: 6.11.2026');
  });

  testWidgets('the due date button on the right sets the due date with a date picker', (tester) async {
    final repository = _repository();
    await _pump(tester, bills: repository);
    expect(byId(TestIds.billsRowDueDateIcon(_nov.key, 1)), findsOneWidget);

    await tester.tap(byId(TestIds.billsRowDueDate(_nov.key, 1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(repository.entryOf(1, _nov).dueDate, CalendarDate(2026, 11, 20));
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 1)), 'Termin: 20.11.2026');
  });

  testWidgets('cancelling the date picker keeps the due date', (tester) async {
    final repository = _repository(entries: {(1, _nov): BillEntry(dueDate: CalendarDate(2026, 11, 20))});
    await _pump(tester, bills: repository);

    await tester.tap(byId(TestIds.billsRowDueDate(_nov.key, 1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();

    expect(repository.entryOf(1, _nov).dueDate, CalendarDate(2026, 11, 20));
  });

  testWidgets('changing the due date of a one-time bill asks a yellow yes/no; a template bill does not', (tester) async {
    final once = BillTemplateBuilder().withId(3).withName('Naprawa').oneOffIn(_nov).withDueDay(10).build();
    final repository = InMemoryBillsRepository(templates: [..._repository().storedTemplates, once]);
    await _pump(tester, bills: repository);

    Future<void> pick(int id, String day) async {
      await tester.ensureVisible(byId(TestIds.billsRowDueDate(_nov.key, id)));
      await tester.tap(byId(TestIds.billsRowDueDate(_nov.key, id)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(day));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    await pick(3, '20');
    expect(textOf(tester, TestIds.confirmDialogMessage), 'Czy na pewno zmienić termin rachunku „Naprawa” na 20.11.2026?');
    expect(_yesColor(tester), AppColors.dark.yellow);
    await tester.tap(byId(TestIds.confirmDialogNo));
    await tester.pumpAndSettle();
    expect(repository.entryOf(3, _nov).dueDate, isNull, reason: 'No keeps the due day');
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 3)), 'Termin: 10.11.2026');

    await pick(3, '20');
    await tester.tap(byId(TestIds.confirmDialogYes));
    await tester.pumpAndSettle();
    expect(repository.entryOf(3, _nov).dueDate, CalendarDate(2026, 11, 20));
    expect(textOf(tester, TestIds.billsRowDetails(_nov.key, 3)), 'Termin: 20.11.2026');

    await pick(1, '15');
    expect(byId(TestIds.confirmDialog), findsNothing);
    expect(repository.entryOf(1, _nov).dueDate, CalendarDate(2026, 11, 15));
  });
}
