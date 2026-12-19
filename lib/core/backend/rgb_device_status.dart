/// Whether the last write to an output was accepted.
enum RgbOutputState { ok, unavailable, unsupported }

/// Whether the current configuration was written to a ready device. There is
/// no "confirmed": no lighting device is read back, so `sent` only means the
/// system accepted the write.
enum RgbDelivery { pending, sent }

/// Why an output has no lighting.
enum RgbOutputIssue { unsupported, hub, ite, gpu, ram, blocked }

/// Output state of one lighting device.
class RgbDeviceStatus {
  const RgbDeviceStatus({
    required this.device,
    required this.state,
    this.issue,
    this.args = const [],
    this.delivery = RgbDelivery.pending,
  });

  /// Backend device id (`alv2Group1`, `gpu`, ...).
  final String device;
  final RgbOutputState state;
  final RgbOutputIssue? issue;

  /// Technical detail for [issue]; not translated.
  final List<String> args;

  /// Delivery of the current configuration; `pending` while the output is not
  /// `ok`, and for a payload that does not carry it.
  final RgbDelivery delivery;
}
