import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// A boxed message about the fans (hub state, safe speed) in a state color.
class FanNotice extends StatelessWidget {
  const FanNotice({
    super.key,
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(WeSizes.unit * 1.5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .1),
      border: Border.all(color: color.withValues(alpha: .4)),
      borderRadius: BorderRadius.circular(WeSizes.radius),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: WeSizes.iconLarge),
        const SizedBox(width: WeSizes.unit * 1.5),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.text),
          ),
        ),
      ],
    ),
  );
}
