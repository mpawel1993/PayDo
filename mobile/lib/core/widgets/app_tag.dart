import 'package:flutter/widgets.dart';

import '../testing/test_id.dart';
import '../theme/app_colors.dart';

/// PrimeReact `<Tag>`: small rounded label tinted with [color].
class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.id, required this.label, this.color});

  final String id;
  final String label;

  /// Primary when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.colors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(AppRadius.field)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: AppFontSize.xs, fontWeight: FontWeight.w500),
      ),
    ).testId(id);
  }
}
