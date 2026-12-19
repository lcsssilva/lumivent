import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/application/status/affected_devices.dart';
import 'package:lumivent/features/lighting/domain/config/board_zone_config.dart';
import 'package:lumivent/features/lighting/domain/config/lighting_config.dart';
import 'package:lumivent/features/lighting/domain/hardware_mode/gpu_hardware_config.dart';
import 'package:lumivent/features/lighting/domain/light_device.dart';
import 'package:lumivent/features/lighting/domain/rgb.dart';

void main() {
  final base = LightingConfig();
  final everything = LightDeviceId.values.toSet();
  final fans = {
    for (final id in LightDeviceId.values)
      if (id.isFan) id,
  };

  test('an identical config affects nothing', () {
    expect(devicesAffectedBy(base, LightingConfig()), isEmpty);
  });

  test('global settings affect every device', () {
    expect(devicesAffectedBy(base, base.copyWith(brightness: .4)), everything);
    expect(
      devicesAffectedBy(base, base.copyWith(effectId: 'spectrum')),
      everything,
    );
    expect(devicesAffectedBy(base, base.copyWith(argbOff: true)), everything);
    expect(
      devicesAffectedBy(
        base,
        base.copyWith(
          effectValues: {
            'solid': {'color': 1},
          },
        ),
      ),
      everything,
    );
  });

  test('a setting that sends nothing affects nothing', () {
    expect(devicesAffectedBy(base, base.copyWith(offOnSleep: false)), isEmpty);
  });

  test('one device edit affects only that device', () {
    final next = base.withDevice(
      LightDeviceId.ram1,
      base.device(LightDeviceId.ram1).copyWith(enabled: false),
    );
    expect(devicesAffectedBy(base, next), {LightDeviceId.ram1});
  });

  test('hub settings affect the fan groups', () {
    expect(
      devicesAffectedBy(base, base.copyWith(fanQuantity: [0, 2, 3, 1])),
      fans,
    );
    expect(devicesAffectedBy(base, base.copyWith(alv2Merge: true)), fans);
    expect(
      devicesAffectedBy(base, base.copyWith(alv2MergeOrder: [3, 2, 1, 0])),
      fans,
    );
  });

  test('board zones affect the motherboard, GPU hardware affects the GPU', () {
    final zones = {
      ...base.boardZones,
      0x20: const BoardZoneConfig(color: Rgb(1, 2, 3)),
    };
    expect(devicesAffectedBy(base, base.copyWith(boardZones: zones)), {
      LightDeviceId.motherboard,
    });
    expect(
      devicesAffectedBy(
        base,
        base.copyWith(
          gpuHardware: const GpuHardwareConfig(effect: GpuEffect.rainbow),
        ),
      ),
      {LightDeviceId.gpu},
    );
  });
}
