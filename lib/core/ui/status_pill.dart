import 'package:material_ui/material_ui.dart';

import 'status_dot.dart';
import 'we_sizes.dart';

/// Rounded badge with a colored dot and text.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.background,
  });

  /// Strength of the tint of [color] behind the label.
  static const tintAlpha = .12;

  /// Strength of the window color behind a pill drawn over an image.
  static const overImageAlpha = .92;

  final String label;
  final Color color;

  /// Backdrop for pills drawn over an image; defaults to a tint of [color].
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: WeSizes.unit,
      vertical: WeSizes.unit / 2,
    ),
    decoration: BoxDecoration(
      color: background ?? color.withValues(alpha: tintAlpha),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StatusDot(color, size: 6),
        const SizedBox(width: WeSizes.unit / 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: color),
        ),
      ],
    ),
  );
}
