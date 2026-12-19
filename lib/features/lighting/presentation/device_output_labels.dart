// Text, color and icon of a device output phase, shared by the device strip
// and the selected-device note so both say the same thing.

import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/ui/lumivent_colors.dart';
import 'view_models/device_output_phase.dart';

/// Short label shown next to the status icon, or `null` when there is nothing
/// to add to the dot (not reported yet, no driver).
String? outputPhaseLabel(AppStrings strings, DeviceOutputPhase phase) {
  final l = strings.lighting;
  return switch (phase) {
    DeviceOutputPhase.waiting || DeviceOutputPhase.unsupported => null,
    DeviceOutputPhase.unavailable => l.unavailable,
    DeviceOutputPhase.pending => l.deliveryPending,
    DeviceOutputPhase.sent => l.deliverySent,
  };
}

/// Explanation for pending and sent; other phases explain themselves with the
/// engine's issue text.
String? outputPhaseHint(AppStrings strings, DeviceOutputPhase phase) =>
    switch (phase) {
      DeviceOutputPhase.pending => strings.lighting.deliveryPendingHint,
      DeviceOutputPhase.sent => strings.lighting.deliverySentHint,
      _ => null,
    };

Color outputPhaseColor(LumiventColors colors, DeviceOutputPhase phase) =>
    switch (phase) {
      DeviceOutputPhase.waiting ||
      DeviceOutputPhase.unsupported => colors.muted,
      DeviceOutputPhase.unavailable => colors.danger,
      DeviceOutputPhase.pending => colors.warn,
      DeviceOutputPhase.sent => colors.ok,
    };

/// Icon that repeats the phase so color is never the only signal.
IconData outputPhaseIcon(DeviceOutputPhase phase) => switch (phase) {
  DeviceOutputPhase.waiting => Icons.hourglass_empty,
  DeviceOutputPhase.unsupported => Icons.block,
  DeviceOutputPhase.unavailable => Icons.error_outline,
  DeviceOutputPhase.pending => Icons.sync,
  DeviceOutputPhase.sent => Icons.check_circle_outline,
};
