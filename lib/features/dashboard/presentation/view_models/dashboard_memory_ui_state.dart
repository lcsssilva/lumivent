import 'package:flutter/foundation.dart' show listEquals;

import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart' show dash, formatGiB, formatTemp;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_reading_ui_state.dart';
import '../../../../core/ui/status_tone.dart';

/// Memory card: RAM in use and, when the modules report it, their temperature.
class DashboardMemoryUiState {
  const DashboardMemoryUiState({
    required this.loading,
    required this.stale,
    required this.unit,
    required this.used,
    required this.total,
    required this.dimmTemps,
  });

  /// No sample yet.
  final bool loading;
  final bool stale;
  final TemperatureUnit unit;
  final DashboardReadingUiState used;
  final DashboardReadingUiState total;

  /// Temperature of each module that has ever reported one.
  final List<DashboardReadingUiState> dimmTemps;

  StatusTone get tone => stale
      ? StatusTone.neutral
      : used.invalid || total.invalid
      ? StatusTone.warn
      : StatusTone.ok;

  /// Share of the memory in use, 0–100; `null` without both readings.
  double? get percent {
    final u = used.value, t = total.value;
    return u == null || t == null || t <= 0 ? null : u / t * 100;
  }

  String usedText(AppStrings strings) =>
      used.text(strings, (v) => formatGiB(v, strings));

  /// "of 32.0 GiB · 28 %", `null` without both readings.
  String? ofTotalText(AppStrings strings) {
    final p = percent, t = total.value;
    return p == null || t == null
        ? null
        : strings.monitoring.memoryOf(formatGiB(t, strings), p.round());
  }

  /// Whether any module reported a temperature, valid or not.
  bool get hasDimmTemps => dimmTemps.any((r) => !r.missing);

  /// The hottest module temperature; the invalid word when every answer was
  /// implausible; a dash otherwise.
  String dimmTempText(AppStrings strings) {
    final values = [for (final r in dimmTemps) ?r.value];
    if (values.isNotEmpty) {
      return formatTemp(values.reduce((a, b) => a > b ? a : b), unit);
    }
    return dimmTemps.any((r) => r.invalid)
        ? strings.monitoring.invalidReading
        : dash;
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardMemoryUiState &&
      other.loading == loading &&
      other.stale == stale &&
      other.unit == unit &&
      other.used == used &&
      other.total == total &&
      listEquals(other.dimmTemps, dimmTemps);

  @override
  int get hashCode =>
      Object.hash(loading, stale, unit, used, total, Object.hashAll(dimmTemps));
}
