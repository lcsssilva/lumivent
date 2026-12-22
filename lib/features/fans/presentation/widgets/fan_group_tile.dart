import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/stale_mark.dart';
import '../../../../core/ui/focus_ring.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../domain/fan_group_config.dart';

class FanGroupTile extends StatelessWidget {
  const FanGroupTile({
    super.key,
    required this.config,
    required this.rpm,
    required this.hasFan,
    required this.selected,
    required this.label,
    required this.onTap,
    this.invalid = false,
    this.failsafe = false,
    this.stale = false,
  });

  final FanGroupConfig config;
  final double? rpm;
  final bool hasFan;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  /// The RPM reading was implausible: named as invalid, not shown as a number.
  final bool invalid;

  /// The group runs at the safe speed because its temperature source stopped.
  final bool failsafe;

  /// Sampling stopped: the RPM is old.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final shape = BorderRadius.circular(WeSizes.radius);
    return Material(
      color: selected
          ? context.colors.accent.withValues(alpha: .12)
          : context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: BorderSide(
          color: selected ? context.colors.accent : context.colors.border,
        ),
      ),
      child: FocusRing(
        radius: shape,
        color: selected ? context.colors.text : null,
        builder: (focusNode) => InkWell(
          focusNode: focusNode,
          key: ValueKey('group-${config.group}'),
          borderRadius: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(WeSizes.unit * 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        // Muted without a fan, which the line below says.
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: hasFan || selected
                              ? null
                              : context.colors.muted,
                        ),
                      ),
                    ),
                    if (failsafe) ...[
                      Tooltip(
                        message: strings.fans.noTemperatureSafeSpeed,
                        child: Icon(
                          StatusTone.warn.icon,
                          key: ValueKey('group-failsafe-${config.group}'),
                          size: WeSizes.iconSmall,
                          color: StatusTone.warn.color(context.colors),
                        ),
                      ),
                      const SizedBox(width: WeSizes.unit / 2),
                    ],
                    Text(
                      '${config.size.diameterMm} mm',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.colors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: WeSizes.unit / 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        invalid
                            ? strings.monitoring.invalidReading
                            : hasFan
                            ? '${strings.grouped((rpm ?? 0).round())} RPM'
                            : strings.fans.noFan,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: invalid
                              ? context.colors.warn
                              : hasFan
                              ? context.colors.text
                              : context.colors.muted,
                        ),
                      ),
                    ),
                    if (stale && hasFan) ...[
                      const SizedBox(width: WeSizes.unit),
                      StaleMark(strings.monitoring.staleReadings),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
