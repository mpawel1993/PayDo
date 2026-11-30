import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_page_header.dart';
import '../application/todo_state.dart';
import 'recurring_tasks_page.dart';
import 'week_switcher.dart';
import 'week_view.dart';

class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  late final PageController _controller = PageController(initialPage: ref.read(todoWindowState).indexOf(ref.read(selectedWeekState)));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Animates to a neighbouring week; jumps when the calendar picked a far one.
  void _showWeek(int index) {
    final page = _controller.hasClients ? _controller.page?.round() : null;
    if (page == null || page == index) return;
    if ((page - index).abs() > 1) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(index, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  static DateTime _day(CalendarDate d) => DateTime(d.year, d.month, d.day);

  Future<void> _jump() async {
    final window = ref.read(todoWindowState);
    final selected = ref.read(selectedWeekState);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day(selected.contains(window.today) ? window.today : selected.monday),
      firstDate: _day(window.firstDate),
      lastDate: _day(window.lastDate),
    );
    if (picked != null) ref.read(selectedWeekState.notifier).selectDate(CalendarDate.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final window = ref.watch(todoWindowState);
    final onCurrentWeek = ref.watch(selectedWeekState.select((week) => week == window.current));
    // The window may have moved with the selection (new week), so read it fresh.
    ref.listen(selectedWeekState, (_, week) => _showWeek(ref.read(todoWindowState).indexOf(week)));
    final padding = appPagePadding(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(padding, padding, padding, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                AppPageHeader(
                  titleId: TestIds.todoTitle,
                  title: l10n.navTodo,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.sm,
                    children: [
                      MergeSemantics(
                        child: Semantics(
                          label: l10n.todoCurrentWeek,
                          button: true,
                          child: TextButton(
                            onPressed: onCurrentWeek ? null : ref.read(selectedWeekState.notifier).selectCurrent,
                            child: AppIcon(
                              PrimeIcon.bullseye,
                              color: onCurrentWeek ? context.colors.placeholder : context.colors.primary,
                              size: 20,
                            ).testId(TestIds.todoCurrentWeekIcon),
                          ),
                        ),
                      ).testId(TestIds.todoCurrentWeek),
                      MergeSemantics(
                        child: Semantics(
                          label: l10n.todoJumpToDate,
                          button: true,
                          child: TextButton(
                            onPressed: _jump,
                            child: AppIcon(PrimeIcon.calendar, color: context.colors.primary, size: 20).testId(TestIds.todoJumpIcon),
                          ),
                        ),
                      ).testId(TestIds.todoJump),
                      FilledButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecurringTasksPage())),
                        child: Text(l10n.todoRecurringButton),
                      ).testId(TestIds.todoRecurringButton),
                    ],
                  ),
                ),
                const WeekSwitcher(),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: window.length,
              onPageChanged: (index) => ref.read(selectedWeekState.notifier).select(window.weekAt(index)),
              itemBuilder: (_, index) => WeekView(week: window.weekAt(index)),
            ).testId(TestIds.todoPager),
          ),
        ],
      ),
    ).testId(TestIds.todoPage);
  }
}
