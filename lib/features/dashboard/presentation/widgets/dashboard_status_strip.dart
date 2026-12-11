import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../dashboard_tone_color.dart';
import '../view_models/dashboard_status_ui_state.dart';

/// Overview strip: whether the sensors are live and the state of the devices.
class DashboardStatusStrip extends StatelessWidget {
  const DashboardStatusStrip({super.key, required this.status});

  final DashboardStatusUiState status;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final d = strings.dashboard;
    return Wrap(
      spacing: WeSizes.unit * 1.5,
      runSpacing: WeSizes.unit,
      children: [
        StatusPill(
          label: '${d.sensors}: ${status.sensorsText(strings)}',
          color: toneColor(status.sensorsTone, context.colors),
        ),
        StatusPill(
          label: '${d.devices}: ${status.devicesText(strings)}',
          color: toneColor(status.devicesTone, context.colors),
        ),
      ],
    );
  }
}
