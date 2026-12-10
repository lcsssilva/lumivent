import 'fan_group_telemetry.dart';

/// Result of one fan loop cycle: the groups and the hub state.
class FansTelemetry {
  const FansTelemetry({
    required this.groups,
    required this.hubOk,
    this.syncOff = false,
  });

  final List<FanGroupTelemetry> groups;

  /// The hub accepted this cycle's packets.
  final bool hubOk;

  /// The motherboard RPM sync was turned off by this session.
  final bool syncOff;
}
