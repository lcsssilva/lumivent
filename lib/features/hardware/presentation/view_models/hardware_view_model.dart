import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../devices/devices.dart'
    show devicesProvider, lostDevicesProvider;
import '../../../monitoring/monitoring.dart'
    show monitoringProvider, sensorsStaleProvider;
import 'hardware_component_id.dart';
import 'hardware_component_ui_state.dart';
import 'hardware_ui_state.dart';

/// The Hardware list has no actions (opening a component is the router's job),
/// so its ViewModel is an immutable value rebuilt when a source changes; each
/// row compares its own component and rebuilds only when that differs.
final hardwareViewModelProvider = Provider.autoDispose<HardwareUiState>((ref) {
  final monitoring = ref.watch(monitoringProvider);
  final stale = ref.watch(sensorsStaleProvider);
  final snapshot = ref.watch(devicesProvider);
  final lost = ref.watch(lostDevicesProvider);
  return HardwareUiState(
    stale: stale,
    conflicts: snapshot?.conflicts ?? const [],
    components: [
      for (final id in HardwareComponentId.values)
        HardwareComponentUiState.of(
          id,
          history: monitoring.history,
          stale: stale,
          devices: snapshot?.devices,
          ssds: monitoring.ssds,
          lostDevices: lost,
        ),
    ],
  );
});
