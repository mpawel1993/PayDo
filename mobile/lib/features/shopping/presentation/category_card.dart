import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/state/today_state.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/tap_guard.dart';
import '../application/shopping_state.dart';
import '../domain/shopping_category.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_list.dart';
import 'category_dialog.dart';
import 'item_dialog.dart';
import 'shopping_l10n.dart';

/// One category with its items of [section]; "To buy" adds the item and category buttons.
class CategoryCard extends ConsumerWidget {
  const CategoryCard({super.key, required this.entry, required this.section});

  final CategoryItems entry;
  final ShoppingSection section;

  ShoppingCategory get _category => entry.category;

  Future<void> _addItem(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showDialog<ItemDraft>(
      context: context,
      builder: (_) => ItemDialog(
        title: l10n.shoppingNewItemTitle,
        subtitle: categoryName(context, _category),
        saveLabel: l10n.shoppingAdd,
        today: ref.read(todayState),
      ),
    );
    if (draft != null) {
      await ref.read(shoppingListState.notifier).addItem(_category, draft.name, dueDate: draft.dueDate, reminders: draft.reminders);
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = categoryName(context, _category);
    final free = ref.read(shoppingListState).value?.freeColors ?? const [];
    final draft = await showDialog<CategoryDraft>(
      context: context,
      builder: (_) => CategoryDialog(
        title: l10n.shoppingEditCategoryTitle,
        saveLabel: l10n.save,
        colors: [
          for (final c in CategoryColor.values)
            if (c == _category.color || free.contains(c)) c,
        ],
        initial: (name: name, color: _category.color),
      ),
    );
    if (draft == null || !context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditShoppingCategory(name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) await ref.read(shoppingListState.notifier).editCategory(_category, name: draft.name, color: draft.color);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteShoppingCategory(categoryName(context, _category)),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(shoppingListState.notifier).deleteCategory(_category);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = _category.id;
    final name = categoryName(context, _category);
    return AppCard(
      id: TestIds.shoppingCategory(id),
      titleId: TestIds.shoppingCategoryTitle(id),
      title: name,
      aside: section == ShoppingSection.bought
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                MergeSemantics(
                  child: Semantics(
                    label: l10n.shoppingAddItem(name),
                    button: true,
                    child: TextButton(
                      onPressed: () => _addItem(context, ref),
                      child: AppIcon(PrimeIcon.plus, color: context.colors.primary).testId(TestIds.shoppingCategoryAddIcon(id)),
                    ),
                  ),
                ).testId(TestIds.shoppingCategoryAdd(id)),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.shoppingEdit(name),
                    button: true,
                    child: TextButton(
                      onPressed: () => _edit(context, ref),
                      child: AppIcon(PrimeIcon.pencil, color: context.colors.primary).testId(TestIds.shoppingCategoryEditIcon(id)),
                    ),
                  ),
                ).testId(TestIds.shoppingCategoryEdit(id)),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.shoppingDelete(name),
                    button: true,
                    child: TextButton(
                      style: textButtonSeverity(context.colors.danger),
                      onPressed: () => _delete(context, ref),
                      child: AppIcon(PrimeIcon.trash, color: context.colors.danger).testId(TestIds.shoppingCategoryDeleteIcon(id)),
                    ),
                  ),
                ).testId(TestIds.shoppingCategoryDelete(id)),
              ],
            ),
      child: entry.items.isEmpty
          ? Text(
              l10n.shoppingCategoryEmpty,
              style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
            ).testId(TestIds.shoppingCategoryEmpty(id))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                for (final item in entry.items)
                  _ItemRow(key: ValueKey(item.id), item: item, category: _category, color: categoryColor(context, _category.color)),
              ],
            ),
    );
  }
}

/// Tapping the row works like the checkbox. A ticked item shows the arrow moving it to "Bought" and is read-only.
class _ItemRow extends ConsumerWidget {
  const _ItemRow({super.key, required this.item, required this.category, required this.color});

  final ShoppingItem item;
  final ShoppingCategory category;

