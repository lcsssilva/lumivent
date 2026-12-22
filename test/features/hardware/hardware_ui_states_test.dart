import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_capability.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_capability_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_id.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_output_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_outputs_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_sensor_status.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_ui_state.dart';
import 'package:lumivent/features/lighting/lighting.dart';

void main() {
  group('HardwareOutputUiState', () {
    test('equality compares device, state, issue, and args', () {
      const a = HardwareOutputUiState(
        device: LightDeviceId.alv2Group1,
        state: LightOutputState.unavailable,
        issue: LightOutputIssue.blocked,
        args: ['reason'],
      );
      const same = HardwareOutputUiState(
        device: LightDeviceId.alv2Group1,
        state: LightOutputState.unavailable,
        issue: LightOutputIssue.blocked,
        args: ['reason'],
      );
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(
        a,
        isNot(
          const HardwareOutputUiState(
            device: LightDeviceId.alv2Group2,
            state: LightOutputState.unavailable,
            issue: LightOutputIssue.blocked,
            args: ['reason'],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const HardwareOutputUiState(
            device: LightDeviceId.alv2Group1,
            state: LightOutputState.ok,
            issue: LightOutputIssue.blocked,
            args: ['reason'],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const HardwareOutputUiState(
            device: LightDeviceId.alv2Group1,
            state: LightOutputState.unavailable,
            issue: LightOutputIssue.hub,
            args: ['reason'],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const HardwareOutputUiState(
            device: LightDeviceId.alv2Group1,
            state: LightOutputState.unavailable,
            issue: LightOutputIssue.blocked,
            args: ['other'],
          ),
        ),
      );
    });
  });

  group('HardwareOutputsUiState', () {
    test('equality compares known and the output list', () {
      const output = HardwareOutputUiState(
        device: LightDeviceId.gpu,
        state: LightOutputState.ok,
      );
      const a = HardwareOutputsUiState(known: true, outputs: [output]);
      const same = HardwareOutputsUiState(known: true, outputs: [output]);
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(a, isNot(const HardwareOutputsUiState(known: false)));
      expect(a, isNot(const HardwareOutputsUiState(known: true, outputs: [])));
    });
  });

  group('HardwareCapabilityUiState', () {
    test('equality compares capability and usability', () {
      const a = HardwareCapabilityUiState(
        HardwareCapability.fanControl,
        usable: true,
      );
      const same = HardwareCapabilityUiState(
        HardwareCapability.fanControl,
        usable: true,
      );
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(
        a,
        isNot(
          const HardwareCapabilityUiState(
            HardwareCapability.lighting,
            usable: true,
          ),
        ),
      );
      expect(
        a,
        isNot(
          const HardwareCapabilityUiState(
            HardwareCapability.fanControl,
            usable: false,
          ),
        ),
      );
    });
  });

  group('HardwareUiState', () {
    const component = HardwareComponentUiState(
      id: HardwareComponentId.cpu,
      sensors: HardwareSensorStatus.live,
      models: [],
      devices: [],
      devicesKnown: false,
      read: {HardwareCapability.temperature},
    );

    test('equality compares components, conflicts, and staleness', () {
      const a = HardwareUiState(
        components: [component],
        conflicts: ['OpenRGB'],
      );
      const same = HardwareUiState(
        components: [component],
        conflicts: ['OpenRGB'],
      );
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(
        a,
        isNot(const HardwareUiState(components: [component], conflicts: [])),
      );
      expect(
        a,
        isNot(
          const HardwareUiState(
            components: [component],
            conflicts: ['OpenRGB'],
            stale: true,
          ),
        ),
      );
      expect(
        a,
        isNot(const HardwareUiState(components: [], conflicts: ['OpenRGB'])),
      );
    });
  });
}
