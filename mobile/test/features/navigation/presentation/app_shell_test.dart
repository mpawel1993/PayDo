import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/state/today_state.dart';
import 'package:paydo/core/testing/test_ids.dart';
import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/navigation/presentation/app_shell.dart';

import '../../../support/fakes/recording_notification_scheduler.dart';
import '../../../support/pump_app.dart';

Finder _id(String id) => find.byKey(ValueKey<String>(id));

String _label(WidgetTester tester, String tabId) =>
    tester.widget<NavigationDestination>(find.descendant(of: _id(tabId), matching: find.byType(NavigationDestination))).label;

void main() {
  testWidgets('shows a bottom bar with Rachunki, Todo, Zakupy, Ustawienia in Polish', (tester) async {
    await pumpApp(tester, const AppShell());
    await tester.pump();

    expect(_id(TestIds.navigationBar), findsOneWidget);
    expect(_label(tester, TestIds.navigationTabBills), 'Rachunki');
    expect(_label(tester, TestIds.navigationTabTodo), 'Todo');
    expect(_label(tester, TestIds.navigationTabShopping), 'Zakupy');
    expect(_label(tester, TestIds.navigationTabSettings), 'Ustawienia');
    for (final id in [
      TestIds.navigationTabBillsIcon,
      TestIds.navigationTabTodoIcon,
      TestIds.navigationTabShoppingIcon,
      TestIds.navigationTabSettingsIcon,
    ]) {
      expect(_id(id), findsOneWidget);
    }
  });

  testWidgets('shows the labels in English for the en locale', (tester) async {
    await pumpApp(tester, const AppShell(), locale: const Locale('en'));
    await tester.pump();

    expect(_label(tester, TestIds.navigationTabBills), 'Bills');
    expect(_label(tester, TestIds.navigationTabTodo), 'Todo');
    expect(_label(tester, TestIds.navigationTabShopping), 'Shopping');
    expect(_label(tester, TestIds.navigationTabSettings), 'Settings');
  });

  testWidgets('starts on the Bills page', (tester) async {
    await pumpApp(tester, const AppShell());
    await tester.pump();

    expect(_id(TestIds.billsPage), findsOneWidget);
    expect(_id(TestIds.todoPage), findsNothing);
    expect(_id(TestIds.settingsPage), findsNothing);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
  });

  testWidgets('tapping a tab shows its page', (tester) async {
    await pumpApp(tester, const AppShell());
    await tester.pump();

    await tester.tap(_id(TestIds.navigationTabTodo));
    await tester.pumpAndSettle();
    expect(_id(TestIds.todoPage), findsOneWidget);
    expect(_id(TestIds.billsPage), findsNothing);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 1);

    await tester.tap(_id(TestIds.navigationTabShopping));
    await tester.pumpAndSettle();
    expect(_id(TestIds.shoppingPage), findsOneWidget);
    expect(_id(TestIds.todoPage), findsNothing);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);

    await tester.tap(_id(TestIds.navigationTabSettings));
    await tester.pumpAndSettle();
    expect(_id(TestIds.settingsPage), findsOneWidget);
    expect(_id(TestIds.todoPage), findsNothing);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 3);

    await tester.tap(_id(TestIds.navigationTabBills));
    await tester.pumpAndSettle();
    expect(_id(TestIds.billsPage), findsOneWidget);
  });

  testWidgets('plans overdue bill reminders when the app starts', (tester) async {
    final scheduler = RecordingNotificationScheduler();
    await pumpApp(tester, const AppShell(), scheduler: scheduler);
    await tester.pumpAndSettle();

    expect(scheduler.calls, greaterThanOrEqualTo(1));
  });

  testWidgets('plans task reminders when the app starts, apart from the bill reminders', (tester) async {
    final bills = RecordingNotificationScheduler();
    final todo = RecordingNotificationScheduler();
    await pumpApp(tester, const AppShell(), scheduler: bills, todoScheduler: todo);
    await tester.pumpAndSettle();

    expect(todo.calls, greaterThanOrEqualTo(1));
    expect(bills.calls, greaterThanOrEqualTo(1));
  });

  testWidgets('plans shopping reminders when the app starts', (tester) async {
    final shopping = RecordingNotificationScheduler();
    await pumpApp(tester, const AppShell(), shoppingScheduler: shopping);
    await tester.pumpAndSettle();

    expect(shopping.calls, greaterThanOrEqualTo(1));
  });

  testWidgets('resuming the app re-reads the date', (tester) async {
    var now = DateTime(2026, 11, 6, 10);
    await pumpApp(tester, const AppShell(), clock: () => now);
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    expect(container.read(todayState), CalendarDate(2026, 11, 6));

    now = DateTime(2026, 11, 8, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(todayState), CalendarDate(2026, 11, 8));
  });
}
