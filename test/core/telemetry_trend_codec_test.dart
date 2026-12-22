import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/backend/codecs/backend_contract_codec.dart';
import 'package:lumivent/core/backend/telemetry_trend.dart';
import 'package:lumivent/core/backend/telemetry_trend_bucket.dart';
import 'package:lumivent/core/backend/trend_metric_stats.dart';

void main() {
  Map<String, Object?> stats({
    Object? id = 'cpu.tctl',
    Object? min = 40,
    Object? max = 60,
    Object? sum = 150,
    Object? count = 3,
  }) => {'id': id, 'min': min, 'max': max, 'sum': sum, 'count': count};

  Map<String, Object?> bucket({
    Object? start = '2026-01-01T00:00:10.000Z',
    Object? metrics,
  }) => {
    'start': start,
    'metrics': metrics ?? [stats()],
  };

  group('trend metric stats', () {
    test('round-trips', () {
      const original = TrendMetricStats(
        id: 'gpu.edge',
        min: 30.5,
        max: 71,
        sum: 140.5,
        count: 3,
      );
      final decoded = decodeTrendMetricStats(encodeTrendMetricStats(original))!;
      expect(decoded.id, 'gpu.edge');
      expect(
        (decoded.min, decoded.max, decoded.sum, decoded.count),
        (30.5, 71, 140.5, 3),
      );
    });

    test('rejects what it cannot trust instead of guessing', () {
      for (final bad in [
        stats(id: ''),
        stats(id: 7),
        stats(min: double.nan),
        stats(max: double.infinity),
        stats(sum: 'x'),
        stats(min: 70, max: 60),
        stats(count: 0),
        stats(count: 2.5),
        stats(count: -1),
        stats(sum: 1000),
        stats(sum: 1),
        'not a map',
        null,
      ]) {
        expect(decodeTrendMetricStats(bad), isNull, reason: '$bad');
      }
    });

    test('accepts an average on the edge of the range', () {
      expect(decodeTrendMetricStats(stats(sum: 120)), isNotNull);
      expect(decodeTrendMetricStats(stats(sum: 180)), isNotNull);
    });
  });

  group('trend', () {
    test('round-trips buckets in order', () {
      final trend = TelemetryTrend(
        buckets: [
          TelemetryTrendBucket(
            start: DateTime.utc(2026, 1, 1, 0, 0, 10),
            metrics: const [
              TrendMetricStats(id: 'a', min: 1, max: 2, sum: 3, count: 2),
            ],
          ),
          TelemetryTrendBucket(
            start: DateTime.utc(2026, 1, 1, 0, 0, 30),
            metrics: const [
              TrendMetricStats(id: 'b', min: 5, max: 5, sum: 5, count: 1),
            ],
          ),
        ],
      );
      final decoded = decodeTelemetryTrend(encodeTelemetryTrend(trend))!;
      expect(decoded.buckets.map((b) => b.start), [
        DateTime.utc(2026, 1, 1, 0, 0, 10),
        DateTime.utc(2026, 1, 1, 0, 0, 30),
      ]);
      expect(decoded.buckets[1].metrics.single.id, 'b');
    });

    test('drops a bucket without a start or without valid metrics', () {
      final decoded = decodeTelemetryTrend({
        'buckets': [
          bucket(),
          bucket(start: 'yesterday'),
          bucket(start: null),
          bucket(metrics: [stats(count: 0)]),
          bucket(metrics: const []),
          bucket(metrics: 'x'),
          'not a bucket',
        ],
      })!;
      expect(decoded.buckets, hasLength(1));
    });

    test('keeps the valid metrics of a bucket with a bad one', () {
      final decoded = decodeTelemetryTrend({
        'buckets': [
          bucket(
            metrics: [
              stats(),
              stats(id: 'bad', min: double.nan),
            ],
          ),
        ],
      })!;
      expect(decoded.buckets.single.metrics.map((m) => m.id), ['cpu.tctl']);
    });

    test('rejects a payload that is not a trend', () {
      expect(decodeTelemetryTrend(null), isNull);
      expect(decodeTelemetryTrend({'buckets': 'x'}), isNull);
      expect(decodeTelemetryTrend({}), isNull);
      expect(decodeTelemetryTrend({'buckets': []})!.buckets, isEmpty);
    });
  });
}
