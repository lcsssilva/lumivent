import 'package:freezed_annotation/freezed_annotation.dart';

import 'alert_kind.dart';
import 'alert_threshold.dart';

part 'alerts_config.freezed.dart';

/// User settings of the alerts feature.
///
/// The model is a plain value object; reading tolerance and the JSON shape
/// live in `infrastructure/alerts_codec.dart`.
@freezed
abstract class AlertsConfig with _$AlertsConfig {
  const factory AlertsConfig({
    /// Master switch: off, nothing is evaluated and nothing is shown.
    @Default(true) bool enabled,

    /// Desktop notifications when an alert fires.
    @Default(true) bool notifications,

    /// CPU temperature (Tctl).
    @Default(AlertThreshold(celsius: 95)) AlertThreshold cpu,

    /// GPU hotspot (junction).
    @Default(AlertThreshold(celsius: 105)) AlertThreshold gpu,

    /// NVMe temperature.
    @Default(AlertThreshold(celsius: 75)) AlertThreshold ssd,

    /// Pump, hub fan, GPU fan, and safe-speed alerts.
    @Default(true) bool fanAlerts,

    /// Device lost and stalled telemetry alerts.
    @Default(true) bool deviceAlerts,

    /// SSD health and critical-warning alerts.
    @Default(true) bool ssdHealthAlerts,
  }) = _AlertsConfig;

  /// Lowest and highest threshold (°C) the user can set for a threshold kind:
  /// wide enough for different cooling setups, narrow enough to stay below
  /// the plausible sensor range (150 °C).
  static ({double min, double max}) limitsOf(AlertKind kind) => switch (kind) {
    AlertKind.cpuTemperature => (min: 60, max: 110),
    AlertKind.gpuTemperature => (min: 70, max: 125),
    AlertKind.ssdTemperature => (min: 50, max: 90),
    _ => throw ArgumentError.value(kind, 'kind', 'has no threshold'),
  };

  /// Keeps [celsius] inside [limitsOf]; a non-finite value is rejected by
  /// returning the default of [kind].
  static double clampCelsius(AlertKind kind, double celsius) {
    if (!celsius.isFinite) {
      return const AlertsConfig().thresholdOf(kind).celsius;
    }
    final limits = limitsOf(kind);
    return celsius.clamp(limits.min, limits.max);
  }
}

extension AlertsConfigX on AlertsConfig {
  /// The threshold of a threshold kind.
  AlertThreshold thresholdOf(AlertKind kind) => switch (kind) {
    AlertKind.cpuTemperature => cpu,
    AlertKind.gpuTemperature => gpu,
    AlertKind.ssdTemperature => ssd,
    _ => throw ArgumentError.value(kind, 'kind', 'has no threshold'),
  };

  /// Changes the enabled flag and/or the limit of a threshold kind; the limit
  /// is clamped to its allowed range.
  AlertsConfig withThreshold(AlertKind kind, {bool? enabled, double? celsius}) {
    final current = thresholdOf(kind);
    final next = current.copyWith(
      enabled: enabled ?? current.enabled,
      celsius: celsius == null
          ? current.celsius
          : AlertsConfig.clampCelsius(kind, celsius),
    );
    return switch (kind) {
      AlertKind.cpuTemperature => copyWith(cpu: next),
      AlertKind.gpuTemperature => copyWith(gpu: next),
      AlertKind.ssdTemperature => copyWith(ssd: next),
      _ => throw ArgumentError.value(kind, 'kind', 'has no threshold'),
    };
  }

  /// Whether the settings let [kind] be evaluated (the master switch is
  /// checked by the notifier).
  bool allows(AlertKind kind) => switch (kind) {
    AlertKind.cpuTemperature => cpu.enabled,
    AlertKind.gpuTemperature => gpu.enabled,
    AlertKind.ssdTemperature => ssd.enabled,
    AlertKind.pumpStopped ||
    AlertKind.fanStopped ||
    AlertKind.gpuFanStopped ||
    AlertKind.fanFailsafe => fanAlerts,
    AlertKind.ssdHealthCaution ||
    AlertKind.ssdHealthBad ||
    AlertKind.ssdCriticalWarning => ssdHealthAlerts,
    AlertKind.deviceLost || AlertKind.telemetryStalled => deviceAlerts,
  };
}
