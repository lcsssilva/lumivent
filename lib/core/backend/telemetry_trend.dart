import 'telemetry_trend_bucket.dart';

/// A reduced history: one bucket per interval, oldest to newest. Intervals
/// without readings have no bucket.
class TelemetryTrend {
  const TelemetryTrend({required this.buckets});

  final List<TelemetryTrendBucket> buckets;
}
