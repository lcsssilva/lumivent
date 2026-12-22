import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;

/// Sensor readings shown in a component's detail, in the user's temperature
/// unit. Text that depends on the language takes the catalog of the widget
/// tree.
class HardwareReadingsUiState {
  const HardwareReadingsUiState({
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

  /// No sample has arrived yet: nothing can be called missing.
  bool get waiting => history.latest == null;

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

  @override
  bool operator ==(Object other) =>
      other is HardwareReadingsUiState &&
      identical(other.history, history) &&
      other.temperatureUnit == temperatureUnit &&
      other.stale == stale &&
      identical(other.ssds, ssds) &&
      other.ssdsReadAt == ssdsReadAt;

  @override
  int get hashCode => Object.hash(
    identityHashCode(history),
    temperatureUnit,
    stale,
    identityHashCode(ssds),
    ssdsReadAt,
  );
}
