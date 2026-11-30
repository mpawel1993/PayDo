import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_field_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_reminder.dart';
import 'shopping_l10n.dart';

typedef ItemDraft = ({String name, CalendarDate? dueDate, Set<ShoppingReminder> reminders});

/// Adds or edits an item: name, optional due date and, with a due date, optional reminders.
/// Pops the [ItemDraft], or null when cancelled; clearing the due date clears the reminders.
class ItemDialog extends StatefulWidget {
  const ItemDialog({super.key, required this.title, required this.subtitle, required this.saveLabel, required this.today, this.initial});

  final String title;
  final String subtitle;
  final String saveLabel;

  /// First date the calendar offers (an earlier due date of an edited item stays pickable).
  final CalendarDate today;
  final ItemDraft? initial;

  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late CalendarDate? _dueDate = widget.initial?.dueDate;
  late Set<ShoppingReminder> _reminders = widget.initial?.reminders ?? const {};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  void _save() {
    if (_valid) Navigator.of(context).pop<ItemDraft>((name: _name.text, dueDate: _dueDate, reminders: _reminders));
  }

  static DateTime _day(CalendarDate d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickDueDate() async {
    final today = widget.today;
    final initial = _dueDate ?? today;
    final first = initial.isBefore(today) ? initial : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _day(initial),
      firstDate: _day(first),
      lastDate: _day(today.addDays(10 * 366)),
    );
    if (picked != null) setState(() => _dueDate = CalendarDate.fromDateTime(picked));
  }

  Future<void> _pickReminders() async {
    final picked = await showDialog<Set<ShoppingReminder>>(
      context: context,
      builder: (_) => _RemindersDialog(initial: _reminders),
    );
    if (picked != null) setState(() => _reminders = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dueDate = _dueDate;
    return Dialog(
      child: SingleChildScrollView(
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
                  widget.title,
                  style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
                ).testId(TestIds.shoppingItemDialogTitle),
                Text(
                  widget.subtitle,
                  style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
                ).testId(TestIds.shoppingItemDialogCategory),
              ],
            ),
            TextField(
              controller: _name,
              style: TextStyle(fontSize: AppFontSize.base, color: context.colors.text),
              decoration: InputDecoration(hintText: l10n.shoppingItemNameHint),
              inputFormatters: [LengthLimitingTextInputFormatter(ShoppingItem.maxNameLength)],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ).testId(TestIds.shoppingItemDialogName),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppFieldButton(
                icon: PrimeIcon.calendar,
                value: dueDate == null ? null : shoppingDateLabel(dueDate),
                hint: l10n.shoppingDueDateHint,
                label: l10n.shoppingDueDateHint,
                clearLabel: l10n.shoppingClearDueDate,
                onTap: _pickDueDate,
                onClear: () => setState(() {
                  _dueDate = null;
                  _reminders = const {};
                }),
                id: TestIds.shoppingItemDialogDueDate,
                clearId: TestIds.shoppingItemDialogDueDateClear,
              ),
            ),
            if (dueDate != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppFieldButton(
                  icon: PrimeIcon.bell,
                  value: _reminders.isEmpty ? null : shoppingRemindersLabel(context, _reminders),
                  hint: l10n.shoppingReminderHint,
                  label: l10n.shoppingReminderPickerTitle,
                  clearLabel: l10n.shoppingClearReminder,
                  onTap: _pickReminders,
                  onClear: () => setState(() => _reminders = const {}),
                  id: TestIds.shoppingItemDialogReminder,
                  clearId: TestIds.shoppingItemDialogReminderClear,
                ),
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
                ).testId(TestIds.shoppingItemDialogCancel),
                ListenableBuilder(
                  listenable: _name,
                  builder: (_, _) => FilledButton(onPressed: _valid ? _save : null, child: Text(widget.saveLabel)),
                ).testId(TestIds.shoppingItemDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.shoppingItemDialog);
  }
}

/// Tapping a preset ticks or unticks it; pops the chosen set on save, null on cancel.
class _RemindersDialog extends StatefulWidget {
  const _RemindersDialog({required this.initial});

  final Set<ShoppingReminder> initial;

  @override
  State<_RemindersDialog> createState() => _RemindersDialogState();
}

class _RemindersDialogState extends State<_RemindersDialog> {
  late final Set<ShoppingReminder> _selected = {...widget.initial};

  void _toggle(ShoppingReminder r) => setState(() => _selected.contains(r) ? _selected.remove(r) : _selected.add(r));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(
              l10n.shoppingReminderPickerTitle,
              style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
            ).testId(TestIds.shoppingReminderDialogTitle),
            for (final r in ShoppingReminder.values)
              ListTile(
                dense: true,
                title: Text(shoppingReminderLabel(context, r)),
                trailing: AppCheckbox(
                  id: TestIds.shoppingReminderOptionCheckbox(r.name),
                  value: _selected.contains(r),
                  onChanged: (_) => _toggle(r),
                  label: shoppingReminderLabel(context, r),
                ),
                onTap: () => _toggle(r),
              ).testId(TestIds.shoppingReminderOption(r.name)),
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
                ).testId(TestIds.shoppingReminderDialogCancel),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop({..._selected}),
                  child: Text(l10n.save),
                ).testId(TestIds.shoppingReminderDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.shoppingReminderDialog);
  }
}
