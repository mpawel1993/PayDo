import '../../../core/time/year_month.dart';
import '../domain/bill_category.dart';
import '../domain/bill_template.dart';

final class BillTemplateRow {
  const BillTemplateRow({
    required this.id,
    required this.name,
    required this.category,
    required this.startMonth,
    required this.endMonth,
    this.dueDay,
    this.isOneOff = false,
    required this.createdAt,
  });

  factory BillTemplateRow.fromRow(Map<String, Object?> row) => BillTemplateRow(
    id: row['id'] as int?,
    name: row['name']! as String,
    category: row['category']! as String,
    startMonth: row['start_month']! as int,
    endMonth: row['end_month'] as int?,
    dueDay: row['due_day'] as int?,
    isOneOff: row['one_off'] == 1,
    createdAt: row['created_at']! as int,
  );

  factory BillTemplateRow.fromDomain(BillTemplate template, {required DateTime createdAt}) => BillTemplateRow(
    id: template.id,
    name: template.name,
    category: template.category.name,
    startMonth: template.startMonth.key,
    endMonth: template.endMonth?.key,
    dueDay: template.dueDay,
    isOneOff: template.isOneOff,
    createdAt: createdAt.millisecondsSinceEpoch,
  );

  final int? id;
  final String name;
  final String category;
  final int startMonth;
  final int? endMonth;
  final int? dueDay;
  final bool isOneOff;
  final int createdAt;

  Map<String, Object?> toRow() => {
    'id': ?id,
    'name': name,
    'category': category,
    'start_month': startMonth,
    'end_month': endMonth,
    'due_day': dueDay,
    'one_off': isOneOff ? 1 : 0,
    'created_at': createdAt,
  };

  BillTemplate toDomain() => BillTemplate(
    id: id!,
    name: name,
    category: BillCategory.fromName(category) ?? (throw StateError('Unknown bill category "$category"')),
    startMonth: YearMonth.fromKey(startMonth),
    endMonth: endMonth == null ? null : YearMonth.fromKey(endMonth!),
    dueDay: dueDay,
    isOneOff: isOneOff,
  );
}
