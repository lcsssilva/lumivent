import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/trend_mapping.dart';
import 'package:lumivent/core/backend/telemetry_trend.dart';
import 'package:lumivent/core/backend/telemetry_trend_bucket.dart';
import 'package:lumivent/core/backend/trend_metric_stats.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  final base = DateTime.utc(2026).millisecondsSinceEpoch;
  DateTime at(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(base + seconds * 1000, isUtc: true);

  TrendMetricStats stats(String id, double min, double max, int count) =>
      TrendMetricStats(
        id: id,
        min: min,
        max: max,
        sum: (min + max) / 2 * count,
        count: count,
      );

  test('buckets become domain buckets, the newest one open', () {
    final trend = sensorTrendFrom(
      TelemetryTrend(
        buckets: [
          TelemetryTrendBucket(
            start: at(0),
            metrics: [stats(Metrics.cpuTctl, 40, 60, 4)],
          ),
          TelemetryTrendBucket(
            start: at(10),
            metrics: [stats(Metrics.cpuTctl, 50, 70, 2)],
          ),
        ],
      ),
    );
    expect(trend.closed, hasLength(1));
    final s = trend.statsOf(Metrics.cpuTctl, const Duration(minutes: 1))!;
    expect((s.min, s.max, s.count), (40, 70, 6));
    expect(s.average, closeTo(320 / 6, 1e-9));
    expect(
      trend.open!.start.isUtc,
      isFalse,
      reason: 'equal to the buckets the UI folds locally',
    );
  });

  test('a start is moved to its aligned interval', () {
    final trend = sensorTrendFrom(
      TelemetryTrend(
        buckets: [
          TelemetryTrendBucket(
            start: at(13),
            metrics: [stats(Metrics.cpuTctl, 40, 60, 1)],
          ),
        ],
      ),
    );
    expect(trend.open!.start.millisecondsSinceEpoch, base + 10000);
  });

  test('implausible statistics are dropped, like an implausible reading', () {
    final trend = sensorTrendFrom(
      TelemetryTrend(
        buckets: [
          TelemetryTrendBucket(
            start: at(0),
            metrics: [
              stats(Metrics.cpuTctl, 40, 400, 2),
              stats(Metrics.cpuUsage, 10, 20, 2),
            ],
          ),
          TelemetryTrendBucket(
            start: at(10),
            metrics: [stats(Metrics.cpuTctl, -300, 40, 2)],
          ),
        ],
      ),
    );
    expect(trend.buckets, hasLength(1));
    expect(trend.open!.metrics.keys, [Metrics.cpuUsage]);
  });

  test('an empty transport trend is an empty domain trend', () {
    expect(sensorTrendFrom(const TelemetryTrend(buckets: [])).isEmpty, isTrue);
  });
}
