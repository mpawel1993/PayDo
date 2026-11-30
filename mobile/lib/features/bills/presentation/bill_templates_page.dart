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
import '../application/bills_state.dart';
import '../domain/bill_category.dart';
import '../domain/bill_template.dart';
import 'bill_due_day_button.dart';
import 'bill_name_field.dart';
import 'bills_l10n.dart';

class BillTemplatesPage extends ConsumerWidget {
  const BillTemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final templates = ref.watch(activeBillTemplatesState);
    return Scaffold(
      body: AppPage(
        id: TestIds.billTemplatesPage,
        titleId: TestIds.billTemplatesTitle,
        title: l10n.billTemplatesTitle,
        leading: MergeSemantics(
          child: Semantics(
            label: l10n.back,
            button: true,
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: AppIcon(PrimeIcon.arrowLeft, color: context.colors.primary, size: 20).testId(TestIds.billTemplatesBackIcon),
            ),
          ),
        ).testId(TestIds.billTemplatesBack),
        children: switch (templates) {
          AsyncValue(:final value?) => [
            for (final category in BillCategory.values)
              _TemplateSection(category: category, templates: [...value.where((t) => t.category == category)]),
          ],
          AsyncError() => [Text(l10n.loadError, style: TextStyle(color: context.colors.danger)).testId(TestIds.billTemplatesError)],
          _ => [const Center(child: CircularProgressIndicator()).testId(TestIds.billTemplatesLoading)],
        },
      ),
    );
  }
}

class _TemplateSection extends StatelessWidget {
  const _TemplateSection({required this.category, required this.templates});

  final BillCategory category;
  final List<BillTemplate> templates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      id: TestIds.billTemplatesSection(category.name),
      titleId: TestIds.billTemplatesSectionTitle(category.name),
      title: category.label(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (templates.isEmpty)
            Text(
              l10n.billTemplatesEmpty,
              style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.billTemplatesEmpty(category.name)),
          for (final t in templates) _TemplateRow(template: t),
          _AddTemplateField(category: category),
        ],
      ),
    );
  }
}

class _TemplateRow extends ConsumerWidget {
  const _TemplateRow({required this.template});

  final BillTemplate template;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteTemplate(template.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(billTemplatesState.notifier).remove(template);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final changes = await showDialog<({String name, int? dueDay})>(
      context: context,
      builder: (_) => _EditTemplateDialog(template: template),
    );
    if (changes == null || !context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditTemplate(template.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) await ref.read(billTemplatesState.notifier).edit(template, name: changes.name, dueDay: changes.dueDay);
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
                Text(
                  template.name,
                  style: TextStyle(color: context.colors.text, fontSize: AppFontSize.base),
                ).testId(TestIds.billTemplatesRowName(template.id)),
                if (template.dueDay case final day?)
                  Text(
                    l10n.billTemplateDueDay(day),
                    style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.xs),
                  ).testId(TestIds.billTemplatesRowDetails(template.id)),
              ],
            ),
          ),
          MergeSemantics(
            child: Semantics(
              label: l10n.billTemplateEdit(template.name),
              button: true,
              child: TextButton(
                onPressed: () => _edit(context, ref),
                child: AppIcon(PrimeIcon.pencil, color: context.colors.primary).testId(TestIds.billTemplatesRowEditIcon(template.id)),
              ),
            ),
          ).testId(TestIds.billTemplatesRowEdit(template.id)),
          MergeSemantics(
            child: Semantics(
              label: l10n.billTemplateDelete(template.name),
              button: true,
              child: TextButton(
                style: textButtonSeverity(context.colors.danger),
                onPressed: () => _delete(context, ref),
                child: AppIcon(PrimeIcon.trash, color: context.colors.danger).testId(TestIds.billTemplatesRowDeleteIcon(template.id)),
              ),
            ),
          ).testId(TestIds.billTemplatesRowDelete(template.id)),
        ],
      ),
    ).testId(TestIds.billTemplatesRow(template.id));
  }
}

class _EditTemplateDialog extends StatefulWidget {
  const _EditTemplateDialog({required this.template});

  final BillTemplate template;

  @override
  State<_EditTemplateDialog> createState() => _EditTemplateDialogState();
}

class _EditTemplateDialogState extends State<_EditTemplateDialog> {
  late final _name = TextEditingController(text: widget.template.name);
  late int? _dueDay = widget.template.dueDay;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!isValidBillName(_name.text)) return;
    Navigator.of(context).pop((name: _name.text, dueDay: _dueDay));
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
            Text(
              l10n.billTemplateEditTitle,
              style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
            ).testId(TestIds.billTemplatesEditTitle),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: BillNameField(controller: _name, id: TestIds.billTemplatesEditName, onSubmitted: _save),
                ),
                BillDueDayButton(day: _dueDay, onChanged: (day) => setState(() => _dueDay = day), id: TestIds.billTemplatesEditDueDay),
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
                ).testId(TestIds.billTemplatesEditCancel),
                ListenableBuilder(
                  listenable: _name,
                  builder: (_, _) => FilledButton(onPressed: isValidBillName(_name.text) ? _save : null, child: Text(l10n.save)),
                ).testId(TestIds.billTemplatesEditSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.billTemplatesEditDialog);
  }
}

class _AddTemplateField extends ConsumerStatefulWidget {
  const _AddTemplateField({required this.category});

  final BillCategory category;

  @override
  ConsumerState<_AddTemplateField> createState() => _AddTemplateFieldState();
}

class _AddTemplateFieldState extends ConsumerState<_AddTemplateField> {
  final _name = TextEditingController();
  int? _dueDay;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!isValidBillName(_name.text)) return;
    await ref.read(billTemplatesState.notifier).add(_name.text, widget.category, dueDay: _dueDay);
    _name.clear();
    if (mounted) setState(() => _dueDay = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = widget.category.name;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: BillNameField(controller: _name, id: TestIds.billTemplatesInput(category), onSubmitted: _submit),
        ),
        BillDueDayButton(day: _dueDay, onChanged: (day) => setState(() => _dueDay = day), id: TestIds.billTemplatesDueDayInput(category)),
        Semantics(
          label: l10n.billTemplateAdd,
          button: true,
          child: ListenableBuilder(
            listenable: _name,
            builder: (_, _) => FilledButton(
              onPressed: isValidBillName(_name.text) ? _submit : null,
              child: AppIcon(PrimeIcon.plus, color: context.colors.primaryContrast).testId(TestIds.billTemplatesAddIcon(category)),
            ),
          ),
        ).testId(TestIds.billTemplatesAdd(category)),
      ],
    );
  }
}
