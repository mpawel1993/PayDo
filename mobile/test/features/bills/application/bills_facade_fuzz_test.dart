import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/features/bills/application/bills_facade.dart';
import 'package:paydo/features/bills/data/sqlite_bills_repository.dart';
import 'package:paydo/features/bills/domain/bill_category.dart';
import 'package:paydo/features/bills/domain/bill_template.dart';
import 'package:paydo/features/bills/domain/bills_error.dart';

import '../../../support/fuzz.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Random (often invalid) calls through the facade onto real SQLite: only BillsErrors, and the stored data always valid.
/// Known gap, not fuzzed: setPaid() of an unknown template id leaks a SQLite foreign-key error (BillTemplateNotFound is never thrown).
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  final now = DateTime(2026, 11, 6, 10);
  final current = YearMonth.fromDate(now);

  for (final seed in [61, 62, 63]) {
    test('the facade keeps every rule under random input (seed $seed)', () async {
      final random = seededRandom(seed);
      final facade = BillsFacade(SqliteBillsRepository(db, now: () => now), () => now);
      final log = <String>[];

      for (var step = 0; step < propertyRuns; step++) {
        final templates = await facade.templates();
        final name = random.name(maxLength: BillTemplate.maxNameLength);
        final dueDay = random.chance(0.3) ? null : random.between(-1, 33); // out of 1..31 sometimes
        final category = random.pick(BillCategory.values);
        final month = current.addMonths(random.between(-3, 3));

        final Future<void> Function() action;
        switch (random.nextInt(7)) {
          case 0:
            log.add('addTemplate "$name" $dueDay');
            action = () => facade.addTemplate(name, category, dueDay: dueDay);
          case 1:
            log.add('addOneOffBill "$name" $month $dueDay');
            action = () => facade.addOneOffBill(name, category, month, dueDay: dueDay);
          case 2 when templates.isNotEmpty:
            final t = random.pick(templates);
            // The templates page edits active recurring templates only; one-off calls on a template must raise NotAOneOffBill.
            final oneOff = t.isOneOff || random.chance(0.2);
            if (!oneOff && t.isArchived) continue;
            log.add('${oneOff ? 'updateOneOffBill' : 'updateTemplate'} ${t.id} (oneOff ${t.isOneOff}) "$name" $dueDay');
            action = () =>
                oneOff ? facade.updateOneOffBill(t, name: name, dueDay: dueDay) : facade.updateTemplate(t, name: name, dueDay: dueDay);
          case 3 when templates.isNotEmpty && random.chance(0.3):
            final t = random.pick(templates);
            final oneOff = t.isOneOff || random.chance(0.2);
            if (!oneOff && t.isArchived) continue;
            log.add('${oneOff ? 'deleteOneOffBill' : 'removeTemplate'} ${t.id} (oneOff ${t.isOneOff})');
            action = () => oneOff ? facade.deleteOneOffBill(t) : facade.removeTemplate(t);
          case 4 || 5 when templates.isNotEmpty:
            final (t, paid) = (random.pick(templates), random.chance(0.6));
            log.add('setPaid ${t.id} $month $paid');
            action = () => facade.setPaid(t.id, month, paid: paid);
          case 6 when templates.isNotEmpty:
            final t = random.pick(templates);
            final due = random.chance(0.3) ? null : CalendarDate(month.year, month.month, random.between(1, 28));
            log.add('setDueDate ${t.id} $month $due');
            action = () => facade.setDueDate(t.id, month, due);
          default:
            continue;
        }
        await expectOnlyDomainErrors(action, (e) => e is BillsError, log);

        final reason = log.join('\n');
        final after = await facade.templates();
        for (final t in after) {
          expect(t.name.length, inInclusiveRange(1, BillTemplate.maxNameLength), reason: reason);
          expect(t.name, t.name.trim(), reason: reason);
          if (t.dueDay case final d?) expect(d, inInclusiveRange(1, 31), reason: reason);
          if (t.isOneOff) expect(t.endMonth, t.startMonth.addMonths(1), reason: 'one-time = one month\n$reason');
        }
        final bills = await facade.monthBills(month, after);
        expect(bills, isNotNull, reason: reason);
      }
    });
  }
}