  /// Border of the row: the category's colour.
  final Color color;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showDialog<ItemDraft>(
      context: context,
      builder: (_) => ItemDialog(
        title: l10n.shoppingEditItemTitle,
        subtitle: categoryName(context, category),
        saveLabel: l10n.save,
        today: ref.read(todayState),
        initial: (name: item.name, dueDate: item.dueDate, reminders: item.reminders),
      ),
    );
    if (draft == null || !context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmEditShoppingItem(item.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.warning,
    );
    if (confirmed) {
      await ref.read(shoppingListState.notifier).editItem(item, name: draft.name, dueDate: draft.dueDate, reminders: draft.reminders);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      message: l10n.confirmDeleteShoppingItem(item.name),
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      severity: ConfirmSeverity.danger,
    );
    if (confirmed) await ref.read(shoppingListState.notifier).deleteItem(item);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = item.id;
    final ticked = item.status != ShoppingStatus.toBuy;
    void toggle() => ref.read(shoppingListState.notifier).toggle(item);

    return Semantics(
      // The row's tap toggles like the checkbox; its texts are separate test-ID nodes.
      label: item.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: Container(
          padding: const EdgeInsets.only(left: AppSpacing.md, right: 2, top: 2, bottom: 2),
          decoration: BoxDecoration(
            border: Border.all(color: color),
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
                            item.name,
                            style: ticked
                                ? TextStyle(
                                    color: context.colors.textMuted,
                                    fontSize: AppFontSize.base,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: context.colors.textMuted,
                                  )
                                : TextStyle(color: context.colors.text, fontSize: AppFontSize.base),
                          ).testId(TestIds.shoppingItemName(id)),
                        ),
                        if (item.reminders.isNotEmpty)
                          Semantics(
                            label: l10n.shoppingReminderSet(shoppingRemindersLabel(context, item.reminders)),
                            child: AppIcon(PrimeIcon.bell, color: context.colors.textMuted, size: 14),
                          ).testId(TestIds.shoppingItemReminderIcon(id)),
                      ],
                    ),
                    if (item.dueDate case final dueDate?)
                      Text(
                        l10n.shoppingDueDate(shoppingDateLabel(dueDate)),
                        style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.xs),
                      ).testId(TestIds.shoppingItemDueDate(id)),
                  ],
                ),
              ),
              if (item.status != ShoppingStatus.bought)
                MergeSemantics(
                  child: Semantics(
                    label: l10n.shoppingEdit(item.name),
                    button: true,
                    child: TextButton(
                      onPressed: ticked ? null : () => _edit(context, ref),
                      child: AppIcon(
                        PrimeIcon.pencil,
                        color: ticked ? context.colors.placeholder : context.colors.primary,
                      ).testId(TestIds.shoppingItemEditIcon(id)),
                    ),
                  ),
                ).swallowTapsWhen(ticked).testId(TestIds.shoppingItemEdit(id)),
              MergeSemantics(
                child: Semantics(
                  label: l10n.shoppingDelete(item.name),
                  button: true,
                  child: TextButton(
                    style: textButtonSeverity(context.colors.danger),
                    onPressed: () => _delete(context, ref),
                    child: AppIcon(PrimeIcon.trash, color: context.colors.danger).testId(TestIds.shoppingItemDeleteIcon(id)),
                  ),
                ),
              ).testId(TestIds.shoppingItemDelete(id)),
              if (item.status == ShoppingStatus.checked)
                MergeSemantics(
                  child: Semantics(
                    label: l10n.shoppingMoveToBought(item.name),
                    button: true,
                    child: TextButton(
                      onPressed: () => ref.read(shoppingListState.notifier).moveToBought(item),
                      child: AppIcon(PrimeIcon.arrowRight, color: context.colors.primary).testId(TestIds.shoppingItemMoveIcon(id)),
                    ),
                  ),
                ).testId(TestIds.shoppingItemMove(id)),
              AppCheckbox(id: TestIds.shoppingItemCheckbox(id), value: ticked, onChanged: (_) => toggle(), label: item.name),
            ],
          ),
        ),
      ),
    ).testId(TestIds.shoppingItem(id));
  }
}
