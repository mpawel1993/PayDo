import 'package:flutter/widgets.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_day_picker.dart';
import '../../../core/widgets/app_icon.dart';

/// Field-styled button showing the optional due day; opens the day-of-month calendar.
class BillDueDayButton extends StatelessWidget {
  const BillDueDayButton({super.key, required this.day, required this.onChanged, required this.id});

  final int? day;
  final ValueChanged<int?> onChanged;
  final String id;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppDayOfMonthPicker(
      context,
      title: l10n.billTemplateDueDayPickerTitle,
      clearLabel: l10n.billTemplateNoDueDay,
      cancelLabel: l10n.cancel,
      initialDay: day,
    );
    if (picked != null) onChanged(picked.day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.billTemplateDueDayPickerTitle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
          decoration: BoxDecoration(
            color: context.colors.fieldBackground,
            border: Border.all(color: context.colors.fieldBorder),
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              AppIcon(PrimeIcon.calendar, color: day == null ? context.colors.placeholder : context.colors.primary),
              Text(
                day?.toString() ?? l10n.billTemplateDueDayHint,
                style: TextStyle(color: day == null ? context.colors.placeholder : context.colors.text, fontSize: AppFontSize.base),
              ),
            ],
          ),
        ),
      ),
    ).testId(id);
  }
}
