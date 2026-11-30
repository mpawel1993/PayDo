import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/shopping_category.dart';
import 'shopping_l10n.dart';

typedef CategoryDraft = ({String name, CategoryColor color});

/// Adds or edits a category: name and one of [colors] (those no other category has). Pops the [CategoryDraft], or null when cancelled.
class CategoryDialog extends StatefulWidget {
  const CategoryDialog({super.key, required this.title, required this.saveLabel, required this.colors, this.initial});

  final String title;
  final String saveLabel;
  final List<CategoryColor> colors;
  final CategoryDraft? initial;

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late CategoryColor _color = widget.initial?.color ?? widget.colors.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  void _save() {
    if (_valid) Navigator.of(context).pop<CategoryDraft>((name: _name.text, color: _color));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Text(
              widget.title,
              style: TextStyle(color: context.colors.text, fontSize: AppFontSize.xl, fontWeight: FontWeight.w500),
            ).testId(TestIds.shoppingCategoryDialogTitle),
            TextField(
              controller: _name,
              style: TextStyle(fontSize: AppFontSize.base, color: context.colors.text),
              decoration: InputDecoration(hintText: l10n.shoppingCategoryNameHint),
              inputFormatters: [LengthLimitingTextInputFormatter(ShoppingCategory.maxNameLength)],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ).testId(TestIds.shoppingCategoryDialogName),
            Text(
              l10n.shoppingCategoryColor,
              style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.shoppingCategoryDialogColorLabel),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final c in widget.colors) _Swatch(color: c, selected: c == _color, onTap: () => setState(() => _color = c))],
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
                ).testId(TestIds.shoppingCategoryDialogCancel),
                ListenableBuilder(
                  listenable: _name,
                  builder: (_, _) => FilledButton(onPressed: _valid ? _save : null, child: Text(widget.saveLabel)),
                ).testId(TestIds.shoppingCategoryDialogSave),
              ],
            ),
          ],
        ),
      ),
    ).testId(TestIds.shoppingCategoryDialog);
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});

  final CategoryColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: AppLocalizations.of(context).shoppingColor(color.name),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: categoryColor(context, color),
          borderRadius: BorderRadius.circular(AppRadius.field),
          border: Border.all(color: selected ? context.colors.text : context.colors.surface, width: 2),
        ),
        child: selected ? AppIcon(PrimeIcon.check, color: context.colors.primaryContrast) : null,
      ),
    ),
  ).testId(TestIds.shoppingCategoryDialogColor(color.name));
}
