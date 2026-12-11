import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';

/// A small labelled value of a dashboard card.
class DashboardStat extends StatelessWidget {
  const DashboardStat({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.color,
  });

  final String label;
  final String value;

  /// A secondary line below the value.
  final String? detail;

  /// Color of [value]; the text color when `null`.
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: context.colors.muted, fontSize: 12),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      if (detail != null)
        Text(
          detail!,
          style: TextStyle(color: context.colors.muted, fontSize: 11.5),
        ),
    ],
  );
}
