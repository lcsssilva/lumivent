import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// Tells the user why an area is empty and what to do about it: an icon, a
/// title, and a body.
///
/// The default layout is a compact row for a card or a list; [centered] fills
/// a whole page that has nothing to show.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.centered = false,
  });

  final IconData icon;
  final String title;
  final String body;

  /// A centered column for an empty page instead of the compact row.
  final bool centered;

  /// Width of the body text in the centered layout.
  static const _centeredBodyWidth = 430.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.colors.muted;
    if (centered) {
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: muted),
          const SizedBox(height: WeSizes.unit * 1.5),
          Text(title, style: text.titleMedium),
          const SizedBox(height: WeSizes.unit / 2),
          SizedBox(
            width: _centeredBodyWidth,
            child: Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      );
      // Centered when it fits; scrolls instead of overflowing when the page
      // leaves less height than the content (small window, large text).
      return LayoutBuilder(
        builder: (context, constraints) {
          if (!constraints.hasBoundedHeight) return Center(child: column);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: constraints.maxHeight,
              ),
              child: Center(child: column),
            ),
          );
        },
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit * 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: muted),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                const SizedBox(height: WeSizes.unit / 2),
                Text(body, style: text.bodyMedium?.copyWith(color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
