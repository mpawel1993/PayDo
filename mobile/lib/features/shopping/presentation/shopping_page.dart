import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/testing/test_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../application/shopping_state.dart';
import '../domain/shopping_item.dart';
import 'category_card.dart';
import 'category_dialog.dart';

class ShoppingPage extends ConsumerWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final section = ref.watch(shoppingSectionState);
    // Next to the title from sm up; on a phone the title and both labels do not fit in one row.
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.sm;
    return AppPage(
      id: TestIds.shoppingPage,
      titleId: TestIds.shoppingTitle,
      title: l10n.navShopping,
      trailing: wide ? const _SectionSwitch() : null,
      // shortcut: one scroll column like the other pages; switch to slivers if lists grow to hundreds of items.
      children: [
        if (!wide) const _SectionSwitch(),
        ...switch (ref.watch(shoppingListState)) {
          AsyncValue(:final value?) => [
            for (final entry in value.section(section)) CategoryCard(key: ValueKey(entry.category.id), entry: entry, section: section),
            if (section == ShoppingSection.bought && value.section(section).isEmpty)
              Text(
                l10n.shoppingBoughtEmpty,
                style: TextStyle(color: context.colors.textMuted, fontSize: AppFontSize.base),
              ).testId(TestIds.shoppingBoughtEmpty),
            if (section == ShoppingSection.toBuy && value.freeColors.isNotEmpty)
              const Align(alignment: AlignmentDirectional.centerStart, child: _AddCategoryButton()),
          ],
          AsyncError() => [Text(l10n.loadError, style: TextStyle(color: context.colors.danger)).testId(TestIds.shoppingError)],
          _ => [const Center(child: CircularProgressIndicator()).testId(TestIds.shoppingLoading)],
        },
      ],
    );
  }
}

/// "Do kupienia" / "Kupione": the selected one is filled.
class _SectionSwitch extends ConsumerWidget {
  const _SectionSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(shoppingSectionState);
    Widget button(ShoppingSection section, String label, String id) {
      void select() => ref.read(shoppingSectionState.notifier).select(section);
      return (section == selected
              ? FilledButton(onPressed: select, child: Text(label))
              : TextButton(style: textButtonSeverity(context.colors.textMuted), onPressed: select, child: Text(label)))
          .testId(id);
    }

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        button(ShoppingSection.toBuy, l10n.shoppingSectionToBuy, TestIds.shoppingSectionToBuy),
        button(ShoppingSection.bought, l10n.shoppingSectionBought, TestIds.shoppingSectionBought),
      ],
    );
  }
}

class _AddCategoryButton extends ConsumerWidget {
  const _AddCategoryButton();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showDialog<CategoryDraft>(
      context: context,
      builder: (_) => CategoryDialog(
        title: l10n.shoppingNewCategoryTitle,
        saveLabel: l10n.shoppingAdd,
        colors: ref.read(shoppingListState).value?.freeColors ?? const [],
      ),
    );
    if (draft != null) await ref.read(shoppingListState.notifier).addCategory(draft.name, draft.color);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    onPressed: () => _add(context, ref),
    icon: AppIcon(PrimeIcon.plus, color: context.colors.primaryContrast),
    label: Text(AppLocalizations.of(context).shoppingAddCategory),
  ).testId(TestIds.shoppingAddCategory);
}
