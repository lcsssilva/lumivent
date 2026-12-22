import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/devices/devices.dart';

DeviceInfo _info(DeviceStatus status, Set<DeviceCapability> capabilities) =>
    DeviceInfo(
      id: 'd',
      kind: DeviceKind.gpu,
      label: DeviceLabel.graphicsCard,
      model: 'GPU',
      status: status,
      capabilities: capabilities,
    );

void main() {
  test('capabilities default to none', () {
    final info = DeviceInfo(
      id: 'd',
      kind: DeviceKind.gpu,
      label: DeviceLabel.graphicsCard,
      model: 'GPU',
      status: DeviceStatus.ok,
    );
    expect(info.capabilities, isEmpty);
    expect(info.supports(DeviceCapability.lighting), isFalse);
  });

  test('an ok device supports only what it lists', () {
    final info = _info(DeviceStatus.ok, {DeviceCapability.lighting});
    expect(info.supports(DeviceCapability.lighting), isTrue);
    expect(info.supports(DeviceCapability.hardwareEffects), isFalse);
  });

  test('a device that is not ok supports nothing but keeps the list', () {
    for (final status in DeviceStatus.values) {
      if (status == DeviceStatus.ok) continue;
      final info = _info(status, {DeviceCapability.lighting});
      expect(
        info.supports(DeviceCapability.lighting),
        isFalse,
        reason: '$status',
      );
      expect(info.capabilities, {DeviceCapability.lighting});
    }
  });
}
