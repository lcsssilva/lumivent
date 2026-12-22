/// Minimum, maximum, and average of one metric over an interval, kept as
/// [min], [max], [sum], and [count] so intervals merge exactly.
class MetricStats {
  const MetricStats({
    required this.min,
    required this.max,
    required this.sum,
    required this.count,
  });

  /// The statistics of a single reading.
  const MetricStats.single(double value)
    : min = value,
      max = value,
      sum = value,
      count = 1;

  final double min;
  final double max;
  final double sum;

  /// Number of readings counted, at least one.
  final int count;

  double get average => sum / count;

  /// These statistics with one more reading.
  MetricStats withValue(double value) => MetricStats(
    min: value < min ? value : min,
    max: value > max ? value : max,
    sum: sum + value,
    count: count + 1,
  );

  /// The statistics of both intervals together (count-weighted average).
  MetricStats merge(MetricStats other) => MetricStats(
    min: other.min < min ? other.min : min,
    max: other.max > max ? other.max : max,
    sum: sum + other.sum,
    count: count + other.count,
  );

  @override
  bool operator ==(Object other) =>
      other is MetricStats &&
      other.min == min &&
      other.max == max &&
      other.sum == sum &&
      other.count == count;

  @override
  int get hashCode => Object.hash(min, max, sum, count);

  @override
  String toString() =>
      'MetricStats(min: $min, max: $max, avg: $average, n: $count)';
}
