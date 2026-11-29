import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/core/theme/app_colors.dart';
import 'package:paydo/core/widgets/app_tag.dart';

import '../../support/finders.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('renders the label 12 w500 in the color on a rounded 16% tint', (tester) async {
    await pumpApp(tester, const AppTag(id: 'test.tag', label: 'jednorazowy', color: AppColors.info));

    final text = textWidget(tester, 'test.tag');
    expect(text.data, 'jednorazowy');
    expect(text.style?.color, AppColors.info);
    expect(text.style?.fontSize, AppFontSize.xs);
    expect(text.style?.fontWeight, FontWeight.w500);

    final container = tester.widget<Container>(find.descendant(of: byId('test.tag'), matching: find.byType(Container)).first);
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.info.withValues(alpha: 0.16));
    expect(decoration.borderRadius, BorderRadius.circular(AppRadius.field));
  });

  testWidgets('defaults to the primary color', (tester) async {
    await pumpApp(tester, const AppTag(id: 'test.tag', label: 'x'));
    expect(textWidget(tester, 'test.tag').style?.color, AppColors.primary);
  });
}
