import '../../../devices/devices.dart' show DeviceKind;

/// A hardware component the Hardware screen lists. The [slug] is the stable id
/// used in the address (`/hardware/<slug>`).
enum HardwareComponentId {
  cpu('cpu'),
  gpu('gpu'),
  motherboard('motherboard'),
  memory('memory'),
  storage('storage'),
  fanHub('fan-hub');

  const HardwareComponentId(this.slug);
  final String slug;

  /// The kind of RGB or fan device that belongs to this component, `null` for
  /// components that only have sensors.
  DeviceKind? get deviceKind => switch (this) {
    cpu || storage => null,
    gpu => DeviceKind.gpu,
    motherboard => DeviceKind.motherboard,
    memory => DeviceKind.memory,
    fanHub => DeviceKind.fans,
  };

  /// The component with address id [slug], `null` for an unknown id.
  static HardwareComponentId? fromSlug(String slug) =>
      values.where((c) => c.slug == slug).firstOrNull;
}
