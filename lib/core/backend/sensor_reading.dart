/// Unit of a [SensorReading]. The value is always stored in this unit; the
/// presentation converts it for display.
enum ReadingUnit { celsius, percent, megahertz, rpm, watts, bytes }

/// Whether [SensorReading.value] is a real measurement.
///
/// An unavailable reading has no value; it is never converted to zero.
enum ReadingAvailability {
  /// The value was read in this cycle.
  available,

  /// The sensor exists but has no reading (no permission, bus error, driver
  /// without support).
  unavailable,

  /// The last value is older than the expected period.
  stale,

  /// The device answered with a value outside the valid range.
  invalid,
}

/// One reading from one sensor, with its origin and meaning.
class SensorReading {
  const SensorReading({
    required this.id,
    required this.unit,
    required this.readAt,
    this.value,
    this.availability = ReadingAvailability.available,
    this.source,
  });

  /// Stable metric identifier (`cpu.tctl`, `gpu.edge`, `alv2.g1`).
  final String id;
  final ReadingUnit unit;

  /// When the backend read the value.
  final DateTime readAt;

  /// Measurement, only when [isAvailable].
  final double? value;
  final ReadingAvailability availability;

  /// Where the value came from (hwmon node, driver, helper). Technical data,
  /// not translated.
  final String? source;

  bool get isAvailable =>
      availability == ReadingAvailability.available && value != null;

  /// A reading without a measurement; [value] stays `null`.
  factory SensorReading.unavailable({
    required String id,
    required ReadingUnit unit,
    required DateTime readAt,
    ReadingAvailability availability = ReadingAvailability.unavailable,
    String? source,
  }) => SensorReading(
    id: id,
    unit: unit,
    readAt: readAt,
    availability: availability,
    source: source,
  );
}
