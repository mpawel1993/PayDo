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
import '../../../core/widgets/tap_guard.dart';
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
          style: TextStyle(color: context.colors.danger),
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
      builder: (_) => _OneOffDialog(month: month),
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
      aside: MergeSemantics(
        child: Semantics(
          label: l10n.billAddOneOff(category.label(l10n)),
          button: true,
          child: TextButton(
            onPressed: () => _addOneOff(context, ref),
            child: AppIcon(PrimeIcon.plus, color: context.colors.primary).testId(TestIds.billsSectionAddIcon(month.key, category.name)),
          ),
        ),
      ).testId(TestIds.billsSectionAdd(month.key, category.name)),
      child: bills.isEmpty
          ? Text(
              l10n.billsEmpty,
              style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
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

  /// A one-time bill asks a yellow yes/no first, like editing it; template bills change at once.
  Future<void> _pickDueDate(BuildContext context, WidgetRef ref, CalendarDate today) async {
    final initial = bill.dueDate ?? (bill.month == today.yearMonth ? today : CalendarDate(bill.month.year, bill.month.month, 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _day(initial),
      firstDate: DateTime(bill.month.year - 1),
      lastDate: DateTime(bill.month.year + 2, 12, 31),
    );
    if (picked == null || !context.mounted) return;
    if (bill.template.isOneOff) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showAppConfirmDialog(
        context,
        message: l10n.confirmChangeBillDueDate(bill.template.name, picked),
        confirmLabel: l10n.yes,
        cancelLabel: l10n.no,
        severity: ConfirmSeverity.warning,
      );
      if (!confirmed) return;
    }
    await ref.read(monthBillsState(bill.month).notifier).setDueDate(bill.template.id, CalendarDate.fromDateTime(picked));
  }

  /// Like editing a template: Save asks a yellow yes/no first.
  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final edited = await showDialog<({String name, int? dueDay})>(
      context: context,
      builder: (_) => _OneOffDialog(month: bill.month, initial: (name: bill.template.name, dueDay: bill.dueDate?.day)),
    );
    if (edited == null || !context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditBill(bill.template.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) await ref.read(billTemplatesState.notifier).editOneOff(bill.template, name: edited.name, dueDay: edited.dueDay);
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

    return Semantics(
      // The row's tap toggles like the checkbox; its texts are separate test-ID nodes.
      label: bill.template.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: Container(
          padding: const EdgeInsets.only(left: AppSpacing.md, right: 2, top: 2, bottom: 2),
          decoration: BoxDecoration(
            border: Border.all(
              color: switch (status) {
                BillStatus.overdue => context.colors.danger,
                _ when bill.template.isOneOff => context.colors.info,
                _ => context.colors.border,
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
                    // The tag goes under the name when the row is too narrow for both.
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          bill.template.name,
                          style: switch (status) {
                            BillStatus.paid => TextStyle(
                              color: context.colors.textMuted,
                              fontSize: AppFontSize.base,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: context.colors.textMuted,
                            ),
                            BillStatus.overdue => TextStyle(color: context.colors.danger, fontSize: AppFontSize.base),
                            BillStatus.due => TextStyle(color: context.colors.text, fontSize: AppFontSize.base),
                          },
                        ).testId(TestIds.billsRowName(key, id)),
                        if (bill.template.isOneOff)
                          AppTag(id: TestIds.billsRowOneOffTag(key, id), label: l10n.billOneOffTag, color: context.colors.info),
                      ],
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details.join(' · '),
                        style: TextStyle(
                          color: status == BillStatus.overdue ? context.colors.danger : context.colors.textMuted,
                          fontSize: AppFontSize.xs,
                        ),
                      ).testId(TestIds.billsRowDetails(key, id)),
                  ],
                ),
              ),
              MergeSemantics(
                child: Semantics(
                  label: l10n.billSetDueDate(bill.template.name),
                  button: true,
                  child: TextButton(
                    // A paid bill is read-only until it is unticked.
                    onPressed: bill.paid ? null : () => _pickDueDate(context, ref, today),
                    child: AppIcon(
                      PrimeIcon.calendar,
                      color: bill.paid
                          ? context.colors.placeholder
                          : bill.dueDate == null
                          ? context.colors.textMuted
                          : context.colors.primary,
                    ).testId(TestIds.billsRowDueDateIcon(key, id)),
                  ),
                ),
              ).swallowTapsWhen(bill.paid).testId(TestIds.billsRowDueDate(key, id)),
              if (bill.template.isOneOff) ...[
                MergeSemantics(
                  child: Semantics(
                    label: l10n.billTemplateEdit(bill.template.name),
                    button: true,
                    child: TextButton(
                      onPressed: bill.paid ? null : () => _edit(context, ref),
                      child: AppIcon(
                        PrimeIcon.pencil,
                        color: bill.paid ? context.colors.placeholder : context.colors.primary,
                      ).testId(TestIds.billsRowEditIcon(key, id)),
                    ),
                  ),
                ).swallowTapsWhen(bill.paid).testId(TestIds.billsRowEdit(key, id)),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.billTemplateDelete(bill.template.name),
                    button: true,
                    child: TextButton(
                      style: textButtonSeverity(context.colors.danger),
                      onPressed: () => _delete(context, ref),
                      child: AppIcon(PrimeIcon.trash, color: context.colors.danger).testId(TestIds.billsRowDeleteIcon(key, id)),
                    ),
                  ),
                ).testId(TestIds.billsRowDelete(key, id)),
              ],
              AppCheckbox(id: TestIds.billsRowCheckbox(key, id), value: bill.paid, onChanged: (_) => toggle(), label: bill.template.name),
            ],
          ),
        ),
      ),
    ).testId(TestIds.billsRow(key, id));
  }
}

/// Asks for the name and optional due day of a bill billed in [month] only, prefilled from [initial] when editing;
/// pops them, or null when cancelled.
class _OneOffDialog extends StatefulWidget {
  const _OneOffDialog({required this.month, this.initial});

  final YearMonth month;
  final ({String name, int? dueDay})? initial;

  @override
  State<_OneOffDialog> createState() => _OneOffDialogState();
}

class _OneOffDialogState extends State<_OneOffDialog> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late int? _dueDay = widget.initial?.dueDay;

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
                  widget.initial == null ? l10n.billAddOneOffTitle : l10n.billEditOneOffTitle,
                  style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
                ).testId(TestIds.billsAddDialogTitle),
                Text(
                  monthLabel(context, widget.month),
                  style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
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
                ).testId(TestIds.billsAddDialogCancel),
                ListenableBuilder(
                  listenable: _name,
                  builder: (_, _) => FilledButton(
                    onPressed: isValidBillName(_name.text) ? _save : null,
                    child: Text(widget.initial == null ? l10n.billTemplateAdd : l10n.save),
                  ),
                ).testId(TestIds.billsAddDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.billsAddDialog);
  }
}
