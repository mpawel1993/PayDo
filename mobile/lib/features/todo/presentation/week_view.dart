import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_tag.dart';
import '../application/todo_state.dart';
import '../domain/task_time.dart';
import '../domain/todo_item.dart';
import '../domain/week.dart';
import 'task_time_range_fields.dart';
import 'todo_l10n.dart';
import 'todo_title_field.dart';

class WeekView extends ConsumerWidget {
  const WeekView({super.key, required this.week});

  final Week week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = appPagePadding(context);
    final child = switch (ref.watch(weekPlanState(week))) {
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [for (final day in week.days) _DayCard(week: week, date: day, items: value.itemsOn(day))],
      ),
      AsyncError() => Center(
        child: Text(
          AppLocalizations.of(context).loadError,
          style: const TextStyle(color: AppColors.danger),
        ).testId(TestIds.todoWeekError(week.key)),
      ),
      _ => const Center(child: CircularProgressIndicator()).testId(TestIds.todoWeekLoading(week.key)),
    };
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(padding, AppSpacing.sm, padding, padding),
      child: child,
    ).testId(TestIds.todoWeek(week.key));
  }
}

class _DayCard extends ConsumerWidget {
  const _DayCard({required this.week, required this.date, required this.items});

  final Week week;
  final CalendarDate date;
  final List<TodoItem> items;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final task = await showDialog<({String title, TaskTime? time, TaskTime? endTime})>(
      context: context,
      builder: (_) => _AddTaskDialog(date: date),
    );
    if (task != null) await ref.read(weekPlanState(week).notifier).addTask(date, task.title, time: task.time, endTime: task.endTime);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = dayTitle(context, date);
    return AppCard(
      id: TestIds.todoDay(date.key),
      titleId: TestIds.todoDayTitle(date.key),
      title: title,
      aside: Semantics(
        label: l10n.todoAddTask(title),
        button: true,
        child: TextButton(
          onPressed: () => _add(context, ref),
          child: const AppIcon(PrimeIcon.plus, color: AppColors.primary).testId(TestIds.todoDayAddIcon(date.key)),
        ),
      ).testId(TestIds.todoDayAdd(date.key)),
      child: items.isEmpty
          ? Text(
              l10n.todoDayEmpty,
              style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.todoDayEmpty(date.key))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [for (final item in items) _TodoRow(week: week, item: item)],
            ),
    );
  }
}

class _TodoRow extends ConsumerWidget {
  const _TodoRow({required this.week, required this.item});

  final Week week;
  final TodoItem item;

  Future<void> _delete(BuildContext context, WidgetRef ref, OneOffItem item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteTask(item.title),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(weekPlanState(week).notifier).deleteTask(item);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = this.item;
    final day = item.date.key;
    final key = item.key;
    void toggle() => ref.read(weekPlanState(week).notifier).toggle(item);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: toggle,
      child: Container(
        padding: const EdgeInsets.only(left: AppSpacing.md, right: 2, top: 2, bottom: 2),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        child: Row(
          spacing: 2,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Flexible(
                        child: Text(
                          item.title,
                          style: item.done
                              ? const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: AppFontSize.base,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: AppColors.textMuted,
                                )
                              : const TextStyle(color: AppColors.text, fontSize: AppFontSize.base),
                        ).testId(TestIds.todoItemName(day, key)),
                      ),
                      if (item is RecurringItem)
                        AppTag(id: TestIds.todoItemWeeklyTag(day, key), label: l10n.todoWeeklyTag, color: AppColors.info),
                    ],
                  ),
                  if (item.time case final time?)
                    Text(
                      taskTimeRangeLabel(context, time, item.endTime),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.xs),
                    ).testId(TestIds.todoItemTime(day, key)),
                ],
              ),
            ),
            if (item case final OneOffItem oneOff)
              Semantics(
                label: l10n.todoDelete(item.title),
                button: true,
                child: TextButton(
                  style: textButtonSeverity(AppColors.danger),
                  onPressed: () => _delete(context, ref, oneOff),
                  child: const AppIcon(PrimeIcon.trash, color: AppColors.danger).testId(TestIds.todoItemDeleteIcon(day, key)),
                ),
              ).testId(TestIds.todoItemDelete(day, key)),
            AppCheckbox(id: TestIds.todoItemCheckbox(day, key), value: item.done, onChanged: (_) => toggle(), label: item.title),
          ],
        ),
      ),
    ).testId(TestIds.todoItem(day, key));
  }
}

/// Asks for the title and optional from–to time of a task on [date]; pops them, or null when cancelled.
class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog({required this.date});

  final CalendarDate date;

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final _title = TextEditingController();
  TaskTime? _time;
  TaskTime? _endTime;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (isValidTodoTitle(_title.text)) Navigator.of(context).pop((title: _title.text, time: _time, endTime: _endTime));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: Padding(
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
                  l10n.todoAddTaskTitle,
                  style: const TextStyle(color: AppColors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
                ).testId(TestIds.todoAddDialogTitle),
                Text(
                  fullDayTitle(context, widget.date),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.base),
                ).testId(TestIds.todoAddDialogDate),
              ],
            ),
            TodoTitleField(controller: _title, id: TestIds.todoAddDialogName, onSubmitted: _save),
            TaskTimeRangeFields(
              start: _time,
              end: _endTime,
              onChanged: (start, end) => setState(() {
                _time = start;
                _endTime = end;
              }),
              startId: TestIds.todoAddDialogTime,
              startClearId: TestIds.todoAddDialogTimeClear,
              endId: TestIds.todoAddDialogEndTime,
              endClearId: TestIds.todoAddDialogEndTimeClear,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                TextButton(
                  style: textButtonSeverity(AppColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ).testId(TestIds.todoAddDialogCancel),
                ListenableBuilder(
                  listenable: _title,
                  builder: (_, _) => FilledButton(onPressed: isValidTodoTitle(_title.text) ? _save : null, child: Text(l10n.todoAdd)),
                ).testId(TestIds.todoAddDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.todoAddDialog);
  }
}
