import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/widgets/app_field_button.dart';
import 'package:paydo/core/widgets/app_icon.dart';

import '../../support/finders.dart';
import '../../support/pump_app.dart';

void main() {
  Future<void> pump(WidgetTester tester, String? value, {VoidCallback? onTap, VoidCallback? onClear}) => pumpApp(
    tester,
    AppFieldButton(
      icon: PrimeIcon.calendar,
      value: value,
      hint: 'Due date',
      label: 'Pick',
      clearLabel: 'Clear',
      onTap: onTap ?? () {},
      onClear: onClear ?? () {},
      id: 'field',
      clearId: 'field.clear',
    ),
  );

  testWidgets('shows the hint without a value and no clear button', (tester) async {
    await pump(tester, null);

    expect(textOf(tester, 'field'), 'Due date');
    expect(byId('field.clear'), findsNothing);
  });

  testWidgets('shows the value with a clear button; taps reach the callbacks', (tester) async {
    var taps = 0;
    var clears = 0;
    await pump(tester, '20.11.2026', onTap: () => taps++, onClear: () => clears++);

    expect(textOf(tester, 'field'), '20.11.2026');
    await tester.tap(byId('field'));
    await tester.tap(byId('field.clear'));

    expect((taps, clears), (1, 1));
  });
}
