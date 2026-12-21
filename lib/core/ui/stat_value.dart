import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// A labelled live value: a muted label, the value in tabular figures (so a
/// reading changing from `9` to `100` does not reflow), an optional detail
/// line, and an optional [footer] such as a sparkline or a progress bar.
class StatValue extends StatelessWidget {
  const StatValue({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.color,
    this.footer,
    this.alignment = CrossAxisAlignment.start,
  });

  final String label;
  final String value;

  /// A secondary line below the value.
  final String? detail;

  /// Color of [value]; the text color when `null`.
  final Color? color;

  /// A widget below the value and detail, separated by half a unit.
  final Widget? footer;

  /// Horizontal alignment of the lines: [CrossAxisAlignment.start] or `end`.
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.colors.muted;
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: WeSizes.tight),
        Text(
          value,
          style: text.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (detail != null)
          Text(detail!, style: text.labelSmall?.copyWith(color: muted)),
        if (footer != null) ...[
          const SizedBox(height: WeSizes.unit / 2),
          footer!,
        ],
      ],
    );
  }
}
