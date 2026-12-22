import 'package:lumivent/features/devices/devices.dart';

/// A device of [kind] with the label that matches it; capabilities default to
/// what the fan hub and the RGB devices really offer.
DeviceInfo deviceOf(
  DeviceKind kind, {
  DeviceStatus status = DeviceStatus.ok,
  String? id,
  String? model,
  DeviceIssue? issue,
  Set<DeviceCapability>? capabilities,
  int? slot,
}) => DeviceInfo(
  id: id ?? kind.name,
  kind: kind,
  label: switch (kind) {
    DeviceKind.fans => DeviceLabel.alv2Fans,
    DeviceKind.motherboard => DeviceLabel.boardAndCase,
    DeviceKind.memory =>
      slot == null ? DeviceLabel.memoryModules : DeviceLabel.memoryModule,
    DeviceKind.gpu => DeviceLabel.graphicsCard,
  },
  slot: slot,
  model: model ?? '${kind.name} model',
  status: status,
  issue: issue,
  capabilities:
      capabilities ??
      switch (kind) {
        DeviceKind.fans => {
          DeviceCapability.fanSpeedRead,
          DeviceCapability.fanControl,
          DeviceCapability.lighting,
          DeviceCapability.hardwareEffects,
        },
        DeviceKind.motherboard => {
          DeviceCapability.lighting,
          DeviceCapability.hardwareEffects,
        },
        DeviceKind.memory || DeviceKind.gpu => {DeviceCapability.lighting},
      },
);

DevicesChanged scanOf(
  List<DeviceInfo> devices, {
  List<String> conflicts = const [],
}) => DevicesChanged(
  DeviceSnapshot(
    devices: devices,
    conflicts: conflicts,
    scannedAt: DateTime(2026),
  ),
);
