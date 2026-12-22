import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../fans/fans.dart' show fanGroupCount, hubPortHasFan;
import '../../../monitoring/monitoring.dart' show MetricUnit, Metrics;
import '../view_models/hardware_readings_ui_state.dart';
import 'metric_card.dart';
import '../../../../core/ui/no_reading.dart';
import 'stat_grid.dart';
import 'stat_tile.dart';

/// Fan speed of each AL V2 hub group that has turned.
class HardwareFanHubCard extends StatelessWidget {
  const HardwareFanHubCard(this.readings, {super.key});

  final HardwareReadingsUiState readings;

  @override
  Widget build(BuildContext context) {
    final v = readings;
    final strings = context.strings;
    final s = strings.monitoring;
    final groups = [
      for (var g = 0; g < fanGroupCount; g++)
        if (hubPortHasFan(v.history, g)) g,
    ];
    return MetricCard(
      title: s.alv2Fans,
      icon: Icons.air_outlined,
      footer: groups.isEmpty
          ? NoReading(s.noAlv2Reading)
          : StatGrid(
              columns: 1,
              children: [
                for (final g in groups)
                  StatTile(
                    label: strings.common.groupName(g),
                    value: v.metric(
                      Metrics.alv2Rpm(g),
                      MetricUnit.rpm,
                      strings,
                    ),
                    series: v.history.series(Metrics.alv2Rpm(g)),
                    min: 0,
                  ),
              ],
            ),
    );
  }
}
