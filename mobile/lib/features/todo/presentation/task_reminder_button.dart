import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/task_reminder.dart';
import 'task_field_button.dart';
import 'todo_l10n.dart';

/// Optional reminders of a task, any number of the [TaskReminder] presets.
class TaskReminderButton extends StatelessWidget {
  const TaskReminderButton({super.key, required this.reminders, required this.onChanged});

  final Set<TaskReminder> reminders;
  final ValueChanged<Set<TaskReminder>> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<Set<TaskReminder>>(
      context: context,
      builder: (_) => _RemindersDialog(initial: reminders),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TaskFieldButton(
      icon: PrimeIcon.bell,
      value: reminders.isEmpty ? null : remindersLabel(context, reminders),
      hint: l10n.todoReminderHint,
      label: l10n.todoReminderPickerTitle,
      clearLabel: l10n.todoClearReminder,
      onTap: () => _pick(context),
      onClear: () => onChanged(const {}),
      id: TestIds.todoTaskDialogReminder,
      clearId: TestIds.todoTaskDialogReminderClear,
    );
  }
}

/// Tapping a preset ticks or unticks it; pops the chosen set on save, null on cancel.
class _RemindersDialog extends StatefulWidget {
  const _RemindersDialog({required this.initial});

  final Set<TaskReminder> initial;

  @override
  State<_RemindersDialog> createState() => _RemindersDialogState();
}

class _RemindersDialogState extends State<_RemindersDialog> {
  late final Set<TaskReminder> _selected = {...widget.initial};

  void _toggle(TaskReminder r) => setState(() => _selected.contains(r) ? _selected.remove(r) : _selected.add(r));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(
              l10n.todoReminderPickerTitle,
              style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
            ).testId(TestIds.todoReminderDialogTitle),
            for (final r in TaskReminder.values)
              ListTile(
                dense: true,
                title: Text(reminderLabel(context, r)),
                trailing: AppCheckbox(
                  id: TestIds.todoReminderOptionCheckbox(r.name),
                  value: _selected.contains(r),
                  onChanged: (_) => _toggle(r),
                  label: reminderLabel(context, r),
                ),
                onTap: () => _toggle(r),
              ).testId(TestIds.todoReminderOption(r.name)),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: AppSpacing.sm,
              // Stacks the buttons when they do not fit side by side (dialogs are 240 wide on a 360 phone).
              overflowSpacing: AppSpacing.xs,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  style: textButtonSeverity(context.colors.textMuted),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ).testId(TestIds.todoReminderDialogCancel),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop({..._selected}),
                  child: Text(l10n.save),
                ).testId(TestIds.todoReminderDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.todoReminderDialog);
  }
}
