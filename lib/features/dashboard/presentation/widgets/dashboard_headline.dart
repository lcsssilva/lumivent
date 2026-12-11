import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// The large primary value of a card with a muted caption beside it.
class DashboardHeadline extends StatelessWidget {
  const DashboardHeadline({
    super.key,
    required this.value,
    required this.color,
    this.caption,
  });

  final String value;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 1.1,
          color: color,
        ),
      ),
      if (caption != null) ...[
        const SizedBox(width: WeSizes.unit),
        Flexible(
          child: Text(
            caption!,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.colors.muted, fontSize: 12.5),
          ),
        ),
      ],
    ],
  );
}
