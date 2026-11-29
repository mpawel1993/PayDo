import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/state/clock_state.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/task_time.dart';
import 'todo_l10n.dart';

/// Field-styled button showing the optional time; opens the time picker (starting at the current time). A clear button follows a set time.
class TaskTimeButton extends ConsumerWidget {
  const TaskTimeButton({
    super.key,
    required this.time,
    required this.onChanged,
    required this.id,
    required this.clearId,
    required this.hint,
    this.pickerTitle,
    this.initialTime,
  });

  final TaskTime? time;
  final ValueChanged<TaskTime?> onChanged;
  final String id;
  final String clearId;

  /// Placeholder without a time.
  final String hint;

  /// Defaults to "Task time".
  final String? pickerTitle;

  /// Where the picker starts without a time; defaults to now.
  final TaskTime? initialTime;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final initial = switch (time ?? initialTime) {
      final t? => TimeOfDay(hour: t.hour, minute: t.minute),
      null => TimeOfDay.fromDateTime(ref.read(clockState)()),
    };
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: pickerTitle ?? AppLocalizations.of(context).todoTimePickerTitle,
    );
    if (picked != null) onChanged(TaskTime(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = this.time;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Semantics(
          button: true,
          label: pickerTitle ?? l10n.todoTimePickerTitle,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(context, ref),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.fieldBackground,
                border: Border.all(color: AppColors.fieldBorder),
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  AppIcon(PrimeIcon.clock, color: time == null ? AppColors.placeholder : AppColors.primary),
                  Text(
                    time == null ? hint : taskTimeLabel(context, time),
                    style: TextStyle(color: time == null ? AppColors.placeholder : AppColors.text, fontSize: AppFontSize.base),
                  ),
                ],
              ),
            ),
          ),
        ).testId(id),
        if (time != null)
          Semantics(
            label: l10n.todoClearTime,
            button: true,
            child: TextButton(
              style: textButtonSeverity(AppColors.textMuted),
              onPressed: () => onChanged(null),
              child: const AppIcon(PrimeIcon.times, color: AppColors.textMuted),
            ),
          ).testId(clearId),
      ],
    );
  }
}
