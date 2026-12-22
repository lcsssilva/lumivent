import 'metric_stats.dart';

/// The statistics of every metric over one aligned interval starting at
/// [start]. A metric absent from [metrics] had no plausible reading in it.
class SensorTrendBucket {
  const SensorTrendBucket(this.start, this.metrics);

  final DateTime start;
  final Map<String, MetricStats> metrics;

  @override
  bool operator ==(Object other) =>
      other is SensorTrendBucket &&
      other.start.millisecondsSinceEpoch == start.millisecondsSinceEpoch &&
      other.metrics.length == metrics.length &&
      metrics.entries.every((e) => other.metrics[e.key] == e.value);

  @override
  int get hashCode => Object.hash(start.millisecondsSinceEpoch, metrics.length);
}
