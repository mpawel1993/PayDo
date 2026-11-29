import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/shopping_reminder_planner.dart';
import 'shopping_reminders_service.dart';

final class L10nShoppingReminderMessages implements ShoppingReminderMessages {
  const L10nShoppingReminderMessages(this._l10n);

  final AppLocalizations _l10n;

  @override
  String title(ShoppingNotice notice) => notice.item.name;

  /// The planner only plans items with a due date.
  @override
  String body(ShoppingNotice notice) {
    final date = notice.item.dueDate!;
    return _l10n.shoppingReminderBody(DateTime(date.year, date.month, date.day));
  }
}
