import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  // 2026-01-01 00:00:00 UTC is a multiple of 10 s since the epoch.
  final base = DateTime.utc(2026).millisecondsSinceEpoch;
  SensorSample at(
    int seconds,
    Map<String, double> values, {
    Set<String>? bad,
  }) => SensorSample(
    DateTime.fromMillisecondsSinceEpoch(base + seconds * 1000),
    values,
    invalid: bad ?? const {},
  );

  SensorTrend fold(Iterable<SensorSample> samples) =>
      samples.fold(const SensorTrend(), (t, s) => t.added(s));

  test('buckets start at multiples of the width since the epoch', () {
    final trend = fold([
      at(13, {Metrics.cpuTctl: 50}),
    ]);
    expect(
      trend.open!.start.millisecondsSinceEpoch,
      base + 10 * 1000,
      reason: '13 s belongs to the bucket that starts at 10 s',
    );
    expect(trend.closed, isEmpty);
  });

  test('min, average, max, and count per metric in a bucket', () {
    final trend = fold([
      at(10, {Metrics.cpuTctl: 40}),
      at(11, {Metrics.cpuTctl: 60}),
      at(12, {Metrics.cpuTctl: 50, Metrics.cpuUsage: 10}),
    ]);
    final tctl = trend.open!.metrics[Metrics.cpuTctl]!;
    expect((tctl.min, tctl.max, tctl.average, tctl.count), (40, 60, 50, 3));
    expect(trend.open!.metrics[Metrics.cpuUsage]!.count, 1);
  });

  test('a new interval closes the open bucket', () {
    final trend = fold([
      at(10, {Metrics.cpuTctl: 40}),
      at(19, {Metrics.cpuTctl: 42}),
      at(20, {Metrics.cpuTctl: 70}),
    ]);
    expect(trend.closed, hasLength(1));
    expect(trend.closed.single.metrics[Metrics.cpuTctl]!.max, 42);
    expect(trend.open!.metrics[Metrics.cpuTctl]!.max, 70);
    expect(trend.buckets, hasLength(2));
  });

  test('updating the open bucket shares the closed list', () {
    final closed = fold([
      at(10, {Metrics.cpuTctl: 40}),
      at(20, {Metrics.cpuTctl: 41}),
    ]);
    final next = closed.added(at(21, {Metrics.cpuTctl: 43}));
    expect(identical(next.closed, closed.closed), isTrue);
    expect(next.open!.metrics[Metrics.cpuTctl]!.count, 2);
    expect(
      closed.open!.metrics[Metrics.cpuTctl]!.count,
      1,
      reason: 'the previous trend is not mutated',
    );
  });

  test('invalid and absent readings do not count', () {
    final trend = fold([
      at(10, {Metrics.cpuTctl: 40}, bad: {Metrics.gpuEdge}),
      at(11, {Metrics.cpuUsage: 5}),
    ]);
    expect(trend.open!.metrics.keys, {Metrics.cpuTctl, Metrics.cpuUsage});
    expect(trend.open!.metrics[Metrics.cpuTctl]!.count, 1);
    expect(trend.added(at(12, const {})), same(trend));
  });

  test('keeps the newest 360 closed buckets', () {
    final trend = fold([
      for (var i = 0; i < 400; i++) at(i * 10, {Metrics.cpuTctl: i.toDouble()}),
    ]);
    expect(trend.closed, hasLength(SensorTrend.capacity));
    expect(trend.closed.first.metrics[Metrics.cpuTctl]!.min, 39);
    expect(trend.closed.last.metrics[Metrics.cpuTctl]!.min, 398);
    expect(trend.open!.metrics[Metrics.cpuTctl]!.min, 399);
  });

  test('a sample older than the open bucket is ignored', () {
    final trend = fold([
      at(30, {Metrics.cpuTctl: 40}),
    ]);
    expect(trend.added(at(5, {Metrics.cpuTctl: 99})), same(trend));
    // Same interval, earlier second: it still belongs to the open bucket.
    expect(
      trend
          .added(at(31, {Metrics.cpuTctl: 41}))
          .open!
          .metrics
          .values
          .single
          .count,
      2,
    );
  });

  test('a gap produces no buckets and is not interpolated', () {
    final trend = fold([
      at(0, {Metrics.cpuTctl: 40}),
      at(120, {Metrics.cpuTctl: 60}),
    ]);
    expect(trend.buckets, hasLength(2));
    final series = trend.seriesOf(Metrics.cpuTctl, const Duration(minutes: 5));
    expect(
      series[1].start.difference(series[0].start),
      const Duration(minutes: 2),
    );
  });

  test('two folds of the same samples are equal', () {
    final samples = [
      for (var i = 0; i < 95; i++)
        at(i, {Metrics.cpuTctl: 40.0 + i % 7, Metrics.cpuUsage: i.toDouble()}),
    ];
    final a = fold(samples);
    // The second fold starts from a replay of the first one's early part.
    final b = samples
        .skip(60)
        .fold(
          SensorTrend.fromBuckets(fold(samples.take(60)).buckets),
          (t, s) => t.added(s),
        );
    expect(b, a);
    expect(b.hashCode, a.hashCode);
    expect(a.added(at(96, {Metrics.cpuTctl: 1})), isNot(a));
  });

  group('queries', () {
    // Ten buckets of 10 s with Tctl 0..9 (one reading each), the last one open.
    final trend = fold([
      for (var i = 0; i < 10; i++)
        at(i * 10, {
          Metrics.cpuTctl: i.toDouble(),
          if (i == 0) Metrics.cpuUsage: 1,
        }),
    ]);

    test(
      'stats of the last period: min of mins, max of maxes, weighted mean',
      () {
        final all = trend.statsOf(Metrics.cpuTctl, const Duration(minutes: 5))!;
        expect((all.min, all.max, all.count, all.average), (0, 9, 10, 4.5));
        final last30 = trend.statsOf(
          Metrics.cpuTctl,
          const Duration(seconds: 30),
        )!;
        expect((last30.min, last30.max, last30.average), (7, 9, 8));
      },
    );

    test('a metric without readings in the period has no stats', () {
      expect(
        trend.statsOf(Metrics.cpuUsage, const Duration(seconds: 30)),
        isNull,
      );
      expect(
        trend.statsOf(Metrics.gpuEdge, const Duration(minutes: 5)),
        isNull,
      );
      expect(trend.idsIn(const Duration(seconds: 30)), {Metrics.cpuTctl});
      expect(trend.idsIn(const Duration(minutes: 5)), {
        Metrics.cpuTctl,
        Metrics.cpuUsage,
      });
    });

    test('count-weighted average over unequal buckets', () {
      final t = fold([
        at(0, {Metrics.cpuTctl: 10}),
        at(1, {Metrics.cpuTctl: 10}),
        at(2, {Metrics.cpuTctl: 10}),
        at(10, {Metrics.cpuTctl: 50}),
      ]);
      expect(
        t.statsOf(Metrics.cpuTctl, const Duration(minutes: 1))!.average,
        20,
      );
    });

    test('an empty trend answers with nothing', () {
      const t = SensorTrend();
      expect(t.isEmpty, isTrue);
      expect(t.end, isNull);
      expect(t.bucketsIn(const Duration(hours: 1)), isEmpty);
      expect(t.statsOf(Metrics.cpuTctl, const Duration(hours: 1)), isNull);
    });
  });

  test('everPositive looks at the whole trend, not a range', () {
    final t = fold([
      at(0, {'alv2.g1': 900, 'alv2.g2': 0}),
      at(10, {'alv2.g1': 0, 'alv2.g2': 0}),
    ]);
    expect(t.everPositive('alv2.g1'), isTrue);
    expect(t.everPositive('alv2.g2'), isFalse);
    expect(t.everPositive('alv2.g3'), isFalse);
    expect(const SensorTrend().everPositive('alv2.g1'), isFalse);
  });

  test('fromBuckets orders, keeps the last open, and trims', () {
    final buckets = [
      for (var i = 0; i < 380; i++)
        SensorTrendBucket(
          DateTime.fromMillisecondsSinceEpoch(base + i * 10000),
          {Metrics.cpuTctl: MetricStats.single(i.toDouble())},
        ),
    ];
    final trend = SensorTrend.fromBuckets(buckets.reversed);
    expect(trend.closed, hasLength(SensorTrend.capacity));
    expect(trend.open, buckets.last);
    expect(trend.closed.last, buckets[378]);
    expect(SensorTrend.fromBuckets(const []).isEmpty, isTrue);
  });
}
