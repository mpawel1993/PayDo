import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../application/todo_state.dart';
import '../domain/recurring_task.dart';
import 'task_dialog.dart';
import 'todo_l10n.dart';

class RecurringTasksPage extends ConsumerWidget {
  const RecurringTasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppPage(
        id: TestIds.todoRecurringPage,
        titleId: TestIds.todoRecurringTitle,
        title: l10n.todoRecurringTitle,
        leading: MergeSemantics(
          child: Semantics(
            label: l10n.back,
            button: true,
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: AppIcon(PrimeIcon.arrowLeft, color: context.colors.primary, size: 20).testId(TestIds.todoRecurringBackIcon),
            ),
          ),
        ).testId(TestIds.todoRecurringBack),
        children: switch (ref.watch(activeRecurringTasksState)) {
          AsyncValue(:final value?) => [
            for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
              _WeekdaySection(weekday: weekday, tasks: [...value.where((t) => t.weekday == weekday)]),
          ],
          AsyncError() => [Text(l10n.loadError, style: TextStyle(color: context.colors.danger)).testId(TestIds.todoRecurringError)],
          _ => [const Center(child: CircularProgressIndicator()).testId(TestIds.todoRecurringLoading)],
        },
      ),
    );
  }
}

class _WeekdaySection extends ConsumerWidget {
  const _WeekdaySection({required this.weekday, required this.tasks});

  final int weekday;
  final List<RecurringTask> tasks;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final task = await showDialog<TaskDraft>(
      context: context,
      builder: (_) => TaskDialog(
        title: l10n.todoNewRecurringTitle,
        subtitle: l10n.todoEveryWeekday(weekdayName(context, weekday)),
        saveLabel: l10n.todoAdd,
      ),
    );
    if (task != null) {
      await ref
          .read(recurringTasksState.notifier)
          .add(task.title, weekday, time: task.time, endTime: task.endTime, description: task.description, reminders: task.reminders);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = weekdayName(context, weekday);
    return AppCard(
      id: TestIds.todoRecurringSection(weekday),
      titleId: TestIds.todoRecurringSectionTitle(weekday),
      title: name,
      aside: MergeSemantics(
        child: Semantics(
          label: l10n.todoAddRecurring(name),
          button: true,
          child: TextButton(
            onPressed: () => _add(context, ref),
            child: AppIcon(PrimeIcon.plus, color: context.colors.primary).testId(TestIds.todoRecurringAddIcon(weekday)),
          ),
        ),
      ).testId(TestIds.todoRecurringAdd(weekday)),
      child: tasks.isEmpty
          ? Text(
              l10n.todoRecurringEmpty,
              style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.todoRecurringEmpty(weekday))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [for (final t in tasks) _RecurringRow(task: t)],
            ),
    );
  }
}

class _RecurringRow extends ConsumerWidget {
  const _RecurringRow({required this.task});

  final RecurringTask task;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showDialog<TaskDraft>(
      context: context,
      builder: (_) => TaskDialog(
        title: l10n.todoEditRecurringTitle,
        subtitle: l10n.todoEveryWeekday(weekdayName(context, task.weekday)),
        saveLabel: l10n.save,
        initial: (title: task.title, time: task.time, endTime: task.endTime, description: task.description, reminders: task.reminders),
      ),
    );
    if (draft == null || !context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditRecurring(task.title),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) {
      await ref
          .read(recurringTasksState.notifier)
          .edit(
            task,
            title: draft.title,
            time: draft.time,
            endTime: draft.endTime,
            description: draft.description,
            reminders: draft.reminders,
          );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteRecurring(task.title),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(recurringTasksState.notifier).remove(task);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.md, right: 2, top: 2, bottom: 2),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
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
                        task.title,
                        style: TextStyle(color: context.colors.text, fontSize: AppFontSize.base),
                      ).testId(TestIds.todoRecurringRowName(task.id)),
                    ),
                    if (task.reminders case final reminders when reminders.isNotEmpty)
                      Semantics(
                        label: l10n.todoReminderSet(remindersLabel(context, reminders)),
                        child: AppIcon(PrimeIcon.bell, color: context.colors.textMuted, size: 14),
                      ).testId(TestIds.todoRecurringRowReminderIcon(task.id)),
                  ],
                ),
                if (task.time case final time?)
                  Text(
                    taskTimeRangeLabel(context, time, task.endTime),
                    style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.xs),
                  ).testId(TestIds.todoRecurringRowDetails(task.id)),
                if (task.description case final description?)
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.colors.slate, fontSize: AppFontSize.xs),
                  ).testId(TestIds.todoRecurringRowDescription(task.id)),
              ],
            ),
          ),
          MergeSemantics(
            child: Semantics(
              label: l10n.todoEdit(task.title),
              button: true,
              child: TextButton(
                onPressed: () => _edit(context, ref),
                child: AppIcon(PrimeIcon.pencil, color: context.colors.primary).testId(TestIds.todoRecurringRowEditIcon(task.id)),
              ),
            ),
          ).testId(TestIds.todoRecurringRowEdit(task.id)),
          MergeSemantics(
            child: Semantics(
              label: l10n.todoDelete(task.title),
              button: true,
              child: TextButton(
                style: textButtonSeverity(context.colors.danger),
                onPressed: () => _delete(context, ref),
                child: AppIcon(PrimeIcon.trash, color: context.colors.danger).testId(TestIds.todoRecurringRowDeleteIcon(task.id)),
              ),
            ),
          ).testId(TestIds.todoRecurringRowDelete(task.id)),
        ],
      ),
    ).testId(TestIds.todoRecurringRow(task.id));
  }
}
