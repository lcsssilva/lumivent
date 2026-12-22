import 'package:flutter/foundation.dart' show listEquals;

import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart'
    show MetricUnit, formatMetric, formatTemp;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_reading_ui_state.dart';
import '../../../../core/ui/status_tone.dart';

/// CPU card: Tctl temperature with its history, usage, and average clock.
class DashboardCpuUiState {
  const DashboardCpuUiState({
    required this.loading,
    required this.stale,
    required this.unit,
    required this.temp,
    required this.tempSeries,
    required this.usage,
    required this.clock,
  });

  /// No sample yet.
  final bool loading;
  final bool stale;
  final TemperatureUnit unit;
  final DashboardReadingUiState temp;

  /// Tctl history in °C, oldest first; `null` where there was no reading.
  final List<double?> tempSeries;
  final DashboardReadingUiState usage;
  final DashboardReadingUiState clock;

  StatusTone get tone => stale
      ? StatusTone.neutral
      : temp.invalid
      ? StatusTone.warn
      : StatusTone.ok;

  String tempText(AppStrings strings) =>
      temp.text(strings, (v) => formatTemp(v, unit));

  String usageText(AppStrings strings) => usage.text(
    strings,
    (v) => formatMetric(v, MetricUnit.percent, unit, strings),
  );

  String clockText(AppStrings strings) => clock.text(
    strings,
    (v) => formatMetric(v, MetricUnit.megahertz, unit, strings),
  );

  @override
  bool operator ==(Object other) =>
      other is DashboardCpuUiState &&
      other.loading == loading &&
      other.stale == stale &&
      other.unit == unit &&
      other.temp == temp &&
      listEquals(other.tempSeries, tempSeries) &&
      other.usage == usage &&
      other.clock == clock;

  @override
  int get hashCode => Object.hash(
    loading,
    stale,
    unit,
    temp,
    Object.hashAll(tempSeries),
    usage,
    clock,
  );
}
