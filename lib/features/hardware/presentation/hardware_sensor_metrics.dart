import '../../monitoring/monitoring.dart' show BoardSensorLayout, Metrics;
import 'view_models/hardware_capability.dart';
import 'view_models/hardware_component_id.dart';

/// The metrics a component reads, grouped by what each proves it can report.
/// Storage is not here: its drives come from the SSD readings, not metrics.
Map<HardwareCapability, List<String>> hardwareSensorMetrics(
  HardwareComponentId id,
) => switch (id) {
  HardwareComponentId.cpu => {
    HardwareCapability.temperature: [Metrics.cpuTctl, Metrics.cpuTccd1],
    HardwareCapability.clock: [Metrics.cpuClock],
    HardwareCapability.usage: [Metrics.cpuUsage],
  },
  HardwareComponentId.gpu => {
    HardwareCapability.temperature: [
      Metrics.gpuEdge,
      Metrics.gpuJunction,
      Metrics.gpuMem,
    ],
    HardwareCapability.fanSpeed: [Metrics.gpuFan],
    HardwareCapability.usage: [Metrics.gpuUsage],
    HardwareCapability.clock: [Metrics.gpuClock],
    HardwareCapability.power: [Metrics.gpuPower],
    HardwareCapability.memoryUsage: [Metrics.gpuVramUsed, Metrics.gpuVramTotal],
  },
  HardwareComponentId.motherboard => {
    HardwareCapability.temperature: [
      for (final d in BoardSensorLayout.knownTemps) d.id,
    ],
    HardwareCapability.fanSpeed: [
      for (final d in BoardSensorLayout.knownFans) d.id,
    ],
  },
  HardwareComponentId.memory => {
    HardwareCapability.memoryUsage: [Metrics.memUsed, Metrics.memTotal],
    HardwareCapability.temperature: [
      for (var slot = 1; slot <= 2; slot++) Metrics.dimmTemp(slot),
    ],
  },
  HardwareComponentId.storage => const {},
  HardwareComponentId.fanHub => {
    HardwareCapability.fanSpeed: [
      for (var g = 0; g < 4; g++) Metrics.alv2Rpm(g),
    ],
  },
};

/// Every metric a component reads, in display order, without the capability
/// grouping (for screens that list readings per component).
List<String> hardwareMetricIds(HardwareComponentId id) => [
  for (final ids in hardwareSensorMetrics(id).values) ...ids,
];
