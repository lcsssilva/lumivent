import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../dashboard_tone_color.dart';
import '../view_models/dashboard_cooling_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_cooling_group_row.dart';
import 'dashboard_note.dart';
import 'dashboard_stat.dart';

/// Cooling summary: hub fan groups, the AIO pump, and the GPU fan.
class DashboardCoolingCard extends StatelessWidget {
  const DashboardCoolingCard({
    super.key,
    required this.cooling,
    required this.onOpen,
  });

  final DashboardCoolingUiState cooling;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    return DashboardCard(
      title: strings.dashboard.cooling,
      icon: Icons.toys_outlined,
      dimmed: cooling.stale,
      onOpen: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cooling.hubOk == false) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill(
                label: strings.fans.hubUnavailable,
                color: colors.danger,
              ),
            ),
            const SizedBox(height: WeSizes.unit),
          ],
          if (cooling.empty)
            DashboardNote(strings.dashboard.noFanGroups)
          else
            for (final group in cooling.groups)
              DashboardCoolingGroupRow(group: group, unit: cooling.unit),
          const SizedBox(height: WeSizes.unit * 1.5),
          Wrap(
            spacing: WeSizes.unit * 4,
            runSpacing: WeSizes.unit * 1.5,
            children: [
              DashboardStat(
                label: strings.dashboard.pump,
                value: cooling.pumpText(strings),
                color: toneColor(cooling.pumpTone, colors, normal: colors.text),
              ),
              DashboardStat(
                label: strings.dashboard.gpuFan,
                value: cooling.gpuFanText(strings),
                color: toneColor(
                  cooling.gpuFanTone,
                  colors,
                  normal: colors.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
