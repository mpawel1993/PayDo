import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/testing/test_ids.dart';

Finder byId(String id) => find.byKey(ValueKey<String>(id));

Text textWidget(WidgetTester tester, String id) =>
    tester.widget<Text>(find.descendant(of: byId(id), matching: find.byType(Text), matchRoot: true).first);

String textOf(WidgetTester tester, String id) => textWidget(tester, id).data!;

/// Opens the day-of-month picker behind [buttonId] and picks [day].
Future<void> pickDay(WidgetTester tester, String buttonId, int day) async {
  await tester.tap(byId(buttonId));
  await tester.pumpAndSettle();
  await tester.tap(byId(TestIds.dayPickerDay(day)));
  await tester.pumpAndSettle();
}
