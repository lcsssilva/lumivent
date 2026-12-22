import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../monitoring/monitoring.dart' show Metrics, dash, formatGiB;
import '../view_models/hardware_readings_ui_state.dart';
import 'metric_card.dart';
import 'stat_tile.dart';

/// Memory: used and total with the usage history, and the temperature of each
/// module that has a sensor.
class HardwareMemoryCard extends StatelessWidget {
  const HardwareMemoryCard(this.readings, {super.key});

  final HardwareReadingsUiState readings;

  @override
  Widget build(BuildContext context) {
    final v = readings;
    final strings = context.strings;
    final s = strings.monitoring;
    final used = v.now(Metrics.memUsed), total = v.now(Metrics.memTotal);
    final percent = [
      for (final sample in v.history.samples)
        if (sample[Metrics.memUsed] case final u?
            when (sample[Metrics.memTotal] ?? 0) > 0)
          u / sample[Metrics.memTotal]! * 100
        else
          null,
    ];
    return MetricCard(
      title: s.memory,
      icon: Icons.storage_outlined,
      headline: used == null
          ? (v.isInvalid(Metrics.memUsed) ? s.invalidReading : dash)
          : formatGiB(used, strings),
      caption: total == null || used == null
          ? null
          : s.memoryOf(formatGiB(total, strings), (used / total * 100).round()),
      series: percent,
      seriesMin: 0,
      seriesMax: 100,
      seriesLabel: (p) => '${p.round()} %',
      color: context.colors.warn,
      statColumns: 2,
      stats: [
        for (var slot = 1; slot <= 2; slot++)
          StatTile(
            label: s.memoryStick(slot),
            value: v.temp(Metrics.dimmTemp(slot), strings),
            series: v.history.seen(Metrics.dimmTemp(slot))
                ? v.history.series(Metrics.dimmTemp(slot))
                : null,
            color: context.colors.warn,
          ),
      ],
    );
  }
}
