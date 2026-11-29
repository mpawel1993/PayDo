import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/bills/application/bill_reminders_service.dart';
import 'package:paydo/features/bills/domain/bill.dart';
import 'package:paydo/features/bills/domain/calendar_date.dart';
import 'package:paydo/features/bills/domain/reminders/notification_scheduler.dart';
import 'package:paydo/features/bills/domain/reminders/reminder_planner.dart';
import 'package:paydo/features/bills/domain/year_month.dart';

import '../../../support/builders/bill_template_builder.dart';
import '../../../support/fakes/in_memory_bills_repository.dart';
import '../../../support/fakes/recording_notification_scheduler.dart';

final class _FixedTime implements ReminderTimeStrategy {
  @override
  int minuteOfDay(Bill bill, CalendarDate day) => 12 * 60;
}

/// Yields between cancelling and scheduling, like the real plugin, and records overlapping calls.
final class _SlowScheduler implements NotificationScheduler {
  _SlowScheduler({this.failFirst = false});

  final bool failFirst;
  List<ScheduledNotification> scheduled = const [];
  int calls = 0;
  int _running = 0;
  int maxRunning = 0;

  @override
  Future<void> replaceAll(List<ScheduledNotification> notifications) async {
    calls++;
    _running++;
    maxRunning = _running > maxRunning ? _running : maxRunning;
    try {
      await Future<void>.delayed(Duration.zero);
      if (failFirst && calls == 1) throw StateError('plugin failed');
      scheduled = [...notifications];
    } finally {
      _running--;
    }
  }
}

final class _Messages implements ReminderMessages {
  @override
  String title(BillReminder reminder) => 'Unpaid';

  @override
  String body(BillReminder reminder) => '${reminder.bill.template.name} ${reminder.bill.dueDate}';
}

void main() {
  final sep = YearMonth(2026, 9);
  final due = CalendarDate(2026, 9, 20);

  BillRemindersService service(InMemoryBillsRepository repository, NotificationScheduler scheduler, DateTime now) => BillRemindersService(
    repository: repository,
    scheduler: scheduler,
    planner: ReminderPlanner(timeStrategy: _FixedTime(), horizonDays: 2),
    messages: _Messages(),
    now: () => now,
  );

  test('schedules the planned reminders of unpaid overdue bills with sequential ids', () async {
    final rent = BillTemplateBuilder().withId(1).withName('Rent').startingAt(sep).build();
    final gas = BillTemplateBuilder().withId(2).withName('Gas').startingAt(sep).build();
    final repository = InMemoryBillsRepository(
      templates: [rent, gas],
      entries: {
        (1, sep): BillEntry(dueDate: due),
        (2, sep): BillEntry(dueDate: due, paidAt: DateTime.utc(2026, 9, 19)),
      },
    );
    final scheduler = RecordingNotificationScheduler();

    final result = await service(repository, scheduler, DateTime(2026, 9, 20, 8)).reschedule();

    final expected = [
      ScheduledNotification(id: 0, at: DateTime(2026, 9, 21, 9), title: 'Unpaid', body: 'Rent $due'),
      ScheduledNotification(id: 1, at: DateTime(2026, 9, 22, 12), title: 'Unpaid', body: 'Rent $due'),
    ];
    expect(scheduler.scheduled, expected);
    expect(result, expected);
  });

  test('replaces everything with nothing once all bills are paid', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).startingAt(sep).build()],
      entries: {(1, sep): BillEntry(dueDate: due, paidAt: DateTime.utc(2026, 9, 25))},
    );
    final scheduler = RecordingNotificationScheduler()..scheduled = [ScheduledNotification(id: 0, at: DateTime(2026), title: '', body: '')];

    await service(repository, scheduler, DateTime(2026, 9, 26)).reschedule();

    expect(scheduler.calls, 1);
    expect(scheduler.scheduled, isEmpty);
  });

  test('uses the template due day for months without their own due date', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).withName('Rent').withDueDay(20).startingAt(sep).build()],
    );
    final scheduler = RecordingNotificationScheduler();

    await service(repository, scheduler, DateTime(2026, 9, 20, 8)).reschedule();

    expect(scheduler.scheduled.map((n) => n.at), [DateTime(2026, 9, 21, 9), DateTime(2026, 9, 22, 12)]);
  });

  test('reminds about an unpaid one-time bill once its due day passed', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).withName('Repair').oneOffIn(sep).withDueDay(20).build()],
    );
    final scheduler = RecordingNotificationScheduler();

    await service(repository, scheduler, DateTime(2026, 9, 20, 8)).reschedule();

    expect(scheduler.scheduled.map((n) => n.body), ['Repair $due', 'Repair $due']);
  });

  test('ignores bills older than 12 months', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).withDueDay(20).startingAt(YearMonth(2024, 1)).build()],
      entries: {
        for (var m = YearMonth(2025, 9); !m.isAfter(YearMonth(2026, 10)); m = m.addMonths(1)) (1, m): BillEntry(paidAt: DateTime.utc(2026)),
      },
    );
    final scheduler = RecordingNotificationScheduler();

    await service(repository, scheduler, DateTime(2026, 9, 25)).reschedule();

    expect(scheduler.scheduled, isEmpty);
  });

  test('overlapping calls run one after another and the last one sees the latest bills', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).withName('Rent').startingAt(sep).build()],
      entries: {(1, sep): BillEntry(dueDate: due)},
    );
    final scheduler = _SlowScheduler();
    final s = service(repository, scheduler, DateTime(2026, 9, 20, 8));

    final first = s.reschedule();
    await repository.setPaidAt(1, sep, DateTime.utc(2026, 9, 20));
    final second = s.reschedule();
    await Future.wait([first, second]);

    expect(scheduler.calls, 2);
    expect(scheduler.maxRunning, 1);
    expect(scheduler.scheduled, isEmpty);
  });

  test('a failed call does not block the next one', () async {
    final repository = InMemoryBillsRepository(
      templates: [BillTemplateBuilder().withId(1).withName('Rent').startingAt(sep).build()],
      entries: {(1, sep): BillEntry(dueDate: due)},
    );
    final scheduler = _SlowScheduler(failFirst: true);
    final s = service(repository, scheduler, DateTime(2026, 9, 20, 8));

    final first = s.reschedule();
    final second = s.reschedule();

    await expectLater(first, throwsStateError);
    expect(await second, hasLength(2));
    expect(scheduler.scheduled, hasLength(2));
  });
}
