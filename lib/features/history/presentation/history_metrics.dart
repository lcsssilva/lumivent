// Which metrics the History screen lists for each component.

import '../../hardware/hardware.dart'
    show HardwareComponentId, hardwareMetricIds;
import '../../monitoring/monitoring.dart' show MetricUnit, Metrics, SensorTrend;

/// Totals that never change: min, average, and max say nothing about them.
const _constants = {Metrics.memTotal, Metrics.gpuVramTotal};

/// Fan speeds shown even if they never read above zero: the pump tachometer
/// and the GPU fan (0 rpm is its zero-RPM mode).
final _alwaysShown = {Metrics.boardFans.first.id, Metrics.gpuFan};

/// Whether a fan-speed metric is listed: like the other screens, hub group 0
/// or a board header that never turned is not a fan the user has. Hub groups
/// 1-3 are listed when seen. A fan that turned and then stopped stays listed.
bool _isListed(String id, SensorTrend trend) {
  if (Metrics.unitOf(id) != MetricUnit.rpm || _alwaysShown.contains(id)) {
    return true;
  }
  if (id.startsWith('alv2.g') && id != Metrics.alv2Rpm(0)) return true;
  return trend.everPositive(id);
}

/// The metrics of [component] to look for, in display order. [seen] are the
/// metrics the trend has in the range: drives are not a fixed list, so storage
/// takes the SSD temperatures found there (sorted by name).
List<String> historyMetricIds(
  HardwareComponentId component,
  Set<String> seen,
  SensorTrend trend,
) {
  if (component == HardwareComponentId.storage) {
    return seen.where(Metrics.isSsdTemp).toList()..sort();
  }
  return [
    for (final id in hardwareMetricIds(component))
      if (!_constants.contains(id) && seen.contains(id) && _isListed(id, trend))
        id,
  ];
}
