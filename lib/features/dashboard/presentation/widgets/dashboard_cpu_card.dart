import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../../core/ui/sparkline.dart';
import '../../../../core/ui/we_sizes.dart';
import '../view_models/dashboard_cpu_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_headline.dart';
import 'dashboard_note.dart';
import '../../../../core/ui/stat_value.dart';

/// CPU summary: Tctl temperature and history, usage, and average clock.
class DashboardCpuCard extends StatelessWidget {
  const DashboardCpuCard({super.key, required this.cpu, required this.onOpen});

  final DashboardCpuUiState cpu;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final color = cpu.tone.color(context.colors, ok: context.colors.accent);
    return DashboardCard(
      title: 'CPU',
      icon: Icons.memory_outlined,
      dimmed: cpu.stale,
      onOpen: onOpen,
      child: cpu.loading
          ? DashboardNote(strings.dashboard.waitingFirstReading)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardHeadline(
                  value: cpu.tempText(strings),
                  caption: 'Tctl',
                  color: color,
                ),
                const SizedBox(height: WeSizes.unit * 1.5),
                Sparkline(values: cpu.tempSeries, height: 40, color: color),
                const SizedBox(height: WeSizes.unit * 1.5),
                Row(
                  children: [
                    Expanded(
                      child: StatValue(
                        label: strings.monitoring.usage,
                        value: cpu.usageText(strings),
                      ),
                    ),
                    Expanded(
                      child: StatValue(
                        label: strings.monitoring.averageClock,
                        value: cpu.clockText(strings),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
