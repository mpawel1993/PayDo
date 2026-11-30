import 'package:flutter/material.dart';

import '../testing/test_id.dart';
import '../testing/test_ids.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ConfirmSeverity { primary, warning, danger }

ButtonStyle _confirmStyle(BuildContext context, ConfirmSeverity severity) {
  final color = switch (severity) {
    ConfirmSeverity.primary => context.colors.primary,
    ConfirmSeverity.warning => context.colors.yellow,
    ConfirmSeverity.danger => context.colors.danger,
  };
  return ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered)
          ? Color.lerp(color, context.colors.text, 0.25)
          : color,
    ),
    foregroundColor: WidgetStatePropertyAll(context.colors.primaryContrast),
  );
}

/// Simple yes/no dialog; resolves to true only when the user confirms.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  ConfirmSeverity severity = ConfirmSeverity.primary,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xl,
            children: [
              Text(
                message,
                style: TextStyle(color: context.colors.text, fontSize: AppFontSize.base),
              ).testId(TestIds.confirmDialogMessage),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: AppSpacing.sm,
                // Stacks the buttons when they do not fit side by side (dialogs are 240 wide on a 360 phone).
                overflowSpacing: AppSpacing.xs,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  TextButton(
                    style: textButtonSeverity(context.colors.textMuted),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(cancelLabel),
                  ).testId(TestIds.confirmDialogNo),
                  FilledButton(
                    style: _confirmStyle(context, severity),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(confirmLabel),
                  ).testId(TestIds.confirmDialogYes),
                ],
              ),
            ],
          ),
        ),
      ).testId(TestIds.confirmDialog),
    ) ??
    false;
