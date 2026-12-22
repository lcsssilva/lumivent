import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/backend/codecs/backend_contract_codec.dart';
import 'package:lumivent/core/backend/command_result.dart';
import 'package:lumivent/core/backend/device_descriptor.dart';
import 'package:lumivent/core/backend/sensor_reading.dart';
import 'package:lumivent/core/backend/telemetry_snapshot.dart';

void main() {
  final at = DateTime.utc(2026, 12, 10, 12);

  group('sensor reading', () {
    test('round-trips an available reading with its origin', () {
      final reading = SensorReading(
        id: 'cpu.tctl',
        unit: ReadingUnit.celsius,
        readAt: at,
        value: 52.5,
        source: 'hwmon/k10temp',
      );
      final decoded = decodeSensorReading(encodeSensorReading(reading))!;
      expect(decoded.id, 'cpu.tctl');
      expect(decoded.unit, ReadingUnit.celsius);
      expect(decoded.value, 52.5);
      expect(decoded.readAt, at);
      expect(decoded.availability, ReadingAvailability.available);
      expect(decoded.source, 'hwmon/k10temp');
      expect(decoded.isAvailable, isTrue);
    });

    test('an unavailable reading keeps a null value instead of zero', () {
      final reading = SensorReading.unavailable(
        id: 'gpu.edge',
        unit: ReadingUnit.celsius,
        readAt: at,
        availability: ReadingAvailability.stale,
      );
      final encoded = encodeSensorReading(reading);
      expect(encoded.containsKey('value'), isFalse);
      final decoded = decodeSensorReading(encoded)!;
      expect(decoded.value, isNull);
      expect(decoded.availability, ReadingAvailability.stale);
      expect(decoded.isAvailable, isFalse);
    });

    test('available without a finite value is rejected', () {
      expect(
        decodeSensorReading({
          'id': 'cpu.tctl',
          'unit': 'celsius',
          'at': at.toIso8601String(),
          'availability': 'available',
        }),
        isNull,
      );
      expect(
        decodeSensorReading({
          'id': 'cpu.tctl',
          'unit': 'celsius',
          'at': at.toIso8601String(),
          'availability': 'available',
          'value': double.nan,
        }),
        isNull,
      );
    });

    test('a value on an unavailable reading is dropped, not reported', () {
      // Malformed peer: the reading says "no measurement" but carries a
      // number. It must not survive as a zero-like value.
      final decoded = decodeSensorReading({
        'id': 'fan.g1',
        'unit': 'rpm',
        'at': at.toIso8601String(),
        'availability': 'unavailable',
        'value': 1200,
      })!;
      expect(decoded.value, isNull);
      expect(decoded.isAvailable, isFalse);
      expect(encodeSensorReading(decoded).containsKey('value'), isFalse);
    });

    test('unknown unit or timestamp is rejected', () {
      expect(
        decodeSensorReading({
          'id': 'cpu.tctl',
          'unit': 'furlongs',
          'at': at.toIso8601String(),
          'availability': 'available',
          'value': 1,
        }),
        isNull,
      );
      expect(decodeSensorReading({'id': 'cpu.tctl'}), isNull);
    });
  });

  test('device descriptor round-trips status and capabilities', () {
    const device = DeviceDescriptor(
      id: 'alv2',
      kind: HardwareDeviceKind.fanHub,
      model: 'UNI FAN AL V2',
      vendor: 'Lian Li',
      status: HardwareConnectionStatus.connected,
      capabilities: {
        HardwareCapability.fanSpeedRead,
        HardwareCapability.fanControl,
        HardwareCapability.lightingControl,
      },
    );
    final decoded = decodeDeviceDescriptor(encodeDeviceDescriptor(device))!;
    expect(decoded.id, 'alv2');
    expect(decoded.kind, HardwareDeviceKind.fanHub);
    expect(decoded.status, HardwareConnectionStatus.connected);
    expect(decoded.capabilities, device.capabilities);
    expect(decoded.supports(HardwareCapability.fanControl), isTrue);
    expect(decoded.supports(HardwareCapability.pumpControl), isFalse);
  });

  test('a missing device never reports a capability as supported', () {
    final decoded = decodeDeviceDescriptor({
      'id': 'gpu',
      'kind': 'gpu',
      'model': 'RX 9060 XT',
      'status': 'missing',
      'capabilities': ['lightingControl'],
    })!;
    expect(decoded.supports(HardwareCapability.lightingControl), isFalse);
  });

  group('command result', () {
    test('round-trips success and failure', () {
      final ok = decodeCommandResult(
        encodeCommandResult(const CommandResult.ok('setFansConfig')),
      )!;
      expect(ok.isOk, isTrue);
      expect(ok.command, 'setFansConfig');

      final failure = decodeCommandResult(
        encodeCommandResult(
          const CommandResult.failure(
            'setLightingConfig',
            CommandError.rejected,
            message: 'safety guard',
            detail: 'ssid 0x1234',
          ),
        ),
      )!;
      expect(failure.isOk, isFalse);
      expect(failure.error, CommandError.rejected);
      expect(failure.message, 'safety guard');
      expect(failure.detail, 'ssid 0x1234');
    });

    test('failure without an error code is rejected', () {
      expect(
        decodeCommandResult({'command': 'setFansConfig', 'ok': false}),
        isNull,
      );
    });
  });

  test('telemetry snapshot drops invalid readings and keeps the sequence', () {
    final snapshot = TelemetrySnapshot(
      sequence: 7,
      capturedAt: at,
      readings: [
        SensorReading(
          id: 'cpu.usage',
          unit: ReadingUnit.percent,
          readAt: at,
          value: 20,
        ),
        SensorReading.unavailable(
          id: 'gpu.edge',
          unit: ReadingUnit.celsius,
          readAt: at,
        ),
      ],
    );
    final encoded = encodeTelemetrySnapshot(snapshot);
    final withGarbage = {
      ...encoded,
      'readings': [
        ...encoded['readings'] as List,
        {'id': 3},
      ],
    };
    final decoded = decodeTelemetrySnapshot(withGarbage)!;
    expect(decoded.sequence, 7);
    expect(decoded.readings, hasLength(2));
    expect(decoded.availableValues, {'cpu.usage': 20.0});
  });
}
