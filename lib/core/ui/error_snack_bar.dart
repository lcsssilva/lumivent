import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'status_tone.dart';
import 'we_sizes.dart';

/// The snackbar of a failure: filled with the danger color, with the content
/// color of filled controls (at least 4.5:1 in both palettes) and the error
/// icon, so it does not depend on color alone.
SnackBar errorSnackBar(BuildContext context, String message) {
  final colors = context.colors;
  return SnackBar(
    backgroundColor: colors.danger,
    duration: const Duration(seconds: 6),
    content: Row(
      children: [
        Icon(
          StatusTone.danger.icon,
          size: WeSizes.iconMedium,
          color: colors.onAccent,
        ),
        const SizedBox(width: WeSizes.unit),
        Expanded(
          child: Text(message, style: TextStyle(color: colors.onAccent)),
        ),
      ],
    ),
  );
}
