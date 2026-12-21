import 'package:material_ui/material_ui.dart';

import 'status_dot.dart';
import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// Subtle text shown when an area has no reading.
class NoReading extends StatelessWidget {
  const NoReading(this.text, {super.key});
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
