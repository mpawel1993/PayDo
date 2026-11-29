import 'package:collection/collection.dart';

import 'shopping_item.dart';

final class ShoppingNotice {
  const ShoppingNotice({required this.item, required this.at});

  final ShoppingItem item;

  /// Local date-time of the notification.
  final DateTime at;

  @override
  bool operator ==(Object other) => other is ShoppingNotice && other.item == item && other.at == at;

  @override
  int get hashCode => Object.hash(item, at);

  @override
  String toString() => 'ShoppingNotice($item, $at)';
}

/// Plans one notification per reminder of an item still to buy (not ticked), after now and within [horizonDays].
final class ShoppingReminderPlanner {
  const ShoppingReminderPlanner({this.horizonDays = 30, this.maxReminders = 250});

  final int horizonDays;

  /// Platform limit of pending notifications; the earliest reminders are kept.
  final int maxReminders;

  List<ShoppingNotice> plan({required Iterable<ShoppingItem> items, required DateTime now}) {
    final until = now.add(Duration(days: horizonDays));
    final notices = [
      for (final item in items)
        if ((item.status, item.dueDate) case (ShoppingStatus.toBuy, final dueDate?))
          for (final reminder in item.reminders)
            if (reminder.at(dueDate) case final at when at.isAfter(now) && !at.isAfter(until)) ShoppingNotice(item: item, at: at),
    ];
    mergeSort(notices, compare: (a, b) => a.at.compareTo(b.at));
    return notices.take(maxReminders).toList();
  }
}
