import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../monitoring/monitoring.dart'
    show GpuFanState, MetricUnit, Metrics, formatGiB, gpuFanState;
import '../view_models/hardware_readings_ui_state.dart';
import 'metric_card.dart';
import 'stat_tile.dart';

/// GPU sensors: junction temperature with its history, fan, edge and memory
/// temperatures, usage, clock, power, and VRAM.
class HardwareGpuCard extends StatelessWidget {
  const HardwareGpuCard(this.readings, {super.key});

  final HardwareReadingsUiState readings;

  @override
  Widget build(BuildContext context) {
    final v = readings;
    final strings = context.strings;
    final s = strings.monitoring;
    final used = v.now(Metrics.gpuVramUsed),
        total = v.now(Metrics.gpuVramTotal);
    final fan = gpuFanState(
      rpm: v.now(Metrics.gpuFan),
      junction: v.now(Metrics.gpuJunction),
    );
    // The fan controller follows the junction (hotspot), not the edge
    // (`docs/hardware.md`), so the junction is the headline.
    return MetricCard(
      title: s.gpu,
      icon: Icons.videogame_asset_outlined,
      headline: v.temp(Metrics.gpuJunction, strings),
      caption: s.junction,
      series: v.history.series(Metrics.gpuJunction),
      seriesLabel: v.tempLabel,
      color: context.colors.ok,
      stats: [
        StatTile(
          label: s.fan,
          value: switch (fan) {
            GpuFanState.zeroFan => s.fanStoppedZeroFan,
            GpuFanState.stoppedHot => s.fanStoppedHot,
            _ => v.metric(Metrics.gpuFan, MetricUnit.rpm, strings),
          },
          series: v.history.series(Metrics.gpuFan),
          min: 0,
          color: fan == GpuFanState.stoppedHot
              ? context.colors.danger
              : context.colors.ok,
        ),
        StatTile(label: s.edge, value: v.temp(Metrics.gpuEdge, strings)),
        StatTile(label: s.memoryLabel, value: v.temp(Metrics.gpuMem, strings)),
        StatTile(
          label: s.usage,
          value: v.metric(Metrics.gpuUsage, MetricUnit.percent, strings),
          series: v.history.series(Metrics.gpuUsage),
          min: 0,
          max: 100,
          color: context.colors.ok,
        ),
        StatTile(
          label: s.clock,
          value: v.metric(Metrics.gpuClock, MetricUnit.megahertz, strings),
        ),
        StatTile(
          label: s.power,
          value: v.metric(Metrics.gpuPower, MetricUnit.watts, strings),
          series: v.history.series(Metrics.gpuPower),
          min: 0,
          color: context.colors.ok,
        ),
        if (used != null && total != null)
          StatTile(
            label: s.vram,
            value:
                '${strings.decimal(used / (1 << 30), 1)} / '
                '${formatGiB(total, strings)}',
          ),
      ],
    );
  }
}
