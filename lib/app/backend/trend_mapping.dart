import '../../core/backend/telemetry_trend.dart';
import '../../features/monitoring/monitoring.dart';

// Where the transport trend (`core/backend`) becomes the monitoring domain
// trend, like `reading_mapping.dart` does for one sample.

/// The domain trend of [trend].
///
/// A bucket start is moved to its aligned interval (so a backend with another
/// clock still lands in the buckets the UI folds into), and statistics that
/// are implausible for their metric's unit are dropped, as an implausible
/// reading is for a sample. A bucket left without metrics is dropped. The
/// newest bucket stays open.
SensorTrend sensorTrendFrom(TelemetryTrend trend) {
  final buckets = <SensorTrendBucket>[];
  for (final bucket in trend.buckets) {
    final metrics = <String, MetricStats>{};
    for (final s in bucket.metrics) {
      final unit = Metrics.unitOf(s.id);
      final plausible = unit != null
          ? unit.isPlausible(s.min) && unit.isPlausible(s.max)
          : true;
      if (plausible) {
        metrics[s.id] = MetricStats(
          min: s.min,
          max: s.max,
          sum: s.sum,
          count: s.count,
        );
      }
    }
    if (metrics.isEmpty) continue;
    buckets.add(
      SensorTrendBucket(SensorTrend.bucketStart(bucket.start), metrics),
    );
  }
  return SensorTrend.fromBuckets(buckets);
}
