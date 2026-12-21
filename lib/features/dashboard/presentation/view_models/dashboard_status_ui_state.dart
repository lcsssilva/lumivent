import '../../../../core/i18n/app_strings.dart';
import 'dashboard_tone.dart';

/// The overview strip: whether the sensors are live and how many detected
/// devices have a problem.
class DashboardStatusUiState {
  const DashboardStatusUiState({
    required this.hasSample,
    required this.stale,
    required this.devicesKnown,
    required this.deviceCount,
    required this.problemCount,
  });

  /// At least one sensor sample has arrived.
  final bool hasSample;

  /// Sampling stopped: the values are old.
  final bool stale;

  /// The first device scan has finished.
  final bool devicesKnown;

  /// Detected devices: every device except those never found (missing and
  /// never connected in this session). A device that was lost counts.
  final int deviceCount;

  /// Detected devices whose status is not "connected", lost ones included.
  final int problemCount;

  /// No sample yet.
  bool get loading => !hasSample;

  DashboardTone get sensorsTone =>
      !hasSample || stale ? DashboardTone.muted : DashboardTone.normal;

  DashboardTone get devicesTone => !devicesKnown || deviceCount == 0
      ? DashboardTone.muted
      : problemCount > 0
      ? DashboardTone.warning
      : DashboardTone.normal;

  String sensorsText(AppStrings strings) => !hasSample
      ? strings.dashboard.waitingFirstReading
      : stale
      ? strings.dashboard.sensorsStale
      : strings.dashboard.sensorsLive;

  String devicesText(AppStrings strings) => !devicesKnown
      ? strings.shell.detecting
      : deviceCount == 0
      ? strings.dashboard.devicesNone
      : problemCount > 0
      ? strings.dashboard.devicesNeedAttention(problemCount, deviceCount)
      : strings.dashboard.devicesAllConnected(deviceCount);

  @override
  bool operator ==(Object other) =>
      other is DashboardStatusUiState &&
      other.hasSample == hasSample &&
      other.stale == stale &&
      other.devicesKnown == devicesKnown &&
      other.deviceCount == deviceCount &&
      other.problemCount == problemCount;

  @override
  int get hashCode =>
      Object.hash(hasSample, stale, devicesKnown, deviceCount, problemCount);
}
