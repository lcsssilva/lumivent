import 'metric_stats.dart';
import 'sensor_sample.dart';
import 'sensor_trend_bucket.dart';
import 'sensor_trend_point.dart';

/// A long, reduced history: minimum, average, and maximum of each metric per
/// [bucketWidth], kept for [capacity] closed buckets (one hour).
///
/// It is separate from `SensorHistory` on purpose: that one keeps every
/// reading for 5 minutes and is copied each second, so raising its capacity
/// would cost CPU, while the trend only copies its closed buckets when one
/// closes. Bucket starts are multiples of [bucketWidth] since the epoch, so
/// two folds of the same samples (the engine's and the UI's) give equal
/// trends. Only plausible values count, and a time without samples has no
/// bucket: queries return gaps, never interpolated values.
///
/// Immutable: [added] returns a new trend that shares the closed buckets.
class SensorTrend {
  const SensorTrend({this.closed = const [], this.open});

  /// The trend of [buckets] in any order: the last one stays open (it may
  /// still receive samples), the others close, and only the newest [capacity]
  /// closed ones are kept. A repeated start keeps the later bucket.
  factory SensorTrend.fromBuckets(Iterable<SensorTrendBucket> buckets) {
    final byStart = <int, SensorTrendBucket>{
      for (final b in buckets) b.start.millisecondsSinceEpoch: b,
    };
    final sorted = [
      for (final key in byStart.keys.toList()..sort()) byStart[key]!,
    ];
    if (sorted.isEmpty) return const SensorTrend();
    final open = sorted.removeLast();
    return SensorTrend(closed: List.unmodifiable(_newest(sorted)), open: open);
  }

  static const bucketWidth = Duration(seconds: 10);

  /// Closed buckets kept (one hour at [bucketWidth]).
  static const capacity = 360;

  /// Closed buckets, oldest to newest.
  final List<SensorTrendBucket> closed;

  /// The bucket that still receives samples, `null` before the first.
  final SensorTrendBucket? open;

  bool get isEmpty => open == null;

  /// Every bucket, oldest to newest.
  List<SensorTrendBucket> get buckets => [...closed, ?open];

  /// The start of the bucket that holds [at]: a multiple of [bucketWidth]
  /// since the epoch.
  static DateTime bucketStart(DateTime at) {
    final ms = at.millisecondsSinceEpoch;
    return DateTime.fromMillisecondsSinceEpoch(ms - ms % _widthMs);
  }

  static int get _widthMs => bucketWidth.inMilliseconds;

  /// This trend with [sample] folded in. A sample without plausible values, or
  /// older than the open bucket, changes nothing.
  SensorTrend added(SensorSample sample) {
    if (sample.values.isEmpty) return this;
    final start = bucketStart(sample.at);
    final current = open;
    if (current == null) {
      return SensorTrend(closed: closed, open: _bucketOf(start, sample));
    }
    final order = start.millisecondsSinceEpoch.compareTo(
      current.start.millisecondsSinceEpoch,
    );
    if (order < 0) return this;
    if (order == 0) {
      return SensorTrend(closed: closed, open: _fold(current, sample));
    }
    // The open bucket closes: the only time the closed list is copied.
    return SensorTrend(
      closed: List.unmodifiable(_newest([...closed, current])),
      open: _bucketOf(start, sample),
    );
  }

  static List<SensorTrendBucket> _newest(List<SensorTrendBucket> list) =>
      list.length > capacity ? list.sublist(list.length - capacity) : list;

  static SensorTrendBucket _bucketOf(DateTime start, SensorSample sample) =>
      SensorTrendBucket(start, {
        for (final MapEntry(:key, :value) in sample.values.entries)
          key: MetricStats.single(value),
      });

  static SensorTrendBucket _fold(SensorTrendBucket b, SensorSample sample) {
    final metrics = Map<String, MetricStats>.of(b.metrics);
    for (final MapEntry(:key, :value) in sample.values.entries) {
      metrics[key] = switch (metrics[key]) {
        final MetricStats s => s.withValue(value),
        null => MetricStats.single(value),
      };
    }
    return SensorTrendBucket(b.start, metrics);
  }

  /// The end of the newest bucket: where the last [Duration] windows end.
  DateTime? get end {
    final last = open ?? closed.lastOrNull;
    return last?.start.add(bucketWidth);
  }

  /// The buckets that overlap the [last] period before [end], oldest first.
  List<SensorTrendBucket> bucketsIn(Duration last) {
    final until = end;
    if (until == null) return const [];
    final since = until.subtract(last);
    return [
      for (final b in buckets)
        if (b.start.add(bucketWidth).isAfter(since)) b,
    ];
  }

  /// Whether [id] read above zero in any bucket of the whole trend (a fan that
  /// has turned).
  bool everPositive(String id) =>
      buckets.any((b) => (b.metrics[id]?.max ?? 0) > 0);

  /// Metrics with at least one reading in the [last] period.
  Set<String> idsIn(Duration last) => {
    for (final b in bucketsIn(last)) ...b.metrics.keys,
  };

  /// The minimum, maximum, and count-weighted average of [id] over the [last]
  /// period, `null` when it has no reading in it.
  MetricStats? statsOf(String id, Duration last) {
    MetricStats? total;
    for (final b in bucketsIn(last)) {
      final s = b.metrics[id];
      if (s != null) total = total?.merge(s) ?? s;
    }
    return total;
  }

  /// The buckets of [id] in the [last] period for a chart: one point per
  /// bucket that has it, so a gap in time stays a gap in the list.
  List<SensorTrendPoint> seriesOf(String id, Duration last) => [
    for (final b in bucketsIn(last))
      if (b.metrics[id] case final MetricStats s) SensorTrendPoint(b.start, s),
  ];

  @override
  bool operator ==(Object other) =>
      other is SensorTrend &&
      other.open == open &&
      (identical(other.closed, closed) || _sameBuckets(other.closed, closed));

  static bool _sameBuckets(
    List<SensorTrendBucket> a,
    List<SensorTrendBucket> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(open, closed.length);
}
