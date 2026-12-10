import '../../core/backend/sensor_reading.dart';
import '../../core/backend/telemetry_snapshot.dart';
import '../../features/monitoring/monitoring.dart';

// The only place where the transport contract (`core/backend`) and the
// monitoring domain meet. `core/` cannot import features and a feature's
// `domain/` imports only its own domain, so the unit enum exists on both sides
// and these exhaustive switches keep them aligned: a unit added to one enum
// fails to compile here until the other side handles it.

/// Domain unit of a transport [unit].
MetricUnit metricUnitOf(ReadingUnit unit) => switch (unit) {
  ReadingUnit.celsius => MetricUnit.celsius,
  ReadingUnit.percent => MetricUnit.percent,
  ReadingUnit.megahertz => MetricUnit.megahertz,
  ReadingUnit.rpm => MetricUnit.rpm,
  ReadingUnit.watts => MetricUnit.watts,
  ReadingUnit.bytes => MetricUnit.bytes,
};

/// Transport unit of a domain [unit].
ReadingUnit readingUnitOf(MetricUnit unit) => switch (unit) {
  MetricUnit.celsius => ReadingUnit.celsius,
  MetricUnit.percent => ReadingUnit.percent,
  MetricUnit.megahertz => ReadingUnit.megahertz,
  MetricUnit.rpm => ReadingUnit.rpm,
  MetricUnit.watts => ReadingUnit.watts,
  MetricUnit.bytes => ReadingUnit.bytes,
};

/// The monitoring sample for one [snapshot].
///
/// - `available` readings become values (and still go through the domain
///   plausibility check, so an out-of-range value is invalid);
/// - `invalid` readings become invalid metrics, never numbers;
/// - `unavailable` and `stale` readings have no entry: a stale value is old,
///   so it must not drive the UI or the fans as if it were current.
SensorSample sensorSampleFrom(TelemetrySnapshot snapshot) =>
    SensorSample.checked(
      snapshot.capturedAt,
      snapshot.availableValues,
      alsoInvalid: [
        for (final r in snapshot.readings)
          if (r.availability == ReadingAvailability.invalid) r.id,
      ],
    );
