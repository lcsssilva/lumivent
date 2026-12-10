/// State of one fan group in the last control cycle.
///
/// Mirrors what the fan loop reports and nothing else. A value the backend
/// could not obtain is `null`, never zero.
class FanGroupTelemetry {
  const FanGroupTelemetry({
    required this.group,
    this.temperature,
    this.rawTemperature,
    this.targetRpm,
    this.duty,
    this.failsafe = false,
  });

  final int group;

  /// Average temperature the curve used; `null` when there was no reading.
  final double? temperature;

  /// Raw reading of the temperature source in this cycle.
  final double? rawTemperature;

  /// RPM the curve requested.
  final int? targetRpm;

  /// Duty (percent) sent; `null` when nothing was sent.
  final int? duty;

  /// The temperature source was lost long enough that [duty] is the safe duty,
  /// not the curve.
  final bool failsafe;
}
