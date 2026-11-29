import '../../../core/state/today_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/time/year_month.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_tag.dart';
import '../application/bills_state.dart';
import '../domain/bill.dart';
import '../domain/bill_category.dart';
import '../domain/month_bills.dart';
import 'bill_due_day_button.dart';
import 'bill_name_field.dart';
import 'bills_l10n.dart';

class MonthBillsView extends ConsumerWidget {
  const MonthBillsView({super.key, required this.month});

  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = appPagePadding(context);
    final child = switch (ref.watch(monthBillsState(month))) {
      AsyncValue(:final value?) => _Sections(bills: value),
      AsyncError() => Center(
        child: Text(
          AppLocalizations.of(context).loadError,
          style: const TextStyle(color: AppColors.danger),
        ).testId(TestIds.billsMonthError(month.key)),
      ),
      _ => const Center(child: CircularProgressIndicator()).testId(TestIds.billsMonthLoading(month.key)),
    };
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(padding, AppSpacing.sm, padding, padding),
      child: child,
    ).testId(TestIds.billsMonth(month.key));
  }
}

class _Sections extends StatelessWidget {
  const _Sections({required this.bills});

  final MonthBills bills;

  @override
  Widget build(BuildContext context) {
    final sections = [
      for (final category in BillCategory.values) _BillSection(month: bills.month, category: category, bills: bills.inCategory(category)),
    ];
    return MediaQuery.sizeOf(context).width >= Breakpoints.md
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [for (final s in sections) Expanded(child: s)],
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.lg, children: sections);
  }
}

class _BillSection extends ConsumerWidget {
  const _BillSection({required this.month, required this.category, required this.bills});

  final YearMonth month;
  final BillCategory category;
  final List<Bill> bills;

  Future<void> _addOneOff(BuildContext context, WidgetRef ref) async {
    final bill = await showDialog<({String name, int? dueDay})>(
      context: context,
      builder: (_) => _AddOneOffDialog(month: month),
    );
    if (bill != null) await ref.read(billTemplatesState.notifier).addOneOff(bill.name, category, month, dueDay: bill.dueDay);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      id: TestIds.billsSection(month.key, category.name),
      titleId: TestIds.billsSectionTitle(month.key, category.name),
      title: category.label(l10n),
      aside: Semantics(
        label: l10n.billAddOneOff(category.label(l10n)),
        button: true,
        child: TextButton(
          onPressed: () => _addOneOff(context, ref),
          child: const AppIcon(PrimeIcon.plus, color: AppColors.primary).testId(TestIds.billsSectionAddIcon(month.key, category.name)),
        ),
      ).testId(TestIds.billsSectionAdd(month.key, category.name)),
      child: bills.isEmpty
          ? Text(
              l10n.billsEmpty,
              style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.billsSectionEmpty(month.key, category.name))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [for (final b in bills) _BillRow(bill: b)],
            ),
    );
  }
}

class _BillRow extends ConsumerWidget {
  const _BillRow({required this.bill});

  final Bill bill;

