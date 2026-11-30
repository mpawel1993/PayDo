import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/db/app_database.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/features/bills/data/sqlite_bills_repository.dart';
import 'package:paydo/features/bills/domain/bill_category.dart';
import 'package:paydo/features/bills/domain/bills_repository.dart';

import '../../../support/fakes/in_memory_bills_repository.dart';
import '../../../support/open_test_database.dart';
import '../../../support/random_data.dart';

/// Model-based: the same random operations on SQLite and on the in-memory fake used by the widget tests must give the same data.
void main() {
  late AppDatabase db;
  setUp(() async => db = await openTestDatabase());
  tearDown(() async => db.close());

  final from = YearMonth(2025, 1);
  final to = YearMonth(2027, 12);

  for (final seed in [31, 32, 33]) {
    test('SQLite and the fake stay identical over random operations (seed $seed)', () async {
      final random = seededRandom(seed);
      final sqlite = SqliteBillsRepository(db, now: () => DateTime.utc(2026, 11, 6));
      final fake = InMemoryBillsRepository();
      final repos = <BillsRepository>[sqlite, fake];
      final log = <String>[];
      YearMonth month() => from.addMonths(random.nextInt(from.monthsUntil(to) + 1));

      for (var step = 0; step < propertyRuns; step++) {
        final templates = await sqlite.templates();
        switch (random.nextInt(7)) {
          case 0 || 1:
            final (name, category, start, oneOff) = (random.word(), random.pick(BillCategory.values), month(), random.chance(0.3));
            final end = oneOff ? start.addMonths(1) : (random.chance(0.2) ? start.addMonths(random.between(1, 12)) : null);
            final dueDay = random.chance(0.5) ? null : random.between(1, 31);
            log.add('insertTemplate $name $start-$end');
            for (final r in repos) {
              await r.insertTemplate(name: name, category: category, startMonth: start, endMonth: end, dueDay: dueDay, isOneOff: oneOff);
            }
          case 2 when templates.isNotEmpty:
            final (t, name, dueDay) = (random.pick(templates), random.word(), random.chance(0.5) ? null : random.between(1, 31));
            log.add('updateTemplate ${t.id}');
            for (final r in repos) {
              await r.updateTemplate(t.id, name: name, dueDay: dueDay);
            }
          case 3 when templates.isNotEmpty && random.chance(0.4):
            final (t, archive, end) = (random.pick(templates), random.chance(0.5), month());
            log.add('${archive ? 'archive' : 'delete'}Template ${t.id}');
            for (final r in repos) {
              archive ? await r.archiveTemplate(t.id, end) : await r.deleteTemplate(t.id);
            }
          case 4 || 5 when templates.isNotEmpty:
            final (t, m) = (random.pick(templates), month());
            final paidAt = random.chance(0.4) ? null : DateTime.utc(2026, random.between(1, 12), random.between(1, 28), 8, 30, 15, 123);
            log.add('setPaidAt ${t.id} $m $paidAt');
            for (final r in repos) {
              await r.setPaidAt(t.id, m, paidAt);
            }
          case 6 when templates.isNotEmpty:
            final (t, m) = (random.pick(templates), month());
            final due = random.chance(0.4) ? null : CalendarDate(m.year, m.month, random.between(1, 28));
            log.add('setDueDate ${t.id} $m $due');
            for (final r in repos) {
              await r.setDueDate(t.id, m, due);
            }
        }

        final reason = 'after ${log.length} ops, last: ${log.lastOrNull} (seed $seed)';
        expect(await fake.templates(), await sqlite.templates(), reason: reason);
        expect(await fake.entriesBetween(from, to), await sqlite.entriesBetween(from, to), reason: reason);
        for (final t in await sqlite.templates()) {
          expect(await fake.hasPayments(t.id), await sqlite.hasPayments(t.id), reason: reason);
        }
      }
    });
  }
}
