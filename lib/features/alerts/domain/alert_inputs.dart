import 'device_alert_input.dart';
import 'fan_group_alert_input.dart';
import 'ssd_alert_input.dart';

/// Everything the evaluator reads at one instant. Time is an explicit input,
/// so the rules are deterministic and testable without a clock.
class AlertInputs {
  const AlertInputs({
    required this.now,
    this.telemetryStale = false,
    this.cpuCelsius,
    this.gpuCelsius,
    this.ssds = const [],
    this.pumpRpm,
    this.pumpHasTurned = false,
    this.fanGroups = const [],
    this.gpuFanStoppedHot,
    this.devices = const [],
    this.fanHubAnswers,
  });

  final DateTime now;

  /// Sensor sampling stopped: readings are old.
  final bool telemetryStale;

  /// CPU Tctl; `null` when missing or implausible.
  final double? cpuCelsius;

  /// GPU junction; `null` when missing or implausible.
  final double? gpuCelsius;
  final List<SsdAlertInput> ssds;

  /// Pump speed; `null` when missing, implausible, or the board has no pump
  /// source.
  final double? pumpRpm;
  final bool pumpHasTurned;
  final List<FanGroupAlertInput> fanGroups;

  /// The GPU fan reads 0 rpm with a hot junction; `null` without a fan
  /// reading.
  final bool? gpuFanStoppedHot;
  final List<DeviceAlertInput> devices;

  /// The hub took the fan loop's last commands; `null` before its first cycle.
  final bool? fanHubAnswers;
}
