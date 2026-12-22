import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../application/status/light_output_status.dart';
import '../device_output_labels.dart';
import '../lighting_labels.dart';
import '../view_models/device_output_phase.dart';
import '../../../../core/ui/we_sizes.dart';

/// What the engine says about the selected device: unavailable with its
/// reason, applying, or sent (accepted by the system, not confirmed by the
/// device), plus a note when the configuration turns the device off.
class DeviceOutputNote extends StatelessWidget {
  const DeviceOutputNote({
    super.key,
    required this.phase,
    required this.status,
    required this.turnedOff,
  });

  final DeviceOutputPhase phase;

  /// Output status from the engine, `null` until it reports one.
  final LightOutputStatus? status;

  /// The configuration turns the device off (not a failure).
  final bool turnedOff;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final l = strings.lighting;
    final colors = context.colors;
    final color = outputPhaseColor(colors, phase);
    final issue = status?.issue;
    final label = switch (phase) {
      DeviceOutputPhase.waiting => l.waitingStatus,
      DeviceOutputPhase.unsupported => l.unsupported,
      _ => outputPhaseLabel(strings, phase)!,
    };
    final detail = switch (phase) {
      DeviceOutputPhase.unavailable when issue != null => outputIssueLabel(
        strings,
        issue,
        status!.args,
      ),
      _ => outputPhaseHint(strings, phase),
    };
    return Container(
      key: const ValueKey('device-output-note'),
      padding: const EdgeInsets.all(WeSizes.unit),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        border: Border.all(color: color.withValues(alpha: .35)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                outputPhaseIcon(phase),
                size: WeSizes.iconSmall,
                color: color,
              ),
              const SizedBox(width: WeSizes.unit / 2),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (detail != null)
            Padding(
              padding: const EdgeInsets.only(top: WeSizes.unit / 2),
              child: Text(
                detail,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.muted),
              ),
            ),
          if (turnedOff)
            Padding(
              padding: const EdgeInsets.only(top: WeSizes.unit / 2),
              child: Row(
                key: const ValueKey('device-off-note'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.power_settings_new, size: 14, color: colors.muted),
                  const SizedBox(width: WeSizes.unit / 2),
                  Expanded(
                    child: Text(
                      l.turnedOffByConfigHint,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.muted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
