import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/reading_mapping.dart';
import 'package:lumivent/core/backend/sensor_reading.dart';
import 'package:lumivent/core/backend/telemetry_snapshot.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  group('units', () {
    test('every transport unit round-trips through the domain unit', () {
      for (final unit in ReadingUnit.values) {
        expect(readingUnitOf(metricUnitOf(unit)), unit);
      }
    });

    test('every domain unit round-trips through the transport unit', () {
      for (final unit in MetricUnit.values) {
        expect(metricUnitOf(readingUnitOf(unit)), unit);
      }
    });

    test('both enums list the same units by name', () {
      expect(
        ReadingUnit.values.map((u) => u.name),
        MetricUnit.values.map((u) => u.name),
      );
    });
  });

  group('sensorSampleFrom', () {
    final at = DateTime(2026, 12, 10, 12);

    SensorReading reading(
      String id,
      double? value, [
      ReadingAvailability availability = ReadingAvailability.available,
    ]) => SensorReading(
      id: id,
      unit: readingUnitOf(Metrics.unitOf(id)!),
      readAt: at,
      value: value,
      availability: availability,
    );

    SensorSample map(List<SensorReading> readings) => sensorSampleFrom(
      TelemetrySnapshot(sequence: 1, capturedAt: at, readings: readings),
    );

    test('available readings become values at the capture time', () {
      final sample = map([reading(Metrics.cpuTctl, 55)]);
      expect(sample.at, at);
      expect(sample[Metrics.cpuTctl], 55);
      expect(sample.invalid, isEmpty);
    });

    test('an invalid reading is invalid, never a number', () {
      final sample = map([
        reading(Metrics.cpuTctl, 255, ReadingAvailability.invalid),
      ]);
      expect(sample[Metrics.cpuTctl], isNull);
      expect(sample.isInvalid(Metrics.cpuTctl), isTrue);
    });

    test('an available but implausible value is invalid too', () {
      final sample = map([reading(Metrics.cpuUsage, 140)]);
      expect(sample[Metrics.cpuUsage], isNull);
      expect(sample.isInvalid(Metrics.cpuUsage), isTrue);
    });

    test('unavailable and stale readings have neither value nor flag', () {
      final sample = map([
        reading(Metrics.gpuEdge, null, ReadingAvailability.unavailable),
        reading(Metrics.gpuFan, 900, ReadingAvailability.stale),
      ]);
      expect(sample.values, isEmpty);
      expect(sample.invalid, isEmpty);
    });
  });
}
