import '../../../hardware/hardware.dart' show HardwareComponentId;
import '../../../monitoring/monitoring.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../history_metrics.dart';
import 'history_group_ui_state.dart';
import 'history_metric_ui_state.dart';
import 'history_range.dart';

/// What the History screen shows: the trend over [range], grouped by
/// component.
class HistoryUiState {
  HistoryUiState({
    required this.trend,
    required this.range,
    required this.temperatureUnit,
    this.latest,
    this.stale = false,
  });

  /// `null` until the engine answers.
  final SensorTrend? trend;
  final HistoryRange range;
  final TemperatureUnit temperatureUnit;

  /// The latest live sample, for the "now" column.
  final SensorSample? latest;

  /// Sampling stopped: the figures are the last ones, not current.
  final bool stale;

  /// The trend has not arrived yet.
  bool get loading => trend == null;

  /// The trend arrived with nothing in the range.
  bool get isEmpty {
    final trend = this.trend;
    return trend != null && trend.bucketsIn(range.duration).isEmpty;
  }

  /// Components with at least one metric read in the range, in the order of
  /// the Hardware screen.
  late final List<HistoryGroupUiState> groups = _groups();

  HistoryUiState withRange(HistoryRange range) => HistoryUiState(
    trend: trend,
    range: range,
    temperatureUnit: temperatureUnit,
    latest: latest,
    stale: stale,
  );

  List<HistoryGroupUiState> _groups() {
    final trend = this.trend;
    final end = trend?.end;
    if (trend == null || end == null) return const [];
    final last = range.duration;
    final seen = trend.idsIn(last);
    return [
      for (final component in HardwareComponentId.values)
        if (_metrics(trend, component, seen, end) case final metrics
            when metrics.isNotEmpty)
          HistoryGroupUiState(component: component, metrics: metrics),
    ];
  }

  List<HistoryMetricUiState> _metrics(
    SensorTrend trend,
    HardwareComponentId component,
    Set<String> seen,
    DateTime end,
  ) {
    final last = range.duration;
    return [
      for (final id in historyMetricIds(component, seen, trend))
        if (Metrics.unitOf(id) case final MetricUnit unit)
          if (trend.statsOf(id, last) case final MetricStats stats)
            HistoryMetricUiState(
              id: id,
              unit: unit,
              stats: stats,
              points: trend.seriesOf(id, last),
              windowStart: end.subtract(last),
              windowEnd: end,
              temperatureUnit: temperatureUnit,
              current: latest?[id],
              currentInvalid: latest?.isInvalid(id) ?? false,
            ),
    ];
  }
}
