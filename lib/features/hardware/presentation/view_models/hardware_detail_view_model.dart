import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../devices/devices.dart'
    show devicesProvider, lostDevicesProvider;
import '../../../lighting/lighting.dart'
    show
        LightDeviceId,
        LightOutputStatus,
        LightingConfigX,
        lightingProvider,
        lightingStatusProvider;
import '../../../monitoring/monitoring.dart'
    show monitoringProvider, sensorsStaleProvider;
import '../../../preferences/preferences.dart' show preferencesProvider;
import 'hardware_component_id.dart';
import 'hardware_component_ui_state.dart';
import 'hardware_detail_ui_state.dart';
import 'hardware_output_ui_state.dart';
import 'hardware_outputs_ui_state.dart';
import 'hardware_readings_ui_state.dart';

/// The detail of the component with address id `slug`. It has no actions, so
/// it is an immutable value; the detail view reads each section through
/// `select`.
final hardwareDetailViewModelProvider = Provider.autoDispose
    .family<HardwareDetailUiState, String>((ref, slug) {
      final id = HardwareComponentId.fromSlug(slug);
      if (id == null) return HardwareDetailUiState(slug: slug);
      final monitoring = ref.watch(monitoringProvider);
      final stale = ref.watch(sensorsStaleProvider);
      return HardwareDetailUiState(
        slug: slug,
        component: HardwareComponentUiState.of(
          id,
          history: monitoring.history,
          stale: stale,
          devices: ref.watch(devicesProvider)?.devices,
          ssds: monitoring.ssds,
          lostDevices: ref.watch(lostDevicesProvider),
        ),
        readings: HardwareReadingsUiState(
          history: monitoring.history,
          temperatureUnit: ref.watch(
            preferencesProvider.select((p) => p.temperatureUnit),
          ),
          stale: stale,
          ssds: monitoring.ssds,
          ssdsReadAt: monitoring.ssdsReadAt,
        ),
        outputs: _outputs(ref, id),
      );
    });

/// Lighting devices that belong to each component.
List<LightDeviceId> _lightDevices(HardwareComponentId id) => switch (id) {
  HardwareComponentId.motherboard => [
    LightDeviceId.chassis,
    LightDeviceId.motherboard,
  ],
  HardwareComponentId.memory => [LightDeviceId.ram1, LightDeviceId.ram2],
  HardwareComponentId.gpu => [LightDeviceId.gpu],
  HardwareComponentId.fanHub => [
    LightDeviceId.alv2Group0,
    LightDeviceId.alv2Group1,
    LightDeviceId.alv2Group2,
    LightDeviceId.alv2Group3,
  ],
  HardwareComponentId.cpu || HardwareComponentId.storage => const [],
};

HardwareOutputsUiState _outputs(Ref ref, HardwareComponentId id) {
  final devices = _lightDevices(id);
  if (devices.isEmpty) return const HardwareOutputsUiState();
  final status = ref.watch(lightingStatusProvider);
  if (status == null) return const HardwareOutputsUiState();
  final config = ref.watch(lightingProvider);
  return HardwareOutputsUiState(
    known: true,
    outputs: [
      for (final device in devices)
        // Hub ports without fans are not outputs the user has.
        if (!device.isFan || config.hasFans(device))
          if (status.devices[device] case final LightOutputStatus out)
            HardwareOutputUiState(
              device: device,
              state: out.state,
              issue: out.issue,
              args: out.args,
            ),
    ],
  );
}
