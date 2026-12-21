// User-facing names and colors for the Hardware screens. The catalogs own the
// text; this file only maps values to the matching catalog entry.

import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/status_tone.dart';
import '../../lighting/lighting.dart' show LightOutputState;
import 'view_models/hardware_capability.dart';
import 'view_models/hardware_capability_ui_state.dart';
import 'view_models/hardware_component_id.dart';
import 'view_models/hardware_sensor_status.dart';

String componentName(AppStrings strings, HardwareComponentId id) {
  final s = strings.hardware;
  return switch (id) {
    HardwareComponentId.cpu => s.cpu,
    HardwareComponentId.gpu => s.gpu,
    HardwareComponentId.motherboard => s.motherboard,
    HardwareComponentId.memory => s.memory,
    HardwareComponentId.storage => s.storage,
    HardwareComponentId.fanHub => s.fanHub,
  };
}

IconData componentIcon(HardwareComponentId id) => switch (id) {
  HardwareComponentId.cpu => Icons.memory_outlined,
  HardwareComponentId.gpu => Icons.videogame_asset_outlined,
  HardwareComponentId.motherboard => Icons.developer_board_outlined,
  HardwareComponentId.memory => Icons.storage_outlined,
  HardwareComponentId.storage => Icons.save_outlined,
  HardwareComponentId.fanHub => Icons.toys_outlined,
};

String sensorStatusLabel(AppStrings strings, HardwareSensorStatus status) {
  final s = strings.hardware;
  return switch (status) {
    HardwareSensorStatus.waiting => s.sensorsWaiting,
    HardwareSensorStatus.noReading => s.sensorsNoReading,
    HardwareSensorStatus.stale => s.sensorsStale,
    HardwareSensorStatus.live => s.sensorsLive,
  };
}

StatusTone sensorStatusTone(HardwareSensorStatus status) => switch (status) {
  HardwareSensorStatus.live => StatusTone.ok,
  HardwareSensorStatus.stale => StatusTone.warn,
  HardwareSensorStatus.waiting ||
  HardwareSensorStatus.noReading => StatusTone.neutral,
};

Color sensorStatusColor(LumiventColors colors, HardwareSensorStatus status) =>
    sensorStatusTone(status).color(colors);

String capabilityLabel(AppStrings strings, HardwareCapability capability) {
  final s = strings.hardware;
  return switch (capability) {
    HardwareCapability.temperature => s.capTemperature,
    HardwareCapability.fanSpeed => s.capFanSpeed,
    HardwareCapability.usage => s.capUsage,
    HardwareCapability.clock => s.capClock,
    HardwareCapability.power => s.capPower,
    HardwareCapability.memoryUsage => s.capMemoryUsage,
    HardwareCapability.storageHealth => s.capStorageHealth,
    HardwareCapability.fanControl => s.capFanControl,
    HardwareCapability.lighting => s.capLighting,
    HardwareCapability.hardwareEffects => s.capHardwareEffects,
  };
}

String outputStateLabel(AppStrings strings, LightOutputState state) {
  final s = strings.hardware;
  return switch (state) {
    LightOutputState.ok => s.outputAvailable,
    LightOutputState.unavailable => s.outputUnavailable,
    LightOutputState.unsupported => s.outputUnsupported,
  };
}

StatusTone outputStateTone(LightOutputState state) => switch (state) {
  LightOutputState.ok => StatusTone.ok,
  LightOutputState.unavailable => StatusTone.warn,
  LightOutputState.unsupported => StatusTone.neutral,
};

Color outputStateColor(LumiventColors colors, LightOutputState state) =>
    outputStateTone(state).color(colors);

/// The capability name, saying so when it cannot be used now.
String capabilityText(AppStrings strings, HardwareCapabilityUiState c) {
  final name = capabilityLabel(strings, c.capability);
  return c.usable ? name : strings.hardware.capabilityUnavailable(name);
}
