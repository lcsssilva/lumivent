// User-facing names for the History screen. The catalogs own the text; this
// file only maps a metric or a range to the matching catalog entry.

import '../../../core/i18n/app_strings.dart';
import '../../monitoring/monitoring.dart' show BoardSensorLayout, Metrics;
import 'view_models/history_range.dart';

String rangeLabel(AppStrings strings, HistoryRange range) {
  final s = strings.history;
  return switch (range) {
    HistoryRange.fiveMinutes => s.range5Minutes,
    HistoryRange.fifteenMinutes => s.range15Minutes,
    HistoryRange.oneHour => s.range1Hour,
  };
}

/// The name of metric [id] inside its component card.
String metricLabel(AppStrings strings, String id) {
  final s = strings.history;
  switch (id) {
    case Metrics.cpuTctl:
      return s.cpuTctl;
    case Metrics.cpuTccd1:
      return s.cpuCcd1;
    case Metrics.cpuClock || Metrics.gpuClock:
      return s.clock;
    case Metrics.cpuUsage || Metrics.gpuUsage:
      return s.usage;
    case Metrics.gpuEdge:
      return s.gpuEdge;
    case Metrics.gpuJunction:
      return s.gpuJunction;
    case Metrics.gpuMem:
      return s.gpuMemory;
    case Metrics.gpuFan:
      return s.gpuFan;
    case Metrics.gpuPower:
      return s.gpuPower;
    case Metrics.gpuVramUsed:
      return s.videoMemoryUsed;
    case Metrics.memUsed:
      return s.memoryUsed;
  }
  if (id.startsWith('mem.dimm')) {
    final slot = int.tryParse(id.substring('mem.dimm'.length));
    if (slot != null) return s.dimmTemperature(slot);
  }
  if (id.startsWith('alv2.g')) {
    final group = int.tryParse(id.substring('alv2.g'.length));
    if (group != null) return strings.common.groupName(group);
  }
  if (Metrics.isSsdTemp(id)) {
    return s.ssdTemperature(id.substring('ssd.'.length));
  }
  for (final def in [
    ...BoardSensorLayout.knownTemps,
    ...BoardSensorLayout.knownFans,
  ]) {
    if (def.id == id) return strings.monitoring.metricLabel(id, def.label);
  }
  return id;
}
