import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../view_models/dashboard_lighting_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_note.dart';
import '../../../../core/ui/stat_value.dart';

/// RGB summary: the active effect and how many lighting outputs work.
class DashboardLightingCard extends StatelessWidget {
  const DashboardLightingCard({
    super.key,
    required this.lighting,
    required this.onOpen,
  });

  final DashboardLightingUiState lighting;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    return DashboardCard(
      title: strings.dashboard.lighting,
      icon: Icons.auto_awesome_outlined,
      onOpen: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lighting.argbOff) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill(
                label: strings.lighting.argbOff,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: WeSizes.unit),
          ],
          Wrap(
            spacing: WeSizes.unit * 4,
            runSpacing: WeSizes.unit * 1.5,
            children: [
              StatValue(
                label: strings.dashboard.effect,
                value: lighting.effectText(strings),
                detail: strings.dashboard.brightnessValue(
                  lighting.brightnessPercent,
                ),
              ),
              if (lighting.hasStatus && !lighting.empty)
                StatValue(
                  label: strings.dashboard.outputs,
                  value: strings.dashboard.outputsAvailable(
                    lighting.available,
                    lighting.total,
                  ),
                  color: lighting.tone.color(colors, ok: colors.text),
                ),
            ],
          ),
          if (lighting.waiting)
            DashboardNote(strings.dashboard.waitingOutputStatus)
          else if (lighting.empty)
            DashboardNote(strings.dashboard.noLightingOutputs),
        ],
      ),
    );
  }
}
