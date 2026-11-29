import '../../../core/time/calendar_date.dart';
import '../../../core/time/year_month.dart';
import 'bill.dart';
import 'bill_category.dart';
import 'bill_template.dart';

abstract interface class BillsRepository {
  Future<List<BillTemplate>> templates();

  /// [endMonth] is exclusive; a template active in one month only is a one-time bill.
  Future<BillTemplate> insertTemplate({
    required String name,
    required BillCategory category,
    required YearMonth startMonth,
    YearMonth? endMonth,
    int? dueDay,
    bool isOneOff = false,
  });

  Future<void> updateTemplate(int id, {required String name, required int? dueDay});

  Future<void> deleteTemplate(int id);

  Future<void> archiveTemplate(int id, YearMonth endMonth);

  /// Whether any month of the template is paid.
  Future<bool> hasPayments(int templateId);

  /// Entries of [month] keyed by template id; templates without an entry are absent.
  Future<Map<int, BillEntry>> entries(YearMonth month);

  /// Entries of all months in [from]..[to] keyed by (template id, month).
  Future<Map<(int, YearMonth), BillEntry>> entriesBetween(YearMonth from, YearMonth to);

  /// [paidAt] null marks the bill unpaid.
  Future<void> setPaidAt(int templateId, YearMonth month, DateTime? paidAt);

  /// [dueDate] null clears the due date.
  Future<void> setDueDate(int templateId, YearMonth month, CalendarDate? dueDate);
}
