import 'device_descriptor.dart';

/// Result of a full device scan, as the backend reports it.
class DeviceInventory {
  const DeviceInventory({
    required this.devices,
    required this.scannedAt,
    this.conflicts = const [],
  });

  final List<DeviceDescriptor> devices;

  /// Running programs that compete for the same devices (OpenRGB, etc.).
  final List<String> conflicts;
  final DateTime scannedAt;
}
