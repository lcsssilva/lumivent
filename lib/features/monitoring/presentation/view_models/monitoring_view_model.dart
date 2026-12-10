import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../preferences/preferences.dart';
import '../../application/monitoring_notifier.dart';
import '../../application/sensors_stale_notifier.dart';
import '../../domain/metrics.dart';
import '../../domain/sensor_history.dart';
import '../../domain/ssd_info.dart';
import '../sensor_format.dart';

/// Readings shown by the monitoring view, in the user's temperature unit.
/// The view has no actions, so this is an immutable presentation model;
/// text that depends on the language takes the catalog of the widget tree.
class MonitoringViewModel {
  const MonitoringViewModel({
    required this.history,
    required this.temperatureUnit,
    this.stale = false,
    this.ssds,
    this.ssdsReadAt,
  });

  final SensorHistory history;
  final TemperatureUnit temperatureUnit;

  /// Sampling stopped: the values shown are old, not current.
  final bool stale;

  /// NVMe drives, `null` until the first SSD reading.
  final List<SsdInfo>? ssds;
  final DateTime? ssdsReadAt;

  /// Latest value of metric [id], `null` without a reading.
  double? now(String id) => history.latest?[id];

  /// Whether the latest sample flagged metric [id] as implausible.
  bool isInvalid(String id) => history.latest?.isInvalid(id) ?? false;

  /// Latest temperature of metric [id], formatted; an implausible reading is
  /// named as such, no reading is a dash.
  String temp(String id, AppStrings strings) => isInvalid(id)
      ? strings.monitoring.invalidReading
      : formatTemp(now(id), temperatureUnit);

  /// A temperature given in °C, formatted (chart labels).
  String tempLabel(double celsius) => formatTemp(celsius, temperatureUnit);

  /// Latest value of metric [id] in [unit], formatted for [strings].
  String metric(String id, MetricUnit unit, AppStrings strings) => isInvalid(id)
      ? strings.monitoring.invalidReading
      : formatMetric(now(id), unit, temperatureUnit, strings);
}

final monitoringViewModelProvider = Provider.autoDispose<MonitoringViewModel>((
  ref,
) {
  final monitoring = ref.watch(monitoringProvider);
  return MonitoringViewModel(
    history: monitoring.history,
    temperatureUnit: ref.watch(
      preferencesProvider.select((p) => p.temperatureUnit),
    ),
    stale: ref.watch(sensorsStaleProvider),
    ssds: monitoring.ssds,
    ssdsReadAt: monitoring.ssdsReadAt,
  );
});
