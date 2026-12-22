import 'fake_scenario.dart';

/// What one [FakeScenario] turns on or off. Pure data, so the simulation is
/// deterministic and the scenario is chosen in one place.
class FakeScenarioProfile {
  const FakeScenarioProfile({
    this.devicesConnected = true,
    this.gpuConnected = true,
    this.hubConnected = true,
    this.coolerConnected = true,
    this.sensorsReadable = true,
    this.telemetryRunning = true,
    this.fanStopped = false,
    this.invalidCpuReading = false,
    this.alertsFiring = false,
    this.pumpStops = false,
    this.hubFanStops = false,
    this.fanFailsafe = false,
    this.ssdWearing = false,
    this.ssdFailing = false,
    this.loseGpuAfter,
    this.rgbCommandsFail = false,
    this.fanCommandsFail = false,
    this.reconnectAfter,
  });

  /// Whether any device is detected at all.
  final bool devicesConnected;
  final bool gpuConnected;
  final bool hubConnected;

  /// Whether the pump/water cooler reading exists.
  final bool coolerConnected;

  /// Whether temperatures and RPM have a value.
  final bool sensorsReadable;

  /// Whether the backend emits periodic telemetry.
  final bool telemetryRunning;

  /// Hub fans report 0 RPM (stopped) instead of being unavailable.
  final bool fanStopped;

  /// The CPU temperature sensor reports an implausible value.
  final bool invalidCpuReading;

  /// Readings sit above the default alert limits and the GPU fan reads 0 rpm
  /// while hot.
  final bool alertsFiring;

  /// The pump (board CPU_FAN) reads 0 rpm after the first samples.
  final bool pumpStops;

  /// Hub group 2 reads 0 rpm after the first samples while its duty stays
  /// above zero.
  final bool hubFanStops;

  /// Hub group 1 reports the failsafe duty and no temperature.
  final bool fanFailsafe;

  /// The SSD has 7 % of its life left (caution).
  final bool ssdWearing;

  /// The SSD has no life left and a low available spare with its critical
  /// warning bit set.
  final bool ssdFailing;

  /// The GPU goes missing after this delay and stays missing (`null` =
  /// never).
  final Duration? loseGpuAfter;
  final bool rgbCommandsFail;
  final bool fanCommandsFail;

  /// Devices come back after this delay (`null` = never).
  final Duration? reconnectAfter;

  static FakeScenarioProfile of(FakeScenario scenario) => switch (scenario) {
    FakeScenario.allConnected => const FakeScenarioProfile(),
    FakeScenario.noDevices => const FakeScenarioProfile(
      devicesConnected: false,
      gpuConnected: false,
      hubConnected: false,
      coolerConnected: false,
      sensorsReadable: false,
      telemetryRunning: false,
    ),
    FakeScenario.gpuUnavailable => const FakeScenarioProfile(
      gpuConnected: false,
    ),
    FakeScenario.coolerDisconnected => const FakeScenarioProfile(
      coolerConnected: false,
    ),
    FakeScenario.fanStopped => const FakeScenarioProfile(fanStopped: true),
    FakeScenario.sensorWithoutReading => const FakeScenarioProfile(
      sensorsReadable: false,
    ),
    FakeScenario.invalidReading => const FakeScenarioProfile(
      invalidCpuReading: true,
    ),
    FakeScenario.telemetryStalled => const FakeScenarioProfile(
      telemetryRunning: false,
    ),
    FakeScenario.alertsFiring => const FakeScenarioProfile(alertsFiring: true),
    FakeScenario.pumpStopped => const FakeScenarioProfile(pumpStops: true),
    FakeScenario.hubFanStopped => const FakeScenarioProfile(hubFanStops: true),
    FakeScenario.fanFailsafe => const FakeScenarioProfile(fanFailsafe: true),
    FakeScenario.ssdWearing => const FakeScenarioProfile(ssdWearing: true),
    FakeScenario.ssdFailing => const FakeScenarioProfile(ssdFailing: true),
    FakeScenario.deviceLost => const FakeScenarioProfile(
      loseGpuAfter: Duration(seconds: 5),
    ),
    FakeScenario.backendUnavailable => const FakeScenarioProfile(
      devicesConnected: false,
      gpuConnected: false,
      hubConnected: false,
      coolerConnected: false,
      sensorsReadable: false,
      telemetryRunning: false,
    ),
    FakeScenario.rgbCommandFailure => const FakeScenarioProfile(
      rgbCommandsFail: true,
    ),
    FakeScenario.fanCommandFailure => const FakeScenarioProfile(
      fanCommandsFail: true,
    ),
    FakeScenario.recoveryAfterReconnect => const FakeScenarioProfile(
      devicesConnected: false,
      gpuConnected: false,
      hubConnected: false,
      coolerConnected: false,
      sensorsReadable: false,
      telemetryRunning: false,
      reconnectAfter: Duration(seconds: 10),
    ),
  };

  /// The profile after [loseGpuAfter]: the GPU is gone for good.
  FakeScenarioProfile get withoutGpu =>
      const FakeScenarioProfile(gpuConnected: false);

  /// The full profile used once a disconnected device comes back.
  FakeScenarioProfile get recovered => const FakeScenarioProfile();
}
