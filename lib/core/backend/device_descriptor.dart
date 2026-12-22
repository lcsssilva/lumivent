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
    this.label,
    this.slot,
    this.issue,
    this.issueArg,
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

  /// Stable name of the generic device label the UI shows (for example
  /// `alv2Fans`). A string so the contract does not depend on a feature; a
  /// consumer that does not know it skips the device.
  final String? label;

  /// 1-based memory slot, for per-module devices.
  final int? slot;

  /// Stable name of the actionable issue (for example `udevRules`) and the
  /// data it needs. The UI composes the sentence; the backend sends no text.
  final String? issue;
  final String? issueArg;

  bool supports(HardwareCapability capability) =>
      status == HardwareConnectionStatus.connected &&
      capabilities.contains(capability);
}
