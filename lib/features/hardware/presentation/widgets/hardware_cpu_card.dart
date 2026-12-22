import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../monitoring/monitoring.dart' show MetricUnit, Metrics;
import '../view_models/hardware_readings_ui_state.dart';
import 'metric_card.dart';
import 'stat_tile.dart';

/// CPU sensors: Tctl with its history, CCD temperature, clock, and usage.
class HardwareCpuCard extends StatelessWidget {
  const HardwareCpuCard(this.readings, {super.key});

  final HardwareReadingsUiState readings;

  @override
  Widget build(BuildContext context) {
    final v = readings;
    final strings = context.strings;
    final s = strings.monitoring;
    return MetricCard(
      title: 'CPU',
      icon: Icons.memory_outlined,
      headline: v.temp(Metrics.cpuTctl, strings),
      caption: 'Tctl',
      series: v.history.series(Metrics.cpuTctl),
      seriesLabel: v.tempLabel,
      color: context.colors.accent,
      stats: [
        StatTile(label: 'CCD 1', value: v.temp(Metrics.cpuTccd1, strings)),
        StatTile(
          label: s.averageClock,
          value: v.metric(Metrics.cpuClock, MetricUnit.megahertz, strings),
        ),
        StatTile(
          label: s.usage,
          value: v.metric(Metrics.cpuUsage, MetricUnit.percent, strings),
          series: v.history.series(Metrics.cpuUsage),
          min: 0,
          max: 100,
        ),
      ],
    );
  }
}
