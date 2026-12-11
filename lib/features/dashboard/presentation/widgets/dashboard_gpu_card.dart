import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/sparkline.dart';
import '../../../../core/ui/we_sizes.dart';
import '../dashboard_tone_color.dart';
import '../view_models/dashboard_gpu_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_headline.dart';
import 'dashboard_note.dart';
import 'dashboard_stat.dart';

/// GPU summary: junction temperature and history, usage, power, and VRAM.
class DashboardGpuCard extends StatelessWidget {
  const DashboardGpuCard({super.key, required this.gpu, required this.onOpen});

  final DashboardGpuUiState gpu;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final s = strings.monitoring;
    final color = toneColor(
      gpu.tone,
      context.colors,
      normal: context.colors.accent,
    );
    return DashboardCard(
      title: s.gpu,
      icon: Icons.videogame_asset_outlined,
      dimmed: gpu.stale,
      onOpen: onOpen,
      child: gpu.loading
          ? DashboardNote(strings.dashboard.waitingFirstReading)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardHeadline(
                  value: gpu.junctionText(strings),
                  caption: s.junction,
                  color: color,
                ),
                const SizedBox(height: WeSizes.unit * 1.5),
                Sparkline(values: gpu.junctionSeries, height: 40, color: color),
                const SizedBox(height: WeSizes.unit * 1.5),
                Wrap(
                  spacing: WeSizes.unit * 3,
                  runSpacing: WeSizes.unit * 1.5,
                  children: [
                    DashboardStat(
                      label: s.usage,
                      value: gpu.usageText(strings),
                    ),
                    DashboardStat(
                      label: s.power,
                      value: gpu.powerText(strings),
                    ),
                    DashboardStat(label: s.vram, value: gpu.vramText(strings)),
                  ],
                ),
              ],
            ),
    );
  }
}
