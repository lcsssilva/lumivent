import 'package:flutter/foundation.dart' show listEquals;

import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart'
    show GpuFanState, MetricUnit, formatMetric;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_cooling_group_ui_state.dart';
import 'dashboard_reading_ui_state.dart';
import 'dashboard_tone.dart';

/// Cooling card: the hub fan groups, the AIO pump, and the GPU fan.
class DashboardCoolingUiState {
  const DashboardCoolingUiState({
    required this.stale,
    required this.unit,
    required this.groups,
    required this.hubOk,
    required this.pump,
    required this.gpuFan,
    required this.gpuFanState,
  });

  final bool stale;
  final TemperatureUnit unit;

  /// Hub groups with a fan, in port order.
  final List<DashboardCoolingGroupUiState> groups;

  /// The hub accepted the last cycle; `null` until the fan loop reports.
  final bool? hubOk;

  /// Motherboard CPU_FAN, where the AIO pump is connected.
  final DashboardReadingUiState pump;
  final DashboardReadingUiState gpuFan;

  /// The GPU fan judged against the junction temperature (zero-fan idle is
  /// normal; stopped while hot is a fault).
  final GpuFanState gpuFanState;

  /// No hub group has a fan to show.
  bool get empty => groups.isEmpty;

  DashboardTone get tone => stale
      ? DashboardTone.muted
      : hubOk == false || gpuFanState == GpuFanState.stoppedHot
      ? DashboardTone.danger
      : groups.any((g) => g.failsafe)
      ? DashboardTone.warning
      : DashboardTone.normal;

  DashboardTone get pumpTone => pump.invalid || pump.value == 0
      ? DashboardTone.warning
      : pump.missing
      ? DashboardTone.muted
      : DashboardTone.normal;

  DashboardTone get gpuFanTone => switch (gpuFanState) {
    GpuFanState.stoppedHot => DashboardTone.danger,
    GpuFanState.unknown =>
      gpuFan.invalid ? DashboardTone.warning : DashboardTone.muted,
    _ => DashboardTone.normal,
  };

  String pumpText(AppStrings strings) => _rpmText(pump, strings);

  String gpuFanText(AppStrings strings) => switch (gpuFanState) {
    GpuFanState.zeroFan => strings.monitoring.fanStoppedZeroFan,
    GpuFanState.stoppedHot => strings.monitoring.fanStoppedHot,
    _ => _rpmText(gpuFan, strings),
  };

  String _rpmText(DashboardReadingUiState rpm, AppStrings strings) =>
      rpm.invalid
      ? strings.monitoring.invalidReading
      : rpm.missing
      ? strings.dashboard.noReading
      : rpm.value == 0
      ? strings.dashboard.stopped
      : formatMetric(rpm.value, MetricUnit.rpm, unit, strings);

  @override
  bool operator ==(Object other) =>
      other is DashboardCoolingUiState &&
      other.stale == stale &&
      other.unit == unit &&
      listEquals(other.groups, groups) &&
      other.hubOk == hubOk &&
      other.pump == pump &&
      other.gpuFan == gpuFan &&
      other.gpuFanState == gpuFanState;

  @override
  int get hashCode => Object.hash(
    stale,
    unit,
    Object.hashAll(groups),
    hubOk,
    pump,
    gpuFan,
    gpuFanState,
  );
}
