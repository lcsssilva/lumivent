import 'package:freezed_annotation/freezed_annotation.dart';

import 'device.dart';

part 'device_info.freezed.dart';

/// Immutable device snapshot, safe to send between isolates.
@freezed
abstract class DeviceInfo with _$DeviceInfo {
  const DeviceInfo._();

  const factory DeviceInfo({
    /// Stable between runs (used by configuration in future phases).
    required String id,
    required DeviceKind kind,
    required DeviceLabel label,

    /// Memory slot for [DeviceLabel.memoryModule] (1-based).
    int? slot,
    required String model,
    required DeviceStatus status,

    /// Firmware, node path, or a neutral technical error.
    String? detail,

    /// Actionable issue and its data (for example the bus that did not
    /// respond).
    DeviceIssue? issue,
    String? issueArg,

    /// What the driver can do with this device. Listed even when [status] is
    /// not [DeviceStatus.ok]; use [supports] to know what is usable now.
    @Default(<DeviceCapability>{}) Set<DeviceCapability> capabilities,
  }) = _DeviceInfo;

  /// Whether [capability] is usable now: the driver offers it and the device
  /// is [DeviceStatus.ok].
  bool supports(DeviceCapability capability) =>
      status == DeviceStatus.ok && capabilities.contains(capability);
}
