import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_capability.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_capability_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_id.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_sensor_status.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import 'hardware_fixtures.dart';

SensorHistory _history(Map<String, double> values, {Iterable<String>? bad}) =>
    SensorHistory.from([
      SensorSample.checked(
        DateTime(2026),
        values,
        alsoInvalid: bad ?? const [],
      ),
    ]);

HardwareComponentUiState _of(
  HardwareComponentId id, {
  SensorHistory history = const SensorHistory(),
  bool stale = false,
  List<DeviceInfo>? devices = const [],
  List<SsdInfo>? ssds,
}) => HardwareComponentUiState.of(
  id,
  history: history,
  stale: stale,
  devices: devices,
  ssds: ssds,
);

void main() {
  group('component ids', () {
    test('slugs are stable and round-trip', () {
      expect(HardwareComponentId.fanHub.slug, 'fan-hub');
      for (final id in HardwareComponentId.values) {
        expect(HardwareComponentId.fromSlug(id.slug), id);
      }
      expect(HardwareComponentId.fromSlug('nope'), isNull);
      expect(HardwareComponentId.fromSlug('fanHub'), isNull);
    });

    test('device kinds map to their components', () {
      expect(HardwareComponentId.cpu.deviceKind, isNull);
      expect(HardwareComponentId.storage.deviceKind, isNull);
      expect(HardwareComponentId.gpu.deviceKind, DeviceKind.gpu);
      expect(HardwareComponentId.fanHub.deviceKind, DeviceKind.fans);
    });
  });

  group('sensor status', () {
    test('waits for the first sample', () {
      expect(
        _of(HardwareComponentId.cpu).sensors,
        HardwareSensorStatus.waiting,
      );
    });

    test('no reading when none of its metrics was ever seen', () {
      final c = _of(
        HardwareComponentId.cpu,
        history: _history({Metrics.gpuJunction: 50}),
      );
      expect(c.sensors, HardwareSensorStatus.noReading);
      expect(c.capabilities, isEmpty);
    });

    test('live, stale, and an implausible reading still counts as seen', () {
      final history = _history({Metrics.cpuTctl: 50});
      expect(
        _of(HardwareComponentId.cpu, history: history).sensors,
        HardwareSensorStatus.live,
      );
      expect(
        _of(HardwareComponentId.cpu, history: history, stale: true).sensors,
        HardwareSensorStatus.stale,
      );
      expect(
        _of(
          HardwareComponentId.cpu,
          history: _history(const {}, bad: [Metrics.cpuTctl]),
        ).sensors,
        HardwareSensorStatus.live,
      );
    });

    test('storage follows the SSD reading, not the metrics', () {
      expect(
        _of(HardwareComponentId.storage, history: _history({})).sensors,
        HardwareSensorStatus.waiting,
      );
      expect(
        _of(HardwareComponentId.storage, ssds: const []).sensors,
        HardwareSensorStatus.noReading,
      );
      const ssd = SsdInfo(
        controller: 'nvme0',
        model: 'KINGSTON X',
        serial: 'S',
        firmware: '1',
      );
      final c = _of(HardwareComponentId.storage, ssds: const [ssd]);
      expect(c.sensors, HardwareSensorStatus.live);
      expect(c.models, ['KINGSTON X']);
    });
  });

  group('identity', () {
    test('a sensor-only component has no model, not an invented one', () {
      final c = _of(
        HardwareComponentId.cpu,
        history: _history({Metrics.cpuTctl: 50}),
      );
      expect(c.model, isNull);
      expect(c.models, isEmpty);
    });

    test('models come from the devices of the component kind, once each', () {
      final c = _of(
        HardwareComponentId.memory,
        devices: [
          deviceOf(DeviceKind.memory, id: 'ram1', model: 'Fury', slot: 1),
          deviceOf(DeviceKind.memory, id: 'ram2', model: 'Fury', slot: 2),
          deviceOf(DeviceKind.gpu, model: 'Not memory'),
        ],
      );
      expect(c.model, 'Fury');
      expect(c.devices, hasLength(2));
    });
  });

  group('device status', () {
    test('keeps the sensors available when only the device fails', () {
      final c = _of(
        HardwareComponentId.gpu,
        history: _history({Metrics.gpuJunction: 60}),
        devices: [
          deviceOf(
            DeviceKind.gpu,
            status: DeviceStatus.noPermission,
            issue: DeviceIssue.udevRules,
          ),
        ],
      );
      expect(c.sensors, HardwareSensorStatus.live);
      expect(c.deviceStatus, DeviceStatus.noPermission);
      expect(c.problemDevice?.issue, DeviceIssue.udevRules);
    });

    test('a known-missing device is kept, with its status', () {
      final c = _of(
        HardwareComponentId.fanHub,
        devices: [deviceOf(DeviceKind.fans, status: DeviceStatus.missing)],
      );
      expect(c.devices, hasLength(1));
      expect(c.deviceStatus, DeviceStatus.missing);
    });

    test('the worst status of several devices wins', () {
      final c = _of(
        HardwareComponentId.memory,
        devices: [
          deviceOf(DeviceKind.memory, id: 'a', slot: 1),
          deviceOf(
            DeviceKind.memory,
            id: 'b',
            slot: 2,
            status: DeviceStatus.error,
          ),
        ],
      );
      expect(c.deviceStatus, DeviceStatus.error);
    });

    test('before the first scan the device is not known, not missing', () {
      final c = _of(HardwareComponentId.gpu, devices: null);
      expect(c.devicesKnown, isFalse);
      expect(c.deviceStatus, isNull);
      expect(c.hasDeviceSlot, isTrue);
      expect(_of(HardwareComponentId.cpu).hasDeviceSlot, isFalse);
    });
  });

  group('capabilities', () {
    test('sensor reads come from the metrics actually seen', () {
      final c = _of(
        HardwareComponentId.gpu,
        history: _history({
          Metrics.gpuJunction: 60,
          Metrics.gpuPower: 80,
          Metrics.gpuFan: 0,
        }),
      );
      expect(c.capabilities, const [
        HardwareCapabilityUiState(HardwareCapability.temperature, usable: true),
        HardwareCapabilityUiState(HardwareCapability.fanSpeed, usable: true),
        HardwareCapabilityUiState(HardwareCapability.power, usable: true),
      ]);
    });

    test('device capabilities are unusable unless the status is ok', () {
      final ok = _of(
        HardwareComponentId.motherboard,
        devices: [deviceOf(DeviceKind.motherboard)],
      );
      expect(ok.capabilities.map((c) => (c.capability, c.usable)), [
        (HardwareCapability.lighting, true),
        (HardwareCapability.hardwareEffects, true),
      ]);
      final blocked = _of(
        HardwareComponentId.motherboard,
        devices: [
          deviceOf(DeviceKind.motherboard, status: DeviceStatus.noPermission),
        ],
      );
      expect(blocked.capabilities.every((c) => !c.usable), isTrue);
      expect(blocked.capabilities, hasLength(2), reason: 'still listed');
    });

    test('the fan hub merges the RPM read with the device capabilities', () {
      final c = _of(
        HardwareComponentId.fanHub,
        history: _history({Metrics.alv2Rpm(1): 1000}),
        devices: [deviceOf(DeviceKind.fans, status: DeviceStatus.error)],
      );
      final byCapability = {
        for (final x in c.capabilities) x.capability: x.usable,
      };
      expect(byCapability[HardwareCapability.fanSpeed], isTrue);
      expect(byCapability[HardwareCapability.fanControl], isFalse);
      expect(byCapability[HardwareCapability.lighting], isFalse);
    });

    test('storage reports health only when SMART was read', () {
      const withoutSmart = SsdInfo(
        controller: 'nvme0',
        model: 'A',
        serial: 'S',
        firmware: '1',
      );
      final c = _of(HardwareComponentId.storage, ssds: const [withoutSmart]);
      expect(c.capabilities, isEmpty);
    });
  });

  test('equal inputs give equal states', () {
    final history = _history({Metrics.cpuTctl: 50});
    expect(
      _of(HardwareComponentId.cpu, history: history),
      _of(HardwareComponentId.cpu, history: history),
    );
    expect(
      _of(HardwareComponentId.cpu, history: history).hashCode,
      _of(HardwareComponentId.cpu, history: history).hashCode,
    );
    expect(
      _of(HardwareComponentId.cpu, history: history),
      isNot(_of(HardwareComponentId.cpu, history: history, stale: true)),
    );
  });

  test('a lost device is reported as lost and ranks as a missing one', () {
    const gpu = DeviceInfo(
      id: 'gpu',
      kind: DeviceKind.gpu,
      label: DeviceLabel.graphicsCard,
      model: 'GPU',
      status: DeviceStatus.missing,
    );
    final never = _of(HardwareComponentId.gpu, devices: [gpu]);
    expect(never.deviceStatus, DeviceStatus.missing);
    expect(never.deviceLost, isFalse);
    final lost = HardwareComponentUiState.of(
      HardwareComponentId.gpu,
      history: const SensorHistory(),
      stale: false,
      devices: [gpu],
      ssds: null,
      lostDevices: {'gpu'},
    );
    expect(lost.deviceLost, isTrue);
    expect(lost, isNot(never));
  });
}