  static DateTime _day(CalendarDate d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickDueDate(BuildContext context, WidgetRef ref, CalendarDate today) async {
    final initial = bill.dueDate ?? (bill.month == today.yearMonth ? today : CalendarDate(bill.month.year, bill.month.month, 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _day(initial),
      firstDate: DateTime(bill.month.year - 1),
      lastDate: DateTime(bill.month.year + 2, 12, 31),
    );
    if (picked != null) {
      await ref.read(monthBillsState(bill.month).notifier).setDueDate(bill.template.id, CalendarDate.fromDateTime(picked));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteBill(bill.template.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(billTemplatesState.notifier).deleteOneOff(bill.template);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayState);
    final status = bill.statusAt(today);
    final id = bill.template.id;
    final key = bill.month.key;
    final details = [
      if (bill.dueDate case final due?) l10n.billDueDate(_day(due)),
      if (bill.paidAt case final paidAt?) l10n.billPaidOn(paidAt.toLocal()),
    ];
    void toggle() => ref.read(monthBillsState(bill.month).notifier).togglePaid(id);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: toggle,
      child: Container(
        padding: const EdgeInsets.only(left: AppSpacing.md, right: 2, top: 2, bottom: 2),
        decoration: BoxDecoration(
          border: Border.all(
            color: switch (status) {
              BillStatus.overdue => AppColors.danger,
              _ when bill.template.isOneOff => AppColors.info,
              _ => AppColors.border,
            },
          ),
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
                          bill.template.name,
                          style: switch (status) {
                            BillStatus.paid => const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: AppFontSize.base,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: AppColors.textMuted,
                            ),
                            BillStatus.overdue => const TextStyle(color: AppColors.danger, fontSize: AppFontSize.base),
                            BillStatus.due => const TextStyle(color: AppColors.text, fontSize: AppFontSize.base),
                          },
                        ).testId(TestIds.billsRowName(key, id)),
                      ),
                      if (bill.template.isOneOff)
                        AppTag(id: TestIds.billsRowOneOffTag(key, id), label: l10n.billOneOffTag, color: AppColors.info),
                    ],
                  ),
                  if (details.isNotEmpty)
                    Text(
                      details.join(' · '),
                      style: TextStyle(
                        color: status == BillStatus.overdue ? AppColors.danger : AppColors.textMuted,
                        fontSize: AppFontSize.xs,
                      ),
                    ).testId(TestIds.billsRowDetails(key, id)),
                ],
              ),
            ),
            Semantics(
              label: l10n.billSetDueDate(bill.template.name),
              button: true,
              child: TextButton(
                onPressed: () => _pickDueDate(context, ref, today),
                child: AppIcon(
                  PrimeIcon.calendar,
                  color: bill.dueDate == null ? AppColors.textMuted : AppColors.primary,
                ).testId(TestIds.billsRowDueDateIcon(key, id)),
              ),
            ).testId(TestIds.billsRowDueDate(key, id)),
            if (bill.template.isOneOff)
              Semantics(
                label: l10n.billTemplateDelete(bill.template.name),
                button: true,
                child: TextButton(
                  style: textButtonSeverity(AppColors.danger),
                  onPressed: () => _delete(context, ref),
                  child: const AppIcon(PrimeIcon.trash, color: AppColors.danger).testId(TestIds.billsRowDeleteIcon(key, id)),
                ),
              ).testId(TestIds.billsRowDelete(key, id)),
            AppCheckbox(id: TestIds.billsRowCheckbox(key, id), value: bill.paid, onChanged: (_) => toggle(), label: bill.template.name),
          ],
        ),
      ),
    ).testId(TestIds.billsRow(key, id));
  }
}

/// Asks for the name and optional due day of a bill billed in [month] only; pops them, or null when cancelled.
class _AddOneOffDialog extends StatefulWidget {
  const _AddOneOffDialog({required this.month});

  final YearMonth month;

  @override
  State<_AddOneOffDialog> createState() => _AddOneOffDialogState();
}

class _AddOneOffDialogState extends State<_AddOneOffDialog> {
  final _name = TextEditingController();
  int? _dueDay;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (isValidBillName(_name.text)) Navigator.of(context).pop((name: _name.text, dueDay: _dueDay));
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
                  l10n.billAddOneOffTitle,
                  style: const TextStyle(color: AppColors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
                ).testId(TestIds.billsAddDialogTitle),
                Text(
                  monthLabel(context, widget.month),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: AppFontSize.base),
                ).testId(TestIds.billsAddDialogMonth),
              ],
            ),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: BillNameField(controller: _name, id: TestIds.billsAddDialogName, onSubmitted: _save),
                ),
                BillDueDayButton(day: _dueDay, onChanged: (day) => setState(() => _dueDay = day), id: TestIds.billsAddDialogDueDay),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                TextButton(
                  style: textButtonSeverity(AppColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ).testId(TestIds.billsAddDialogCancel),
                ListenableBuilder(
                  listenable: _name,
                  builder: (_, _) => FilledButton(onPressed: isValidBillName(_name.text) ? _save : null, child: Text(l10n.billTemplateAdd)),
                ).testId(TestIds.billsAddDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.billsAddDialog);
  }
}
