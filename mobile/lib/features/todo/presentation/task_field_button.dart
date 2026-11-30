import 'package:flutter/material.dart';

import '../../../core/testing/test_id.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';

/// Field-styled button showing an optional [value] (or the [hint]); a clear button follows a set value.
class TaskFieldButton extends StatelessWidget {
  const TaskFieldButton({
    super.key,
    required this.icon,
    required this.value,
    required this.hint,
    required this.label,
    required this.clearLabel,
    required this.onTap,
    required this.onClear,
    required this.id,
    required this.clearId,
  });

  final PrimeIcon icon;
  final String? value;
  final String hint;

  /// Accessibility labels.
  final String label;
  final String clearLabel;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final String id;
  final String clearId;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Flexible(
          child: Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                decoration: BoxDecoration(
                  color: context.colors.fieldBackground,
                  border: Border.all(color: context.colors.fieldBorder),
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    AppIcon(icon, color: value == null ? context.colors.placeholder : context.colors.primary),
                    // Long values (several reminders) wrap instead of overflowing.
                    Flexible(
                      child: Text(
                        value ?? hint,
                        style: TextStyle(
                          color: value == null ? context.colors.placeholder : context.colors.text,
                          fontSize: AppFontSize.base,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).testId(id),
        ),
        if (value != null)
          MergeSemantics(
            child: Semantics(
              label: clearLabel,
              button: true,
              child: TextButton(
                style: textButtonSeverity(context.colors.textMuted),
                onPressed: onClear,
                child: AppIcon(PrimeIcon.times, color: context.colors.textMuted),
              ),
            ),
          ).testId(clearId),
      ],
    );
  }
}
