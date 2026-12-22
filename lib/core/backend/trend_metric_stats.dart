/// Minimum, maximum, and sum of one metric's available readings in a
/// [TelemetryTrendBucket]; the average is [sum] divided by [count].
///
/// The unit is the one the metric id already implies, as for a live reading.
class TrendMetricStats {
  const TrendMetricStats({
    required this.id,
    required this.min,
    required this.max,
    required this.sum,
    required this.count,
  });

  /// Stable metric identifier (`cpu.tctl`, `gpu.edge`, `alv2.g1`).
  final String id;
  final double min;
  final double max;
  final double sum;

  /// Readings counted, at least one.
  final int count;
}
