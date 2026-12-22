import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/backend/codecs/backend_contract_codec.dart';
import 'package:lumivent/core/backend/codecs/device_inventory_codec.dart';
import 'package:lumivent/core/backend/device_descriptor.dart';
import 'package:lumivent/core/backend/device_inventory.dart';

void main() {
  final at = DateTime.utc(2026, 12, 10, 12);

  const full = DeviceDescriptor(
    id: 'fury-2',
    kind: HardwareDeviceKind.memory,
    model: 'Kingston Fury DDR5',
    status: HardwareConnectionStatus.missing,
    detail: 'i2c-3 0x59 · no response',
    label: 'memoryModule',
    slot: 2,
    issue: 'noResponse',
    issueArg: 'i2c-3 0x59',
    capabilities: {HardwareCapability.lightingControl},
  );

  Map<String, Object?> raw([Map<String, Object?> overrides = const {}]) => {
    'id': 'gpu',
    'kind': 'gpu',
    'model': 'GPU',
    'status': 'connected',
    ...overrides,
  };

  group('device descriptor', () {
    test('round-trips label, slot, issue, and issue argument', () {
      final decoded = decodeDeviceDescriptor(encodeDeviceDescriptor(full))!;
      expect(decoded.label, 'memoryModule');
      expect(decoded.slot, 2);
      expect(decoded.issue, 'noResponse');
      expect(decoded.issueArg, 'i2c-3 0x59');
      expect(decoded.detail, full.detail);
      expect(decoded.capabilities, full.capabilities);
    });

    test('the new fields are optional', () {
      final decoded = decodeDeviceDescriptor(raw())!;
      expect(decoded.label, isNull);
      expect(decoded.slot, isNull);
      expect(decoded.issue, isNull);
      expect(decoded.issueArg, isNull);
    });

    test('a malformed slot rejects the device', () {
      for (final slot in <Object?>['2', 0, -1, 1.5, true]) {
        expect(
          decodeDeviceDescriptor(raw({'slot': slot})),
          isNull,
          reason: '$slot',
        );
      }
    });

    test('text fields of the wrong type are dropped', () {
      final decoded = decodeDeviceDescriptor(
        raw({'label': 3, 'issue': [], 'issueArg': 1}),
      )!;
      expect(decoded.label, isNull);
      expect(decoded.issue, isNull);
      expect(decoded.issueArg, isNull);
    });

    test('unknown fields and unknown capabilities are ignored', () {
      final decoded = decodeDeviceDescriptor(
        raw({
          'future': 1,
          'capabilities': ['lightingControl', 'teleport', 7],
        }),
      )!;
      expect(decoded.capabilities, {HardwareCapability.lightingControl});
    });
  });

  group('device inventory', () {
    test('round-trips devices, conflicts, and the scan time', () {
      final inventory = DeviceInventory(
        devices: const [full],
        conflicts: const ['openrgb'],
        scannedAt: at,
      );
      final decoded = decodeDeviceInventory(encodeDeviceInventory(inventory))!;
      expect(decoded.scannedAt, at);
      expect(decoded.conflicts, ['openrgb']);
      expect(decoded.devices.single.id, 'fury-2');
      expect(decoded.devices.single.slot, 2);
    });

    test('drops a malformed device and a non-string conflict', () {
      final decoded = decodeDeviceInventory({
        'at': at.toIso8601String(),
        'devices': [
          raw(),
          raw({'kind': 'toaster'}),
          'x',
          raw({'id': ''}),
        ],
        'conflicts': ['openrgb', 3, ''],
      })!;
      expect(decoded.devices.map((d) => d.id), ['gpu']);
      expect(decoded.conflicts, ['openrgb']);
    });

    test('a missing conflicts list means none', () {
      final decoded = decodeDeviceInventory({
        'at': at.toIso8601String(),
        'devices': <Object?>[],
      })!;
      expect(decoded.conflicts, isEmpty);
    });

    test('a missing or malformed list or time rejects the inventory', () {
      expect(decodeDeviceInventory(null), isNull);
      expect(decodeDeviceInventory('x'), isNull);
      expect(decodeDeviceInventory({'devices': <Object?>[]}), isNull);
      expect(
        decodeDeviceInventory({'at': 'yesterday', 'devices': <Object?>[]}),
        isNull,
      );
      expect(decodeDeviceInventory({'at': at.toIso8601String()}), isNull);
      expect(
        decodeDeviceInventory({'at': at.toIso8601String(), 'devices': {}}),
        isNull,
      );
    });
  });
}
