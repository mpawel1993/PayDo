import '../../../core/time/calendar_date.dart';
import '../../../core/time/year_month.dart';
import '../domain/bill_category.dart';
import '../domain/bill_template.dart';
import '../domain/bills_error.dart';
import '../domain/bills_repository.dart';
import '../domain/month_bills.dart';

final class BillsFacade {
  const BillsFacade(this._repository, this._now);

  final BillsRepository _repository;
  final DateTime Function() _now;

  YearMonth get currentMonth => YearMonth.fromDate(_now());

  CalendarDate get today => CalendarDate.fromDateTime(_now());

  Future<List<BillTemplate>> templates() => _repository.templates();

  Future<BillTemplate> addTemplate(String name, BillCategory category, {int? dueDay}) async => _repository.insertTemplate(
    name: BillTemplate.validateName(name),
    category: category,
    startMonth: currentMonth,
    dueDay: BillTemplate.validateDueDay(dueDay),
  );

  /// A one-time bill is a template billed in [month] only, so it never shows among the templates.
  Future<BillTemplate> addOneOffBill(String name, BillCategory category, YearMonth month, {int? dueDay}) async =>
      _repository.insertTemplate(
        name: BillTemplate.validateName(name),
        category: category,
        startMonth: month,
        endMonth: month.addMonths(1),
        dueDay: BillTemplate.validateDueDay(dueDay),
        isOneOff: true,
      );

  /// Only one-time bills; templates are removed through [removeTemplate], which keeps their history.
  Future<void> deleteOneOffBill(BillTemplate template) async {
    if (!template.isOneOff) throw NotAOneOffBill(template.id);
    await _repository.deleteTemplate(template.id);
  }

  /// Only one-time bills. The due day replaces a due date picked for its month, so the dialog shows what applies.
  Future<void> updateOneOffBill(BillTemplate template, {required String name, required int? dueDay}) async {
    if (!template.isOneOff) throw NotAOneOffBill(template.id);
    await _ensureUnpaid(template.id, template.startMonth);
    await updateTemplate(template, name: name, dueDay: dueDay);
    await _repository.setDueDate(template.id, template.startMonth, null);
  }

  Future<void> updateTemplate(BillTemplate template, {required String name, required int? dueDay}) async =>
      _repository.updateTemplate(template.id, name: BillTemplate.validateName(name), dueDay: BillTemplate.validateDueDay(dueDay));

  /// Templates with history (billed before the current month, or with any paid bill) are archived; others are deleted.
  /// Paid bills of archived templates stay visible in their months.
  Future<void> removeTemplate(BillTemplate template) async {
    final current = currentMonth;
    return template.startMonth.isBefore(current) || await _repository.hasPayments(template.id)
        ? _repository.archiveTemplate(template.id, current)
        : _repository.deleteTemplate(template.id);
  }

  Future<MonthBills> monthBills(YearMonth month, List<BillTemplate> templates) async =>
      MonthBills.build(month, templates, await _repository.entries(month));

  /// Returns the stored payment instant (UTC), or null when marked unpaid.
  Future<DateTime?> setPaid(int templateId, YearMonth month, {required bool paid}) async {
    final paidAt = paid ? _now().toUtc() : null;
    await _repository.setPaidAt(templateId, month, paidAt);
    return paidAt;
  }

  Future<void> setDueDate(int templateId, YearMonth month, CalendarDate? dueDate) async {
    await _ensureUnpaid(templateId, month);
    await _repository.setDueDate(templateId, month, dueDate);
  }

  Future<void> _ensureUnpaid(int templateId, YearMonth month) async {
    if ((await _repository.entries(month))[templateId]?.paidAt != null) throw BillAlreadyPaid(templateId);
  }
}
