/// Whether the last write to an output was accepted.
enum RgbOutputState { ok, unavailable, unsupported }

/// Why an output has no lighting.
enum RgbOutputIssue { unsupported, hub, ite, gpu, ram, blocked }

/// Output state of one lighting device.
class RgbDeviceStatus {
  const RgbDeviceStatus({
    required this.device,
    required this.state,
    this.issue,
    this.args = const [],
  });

  /// Backend device id (`alv2Group1`, `gpu`, ...).
  final String device;
  final RgbOutputState state;
  final RgbOutputIssue? issue;

  /// Technical detail for [issue]; not translated.
  final List<String> args;
}
