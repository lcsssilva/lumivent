/// Category of a device reported by the backend.
enum HardwareDeviceKind {
  cpu,
  gpu,
  motherboard,
  memory,
  storage,
  fanHub,
  cooling,
  lightingController,
}

/// Connection state of a device. Distinct from [HardwareCapability]: a
/// connected device may still not support a given operation.
enum HardwareConnectionStatus {
  connected,
  missing,
  noPermission,
  unavailable,
  blocked,
  unsupported,
  error,
}

/// Operations the backend can actually perform on a device.
///
/// The UI enables controls only when the device reports the capability; being
/// able to identify a device does not imply being able to control it.
enum HardwareCapability {
  temperatureRead,
  fanSpeedRead,
  fanControl,
  pumpRead,
  pumpControl,
  lightingControl,
  firmwareEffects,
}

/// Identity and capabilities of one device, independent of the driver.
class DeviceDescriptor {
  const DeviceDescriptor({
    required this.id,
    required this.kind,
    required this.model,
    required this.status,
    this.vendor,
    this.capabilities = const {},
    this.detail,
  });

  /// Stable between runs.
  final String id;
  final HardwareDeviceKind kind;

  /// Hardware model or, when unknown, a neutral technical name.
  final String model;
  final String? vendor;
  final HardwareConnectionStatus status;
  final Set<HardwareCapability> capabilities;

  /// Firmware, node path, or a neutral technical error.
  final String? detail;

  bool supports(HardwareCapability capability) =>
      status == HardwareConnectionStatus.connected &&
      capabilities.contains(capability);
}
