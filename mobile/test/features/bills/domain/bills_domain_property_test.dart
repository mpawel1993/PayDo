import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';
import 'package:paydo/features/bills/domain/bill.dart';
import 'package:paydo/features/bills/domain/billing_window.dart';
import 'package:paydo/features/bills/domain/reminders/reminder_planner.dart';

import '../../../support/builders/bill_template_builder.dart';
import '../../../support/random_data.dart';

void main() {
  final random = seededRandom(3);

  test('BillingWindow: index <-> month round-trip, current month at currentIndex, bounds', () {
    for (var i = 0; i < propertyRuns; i++) {
      final window = BillingWindow(random.yearMonth(), monthsBack: random.between(0, 200), monthsAhead: random.between(0, 50));
      final index = random.nextInt(window.length);
      final month = window.monthAt(index);

      expect(window.indexOf(month), index);
      expect(window.contains(month), isTrue);
      expect(window.monthAt(window.currentIndex), window.current);
      expect(window.contains(window.first.addMonths(-1)), isFalse);
      expect(window.contains(window.last.addMonths(1)), isFalse);
    }
  });

  test('ReminderPlanner: sorted, after now, within the horizon, capped, only unpaid bills past their due date', () {
    for (var i = 0; i < propertyRuns ~/ 3; i++) {
      final now = random.date(fromYear: 2024, toYear: 2030).atMinute(random.between(0, 24 * 60 - 1));
      final today = CalendarDate.fromDateTime(now);
      final planner = ReminderPlanner(horizonDays: random.between(1, 40), maxReminders: random.between(1, 100));
      final bills = [
        for (var id = 1; id <= random.between(0, 20); id++)
          Bill(
            template: BillTemplateBuilder().withId(id).build(),
            month: YearMonth.fromDate(now),
            entry: BillEntry(
              dueDate: random.chance(0.2) ? null : today.addDays(random.between(-60, 30)),
              paidAt: random.chance(0.3) ? now.subtract(const Duration(days: 1)) : null,
            ),
          ),
      ];

      final plan = planner.plan(bills, now);

      expect(plan.length, lessThanOrEqualTo(planner.maxReminders));
      for (var k = 0; k < plan.length; k++) {
        final r = plan[k];
        expect(r.at.isAfter(now), isTrue, reason: '$r');
        expect(CalendarDate.fromDateTime(r.at).isAfter(today.addDays(planner.horizonDays)), isFalse, reason: '$r');
        expect(r.bill.paid, isFalse, reason: '$r');
        expect(CalendarDate.fromDateTime(r.at).isAfter(r.bill.dueDate!), isTrue, reason: 'only after the due date: $r');
        expect(r.at.hour, inInclusiveRange(9, 21), reason: '$r');
        if (k > 0) expect(plan[k - 1].at.isAfter(r.at), isFalse);
      }
      // Re-planning the same input is deterministic (stable pseudo-random minutes).
      expect(planner.plan(bills, now), plan);
    }
  });
}
