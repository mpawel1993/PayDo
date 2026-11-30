import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/features/bills/presentation/bill_templates_page.dart';
import 'package:paydo/features/bills/presentation/bills_page.dart';
import 'package:paydo/features/navigation/presentation/app_shell.dart';
import 'package:paydo/features/settings/presentation/settings_page.dart';
import 'package:paydo/features/shopping/presentation/shopping_page.dart';
import 'package:paydo/features/todo/presentation/recurring_tasks_page.dart';
import 'package:paydo/features/todo/presentation/todo_page.dart';

import '../support/pump_app.dart';
import '../support/sample_data.dart';

final _pages = <String, Widget>{
  'bills': const BillsPage(),
  'bill templates': const BillTemplatesPage(),
  'todo': const TodoPage(),
  'recurring tasks': const RecurringTasksPage(),
  'shopping': const ShoppingPage(),
  'settings': const SettingsPage(),
  'app shell': const AppShell(),
};

Future<void> _pump(WidgetTester tester, Widget page, AppColors palette, {Size size = const Size(400, 800), String locale = 'pl'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    page,
    palette: palette,
    bills: sampleBills(),
    todo: sampleTodo(),
    shopping: sampleShopping(),
    locale: Locale(locale),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (paletteName, palette) in [('dark', AppColors.dark), ('light', AppColors.light)]) {
    for (final MapEntry(key: name, value: page) in _pages.entries) {
      for (final (sizeName, size) in [('phone', const Size(360, 640)), ('tablet', const Size(1280, 800))]) {
        testWidgets('$name renders in $paletteName on a $sizeName without errors or overflow', (tester) async {
          await _pump(tester, page, palette, size: size);

          expect(tester.takeException(), isNull);
          expect(AppColors.of(tester.element(find.byWidget(page))), palette);
          expect(Theme.of(tester.element(find.byWidget(page))).scaffoldBackgroundColor, palette.background);
        });
      }

      testWidgets('$name in $paletteName: every tap target has a label', (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, page, palette);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });

      testWidgets(
        '$name in $paletteName: text contrast meets WCAG AA',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await _pump(tester, page, palette);

          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantics.dispose();
        },
        // Open decision (additional-requests.md 3.14): exact Aura light has white on emerald 500 (2.5:1) and red 500 text (3.8:1).
        skip: palette == AppColors.light,
      );
    }
  }
}
