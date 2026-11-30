import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../application/todo_state.dart';
import 'todo_l10n.dart';

class WeekSwitcher extends ConsumerWidget {
  const WeekSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final week = ref.watch(selectedWeekState);
    final window = ref.watch(todoWindowState);
    final notifier = ref.read(selectedWeekState.notifier);

    Widget arrow({required String id, required String iconId, required PrimeIcon icon, required String label, VoidCallback? onPressed}) =>
        MergeSemantics(
          child: Semantics(
            label: label,
            button: true,
            child: TextButton(
              onPressed: onPressed,
              child: AppIcon(icon, color: onPressed == null ? context.colors.placeholder : context.colors.primary, size: 20).testId(iconId),
            ),
          ),
        ).testId(id);

    return Row(
      spacing: AppSpacing.sm,
      children: [
        arrow(
          id: TestIds.todoPreviousWeek,
          iconId: TestIds.todoPreviousWeekIcon,
          icon: PrimeIcon.chevronLeft,
          label: l10n.previousWeek,
          onPressed: week == window.first ? null : notifier.previous,
        ),
        // One line on narrow phones: scaled down instead of wrapping.
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              weekLabel(context, week),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
            ).testId(TestIds.todoWeekLabel),
          ),
        ),
        arrow(
          id: TestIds.todoNextWeek,
          iconId: TestIds.todoNextWeekIcon,
          icon: PrimeIcon.chevronRight,
          label: l10n.nextWeek,
          onPressed: week == window.last ? null : notifier.next,
        ),
      ],
    );
  }
}
