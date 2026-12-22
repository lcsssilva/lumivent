import 'sensor_sample.dart';

/// Immutable circular history: [added] returns a new history with at most
/// [capacity] readings (5 minutes at 1 second by default). Which metrics ever
/// read above zero ([everPositive]) is remembered beyond those readings.
class SensorHistory {
  const SensorHistory({
    this.capacity = defaultCapacity,
    this.samples = const [],
  }) : _dropped = const {};

  const SensorHistory._(this.capacity, this.samples, this._dropped);

  /// The last [capacity] readings from [samples] (oldest to newest).
  factory SensorHistory.from(
    List<SensorSample> samples, {
    int capacity = defaultCapacity,
  }) => SensorHistory._limited(capacity, samples, const {});

  /// Keeps the last [capacity] of [samples]; what the others read above zero
  /// joins [dropped].
  factory SensorHistory._limited(
    int capacity,
    List<SensorSample> samples,
    Set<String> dropped,
  ) {
    final cut = samples.length > capacity ? samples.length - capacity : 0;
    return SensorHistory._(
      capacity,
      List.unmodifiable(samples.sublist(cut)),
      _withPositive(dropped, samples.take(cut)),
    );
  }

  /// [ids] plus the metrics that read above zero in [samples]; the same set
  /// when there is nothing new.
  static Set<String> _withPositive(
    Set<String> ids,
    Iterable<SensorSample> samples,
  ) {
    final found = {
      for (final sample in samples)
        for (final MapEntry(:key, :value) in sample.values.entries)
          if (value > 0 && !ids.contains(key)) key,
    };
    return found.isEmpty ? ids : Set.unmodifiable({...ids, ...found});
  }

  static const defaultCapacity = 300;

  final int capacity;

  /// Oldest to newest.
  final List<SensorSample> samples;

  /// Metrics that read above zero in readings no longer in [samples].
  final Set<String> _dropped;

  SensorSample? get latest => samples.lastOrNull;

  SensorHistory added(SensorSample sample) =>
      SensorHistory._limited(capacity, [...samples, sample], _dropped);

  /// This history with its readings replaced by [samples] (the engine's
  /// replay), without forgetting what already read above zero.
  SensorHistory replayed(List<SensorSample> samples) => SensorHistory._limited(
    capacity,
    samples,
    _withPositive(_dropped, this.samples),
  );

  /// Values for [id] in order, with `null` where there was no reading.
  List<double?> series(String id) => [for (final s in samples) s[id]];

  /// Has the metric ever been read in history (even if implausibly)?
  bool seen(String id) =>
      samples.any((s) => s.values.containsKey(id) || s.invalid.contains(id));

  /// Has [id] read above zero at any time (fan connected)?
  bool everPositive(String id) =>
      _dropped.contains(id) || samples.any((s) => (s[id] ?? 0) > 0);
}
