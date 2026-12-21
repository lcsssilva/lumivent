import 'metric_stats.dart';

/// One metric in one bucket, for a chart: [start] is where the bucket begins.
class SensorTrendPoint {
  const SensorTrendPoint(this.start, this.stats);

  final DateTime start;
  final MetricStats stats;
}
