/// Simulated backend scenarios.
///
/// Only the simulated backend uses them; the real backend never reports a
/// scenario. The name is stable because it is selected with
/// `LUMIVENT_SCENARIO`.
enum FakeScenario {
  /// Every supported device connected and healthy.
  allConnected,

  /// No device detected.
  noDevices,

  /// Everything except the GPU.
  gpuUnavailable,

  /// Everything except the water cooler/pump reading.
  coolerDisconnected,

  /// The fan hub reports a stopped fan as 0 RPM.
  fanStopped,

  /// Devices exist but sensors have no reading.
  sensorWithoutReading,

  /// The CPU temperature sensor answers an impossible value (255 °C).
  invalidReading,

  /// Telemetry stops after the first sample, so the values go stale.
  telemetryStalled,

  /// Hot CPU, GPU, and SSD readings plus a stopped GPU fan, so alerts fire
  /// after their hold times.
  alertsFiring,

  /// The pump (board CPU_FAN) turns for its first five samples, then reads
  /// 0 rpm, so the pump alert fires after its hold time.
  pumpStopped,

  /// Hub fans turn for five samples, then group 2 reads 0 rpm while the hub
  /// is still commanded to run it, so the stopped-fan alert fires. Unlike
  /// [fanStopped], the fan status keeps a duty above the stop duty.
  hubFanStopped,

  /// Hub group 1 lost its temperature source and runs the safe duty, so the
  /// failsafe alert fires.
  fanFailsafe,

  /// The SSD has little life left (caution), without a critical warning.
  ssdWearing,

  /// The SSD has no life left, its spare is below the threshold, and it
  /// reports the available-spare critical warning.
  ssdFailing,

  /// Everything starts connected; the GPU goes missing a few seconds later
  /// and does not come back.
  deviceLost,

  /// The backend does not answer.
  backendUnavailable,

  /// RGB commands are refused by the controller.
  rgbCommandFailure,

  /// Fan commands are refused by the hub.
  fanCommandFailure,

  /// Devices start missing and come back after a few seconds.
  recoveryAfterReconnect,
}

/// Selects a scenario by its stable name; unknown or missing names fall back
/// to [FakeScenario.allConnected].
FakeScenario fakeScenarioByName(String? name) {
  if (name == null) return FakeScenario.allConnected;
  for (final scenario in FakeScenario.values) {
    if (scenario.name == name) return scenario;
  }
  return FakeScenario.allConnected;
}
