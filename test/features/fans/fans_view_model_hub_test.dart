import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/status_tone.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/presentation/view_models/fans_ui_state.dart';
import 'package:lumivent/features/fans/presentation/view_models/fans_view_model.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';
import '../hardware/hardware_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = dashboardContainer(engine);
    container.listen(fansViewModelProvider, (_, _) {});
    addTearDown(container.dispose);
  });

  FansUiState ui() => container.read(fansViewModelProvider);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('the hub device comes from the last scan', () async {
    expect(ui().hubDevice, isNull);
    expect(ui().hubControlsEnabled, isTrue);

    engine.emit(
      scanOf([
        deviceOf(DeviceKind.gpu),
        deviceOf(DeviceKind.fans, status: DeviceStatus.missing),
      ]),
    );
    await settle();
    expect(ui().hubDevice?.kind, DeviceKind.fans);
    expect(ui().hubControlsEnabled, isFalse);

    engine.emit(scanOf([deviceOf(DeviceKind.fans)]));
    await settle();
    expect(ui().hubControlsEnabled, isTrue);
  });

  test(
    'the loop status unlocks the controls and keeps the selection',
    () async {
      engine.emit(
        scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.error)]),
      );
      await settle();
      container.read(fansViewModelProvider.notifier).selectGroup(2);
      expect(ui().hubControlsEnabled, isFalse);

      engine.emit(const FansStatus([], hubOk: true));
      await settle();
      expect(ui().hubControlsEnabled, isTrue);
      expect(ui().selectedIndex, 2);
      expect(ui().hubDevice, isNotNull);
    },
  );

  test('stale follows the age of the last sample', () async {
    expect(ui().stale, isFalse);
    engine.emit(
      sensorsUpdate({
        Metrics.cpuTctl: 50,
      }, at: DateTime.now().subtract(const Duration(minutes: 1))),
    );
    await settle();
    expect(ui().stale, isTrue);

    engine.emit(sensorsUpdate({Metrics.cpuTctl: 50}));
    await settle();
    expect(ui().stale, isFalse);
  });

  test('a hub lost during the session is told from one never found', () async {
    engine.emit(
      scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
    );
    await settle();
    expect(ui().hubLost, isFalse);
    expect(ui().hubBannerTone, StatusTone.warn);

    engine.emit(scanOf([deviceOf(DeviceKind.fans)]));
    await settle();
    expect(ui().hubLost, isFalse);

    engine.emit(
      scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
    );
    await settle();
    expect(ui().hubLost, isTrue);
    expect(ui().hubBannerTone, StatusTone.disconnected);

    container.read(fansViewModelProvider.notifier).selectGroup(2);
    expect(ui().hubLost, isTrue);
  });

  test('renaming works with the hub unusable', () async {
    engine.emit(
      scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
    );
    await settle();
    container.read(fansViewModelProvider.notifier)
      ..selectGroup(1)
      ..renameGroup('Front');
    expect(container.read(fansProvider)[1].name, 'Front');
  });
}
