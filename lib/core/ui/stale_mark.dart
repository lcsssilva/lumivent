import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// Says that readings are old: sampling stopped. The values stay fully
/// readable and carry this mark instead of being faded.
///
/// The icon alone marks a card or a value, with [label] as its tooltip and
/// semantics; [showLabel] writes it out for a whole page.
class StaleMark extends StatelessWidget {
  const StaleMark(this.label, {super.key, this.showLabel = false});

  final String label;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = Icon(
      Icons.history,
      size: WeSizes.iconSmall,
      color: colors.warn,
      semanticLabel: showLabel ? null : label,
    );
    if (!showLabel) return Tooltip(message: label, child: icon);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
      child: Row(
        children: [
          icon,
          const SizedBox(width: WeSizes.unit),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
