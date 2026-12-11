import '../../core/backend/device_descriptor.dart';
import '../../core/backend/device_inventory.dart';
import '../../features/devices/devices.dart';

// The only place where the transport device inventory (`core/backend`) and the
// devices feature meet.
//
// The devices feature owns four kinds (fans, motherboard, memory, gpu). The
// other transport kinds (cpu, storage, cooling, lightingController) are sensor
// or controller components that monitoring owns, so this converter skips them.

DeviceKind? _deviceKindOf(HardwareDeviceKind kind) => switch (kind) {
  HardwareDeviceKind.fanHub => DeviceKind.fans,
  HardwareDeviceKind.motherboard => DeviceKind.motherboard,
  HardwareDeviceKind.memory => DeviceKind.memory,
  HardwareDeviceKind.gpu => DeviceKind.gpu,
  HardwareDeviceKind.cpu ||
  HardwareDeviceKind.storage ||
  HardwareDeviceKind.cooling ||
  HardwareDeviceKind.lightingController => null,
};

HardwareDeviceKind _hardwareKindOf(DeviceKind kind) => switch (kind) {
  DeviceKind.fans => HardwareDeviceKind.fanHub,
  DeviceKind.motherboard => HardwareDeviceKind.motherboard,
  DeviceKind.memory => HardwareDeviceKind.memory,
  DeviceKind.gpu => HardwareDeviceKind.gpu,
};

DeviceStatus _statusOf(HardwareConnectionStatus status) => switch (status) {
  HardwareConnectionStatus.connected => DeviceStatus.ok,
  HardwareConnectionStatus.missing => DeviceStatus.missing,
  HardwareConnectionStatus.noPermission => DeviceStatus.noPermission,
  HardwareConnectionStatus.unavailable => DeviceStatus.unavailable,
  HardwareConnectionStatus.blocked => DeviceStatus.blocked,
  HardwareConnectionStatus.unsupported => DeviceStatus.unsupported,
  HardwareConnectionStatus.error => DeviceStatus.error,
};

HardwareConnectionStatus _connectionOf(DeviceStatus status) => switch (status) {
  DeviceStatus.ok => HardwareConnectionStatus.connected,
  DeviceStatus.missing => HardwareConnectionStatus.missing,
  DeviceStatus.noPermission => HardwareConnectionStatus.noPermission,
  DeviceStatus.unavailable => HardwareConnectionStatus.unavailable,
  DeviceStatus.blocked => HardwareConnectionStatus.blocked,
  DeviceStatus.unsupported => HardwareConnectionStatus.unsupported,
  DeviceStatus.error => HardwareConnectionStatus.error,
};

/// The device capability of a transport one; pump and temperature reads belong
/// to components this feature does not show, so they give `null`.
DeviceCapability? _capabilityOf(HardwareCapability capability) =>
    switch (capability) {
      HardwareCapability.fanSpeedRead => DeviceCapability.fanSpeedRead,
      HardwareCapability.fanControl => DeviceCapability.fanControl,
      HardwareCapability.lightingControl => DeviceCapability.lighting,
      HardwareCapability.firmwareEffects => DeviceCapability.hardwareEffects,
      HardwareCapability.temperatureRead ||
      HardwareCapability.pumpRead ||
      HardwareCapability.pumpControl => null,
    };

HardwareCapability _hardwareCapabilityOf(DeviceCapability capability) =>
    switch (capability) {
      DeviceCapability.fanSpeedRead => HardwareCapability.fanSpeedRead,
      DeviceCapability.fanControl => HardwareCapability.fanControl,
      DeviceCapability.lighting => HardwareCapability.lightingControl,
      DeviceCapability.hardwareEffects => HardwareCapability.firmwareEffects,
    };

T? _named<T extends Enum>(List<T> values, String? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// The device of [descriptor], or `null` when this feature does not show it:
/// a kind owned by monitoring, or a missing or unknown label (the UI has no
/// generic name to give it, and one is never invented). An unknown issue only
/// drops the hint; the device still shows its status.
DeviceInfo? _deviceInfoOf(DeviceDescriptor descriptor) {
  final kind = _deviceKindOf(descriptor.kind);
  final label = _named(DeviceLabel.values, descriptor.label);
  if (kind == null || label == null) return null;
  return DeviceInfo(
    id: descriptor.id,
    kind: kind,
    label: label,
    slot: descriptor.slot,
    model: descriptor.model,
    status: _statusOf(descriptor.status),
    detail: descriptor.detail,
    issue: _named(DeviceIssue.values, descriptor.issue),
    issueArg: descriptor.issueArg,
    capabilities: {
      for (final capability in descriptor.capabilities)
        ?_capabilityOf(capability),
    },
  );
}

/// The snapshot of [inventory], without the devices this feature skips.
DeviceSnapshot deviceSnapshotFrom(DeviceInventory inventory) => DeviceSnapshot(
  devices: [
    for (final descriptor in inventory.devices) ?_deviceInfoOf(descriptor),
  ],
  conflicts: inventory.conflicts,
  scannedAt: inventory.scannedAt,
);

/// The `DevicesChanged` event for [inventory].
DevicesChanged devicesChangedFrom(DeviceInventory inventory) =>
    DevicesChanged(deviceSnapshotFrom(inventory));

/// The transport inventory of a [DeviceSnapshot].
DeviceInventory deviceInventoryOf(DeviceSnapshot snapshot) => DeviceInventory(
  devices: [
    for (final device in snapshot.devices)
      DeviceDescriptor(
        id: device.id,
        kind: _hardwareKindOf(device.kind),
        model: device.model,
        status: _connectionOf(device.status),
        detail: device.detail,
        label: device.label.name,
        slot: device.slot,
        issue: device.issue?.name,
        issueArg: device.issueArg,
        capabilities: {
          for (final capability in device.capabilities)
            _hardwareCapabilityOf(capability),
        },
      ),
  ],
  conflicts: snapshot.conflicts,
  scannedAt: snapshot.scannedAt,
);
