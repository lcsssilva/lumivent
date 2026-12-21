import 'alert_area.dart';

/// What the evaluator needs to know about one detected device.
class DeviceAlertInput {
  const DeviceAlertInput({
    required this.id,
    required this.name,
    required this.connected,
    required this.area,
  });

  final String id;

  /// Hardware model; data, not translated.
  final String name;

  /// The device answers (`DeviceStatus.ok`).
  final bool connected;
  final AlertArea area;
}
