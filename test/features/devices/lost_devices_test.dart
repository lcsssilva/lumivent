import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/devices/devices.dart';

import '../../fake_engine.dart';

DevicesChanged _scan(Map<String, DeviceStatus> statuses) => DevicesChanged(
  DeviceSnapshot(
    devices: [
      for (final MapEntry(:key, :value) in statuses.entries)
        DeviceInfo(
          id: key,
          kind: DeviceKind.gpu,
          label: DeviceLabel.graphicsCard,
          model: 'Model $key',
          status: value,
        ),
    ],
    conflicts: const [],
    scannedAt: DateTime(2026),
  ),
);

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = ProviderContainer(
      overrides: [engineProvider.overrideWithValue(engine)],
    );
    container.listen(lostDevicesProvider, (_, _) {});
  });
  tearDown(() => container.dispose());

  Future<Set<String>> scan(Map<String, DeviceStatus> statuses) async {
    engine.emit(_scan(statuses));
    await Future<void>.delayed(Duration.zero);
    return container.read(lostDevicesProvider);
  }

  test('nothing is lost before the first scan', () {
    expect(container.read(lostDevicesProvider), isEmpty);
  });

  test('a device connected and then missing is lost', () async {
    expect(await scan({'gpu': DeviceStatus.ok}), isEmpty);
    expect(await scan({'gpu': DeviceStatus.missing}), {'gpu'});
  });

  test('a device missing from the start is not lost', () async {
    expect(await scan({'gpu': DeviceStatus.missing}), isEmpty);
    expect(await scan({'gpu': DeviceStatus.missing}), isEmpty);
  });

  test('a device that comes back is no longer lost', () async {
    await scan({'gpu': DeviceStatus.ok});
    expect(await scan({'gpu': DeviceStatus.missing}), {'gpu'});
    expect(await scan({'gpu': DeviceStatus.ok}), isEmpty);
    expect(await scan({'gpu': DeviceStatus.missing}), {'gpu'});
  });

  test('other problems are not a loss', () async {
    await scan({'gpu': DeviceStatus.ok});
    expect(await scan({'gpu': DeviceStatus.noPermission}), isEmpty);
  });
}
