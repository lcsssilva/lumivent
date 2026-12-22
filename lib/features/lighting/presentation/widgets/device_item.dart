import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/status_dot.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../application/status/light_output_state.dart';
import '../../application/status/light_output_status.dart';
import '../../domain/light_device.dart';
import '../../domain/config/device_light_config.dart';
import '../../domain/config/lighting_config.dart';
import '../device_output_labels.dart';
import '../lighting_labels.dart';
import '../view_models/device_output_phase.dart';
import 'panel_dropdown.dart';
import '../../../../core/ui/we_sizes.dart';

/// One lighting device in the horizontal device strip.
class DeviceItem extends StatelessWidget {
  const DeviceItem({
    super.key,
    required this.id,
    required this.deviceConfig,
    required this.status,
    required this.phase,
    required this.turnedOff,
    required this.auto,
    required this.fanGroupNames,
    required this.selected,
    required this.onTap,
    required this.onEdit,
  });

  final LightDeviceId id;
  final DeviceLightConfig deviceConfig;

  /// Output status from the engine, `null` until it reports one.
  final LightOutputStatus? status;

  /// What the screen says about the output (see [DeviceOutputPhase]).
  final DeviceOutputPhase phase;

  /// The configuration turns the device off (not a failure).
  final bool turnedOff;

  /// The engine hands this canvas device to the firmware for the effect.
  final bool auto;
  final List<String> fanGroupNames;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<LightingConfigEdit> onEdit;

  @override
  Widget build(BuildContext context) {
    final status = this.status;
    final supported = id.isSupported;
    final strings = context.strings;
    final l = strings.lighting;

    final dot = outputPhaseColor(context.colors, phase);
    final tip = switch (phase) {
      DeviceOutputPhase.waiting => l.waitingStatus,
      DeviceOutputPhase.unsupported when status == null => l.unsupported,
      DeviceOutputPhase.unsupported ||
      DeviceOutputPhase.unavailable => _outputDetail(strings, status!),
      DeviceOutputPhase.pending ||
      DeviceOutputPhase.sent => outputPhaseHint(strings, phase)!,
    };

    return Opacity(
      opacity: supported ? 1 : .5,
      child: Container(
        key: ValueKey('device-${id.name}'),
        decoration: BoxDecoration(
          color: selected ? context.colors.accent.withValues(alpha: .12) : null,
          border: Border.all(
            color: selected ? context.colors.accent : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: FocusRing(
          radius: BorderRadius.circular(10),
          color: selected ? context.colors.text : null,
          builder: (focusNode) => InkWell(
            focusNode: focusNode,
            borderRadius: BorderRadius.circular(10),
            onTap: supported ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                WeSizes.unit,
                0,
                WeSizes.unit / 2,
                WeSizes.unit,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Tooltip(
                        message: tip,
                        child: Padding(
                          padding: const EdgeInsets.all(WeSizes.unit / 2),
                          child: StatusDot(
                            dot,
                            key: ValueKey('status-${id.name}'),
                          ),
                        ),
                      ),
                      const SizedBox(width: WeSizes.unit / 2),
                      Expanded(
                        child: Text(
                          deviceLabel(strings, id, fanGroupNames),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (supported)
                        Transform.scale(
                          scale: .8,
                          child: Switch(
                            key: ValueKey('device-switch-${id.name}'),
                            // The default tap target would add a gap above.
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            value: deviceConfig.enabled,
                            onChanged: (v) => onEdit(
                              (c) => c.withDevice(
                                id,
                                deviceConfig.copyWith(enabled: v),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!supported)
                    Padding(
                      padding: const EdgeInsets.only(left: WeSizes.unit * 3),
                      child: Text(
                        l.unsupported,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: context.colors.muted),
                      ),
                    )
                  else ...[
                    if (outputPhaseLabel(strings, phase) case final label?)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: WeSizes.unit * 3,
                          bottom: WeSizes.tight,
                        ),
                        child: _phaseLine(
                          context,
                          key: ValueKey('phase-${id.name}'),
                          // The dot already carries the issue text of an
                          // unavailable device.
                          tooltip: phase == DeviceOutputPhase.unavailable
                              ? null
                              : tip,
                          icon: outputPhaseIcon(phase),
                          label: label,
                          color: dot,
                        ),
                      ),
                    if (turnedOff)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: WeSizes.unit * 3,
                          bottom: WeSizes.tight,
                        ),
                        child: _phaseLine(
                          context,
                          key: ValueKey('off-${id.name}'),
                          tooltip: l.turnedOffByConfigHint,
                          icon: Icons.power_settings_new,
                          label: l.turnedOffByConfig,
                          color: context.colors.muted,
                        ),
                      ),
                    if (auto)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: WeSizes.unit * 3,
                          bottom: WeSizes.tight,
                        ),
                        child: Text(
                          l.autoHardware,
                          key: const Key('auto-badge'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.colors.muted),
                        ),
                      ),
                    const SizedBox(height: WeSizes.tight),
                    // Full-width dropdown: the strip is narrow, so the mode must
                    // have the whole item width instead of sharing a row.
                    PanelDropdown<LightMode>(
                      key: ValueKey('device-mode-${id.name}'),
                      value: deviceConfig.mode,
                      items: [
                        for (final m in LightMode.values)
                          if (id.accepts(m)) m,
                      ],
                      labelOf: (m) => modeLabel(strings, m),
                      onChanged: (m) {
                        onEdit(
                          (c) =>
                              c.withDevice(id, deviceConfig.copyWith(mode: m)),
                        );
                        onTap();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon and short text of a status line; the tooltip explains it.
Widget _phaseLine(
  BuildContext context, {
  required Key key,
  required String? tooltip,
  required IconData icon,
  required String label,
  required Color color,
}) {
  final line = Row(
    key: key,
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: WeSizes.unit / 2),
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ),
    ],
  );
  return tooltip == null ? line : Tooltip(message: tooltip, child: line);
}

String _outputDetail(AppStrings strings, LightOutputStatus status) {
  final issue = status.issue;
  if (issue == null) {
    return status.state == LightOutputState.unsupported
        ? strings.lighting.unsupported
        : strings.lighting.unavailable;
  }
  return outputIssueLabel(strings, issue, status.args);
}
