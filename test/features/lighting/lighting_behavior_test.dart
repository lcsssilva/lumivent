import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/lighting.dart';

/// A profile-like config where every behavior and every installation field
/// differs from the defaults.
LightingConfig _other() => LightingConfig(
  argbOff: true,
  brightness: .4,
  offOnSleep: false,
  autoHardware: false,
  effectId: 'rainbow',
  effectValues: const {
    'rainbow': {'speed': 7},
  },
  devices: {
    LightDeviceId.alv2Group1: DeviceLightConfig(
      enabled: false,
      mode: LightMode.fixed,
      fixedColor: const Rgb(1, 2, 3),
      placement: const CanvasRect(200, 100, 50, 20),
    ),
  },
  fanQuantity: const [2, 2, 2, 2],
  alv2Ports: const [0, 1, 2, 3],
  alv2Hardware: [
    for (var i = 0; i < 4; i++) Alv2HardwareConfig(mode: 'Rainbow', speed: i),
  ],
  alv2Merge: true,
  alv2MergeMode: 'Tunnel',
  alv2MergeHardware: const Alv2HardwareConfig(mode: 'Meteor'),
  alv2MergeOrder: const [3, 2, 1, 0],
  boardZones: const {0x20: BoardZoneConfig(speed: 1)},
  gpuHardware: const GpuHardwareConfig(effect: GpuEffect.wave),
);

void main() {
  group('LightingConfig.withBehaviorOf', () {
    final current = LightingConfig(
      devices: {
        LightDeviceId.alv2Group1: DeviceLightConfig(
          placement: const CanvasRect(5, 5, 90, 30),
        ),
      },
    );
    final merged = current.withBehaviorOf(_other());

    test('takes what the lights do', () {
      expect(merged.argbOff, isTrue);
      expect(merged.brightness, .4);
      expect(merged.offOnSleep, isFalse);
      expect(merged.autoHardware, isFalse);
      expect(merged.effectId, 'rainbow');
      expect(merged.effectValues, _other().effectValues);
      expect(merged.alv2Hardware, _other().alv2Hardware);
      expect(merged.alv2Merge, isTrue);
      expect(merged.alv2MergeMode, 'Tunnel');
      expect(merged.alv2MergeHardware, _other().alv2MergeHardware);
      expect(merged.boardZones, _other().boardZones);
      expect(merged.gpuHardware, _other().gpuHardware);
      final device = merged.device(LightDeviceId.alv2Group1);
      expect(device.enabled, isFalse);
      expect(device.mode, LightMode.fixed);
      expect(device.fixedColor, const Rgb(1, 2, 3));
    });

    test('keeps the physical installation', () {
      expect(merged.fanQuantity, current.fanQuantity);
      expect(merged.alv2Ports, current.alv2Ports);
      expect(merged.alv2MergeOrder, current.alv2MergeOrder);
      for (final id in LightDeviceId.values) {
        expect(merged.device(id).placement, current.device(id).placement);
      }
      expect(
        merged.device(LightDeviceId.alv2Group1).placement,
        const CanvasRect(5, 5, 90, 30),
      );
    });

    test('is idempotent and keeps the config of the same behavior', () {
      expect(merged.withBehaviorOf(_other()), merged);
      expect(current.withBehaviorOf(current), current);
    });
  });

  group('LightingConfig.hasBehaviorOf', () {
    test('ignores the installation fields', () {
      final other = _other();
      final sameBehavior = LightingConfig().withBehaviorOf(other);
      expect(sameBehavior.hasBehaviorOf(other), isTrue);
      expect(LightingConfig().hasBehaviorOf(other), isFalse);
    });

    test('sees a changed behavior field', () {
      final other = _other();
      final merged = LightingConfig().withBehaviorOf(other);
      expect(merged.copyWith(brightness: .5).hasBehaviorOf(other), isFalse);
      expect(
        merged.withEffectValue('rainbow', 'speed', 8).hasBehaviorOf(other),
        isFalse,
      );
      expect(merged.copyWith(argbOff: false).hasBehaviorOf(other), isFalse);
    });

    test('does not see a moved device or a changed fan count', () {
      final other = _other();
      final merged = LightingConfig().withBehaviorOf(other);
      final edited = merged
          .withFanQuantity(1, 6)
          .withMergeOrderSwapped(0, 1)
          .withDevice(
            LightDeviceId.alv2Group2,
            merged
                .device(LightDeviceId.alv2Group2)
                .copyWith(placement: const CanvasRect(0, 0, 10, 10)),
          );
      expect(edited.hasBehaviorOf(other), isTrue);
    });
  });
}
