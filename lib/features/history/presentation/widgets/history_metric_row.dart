import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/we_sizes.dart';
import '../history_labels.dart';
import '../view_models/history_metric_ui_state.dart';
import '../view_models/history_range.dart';
import 'history_band_chart.dart';
import '../../../../core/ui/stat_value.dart';

/// One metric: its name, the latest value with the minimum, average, and
/// maximum of the [range], and the chart of the range.
class HistoryMetricRow extends StatelessWidget {
  const HistoryMetricRow({
    super.key,
    required this.metric,
    required this.range,
  });

  final HistoryMetricUiState metric;
  final HistoryRange range;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final s = strings.history;
    final name = metricLabel(strings, metric.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              StatValue(
                label: s.current,
                value: metric.currentText(strings),
                alignment: CrossAxisAlignment.end,
              ),
              const SizedBox(width: WeSizes.unit * 2.5),
              StatValue(
                label: s.minimum,
                value: metric.minText(strings),
                alignment: CrossAxisAlignment.end,
              ),
              const SizedBox(width: WeSizes.unit * 2.5),
              StatValue(
                label: s.average,
                value: metric.averageText(strings),
                alignment: CrossAxisAlignment.end,
              ),
              const SizedBox(width: WeSizes.unit * 2.5),
              StatValue(
                label: s.maximum,
                value: metric.maxText(strings),
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: WeSizes.unit),
          HistoryBandChart(
            points: metric.points,
            windowStart: metric.windowStart,
            windowEnd: metric.windowEnd,
            description: s.chartDescription(name, rangeLabel(strings, range)),
          ),
        ],
      ),
    );
  }
}
