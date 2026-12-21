import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../devices/devices.dart' show DeviceStatusUi;
import '../hardware_labels.dart';
import '../view_models/hardware_component_ui_state.dart';

/// The availability of a component's sensors and, when it has one, of its
/// device. They are separate pills: a failed RGB device does not make the
/// sensors unavailable, and the reverse.
class HardwareStatusPills extends StatelessWidget {
  const HardwareStatusPills(this.component, {super.key});

  final HardwareComponentUiState component;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final s = strings.hardware;
    final c = component;
    final status = c.deviceStatus;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        StatusPill(
          label: '${s.sensors}: ${sensorStatusLabel(strings, c.sensors)}',
          color: sensorStatusColor(colors, c.sensors),
        ),
        if (c.hasDeviceSlot)
          StatusPill(
            label:
                '${s.device}: '
                '${status != null
                    ? status.label(strings, lost: c.deviceLost)
                    : c.devicesKnown
                    ? s.deviceNotDetected
                    : s.deviceDetecting}',
            color: status?.color(colors, lost: c.deviceLost) ?? colors.muted,
          ),
      ],
    );
  }
}
