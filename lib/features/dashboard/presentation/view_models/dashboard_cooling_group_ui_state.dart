import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart' show MetricUnit, formatMetric;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_reading_ui_state.dart';
import 'dashboard_tone.dart';

/// One AL V2 hub group in the cooling card: its measured speed and what the
/// fan loop last sent.
class DashboardCoolingGroupUiState {
  const DashboardCoolingGroupUiState({
    required this.group,
    required this.name,
    required this.rpm,
    this.duty,
    this.failsafe = false,
  });

  /// Hub port, 0–3.
  final int group;

  /// Name the user gave the group; empty when it has none.
  final String name;
  final DashboardReadingUiState rpm;

  /// Duty (percent) sent in the last cycle; `null` when nothing was sent.
  final int? duty;

  /// The temperature source was lost for too long, so [duty] is the safe
  /// duty and not the curve.
  final bool failsafe;

  /// The fan reports 0 rpm (a reading, unlike [rpm] being missing).
  bool get stopped => rpm.value == 0;

  DashboardTone get tone => failsafe
      ? DashboardTone.warning
      : rpm.invalid
      ? DashboardTone.warning
      : rpm.missing
      ? DashboardTone.muted
      : DashboardTone.normal;

  String label(AppStrings strings) =>
      name.trim().isEmpty ? strings.common.groupName(group) : name.trim();

  /// Measured speed: "Stopped" for 0 rpm, "No reading" when absent.
  String rpmText(AppStrings strings, TemperatureUnit unit) => rpm.invalid
      ? strings.monitoring.invalidReading
      : rpm.missing
      ? strings.dashboard.noReading
      : stopped
      ? strings.dashboard.stopped
      : formatMetric(rpm.value, MetricUnit.rpm, unit, strings);

  /// Why the speed is what it is: the safe-speed fallback, else the duty.
  String? detailText(AppStrings strings) => failsafe
      ? strings.dashboard.safeSpeed
      : duty == null
      ? null
      : strings.dashboard.dutyValue(duty!);

  @override
  bool operator ==(Object other) =>
      other is DashboardCoolingGroupUiState &&
      other.group == group &&
      other.name == name &&
      other.rpm == rpm &&
      other.duty == duty &&
      other.failsafe == failsafe;

  @override
  int get hashCode => Object.hash(group, name, rpm, duty, failsafe);
}
