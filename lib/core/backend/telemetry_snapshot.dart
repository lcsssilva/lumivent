import 'sensor_reading.dart';

/// Readings from one sampling cycle.
///
/// The sequence number grows by one per cycle, so a consumer can detect a
/// dropped or reordered snapshot; [capturedAt] is the cycle time and each
/// reading keeps its own [SensorReading.readAt].
class TelemetrySnapshot {
  const TelemetrySnapshot({
    required this.sequence,
    required this.capturedAt,
    required this.readings,
  });

  final int sequence;
  final DateTime capturedAt;
  final List<SensorReading> readings;

  SensorReading? reading(String id) =>
      readings.where((r) => r.id == id).firstOrNull;

  /// Available values by id; unavailable readings are omitted (never zero).
  Map<String, double> get availableValues => {
    for (final r in readings)
      if (r.isAvailable) r.id: r.value!,
  };
}
