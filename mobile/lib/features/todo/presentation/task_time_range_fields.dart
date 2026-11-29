import 'package:flutter/widgets.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/task_time.dart';
import 'task_time_button.dart';

/// "From" and, once it is set, "To" time buttons.
/// The end stays only while it is after the start: an earlier end is ignored, clearing or moving the start past it clears it.
class TaskTimeRangeFields extends StatelessWidget {
  const TaskTimeRangeFields({
    super.key,
    required this.start,
    required this.end,
    required this.onChanged,
    required this.startId,
    required this.startClearId,
    required this.endId,
    required this.endClearId,
  });

  final TaskTime? start;
  final TaskTime? end;
  final void Function(TaskTime? start, TaskTime? end) onChanged;
  final String startId;
  final String startClearId;
  final String endId;
  final String endClearId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final end = this.end;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        TaskTimeButton(
          time: start,
          onChanged: (s) => onChanged(s, s == null || (end != null && end.compareTo(s) <= 0) ? null : end),
          id: startId,
          clearId: startClearId,
          hint: l10n.todoStartTimeHint,
        ),
        if (start case final s?)
          TaskTimeButton(
            time: end,
            onChanged: (e) {
              if (e == null || e.compareTo(s) > 0) onChanged(s, e);
            },
            id: endId,
            clearId: endClearId,
            hint: l10n.todoEndTimeHint,
            pickerTitle: l10n.todoEndTimePickerTitle,
            initialTime: TaskTime.fromMinuteOfDay(s.minuteOfDay + 60 < 24 * 60 ? s.minuteOfDay + 60 : 23 * 60 + 59),
          ),
      ],
    );
  }
}
