import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/features/bills/application/bills_facade.dart';
import 'package:paydo/features/bills/data/sqlite_bills_repository.dart';
import 'package:paydo/features/bills/domain/bill_category.dart';
import 'package:paydo/features/bills/domain/bills_error.dart';

import '../../../support/open_test_database.dart';

void main() {
  late AppDatabase db;
  late SqliteBillsRepository repository;
  late DateTime now;
  late BillsFacade facade;
  final oct = YearMonth(2026, 10);
  final nov = YearMonth(2026, 11);
  final dec = YearMonth(2026, 12);

  setUp(() async {
    db = await openTestDatabase();
    repository = SqliteBillsRepository(db);
    now = DateTime(2026, 11, 6, 10);
    facade = BillsFacade(repository, () => now);
  });
  tearDown(() async => db.close());

  test('currentMonth and today follow the clock', () {
    expect(facade.currentMonth, nov);
    expect(facade.today, CalendarDate(2026, 11, 6));
    now = DateTime(2027, 1, 1);
    expect(facade.currentMonth, YearMonth(2027, 1));
  });

  group('addTemplate()', () {
    test('stores a trimmed template starting in the current month', () async {
      final t = await facade.addTemplate('  Rent ', BillCategory.personal);

      expect(t.name, 'Rent');
      expect(t.category, BillCategory.personal);
      expect(t.startMonth, nov);
      expect(await facade.templates(), [t]);
    });

    test('rejects an invalid name without writing', () async {
      await expectLater(facade.addTemplate('  ', BillCategory.company), throwsA(isA<EmptyBillName>()));
      expect(await facade.templates(), isEmpty);
    });
  });

  group('removeTemplate()', () {
    test('deletes a template that started in the current month', () async {
      final t = await facade.addTemplate('Rent', BillCategory.personal);
      await facade.removeTemplate(t);
      expect(await facade.templates(), isEmpty);
    });

    test('archives a template of the current month that has a paid bill, keeping that bill', () async {
      final t = await facade.addTemplate('Rent', BillCategory.personal);
      await facade.setPaid(t.id, nov, paid: true);

      await facade.removeTemplate(t);

      final templates = await facade.templates();
      expect(templates.single.isArchived, isTrue);
      expect((await facade.monthBills(nov, templates)).bills.single.paid, isTrue);
      expect((await facade.monthBills(dec, templates)).bills, isEmpty);
    });

    test('keeps paid bills of later months when archiving', () async {
      now = DateTime(2026, 10, 1);
      final t = await facade.addTemplate('Rent', BillCategory.personal);
      now = DateTime(2026, 11, 6);
      await facade.setPaid(t.id, dec, paid: true);

      await facade.removeTemplate(t);

      final templates = await facade.templates();
      expect((await facade.monthBills(nov, templates)).bills, isEmpty);
      expect((await facade.monthBills(dec, templates)).bills.single.paid, isTrue);
    });

    test('archives a template that started earlier, keeping its history', () async {
      now = DateTime(2026, 10, 1);
      final t = await facade.addTemplate('Rent', BillCategory.personal);
      await facade.setPaid(t.id, oct, paid: true);
      now = DateTime(2026, 11, 6);

      await facade.removeTemplate(t);

      final templates = await facade.templates();
      expect(templates.single.endMonth, nov);
      expect((await facade.monthBills(oct, templates)).bills.single.paid, isTrue);
      expect((await facade.monthBills(nov, templates)).bills, isEmpty);
    });
  });

  group('addOneOffBill()', () {
    test('adds a trimmed bill billed only in the given month', () async {
      final t = await facade.addOneOffBill('  Repair ', BillCategory.company, oct);

      expect((t.name, t.category, t.startMonth, t.endMonth, t.isOneOff), ('Repair', BillCategory.company, oct, nov, true));
      final templates = await facade.templates();
      expect((await facade.monthBills(oct, templates)).bills.single.template, t);
      expect((await facade.monthBills(nov, templates)).bills, isEmpty);
      expect((await facade.monthBills(YearMonth(2026, 9), templates)).bills, isEmpty);
    });

    test('rejects an invalid name without writing', () async {
      await expectLater(facade.addOneOffBill(' ', BillCategory.personal, nov), throwsA(isA<EmptyBillName>()));
      expect(await facade.templates(), isEmpty);
    });

    test('stores an optional due day as the due date in its month', () async {
      final t = await facade.addOneOffBill('Repair', BillCategory.personal, nov, dueDay: 20);

      expect(t.dueDay, 20);
      expect((await facade.monthBills(nov, await facade.templates())).bills.single.dueDate, CalendarDate(2026, 11, 20));
      await expectLater(facade.addOneOffBill('Repair', BillCategory.personal, nov, dueDay: 0), throwsA(isA<InvalidDueDay>()));
      expect(await facade.templates(), hasLength(1));
    });
  });

  group('deleteOneOffBill()', () {
    test('deletes the bill with its payment, even in a past month', () async {
      final t = await facade.addOneOffBill('Repair', BillCategory.personal, oct);
      await facade.setPaid(t.id, oct, paid: true);

      await facade.deleteOneOffBill(t);

      expect(await facade.templates(), isEmpty);
      expect(await repository.hasPayments(t.id), isFalse);
    });

    test('refuses a template, so its history cannot be wiped from the bills page', () async {
      final t = await facade.addTemplate('Rent', BillCategory.personal);

      await expectLater(facade.deleteOneOffBill(t), throwsA(isA<NotAOneOffBill>()));
      expect(await facade.templates(), [t]);
    });
  });

  group('updateOneOffBill()', () {
    test('stores the name and due day; the day replaces a picked due date of its month', () async {
      final t = await facade.addOneOffBill('Repair', BillCategory.personal, nov, dueDay: 10);
      await facade.setDueDate(t.id, nov, CalendarDate(2026, 11, 25));

      await facade.updateOneOffBill(t, name: ' Car repair ', dueDay: 15);

      final templates = await facade.templates();
      expect((templates.single.name, templates.single.dueDay, templates.single.isOneOff), ('Car repair', 15, true));
      expect((await facade.monthBills(nov, templates)).bills.single.dueDate, CalendarDate(2026, 11, 15));
    });

    test('validates like adding and refuses a template', () async {
      final t = await facade.addOneOffBill('Repair', BillCategory.personal, nov);
      await expectLater(facade.updateOneOffBill(t, name: ' ', dueDay: null), throwsA(isA<EmptyBillName>()));
      await expectLater(facade.updateOneOffBill(t, name: 'Repair', dueDay: 32), throwsA(isA<InvalidDueDay>()));
      final rent = await facade.addTemplate('Rent', BillCategory.personal);
      await expectLater(facade.updateOneOffBill(rent, name: 'X', dueDay: null), throwsA(isA<NotAOneOffBill>()));
      expect((await facade.templates()).map((t) => t.name), ['Repair', 'Rent']);
    });
  });

  group('paid bills are read-only', () {
    test('updateOneOffBill() and setDueDate() refuse a paid bill without writing; unpaid it is editable again', () async {
      final repair = await facade.addOneOffBill('Repair', BillCategory.personal, nov, dueDay: 10);
      await facade.setPaid(repair.id, nov, paid: true);

      await expectLater(facade.updateOneOffBill(repair, name: 'Other', dueDay: 20), throwsA(isA<BillAlreadyPaid>()));
      await expectLater(facade.setDueDate(repair.id, nov, CalendarDate(2026, 11, 20)), throwsA(isA<BillAlreadyPaid>()));
      final templates = await facade.templates();
      expect((templates.single.name, templates.single.dueDay), ('Repair', 10));
      expect((await facade.monthBills(nov, templates)).bills.single.dueDate, CalendarDate(2026, 11, 10));

      await facade.setPaid(repair.id, nov, paid: false);
      await facade.setDueDate(repair.id, nov, CalendarDate(2026, 11, 20));
      await facade.updateOneOffBill(repair, name: 'Other', dueDay: 20);
      expect((await facade.templates()).single.name, 'Other');
    });

    test('a template paid in one month keeps its due date editable in the other months', () async {
      final rent = await facade.addTemplate('Rent', BillCategory.personal);
      await facade.setPaid(rent.id, nov, paid: true);

      await expectLater(facade.setDueDate(rent.id, nov, CalendarDate(2026, 11, 20)), throwsA(isA<BillAlreadyPaid>()));
      await facade.setDueDate(rent.id, dec, CalendarDate(2026, 12, 20));
      expect((await facade.monthBills(dec, await facade.templates())).bills.single.dueDate, CalendarDate(2026, 12, 20));
    });
  });

  group('monthBills(), setPaid() and setDueDate()', () {
    test('lists the month bills with their entries', () async {
      final rent = await facade.addTemplate('Rent', BillCategory.personal);
      final zus = await facade.addTemplate('ZUS', BillCategory.company);
      await facade.setPaid(zus.id, nov, paid: true);
      await facade.setDueDate(rent.id, nov, CalendarDate(2026, 11, 20));

      final templates = await facade.templates();
      final bills = await facade.monthBills(nov, templates);

      expect(bills.month, nov);
      expect(bills.bills.map((b) => (b.template.id, b.paid, b.dueDate)), [
        (rent.id, false, CalendarDate(2026, 11, 20)),
        (zus.id, true, null),
      ]);
      expect((await facade.monthBills(dec, templates)).bills.every((b) => !b.paid && b.dueDate == null), isTrue);
      expect((await facade.monthBills(oct, templates)).bills, isEmpty);
    });

    test('setPaid(true) saves the current moment as UTC and returns it', () async {
      final rent = await facade.addTemplate('Rent', BillCategory.personal);

      final paidAt = await facade.setPaid(rent.id, nov, paid: true);

      expect(paidAt, now.toUtc());
      expect((await facade.monthBills(nov, await facade.templates())).bills.single.paidAt, now.toUtc());
    });

    test('setPaid(false) clears the payment', () async {
      final rent = await facade.addTemplate('Rent', BillCategory.personal);
      await facade.setPaid(rent.id, nov, paid: true);

      expect(await facade.setPaid(rent.id, nov, paid: false), isNull);
      expect((await facade.monthBills(nov, await facade.templates())).bills.single.paid, isFalse);
    });
  });

  group('due day and editing', () {
    test('addTemplate() stores an optional due day', () async {
      final t = await facade.addTemplate('Rent', BillCategory.personal, dueDay: 10);
      expect(t.dueDay, 10);
      expect((await facade.monthBills(nov, await facade.templates())).bills.single.dueDate, CalendarDate(2026, 11, 10));
    });

    test('addTemplate() rejects an invalid due day without writing', () async {
      await expectLater(facade.addTemplate('Rent', BillCategory.personal, dueDay: 32), throwsA(isA<InvalidDueDay>()));
      expect(await facade.templates(), isEmpty);
    });

    test('updateTemplate() validates and stores the name and due day', () async {
      final t = await facade.addTemplate('Rent', BillCategory.personal, dueDay: 10);

      await facade.updateTemplate(t, name: '  Czynsz ', dueDay: null);
      expect((await facade.templates()).single, t.copyWith(name: 'Czynsz').withDueDay(null));

      await expectLater(facade.updateTemplate(t, name: ' ', dueDay: 5), throwsA(isA<EmptyBillName>()));
      await expectLater(facade.updateTemplate(t, name: 'X', dueDay: 0), throwsA(isA<InvalidDueDay>()));
      expect((await facade.templates()).single.name, 'Czynsz');
    });
  });
}
