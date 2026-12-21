import 'alert_severity.dart';

/// A condition the app watches, with the timing rules that keep it from
/// flapping.
///
/// Every kind reads data that already exists: sensors (1 s period), the fan
/// loop (1 s), the device scan, and SSD SMART (60 s). Durations are chosen
/// against those cadences:
///
/// - a temperature or fan reading arrives every second, so holding it for
///   [fireAfter] counts real, repeated readings;
/// - SMART data arrives every 60 s and is a state reported by the drive, not a
///   noisy reading, so SMART alerts fire on the first reading (zero hold)
///   instead of waiting several minutes;
/// - the stale-telemetry flag already waits three missed samples, so the
///   stalled alert adds no hold of its own.
enum AlertKind {
  /// CPU Tctl at or above the user's threshold.
  cpuTemperature(AlertSeverity.critical, Duration(seconds: 30), _settle),

  /// GPU hotspot (junction) at or above the user's threshold.
  gpuTemperature(AlertSeverity.critical, Duration(seconds: 30), _settle),

  /// NVMe temperature at or above the user's threshold.
  ssdTemperature(AlertSeverity.warning, Duration(seconds: 30), _settle),

  /// The AIO pump read positive earlier and now reads 0 rpm.
  pumpStopped(AlertSeverity.critical, Duration(seconds: 10), _settle),

  /// A hub fan group that has turned is commanded to spin and reads 0 rpm.
  fanStopped(AlertSeverity.warning, Duration(seconds: 10), _settle),

  /// The GPU fan reads 0 rpm while the junction is hot.
  gpuFanStopped(AlertSeverity.critical, Duration(seconds: 10), _settle),

  /// A fan group runs on the safe speed because its temperature source was
  /// lost (the fan loop already waited its own grace period).
  fanFailsafe(AlertSeverity.warning, Duration(seconds: 5), _settle),

  /// SSD health is "caution" (remaining life 10 % or less).
  ssdHealthCaution(AlertSeverity.warning, Duration.zero, Duration.zero),

  /// SSD health is "bad" (no remaining life).
  ssdHealthBad(AlertSeverity.critical, Duration.zero, Duration.zero),

  /// The drive reports NVMe critical-warning bits.
  ssdCriticalWarning(AlertSeverity.critical, Duration.zero, Duration.zero),

  /// A device that was connected in this session is not any more.
  deviceLost(AlertSeverity.warning, Duration(seconds: 5), _settle),

  /// Sensor sampling stopped.
  telemetryStalled(AlertSeverity.warning, Duration.zero, _settle);

  const AlertKind(this.severity, this.fireAfter, this.clearAfter);

  final AlertSeverity severity;

  /// How long the condition must hold before the alert fires.
  final Duration fireAfter;

  /// How long the recovery must hold before the alert clears.
  final Duration clearAfter;

  /// Whether this kind compares a reading with a user threshold.
  bool get hasThreshold =>
      this == cpuTemperature ||
      this == gpuTemperature ||
      this == ssdTemperature;
}

const _settle = Duration(seconds: 5);

/// A temperature alert clears only this far below its threshold, so a reading
/// hovering around the limit does not fire and clear repeatedly.
const alertHysteresisCelsius = 3.0;
