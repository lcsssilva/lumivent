import 'metric_plausibility.dart';
import 'metrics.dart';

/// Period at which the engine samples the sensors.
const sensorSamplePeriod = Duration(seconds: 1);

/// A sample older than this is stale: sampling stopped (three missed cycles of
/// [sensorSamplePeriod]).
const sensorStaleAfter = Duration(seconds: 3);

/// A reading of all sensors.
///
/// A metric in [values] has a plausible value. A metric in [invalid] answered
/// with an implausible value (never kept as a number). A metric in neither has
/// no reading now.
class SensorSample {
  const SensorSample(this.at, this.values, {this.invalid = const {}});

  /// Builds a sample from raw source values: implausible ones move to
  /// [invalid]. [alsoInvalid] adds metrics a backend already flagged.
  factory SensorSample.checked(
    DateTime at,
    Map<String, double> raw, {
    Iterable<String> alsoInvalid = const [],
  }) {
    final values = <String, double>{};
    final invalid = <String>{...alsoInvalid};
    for (final MapEntry(:key, :value) in raw.entries) {
      final unit = Metrics.unitOf(key);
      if (unit != null ? unit.isPlausible(value) : value.isFinite) {
        if (!invalid.contains(key)) values[key] = value;
      } else {
        invalid.add(key);
      }
    }
    return SensorSample(at, values, invalid: invalid);
  }

  final DateTime at;
  final Map<String, double> values;

  /// Metrics whose reading was implausible; they have no entry in [values].
  final Set<String> invalid;

  double? operator [](String id) => values[id];

  bool isInvalid(String id) => invalid.contains(id);
}
