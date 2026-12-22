import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// Global "ARGB" switch: off means all LEDs are off.
class ArgbToggle extends StatelessWidget {
  const ArgbToggle({super.key, required this.off, required this.onChanged});

  /// Whether all ARGB is off.
  final bool off;

  /// Turns all ARGB off (`true`) or back on (`false`).
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.strings.lighting;
    void set(bool v) => onChanged(v);
    return Tooltip(
      message: off ? l.turnOnAllArgb : l.turnOffAllArgb,
      child: FocusRing(
        radius: BorderRadius.circular(999),
        builder: (focusNode) => InkWell(
          focusNode: focusNode,
          borderRadius: BorderRadius.circular(999),
          onTap: () => set(!off),
          child: Container(
            padding: const EdgeInsets.only(
              left: WeSizes.unit * 1.5,
              right: WeSizes.unit / 2,
            ),
            height: 36,
            decoration: BoxDecoration(
              color: context.colors.surface,
              border: Border.all(color: context.colors.border),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  off ? Icons.lightbulb_outline : Icons.lightbulb,
                  size: WeSizes.iconSmall,
                  color: off
                      ? context.colors.muted
                      : context.colors.accentHover,
                ),
                const SizedBox(width: WeSizes.unit),
                Text(
                  off ? l.argbOff : l.argb,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: off ? context.colors.muted : context.colors.text,
                  ),
                ),
                const SizedBox(width: WeSizes.unit / 2),
                Transform.scale(
                  scale: .8,
                  child: Switch(value: !off, onChanged: (on) => set(!on)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
