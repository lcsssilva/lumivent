import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/status_tone.dart';
import '../domain/device.dart';
import '../domain/device_info.dart';

extension DeviceStatusUi on DeviceStatus {
  /// Label of the status. A [lost] device (missing after having been
  /// connected in this session) reads as disconnected, not as never found.
  String label(AppStrings strings, {bool lost = false}) {
    final s = strings.devices;
    if (lost && this == DeviceStatus.missing) return s.disconnected;
    return switch (this) {
      DeviceStatus.ok => s.connected,
      DeviceStatus.missing => s.notFound,
      DeviceStatus.noPermission => s.noPermission,
      DeviceStatus.unavailable => s.unavailable,
      DeviceStatus.blocked => s.blocked,
      DeviceStatus.unsupported => s.unsupported,
      DeviceStatus.error => s.error,
    };
  }

  /// Tone of the status; a [lost] device is disconnected (a problem), not
  /// never found.
  StatusTone tone({bool lost = false}) => switch (this) {
    DeviceStatus.missing when lost => StatusTone.disconnected,
    DeviceStatus.ok => StatusTone.ok,
    DeviceStatus.missing || DeviceStatus.unsupported => StatusTone.neutral,
    DeviceStatus.noPermission ||
    DeviceStatus.unavailable ||
    DeviceStatus.blocked => StatusTone.warn,
    DeviceStatus.error => StatusTone.danger,
  };

  /// Color of the status, from its [tone].
  Color color(LumiventColors colors, {bool lost = false}) =>
      tone(lost: lost).color(colors);
}

/// Localized generic device name. The model (hardware) is not translated.
String deviceName(DeviceInfo device, AppStrings strings) {
  final s = strings.devices;
  return switch (device.label) {
    DeviceLabel.alv2Fans => s.alv2Fans,
    DeviceLabel.boardAndCase => s.boardAndCase,
    DeviceLabel.memoryModules => s.memoryModules,
    DeviceLabel.memoryModule => s.memoryModule(device.slot ?? 0),
    DeviceLabel.graphicsCard => s.graphicsCard,
  };
}

/// What the user can do about [DeviceInfo.issue], if any.
String? deviceIssue(DeviceInfo device, AppStrings strings) {
  final s = strings.devices;
  return switch (device.issue) {
    null => null,
    DeviceIssue.udevRules => s.udevRulesHint,
    DeviceIssue.fanUsbCable => s.fanUsbCableHint,
    DeviceIssue.motherboardRgb => s.motherboardRgbHint,
    DeviceIssue.memoryBus => s.memoryBusHint,
    DeviceIssue.gpuSsid => s.gpuSsidHint,
    DeviceIssue.unsafeAddress => s.unsafeAddressHint,
    DeviceIssue.noResponse => s.noResponse(device.issueArg ?? ''),
  };
}

/// Worst status of a device group (for the summary).
DeviceStatus worstStatus(Iterable<DeviceStatus> all) {
  const rank = [
    DeviceStatus.error,
    DeviceStatus.noPermission,
    DeviceStatus.unavailable,
    DeviceStatus.blocked,
    DeviceStatus.missing,
    DeviceStatus.unsupported,
    DeviceStatus.ok,
  ];
  return all.reduce((a, b) => rank.indexOf(a) <= rank.indexOf(b) ? a : b);
}

/// Worst device of a group and whether it is lost (see [lostDevicesProvider]):
/// a lost device ranks as a problem above a device that was never found.
({DeviceStatus status, bool lost}) worstDevice(
  Iterable<DeviceInfo> devices,
  Set<String> lostIds,
) {
  final status = worstStatus(devices.map((d) => d.status));
  return (
    status: status,
    lost:
        status == DeviceStatus.missing &&
        devices.any((d) => d.status == status && lostIds.contains(d.id)),
  );
}
