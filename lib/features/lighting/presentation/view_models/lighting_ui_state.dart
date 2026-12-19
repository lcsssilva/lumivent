import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/effects/effect_frame_feed.dart';
import '../../application/effects/html_effect_status.dart';
import '../../application/status/light_output_delivery.dart';
import '../../application/status/light_output_state.dart';
import '../../application/status/light_output_status.dart';
import '../../application/messages/lighting_status.dart';
import '../../domain/hardware_mode/fan_hardware_mode.dart';
import '../../domain/hardware_mode/hardware_equivalent.dart';
import '../../domain/effects/installed_effect.dart';
import '../../domain/light_device.dart';
import '../../domain/config/lighting_config.dart';
import 'device_output_phase.dart';

/// Everything the lighting view and its panels render: the configuration,
/// the installed effects, the live device and effect status, and the
/// selected device.
class LightingUiState {
  const LightingUiState({
    required this.config,
    required this.installedLibrary,
    required this.runnerStatus,
    required this.frames,
    this.status,
    this.fanGroupNames = const [],
    this.fanHardwareModes = const [],
    this.selectedDevice,
  });

  final LightingConfig config;

  /// The installed HTML effects as the library loads them.
  final AsyncValue<List<InstalledEffect>> installedLibrary;

  /// Status of the HTML effect being rendered.
  final HtmlEffectStatus runnerStatus;

  /// Frames of the HTML effect, drawn on the canvas preview.
  final EffectFrameFeed frames;

  /// Last device status from the engine (`null` until the first one).
  final LightingStatus? status;

  /// Names of the hub groups 0–3, empty when the user named none.
  final List<String> fanGroupNames;

  /// Firmware modes the AL V2 fan hub offers.
  final List<FanHardwareMode> fanHardwareModes;

  /// Device whose controls are shown; `null` shows the global effect.
  final LightDeviceId? selectedDevice;

  LightingUiState withSelectedDevice(LightDeviceId? device) => LightingUiState(
    config: config,
    installedLibrary: installedLibrary,
    runnerStatus: runnerStatus,
    frames: frames,
    status: status,
    fanGroupNames: fanGroupNames,
    fanHardwareModes: fanHardwareModes,
    selectedDevice: device,
  );

  /// Installed HTML effects, empty while the library loads or after a
  /// failure (the explore view reports library errors).
  List<InstalledEffect> get installedEffects =>
      installedLibrary.value ?? const [];

  /// Devices the view lists: every device except the hub ports without fans.
  List<LightDeviceId> get devices => [
    for (final id in LightDeviceId.values)
      if (!id.isFan || config.hasFans(id)) id,
  ];

  /// Output status of [device], `null` before the engine reports it.
  LightOutputStatus? deviceStatus(LightDeviceId device) =>
      status?.devices[device];

  /// What the screen says about [device]'s output. Ready devices are `sent`
  /// only after a write of the current configuration was accepted.
  DeviceOutputPhase outputPhase(LightDeviceId device) {
    if (!device.isSupported) return DeviceOutputPhase.unsupported;
    final output = deviceStatus(device);
    if (output == null) return DeviceOutputPhase.waiting;
    return switch (output.state) {
      LightOutputState.unavailable => DeviceOutputPhase.unavailable,
      LightOutputState.unsupported => DeviceOutputPhase.unsupported,
      LightOutputState.ok =>
        output.delivery == LightOutputDelivery.sent
            ? DeviceOutputPhase.sent
            : DeviceOutputPhase.pending,
    };
  }

  /// Whether the configuration turns [device] off (the global ARGB switch or
  /// the device's own switch): off on purpose, not a failure.
  bool isTurnedOff(LightDeviceId device) =>
      config.argbOff || !config.device(device).enabled;

  /// Canvas devices the engine hands to the firmware for the current effect.
  Set<LightDeviceId> get autoHardware => autoHardwareDevices(config);
}
