import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../dashboard_tone_color.dart';
import '../view_models/dashboard_memory_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_headline.dart';
import 'dashboard_note.dart';
import 'dashboard_stat.dart';

/// Memory summary: RAM in use and, when reported, the modules' temperature.
class DashboardMemoryCard extends StatelessWidget {
  const DashboardMemoryCard({
    super.key,
    required this.memory,
    required this.onOpen,
  });

  final DashboardMemoryUiState memory;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final percent = memory.percent;
    final color = toneColor(
      memory.tone,
      context.colors,
      normal: context.colors.accent,
    );
    return DashboardCard(
      title: strings.monitoring.memory,
      icon: Icons.storage_outlined,
      dimmed: memory.stale,
      onOpen: onOpen,
      child: memory.loading
          ? DashboardNote(strings.dashboard.waitingFirstReading)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardHeadline(
                  value: memory.usedText(strings),
                  caption: memory.ofTotalText(strings),
                  color: color,
                ),
                if (percent != null) ...[
                  const SizedBox(height: WeSizes.unit * 1.5),
                  LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 6,
                    color: color,
                    backgroundColor: context.colors.surface2,
                  ),
                ],
                if (memory.hasDimmTemps) ...[
                  const SizedBox(height: WeSizes.unit * 1.5),
                  DashboardStat(
                    label: strings.monitoring.temperature,
                    value: memory.dimmTempText(strings),
                  ),
                ],
              ],
            ),
    );
  }
}
