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
import '../domain/task_time.dart';
import 'task_time_range_fields.dart';
import 'todo_l10n.dart';
import 'todo_title_field.dart';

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
        leading: Semantics(
          label: l10n.back,
          button: true,
          child: TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const AppIcon(PrimeIcon.arrowLeft, color: AppColors.primary, size: 20).testId(TestIds.todoRecurringBackIcon),
          ),
        ).testId(TestIds.todoRecurringBack),
        children: switch (ref.watch(activeRecurringTasksState)) {
          AsyncValue(:final value?) => [
            for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
              _WeekdaySection(weekday: weekday, tasks: [...value.where((t) => t.weekday == weekday)]),
          ],
          AsyncError() => [Text(l10n.loadError, style: const TextStyle(color: AppColors.danger)).testId(TestIds.todoRecurringError)],
          _ => [const Center(child: CircularProgressIndicator()).testId(TestIds.todoRecurringLoading)],
        },
      ),
    );
  }
}

class _WeekdaySection extends StatelessWidget {
  const _WeekdaySection({required this.weekday, required this.tasks});

  final int weekday;
  final List<RecurringTask> tasks;

  @override
  Widget build(BuildContext context) => AppCard(
    id: TestIds.todoRecurringSection(weekday),
    titleId: TestIds.todoRecurringSectionTitle(weekday),
    title: weekdayName(context, weekday),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (tasks.isEmpty)
          Text(
            AppLocalizations.of(context).todoRecurringEmpty,
            style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.base),
          ).testId(TestIds.todoRecurringEmpty(weekday)),
        for (final t in tasks) _RecurringRow(task: t),
        _AddRecurringField(weekday: weekday),
      ],
    ),
  );
}

class _RecurringRow extends ConsumerWidget {
  const _RecurringRow({required this.task});

  final RecurringTask task;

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
                Text(
                  task.title,
                  style: const TextStyle(color: AppColors.text, fontSize: AppFontSize.base),
                ).testId(TestIds.todoRecurringRowName(task.id)),
                if (task.time case final time?)
                  Text(
                    taskTimeRangeLabel(context, time, task.endTime),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.xs),
                  ).testId(TestIds.todoRecurringRowDetails(task.id)),
              ],
            ),
          ),
          Semantics(
            label: l10n.todoDelete(task.title),
            button: true,
            child: TextButton(
              style: textButtonSeverity(AppColors.danger),
              onPressed: () => _delete(context, ref),
              child: const AppIcon(PrimeIcon.trash, color: AppColors.danger).testId(TestIds.todoRecurringRowDeleteIcon(task.id)),
            ),
          ).testId(TestIds.todoRecurringRowDelete(task.id)),
        ],
      ),
    ).testId(TestIds.todoRecurringRow(task.id));
  }
}

class _AddRecurringField extends ConsumerStatefulWidget {
  const _AddRecurringField({required this.weekday});

  final int weekday;

  @override
  ConsumerState<_AddRecurringField> createState() => _AddRecurringFieldState();
}

class _AddRecurringFieldState extends ConsumerState<_AddRecurringField> {
  final _title = TextEditingController();
  TaskTime? _time;
  TaskTime? _endTime;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!isValidTodoTitle(_title.text)) return;
    await ref.read(recurringTasksState.notifier).add(_title.text, widget.weekday, time: _time, endTime: _endTime);
    _title.clear();
    if (mounted) {
      setState(() {
        _time = null;
        _endTime = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekday = widget.weekday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(
              child: TodoTitleField(controller: _title, id: TestIds.todoRecurringInput(weekday), onSubmitted: _submit),
            ),
            _addButton(context, weekday),
          ],
        ),
        TaskTimeRangeFields(
          start: _time,
          end: _endTime,
          onChanged: (start, end) => setState(() {
            _time = start;
            _endTime = end;
          }),
          startId: TestIds.todoRecurringTimeInput(weekday),
          startClearId: TestIds.todoRecurringTimeInputClear(weekday),
          endId: TestIds.todoRecurringEndTimeInput(weekday),
          endClearId: TestIds.todoRecurringEndTimeInputClear(weekday),
        ),
      ],
    );
  }

  Widget _addButton(BuildContext context, int weekday) => Semantics(
    label: AppLocalizations.of(context).todoAdd,
    button: true,
    child: ListenableBuilder(
      listenable: _title,
      builder: (_, _) => FilledButton(
        onPressed: isValidTodoTitle(_title.text) ? _submit : null,
        child: const AppIcon(PrimeIcon.plus, color: AppColors.primaryContrast).testId(TestIds.todoRecurringAddIcon(weekday)),
      ),
    ),
  ).testId(TestIds.todoRecurringAdd(weekday));
}
