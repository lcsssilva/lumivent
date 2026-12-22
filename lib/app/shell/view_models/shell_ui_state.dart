import '../../../features/devices/devices.dart';
import '../../../features/monitoring/monitoring.dart';
import '../../../features/preferences/preferences.dart';

/// What the shell frame shows around the current page: the top-bar readings
/// and ARGB switch, and the sidebar device summary.
class ShellUiState {
  const ShellUiState({
    required this.temperatureUnit,
    required this.argbOff,
    required this.simulated,
    this.latestSensors,
    this.sensorsStale = false,
    this.devices,
    this.lostDevices = const {},
    this.activeAlerts = 0,
    this.engineLost = false,
  });

  final TemperatureUnit temperatureUnit;

  /// Whether all ARGB is off.
  final bool argbOff;

  /// Whether the simulated backend is answering instead of the hardware.
  final bool simulated;

  /// Latest sensor reading, `null` before the first one.
  final SensorSample? latestSensors;

  /// Sampling stopped: [latestSensors] is old.
  final bool sensorsStale;

  /// Last device detection, `null` while the first scan runs.
  final DeviceSnapshot? devices;

  /// Ids of the devices that disappeared during this session.
  final Set<String> lostDevices;

  /// Active alerts shown as the badge next to the Alerts destination.
  final int activeAlerts;

  /// The hardware engine died; nothing is controlled until a restart.
  final bool engineLost;
}
