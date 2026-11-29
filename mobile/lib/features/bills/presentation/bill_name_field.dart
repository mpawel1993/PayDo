import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/testing/test_id.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/bill_template.dart';

bool isValidBillName(String name) => name.trim().isNotEmpty;

class BillNameField extends StatelessWidget {
  const BillNameField({super.key, required this.controller, required this.id, this.onSubmitted});

  final TextEditingController controller;
  final String id;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    style: const TextStyle(fontSize: AppFontSize.base, color: AppColors.text),
    decoration: InputDecoration(hintText: AppLocalizations.of(context).billTemplateNameHint),
    inputFormatters: [LengthLimitingTextInputFormatter(BillTemplate.maxNameLength)],
    textInputAction: TextInputAction.done,
    onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
  ).testId(id);
}
