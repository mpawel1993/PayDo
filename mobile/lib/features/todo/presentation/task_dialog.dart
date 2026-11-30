import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/task_reminder.dart';
import '../domain/task_time.dart';
import '../domain/todo_task.dart';
import 'task_reminder_button.dart';
import 'task_time_range_fields.dart';
import 'todo_title_field.dart';

typedef TaskDraft = ({String title, TaskTime? time, TaskTime? endTime, String? description, Set<TaskReminder> reminders});

/// Adds or edits a task (one-time or recurring): title, optional from–to time, optional reminders and optional description.
/// Pops the [TaskDraft], or null when cancelled; an empty description means none.
class TaskDialog extends StatefulWidget {
  const TaskDialog({super.key, required this.title, required this.subtitle, required this.saveLabel, this.initial});

  final String title;
  final String subtitle;
  final String saveLabel;
  final TaskDraft? initial;

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(text: widget.initial?.description);
  late TaskTime? _time = widget.initial?.time;
  late TaskTime? _endTime = widget.initial?.endTime;
  late Set<TaskReminder> _reminders = widget.initial?.reminders ?? const {};

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!isValidTodoTitle(_title.text)) return;
    Navigator.of(context).pop((title: _title.text, time: _time, endTime: _endTime, description: _description.text, reminders: _reminders));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
                ).testId(TestIds.todoTaskDialogTitle),
                Text(
                  widget.subtitle,
                  style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
                ).testId(TestIds.todoTaskDialogDate),
              ],
            ),
            TodoTitleField(controller: _title, id: TestIds.todoTaskDialogName, onSubmitted: _save),
            TaskTimeRangeFields(
              start: _time,
              end: _endTime,
              onChanged: (start, end) => setState(() {
                _time = start;
                _endTime = end;
              }),
              startId: TestIds.todoTaskDialogTime,
              startClearId: TestIds.todoTaskDialogTimeClear,
              endId: TestIds.todoTaskDialogEndTime,
              endClearId: TestIds.todoTaskDialogEndTimeClear,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TaskReminderButton(reminders: _reminders, onChanged: (r) => setState(() => _reminders = r)),
            ),
            TextField(
              controller: _description,
              style: TextStyle(fontSize: AppFontSize.base, color: context.colors.text),
              decoration: InputDecoration(hintText: l10n.todoDescriptionHint),
              inputFormatters: [LengthLimitingTextInputFormatter(TodoTask.maxDescriptionLength)],
              minLines: 2,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
            ).testId(TestIds.todoTaskDialogDescription),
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
                ).testId(TestIds.todoTaskDialogCancel),
                ListenableBuilder(
                  listenable: _title,
                  builder: (_, _) => FilledButton(onPressed: isValidTodoTitle(_title.text) ? _save : null, child: Text(widget.saveLabel)),
                ).testId(TestIds.todoTaskDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.todoTaskDialog);
  }
}
