import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/focus_ring.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../domain/rgb.dart';
import 'color_picker.dart';
import '../rgb_color.dart';

/// Color swatch that opens the color picker dialog.
class ColorSwatchButton extends StatelessWidget {
  const ColorSwatchButton({
    super.key,
    required this.color,
    required this.onChanged,
    this.size = 28,
  });
  final Rgb color;
  final ValueChanged<Rgb> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      label: context.strings.lighting.chooseColor,
      child: Tooltip(
        message: color.toHex(),
        child: FocusRing(
          radius: BorderRadius.circular(8),
          builder: (focusNode) => InkWell(
            focusNode: focusNode,
            borderRadius: BorderRadius.circular(8),
            onTap: () => showColorPickerDialog(context, color, onChanged),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: toColor(color),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.colors.border),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
