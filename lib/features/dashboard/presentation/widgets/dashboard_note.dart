import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_dot.dart';
import '../../../../core/ui/we_sizes.dart';

/// Short muted message of a card that has nothing to show yet: loading, empty,
/// or no reading.
class DashboardNote extends StatelessWidget {
  const DashboardNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
    child: Row(
      children: [
        StatusDot(context.colors.muted, size: 6),
        const SizedBox(width: WeSizes.unit),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.colors.muted),
          ),
        ),
      ],
    ),
  );
}
