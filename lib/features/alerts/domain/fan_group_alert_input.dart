/// What the evaluator needs to know about one hub fan group.
class FanGroupAlertInput {
  const FanGroupAlertInput({
    required this.group,
    required this.name,
    this.rpm,
    this.hasTurned = false,
    this.commanded,
    this.failsafe,
  });

  final int group;

  /// Name the user gave the group; empty without one.
  final String name;

  /// Measured speed; `null` without a plausible reading.
  final double? rpm;

  /// The group read a positive speed earlier (history of the sensors).
  final bool hasTurned;

  /// The fan loop asks the fan to turn (duty above the stop duty); `false` for
  /// a group deliberately stopped (start/stop) and `null` when the loop sent
  /// no duty.
  final bool? commanded;

  /// The group runs on the safe speed; `null` when the loop reported nothing.
  final bool? failsafe;
}
