import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../domain/fan_group.dart';

/// Lists sources with the current value beside each name. CPU/GPU come first,
/// followed by the motherboard; unavailable board sources are hidden unless
/// selected. A source without a reading (or with an invalid one) is flagged
/// in the warning color, and the values are dimmed when they are old.
class FanSourcePicker extends StatelessWidget {
  const FanSourcePicker({
    super.key,
    required this.selected,
    required this.options,
    required this.onChanged,
    this.stale = false,
  });

  final FanTempSource selected;
  final List<({FanTempSource source, String label, String value, bool warn})>
  options;

  /// `null` disables the picker (the hub is unusable).
  final ValueChanged<FanTempSource>? onChanged;

  /// Sampling stopped: the temperatures are dimmed.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      radius: BorderRadius.circular(WeSizes.radius),
      builder: (focusNode) => DropdownButton<FanTempSource>(
        focusNode: focusNode,
        value: selected,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(WeSizes.radius),
        items: [
          for (final o in options)
            DropdownMenuItem(
              value: o.source,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(o.label),
                  const SizedBox(width: WeSizes.unit * 1.5),
                  Opacity(
                    opacity: stale && !o.warn ? .5 : 1,
                    child: Text(
                      o.value,
                      key: ValueKey('source-value-${o.source.name}'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: o.warn
                            ? context.colors.warn
                            : context.colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        onChanged: onChanged == null
            ? null
            : (s) {
                if (s != null) onChanged!(s);
              },
      ),
    );
  }
}
