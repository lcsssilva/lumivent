import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;

/// One metric of the History screen: its figures over the range and the
/// buckets for its chart, in the user's temperature unit.
class HistoryMetricUiState {
  const HistoryMetricUiState({
    required this.id,
    required this.unit,
    required this.stats,
    required this.points,
    required this.windowStart,
    required this.windowEnd,
    required this.temperatureUnit,
    this.current,
    this.currentInvalid = false,
  });

  final String id;
  final MetricUnit unit;

  /// Minimum, maximum, and count-weighted average over the range.
  final MetricStats stats;

  /// One point per bucket with a reading; time without readings has none.
  final List<SensorTrendPoint> points;

  /// The time span the chart covers.
  final DateTime windowStart;
  final DateTime windowEnd;
  final TemperatureUnit temperatureUnit;

  /// The latest reading, `null` without one now.
  final double? current;

  /// The latest sample flagged the metric as implausible.
  final bool currentInvalid;

  /// [value] in this metric's unit, formatted for [strings].
  String format(double value, AppStrings strings) =>
      formatMetric(value, unit, temperatureUnit, strings);

  /// The latest reading; an implausible one is named as such, none is a dash.
  String currentText(AppStrings strings) => currentInvalid
      ? strings.monitoring.invalidReading
      : formatMetric(current, unit, temperatureUnit, strings);

  String minText(AppStrings strings) => format(stats.min, strings);
  String averageText(AppStrings strings) => format(stats.average, strings);
  String maxText(AppStrings strings) => format(stats.max, strings);
}
