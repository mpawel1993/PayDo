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
import '../../../core/widgets/tap_guard.dart';
import '../application/todo_state.dart';
import '../domain/todo_item.dart';
import '../domain/week.dart';
import 'task_dialog.dart';
import 'todo_l10n.dart';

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
    final l10n = AppLocalizations.of(context);
    final task = await showDialog<TaskDraft>(
      context: context,
      builder: (_) => TaskDialog(title: l10n.todoAddTaskTitle, subtitle: fullDayTitle(context, date), saveLabel: l10n.todoAdd),
    );
    if (task != null) {
      await ref
          .read(weekPlanState(week).notifier)
          .addTask(date, task.title, time: task.time, endTime: task.endTime, description: task.description, reminders: task.reminders);
    }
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
              children: [for (final item in items) _TodoRow(key: ValueKey(item.key), week: week, item: item)],
            ),
    );
  }
}

/// Tapping a row with a description expands it; a row without one toggles done, like the checkbox.
class _TodoRow extends ConsumerStatefulWidget {
  const _TodoRow({super.key, required this.week, required this.item});

  final Week week;
  final TodoItem item;

  @override
  ConsumerState<_TodoRow> createState() => _TodoRowState();
}

class _TodoRowState extends ConsumerState<_TodoRow> {
  bool _expanded = false;

  WeekPlanNotifier get _plan => ref.read(weekPlanState(widget.week).notifier);

  Future<void> _edit(OneOffItem item) async {
    final l10n = AppLocalizations.of(context);
    final task = item.task;
    final draft = await showDialog<TaskDraft>(
      context: context,
      builder: (_) => TaskDialog(
        title: l10n.todoEditTaskTitle,
        subtitle: fullDayTitle(context, task.date),
        saveLabel: l10n.save,
        initial: (title: task.title, time: task.time, endTime: task.endTime, description: task.description, reminders: task.reminders),
      ),
    );
    if (draft == null || !mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditTask(task.title),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) {
      await _plan.editTask(
        item,
        title: draft.title,
        time: draft.time,
        endTime: draft.endTime,
        description: draft.description,
        reminders: draft.reminders,
      );
    }
  }

  Future<void> _delete(OneOffItem item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteTask(item.title),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await _plan.deleteTask(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final day = item.date.key;
    final key = item.key;
    final description = item.description;
    final expanded = _expanded && description != null;
    void toggle() => _plan.toggle(item);

    return Semantics(
      label: description == null ? null : l10n.todoShowDescription(item.title),
      expanded: description == null ? null : expanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: description == null ? toggle : () => setState(() => _expanded = !_expanded),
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
                        if (description != null)
                          AppIcon(
                            expanded ? PrimeIcon.chevronUp : PrimeIcon.chevronDown,
                            color: AppColors.textMuted,
                            size: 14,
                          ).testId(TestIds.todoItemExpandIcon(day, key)),
                        if (item.reminders case final reminders when reminders.isNotEmpty)
                          Semantics(
                            label: l10n.todoReminderSet(remindersLabel(context, reminders)),
                            child: const AppIcon(PrimeIcon.bell, color: AppColors.textMuted, size: 14),
                          ).testId(TestIds.todoItemReminderIcon(day, key)),
                        if (item is RecurringItem)
                          AppTag(id: TestIds.todoItemWeeklyTag(day, key), label: l10n.todoWeeklyTag, color: AppColors.info),
                      ],
                    ),
                    if (item.time case final time?)
                      Text(
                        taskTimeRangeLabel(context, time, item.endTime),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.xs),
                      ).testId(TestIds.todoItemTime(day, key)),
                    if (expanded)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
                        child: Text(
                          description,
                          style: const TextStyle(color: AppColors.slate300, fontSize: AppFontSize.base),
                        ).testId(TestIds.todoItemDescription(day, key)),
                      ),
                  ],
                ),
              ),
              if (item case final OneOffItem oneOff) ...[
                Semantics(
                  label: l10n.todoEdit(item.title),
                  button: true,
                  child: TextButton(
                    // A done task is read-only until it is unticked.
                    onPressed: item.done ? null : () => _edit(oneOff),
                    child: AppIcon(
                      PrimeIcon.pencil,
                      color: item.done ? AppColors.placeholder : AppColors.primary,
                    ).testId(TestIds.todoItemEditIcon(day, key)),
                  ),
                ).swallowTapsWhen(item.done).testId(TestIds.todoItemEdit(day, key)),
                Semantics(
                  label: l10n.todoDelete(item.title),
                  button: true,
                  child: TextButton(
                    style: textButtonSeverity(AppColors.danger),
                    onPressed: () => _delete(oneOff),
                    child: const AppIcon(PrimeIcon.trash, color: AppColors.danger).testId(TestIds.todoItemDeleteIcon(day, key)),
                  ),
                ).testId(TestIds.todoItemDelete(day, key)),
              ],
              AppCheckbox(id: TestIds.todoItemCheckbox(day, key), value: item.done, onChanged: (_) => toggle(), label: item.title),
            ],
          ),
        ),
      ),
    ).testId(TestIds.todoItem(day, key));
  }
}
