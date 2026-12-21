import 'trend_metric_stats.dart';

/// The statistics of every metric over one interval that begins at [start].
class TelemetryTrendBucket {
  const TelemetryTrendBucket({required this.start, required this.metrics});

  final DateTime start;
  final List<TrendMetricStats> metrics;
}
