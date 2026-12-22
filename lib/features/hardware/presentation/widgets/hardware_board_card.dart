import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../monitoring/monitoring.dart' show BoardSensorLayout, MetricUnit;
import '../view_models/hardware_readings_ui_state.dart';
import 'hardware_subtitle.dart';
import 'metric_card.dart';
import '../../../../core/ui/no_reading.dart';
import 'stat_grid.dart';
import 'stat_tile.dart';

/// Motherboard sensors: the temperatures and fan headers (the AIO pump is on
/// CPU_FAN) that were actually seen, in [columns] columns.
class HardwareBoardCard extends StatelessWidget {
  const HardwareBoardCard(this.readings, {super.key, this.columns = 3});

  final HardwareReadingsUiState readings;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final v = readings;
    final strings = context.strings;
    final s = strings.monitoring;
    final temps = BoardSensorLayout.knownTemps
        .where((d) => v.history.seen(d.id))
        .toList();
    final fans = BoardSensorLayout.knownFans
        .where((d) => v.history.everPositive(d.id))
        .toList();
    return MetricCard(
      title: s.motherboard,
      icon: Icons.developer_board_outlined,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HardwareSubtitle(s.temperatures),
          if (temps.isEmpty)
            NoReading(
              v.waiting
                  ? strings.dashboard.waitingFirstReading
                  : s.noBoardSensors,
            )
          else
            StatGrid(
              columns: columns,
              children: [
                for (final d in temps)
                  StatTile(
                    label: s.metricLabel(d.id, d.label),
                    value: v.temp(d.id, strings),
                    series: v.history.series(d.id),
                    color: context.colors.accentHover,
                  ),
              ],
            ),
          const SizedBox(height: WeSizes.unit * 2),
          HardwareSubtitle(s.fansAndPump),
          if (fans.isEmpty)
            NoReading(
              v.waiting
                  ? strings.dashboard.waitingFirstReading
                  : s.noFanConnectors,
            )
          else
            StatGrid(
              columns: columns,
              children: [
                for (final d in fans)
                  StatTile(
                    label: s.metricLabel(d.id, d.label),
                    value: v.metric(d.id, MetricUnit.rpm, strings),
                    series: v.history.series(d.id),
                    min: 0,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
