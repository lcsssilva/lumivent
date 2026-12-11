import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/devices_mapping.dart';
import 'package:lumivent/core/backend/device_descriptor.dart';
import 'package:lumivent/core/backend/device_inventory.dart';
import 'package:lumivent/features/devices/devices.dart';

void main() {
  final at = DateTime.utc(2026, 12, 10, 12);

  DeviceDescriptor descriptor({
    String id = 'd',
    HardwareDeviceKind kind = HardwareDeviceKind.gpu,
    HardwareConnectionStatus status = HardwareConnectionStatus.connected,
    String? label = 'graphicsCard',
    String? issue,
    Set<HardwareCapability> capabilities = const {},
  }) => DeviceDescriptor(
    id: id,
    kind: kind,
    model: 'M',
    status: status,
    label: label,
    issue: issue,
    capabilities: capabilities,
  );

  DeviceSnapshot snapshot(List<DeviceDescriptor> devices) =>
      deviceSnapshotFrom(DeviceInventory(devices: devices, scannedAt: at));

  test('every device kind maps one to one', () {
    const pairs = {
      HardwareDeviceKind.fanHub: DeviceKind.fans,
      HardwareDeviceKind.motherboard: DeviceKind.motherboard,
      HardwareDeviceKind.memory: DeviceKind.memory,
      HardwareDeviceKind.gpu: DeviceKind.gpu,
    };
    for (final MapEntry(:key, :value) in pairs.entries) {
      expect(snapshot([descriptor(kind: key)]).devices.single.kind, value);
    }
  });

  test('every status maps one to one and back', () {
    final inventory = deviceInventoryOf(
      DeviceSnapshot(
        devices: [
          for (final status in DeviceStatus.values)
            DeviceInfo(
              id: status.name,
              kind: DeviceKind.gpu,
              label: DeviceLabel.graphicsCard,
              model: 'M',
              status: status,
            ),
        ],
        conflicts: const [],
        scannedAt: at,
      ),
    );
    expect(
      inventory.devices.map((d) => d.status.name).toSet(),
      HardwareConnectionStatus.values.map((s) => s.name).toSet(),
    );
    final back = deviceSnapshotFrom(inventory);
    expect(back.devices.map((d) => d.status), DeviceStatus.values);
  });

  test('every device capability survives the round trip', () {
    final info = DeviceInfo(
      id: 'd',
      kind: DeviceKind.fans,
      label: DeviceLabel.alv2Fans,
      model: 'M',
      status: DeviceStatus.ok,
      capabilities: DeviceCapability.values.toSet(),
    );
    final inventory = deviceInventoryOf(
      DeviceSnapshot(devices: [info], conflicts: const [], scannedAt: at),
    );
    expect(
      inventory.devices.single.capabilities,
      hasLength(DeviceCapability.values.length),
    );
    expect(deviceSnapshotFrom(inventory).devices.single, info);
  });

  test('capabilities of components this feature does not show are dropped', () {
    final device = snapshot([
      descriptor(
        capabilities: {
          HardwareCapability.temperatureRead,
          HardwareCapability.pumpRead,
          HardwareCapability.pumpControl,
          HardwareCapability.fanControl,
        },
      ),
    ]).devices.single;
    expect(device.capabilities, {DeviceCapability.fanControl});
  });

  test('kinds owned by monitoring are skipped', () {
    final devices = snapshot([
      for (final kind in [
        HardwareDeviceKind.cpu,
        HardwareDeviceKind.storage,
        HardwareDeviceKind.cooling,
        HardwareDeviceKind.lightingController,
      ])
        descriptor(id: kind.name, kind: kind),
      descriptor(id: 'gpu'),
    ]).devices;
    expect(devices.map((d) => d.id), ['gpu']);
  });

  test('a missing or unknown label skips the device', () {
    final devices = snapshot([
      descriptor(id: 'none', label: null),
      descriptor(id: 'unknown', label: 'toaster'),
      descriptor(id: 'ok'),
    ]).devices;
    expect(devices.map((d) => d.id), ['ok']);
  });

  test('an unknown issue only drops the hint', () {
    final devices = snapshot([
      descriptor(id: 'a', issue: 'udevRules'),
      descriptor(id: 'b', issue: 'futureIssue'),
    ]).devices;
    expect(devices[0].issue, DeviceIssue.udevRules);
    expect(devices[1].issue, isNull);
  });

  test('the snapshot keeps conflicts and the scan time', () {
    final result = deviceSnapshotFrom(
      DeviceInventory(
        devices: const [],
        conflicts: const ['openrgb'],
        scannedAt: at,
      ),
    );
    expect(result.conflicts, ['openrgb']);
    expect(result.scannedAt, at);
    expect(
      devicesChangedFrom(DeviceInventory(devices: const [], scannedAt: at))
          .snapshot
          .scannedAt,
      at,
    );
  });

  test('a memory module keeps its slot, issue, and argument', () {
    final info = DeviceInfo(
      id: 'fury-2',
      kind: DeviceKind.memory,
      label: DeviceLabel.memoryModule,
      slot: 2,
      model: 'M',
      status: DeviceStatus.missing,
      detail: 'where',
      issue: DeviceIssue.noResponse,
      issueArg: 'i2c-3 0x59',
      capabilities: const {DeviceCapability.lighting},
    );
    final snap = DeviceSnapshot(
      devices: [info],
      conflicts: const ['x'],
      scannedAt: at,
    );
    final back = deviceSnapshotFrom(deviceInventoryOf(snap));
    expect(back.devices.single, info);
    expect(back.conflicts, ['x']);
    expect(back.scannedAt, at);
  });
}
