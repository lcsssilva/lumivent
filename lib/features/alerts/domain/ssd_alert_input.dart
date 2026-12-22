import 'ssd_alert_health.dart';

/// What the evaluator needs to know about one NVMe drive.
class SsdAlertInput {
  const SsdAlertInput({
    required this.controller,
    required this.name,
    this.celsius,
    this.health,
    this.hasCriticalWarning,
  });

  /// `nvme0`, `nvme1`…
  final String controller;
  final String name;

  /// Temperature now; `null` without a reading.
  final double? celsius;

  /// `null` without fresh SMART data.
  final SsdAlertHealth? health;

  /// Whether the NVMe critical-warning byte is not zero; `null` without fresh
  /// SMART data.
  final bool? hasCriticalWarning;
}
