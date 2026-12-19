import 'package:flutter/foundation.dart' show listEquals, mapEquals;

import '../../domain/config/lighting_config.dart';
import '../../domain/light_device.dart';

/// Devices whose output may differ between [previous] and [next].
///
/// A superset is safe: a device that turns out unaffected becomes sent again
/// at its next evaluation (the deduplicator skip or an unchanged hardware
/// signature). Settings shared by every device (brightness, the effect and its
/// values, the global switches) affect all of them.
Set<LightDeviceId> devicesAffectedBy(
  LightingConfig previous,
  LightingConfig next,
) {
  // Only the per-device parts differ: compare them one by one below.
  final shared = previous.copyWith(
    offOnSleep: next.offOnSleep,
    devices: next.devices,
    fanQuantity: next.fanQuantity,
    alv2Ports: next.alv2Ports,
    alv2Hardware: next.alv2Hardware,
    alv2Merge: next.alv2Merge,
    alv2MergeMode: next.alv2MergeMode,
    alv2MergeHardware: next.alv2MergeHardware,
    alv2MergeOrder: next.alv2MergeOrder,
    boardZones: next.boardZones,
    gpuHardware: next.gpuHardware,
  );
  if (shared != next) return LightDeviceId.values.toSet();

  final fansChanged =
      !listEquals(previous.fanQuantity, next.fanQuantity) ||
      !listEquals(previous.alv2Ports, next.alv2Ports) ||
      !listEquals(previous.alv2Hardware, next.alv2Hardware) ||
      previous.alv2Merge != next.alv2Merge ||
      previous.alv2MergeMode != next.alv2MergeMode ||
      previous.alv2MergeHardware != next.alv2MergeHardware ||
      !listEquals(previous.alv2MergeOrder, next.alv2MergeOrder);
  return {
    for (final id in LightDeviceId.values)
      if (previous.device(id) != next.device(id) ||
          (id.isFan && fansChanged) ||
          (id == LightDeviceId.motherboard &&
              !mapEquals(previous.boardZones, next.boardZones)) ||
          (id == LightDeviceId.gpu && previous.gpuHardware != next.gpuHardware))
        id,
  };
}
