import 'package:flutter/foundation.dart' show listEquals;

import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart'
    show MetricUnit, dash, formatGiB, formatMetric, formatTemp;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_reading_ui_state.dart';
import 'dashboard_tone.dart';

/// GPU card: junction temperature with its history, usage, memory in use, and
/// power. The GPU fan belongs to the cooling card.
class DashboardGpuUiState {
  const DashboardGpuUiState({
    required this.loading,
    required this.stale,
    required this.unit,
    required this.junction,
    required this.junctionSeries,
    required this.usage,
    required this.power,
    required this.vramUsed,
    required this.vramTotal,
  });

  /// No sample yet.
  final bool loading;
  final bool stale;
  final TemperatureUnit unit;
  final DashboardReadingUiState junction;

  /// Junction history in °C, oldest first; `null` where there was no reading.
  final List<double?> junctionSeries;
  final DashboardReadingUiState usage;
  final DashboardReadingUiState power;
  final DashboardReadingUiState vramUsed;
  final DashboardReadingUiState vramTotal;

  DashboardTone get tone => stale
      ? DashboardTone.muted
      : junction.invalid
      ? DashboardTone.warning
      : DashboardTone.normal;

  String junctionText(AppStrings strings) =>
      junction.text(strings, (v) => formatTemp(v, unit));

  String usageText(AppStrings strings) => usage.text(
    strings,
    (v) => formatMetric(v, MetricUnit.percent, unit, strings),
  );

  String powerText(AppStrings strings) => power.text(
    strings,
    (v) => formatMetric(v, MetricUnit.watts, unit, strings),
  );

  /// "used / total", or the invalid word or a dash when either is unusable.
  String vramText(AppStrings strings) {
    if (vramUsed.invalid || vramTotal.invalid) {
      return strings.monitoring.invalidReading;
    }
    final used = vramUsed.value, total = vramTotal.value;
    if (used == null || total == null) return dash;
    return '${strings.decimal(used / (1 << 30), 1)} / '
        '${formatGiB(total, strings)}';
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardGpuUiState &&
      other.loading == loading &&
      other.stale == stale &&
      other.unit == unit &&
      other.junction == junction &&
      listEquals(other.junctionSeries, junctionSeries) &&
      other.usage == usage &&
      other.power == power &&
      other.vramUsed == vramUsed &&
      other.vramTotal == vramTotal;

  @override
  int get hashCode => Object.hash(
    loading,
    stale,
    unit,
    junction,
    Object.hashAll(junctionSeries),
    usage,
    power,
    vramUsed,
    vramTotal,
  );
}
